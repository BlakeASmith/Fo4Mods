param(
    [Parameter(Mandatory = $true)]
    [string]$ModId,
    [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
)

$ErrorActionPreference = 'Stop'
$modJson = Get-Content (Join-Path $RepoRoot "mods\$ModId\mod.json") -Raw | ConvertFrom-Json
$dist = Join-Path $RepoRoot "mods\$ModId\dist"
$pluginOut = Join-Path $dist $modJson.pluginFile
$scriptsOut = Join-Path $dist 'Scripts'
$src = Join-Path $RepoRoot "mods\$ModId\$($modJson.scriptsSource)"

function Get-CapricaExe {
    if ($env:CAPRICA_EXE -and (Test-Path $env:CAPRICA_EXE)) { return $env:CAPRICA_EXE }
    foreach ($root in @($env:F4FORGE_TOOLS, (Join-Path $RepoRoot '.tools'))) {
        if (-not $root -or -not (Test-Path $root)) { continue }
        $hit = Get-ChildItem $root -Recurse -Filter 'Caprica.exe' -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -notmatch 'Caprica020|CapricaOrvid' } |
            Select-Object -First 1
        if ($hit) { return $hit.FullName }
    }
    throw 'Caprica.exe not found (set CAPRICA_EXE or install via f4forge tools sync)'
}

function Invoke-CapricaFile {
    param(
        [string]$CapricaExe,
        [string]$PscPath,
        [string]$StageSourceDir,
        [string]$ImportDir,
        [string]$FlagsFile,
        [string]$OutDir,
        [int]$MaxAttempts = 5
    )
    $name = [IO.Path]::GetFileName($PscPath)
    $attempt = 0
    while ($true) {
        $attempt++
        try {
            New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
            $imp = "$StageSourceDir;$ImportDir"
            & $CapricaExe -g fallout4 --async-read 0 --async-write 0 -f $FlagsFile -i $imp -o $OutDir --ignorecwd $PscPath 2>&1 | Tee-Object -Variable capricaLog | Out-Host
            $text = ($capricaLog | Out-String)
            $retry = ($text -match 'resource deadlock would occur|ios_base::failbit') -and $attempt -lt $MaxAttempts
            if ($retry) {
                Write-Host "Caprica $name attempt $attempt transient failure; retrying..."
                continue
            }
            if ($LASTEXITCODE -ne 0) {
                throw "Caprica failed on $name (exit $LASTEXITCODE)"
            }
            $pex = Join-Path $OutDir ([IO.Path]::ChangeExtension($name, '.pex'))
            if (-not (Test-Path $pex)) {
                throw "Caprica did not emit $pex"
            }
            return
        }
        catch {
            if ($attempt -ge $MaxAttempts) { throw }
        }
    }
}

function Invoke-CapricaCompile {
    param(
        [string]$CapricaExe,
        [string]$SourceDir,
        [string]$ImportDir,
        [string]$FlagsFile,
        [string]$OutDir,
        [string[]]$CompileOrder
    )
    $stageRoot = Join-Path $env:TEMP ("f4m-src-{0}" -f (Get-Random))
    try {
        New-Item -ItemType Directory -Force -Path $stageRoot | Out-Null
        Copy-Item -Path (Join-Path $SourceDir '*.psc') -Destination $stageRoot -Force
        foreach ($rel in $CompileOrder) {
            $psc = Join-Path $stageRoot $rel
            if (-not (Test-Path $psc)) { throw "Missing script $rel" }
            Invoke-CapricaFile -CapricaExe $CapricaExe -PscPath $psc -StageSourceDir $stageRoot -ImportDir $ImportDir -FlagsFile $FlagsFile -OutDir $OutDir
        }
    }
    finally {
        Remove-Item $stageRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

New-Item -ItemType Directory -Force -Path $dist, $scriptsOut | Out-Null

$spriggit = Join-Path $RepoRoot '.tools\SpriggitCLI\Spriggit.CLI.exe'
$spriggitIn = Join-Path $RepoRoot "mods\$ModId\$($modJson.spriggitInput)"
& $spriggit deserialize --InputPath $spriggitIn --OutputPath $pluginOut
if ($LASTEXITCODE -ne 0) { throw "Spriggit deserialize failed for $ModId" }

if (-not (Get-ChildItem $src -Filter '*.psc')) { throw "No .psc files in $src" }

$importBase = Join-Path $RepoRoot 'shared\papyrus\import\Base'
$flagsFile = Join-Path $RepoRoot 'shared\papyrus\Institute_Papyrus_Flags.flg'
$caprica = Get-CapricaExe
$order = @($modJson.compileOrder)
if ($order.Count -eq 0) {
    $order = Get-ChildItem $src -Filter '*.psc' | Sort-Object Name | ForEach-Object { $_.Name }
}
Invoke-CapricaCompile -CapricaExe $caprica -SourceDir $src -ImportDir $importBase -FlagsFile $flagsFile -OutDir $scriptsOut -CompileOrder $order

$zipPath = Join-Path $dist $modJson.artifactZip
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
$stage = Join-Path $dist 'package'
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Force -Path (Join-Path $stage 'Data\Scripts\User') | Out-Null
Copy-Item $pluginOut (Join-Path $stage "Data\$($modJson.pluginFile)")
Copy-Item "$scriptsOut\*.pex" (Join-Path $stage 'Data\Scripts\User\')
Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zipPath -Force
Write-Host "Built $zipPath"