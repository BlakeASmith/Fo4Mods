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

function Get-CapricaStageRoot {
    $base = if ($env:RUNNER_TEMP) { $env:RUNNER_TEMP } else { $env:TEMP }
    return Join-Path $base ("f4{0}" -f (Get-Random -Maximum 999999999))
}

function Invoke-CapricaFile {
    param(
        [string]$CapricaExe,
        [string]$SourceDir,
        [string]$RelName,
        [string]$ImportDir,
        [string]$FlagsFile,
        [string]$OutDir,
        [int]$MaxAttempts = 8
    )
    $attempt = 0
    while ($attempt -lt $MaxAttempts) {
        $attempt++
        $stageRoot = Get-CapricaStageRoot
        try {
            New-Item -ItemType Directory -Force -Path $stageRoot, $OutDir | Out-Null
            Copy-Item -Path (Join-Path $SourceDir '*.psc') -Destination $stageRoot -Force
            $psc = Join-Path $stageRoot $RelName
            if (-not (Test-Path $psc)) { throw "Missing script $RelName" }
            $imp = "$stageRoot;$ImportDir"
            & $CapricaExe -g fallout4 --async-read 0 --async-write 0 -f $FlagsFile -i $imp -o $OutDir --ignorecwd $psc 2>&1 | Tee-Object -Variable capricaLog | Out-Host
            $text = ($capricaLog | Out-String)
            if ($text -match 'resource deadlock would occur|ios_base::failbit') {
                if ($attempt -lt $MaxAttempts) {
                    Write-Host "Caprica $RelName attempt $attempt transient failure; new stage..."
                    continue
                }
            }
            if ($LASTEXITCODE -ne 0) {
                throw "Caprica failed on $RelName (exit $LASTEXITCODE)"
            }
            $pex = Join-Path $OutDir ([IO.Path]::ChangeExtension($RelName, '.pex'))
            if (-not (Test-Path $pex)) {
                throw "Caprica did not emit $pex"
            }
            return
        }
        finally {
            Remove-Item $stageRoot -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    throw "Caprica failed on $RelName after $MaxAttempts attempts"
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
    foreach ($rel in $CompileOrder) {
        Invoke-CapricaFile -CapricaExe $CapricaExe -SourceDir $SourceDir -RelName $rel -ImportDir $ImportDir -FlagsFile $FlagsFile -OutDir $OutDir
    }
}

function Get-IniKeyValue {
    param(
        [string]$Path,
        [string]$Section,
        [string]$Key,
        [string]$Default = ''
    )
    if (-not (Test-Path $Path)) { return $Default }
    $current = ''
    foreach ($line in Get-Content $Path) {
        $trim = $line.Trim()
        if ($trim -match '^\s*;' -or $trim -eq '') { continue }
        if ($trim -match '^\[(.+)\]\s*$') {
            $current = $Matches[1].Trim()
            continue
        }
        if ($current -ne $Section) { continue }
        if ($trim -match '^(?<k>[^=]+)=(?<v>.*)$') {
            if ($Matches.k.Trim() -eq $Key) { return $Matches.v.Trim() }
        }
    }
    return $Default
}

function Set-LockpickGlobalYaml {
    param(
        [string]$SpriggitFolder,
        [int]$Count
    )
    $globalYaml = Get-ChildItem $SpriggitFolder -Recurse -Filter 'CP_LockpickCount*.yaml' -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if (-not $globalYaml) { throw "CP_LockpickCount global yaml not found under $SpriggitFolder" }
    $text = Get-Content $globalYaml.FullName -Raw
    if ($text -notmatch '(?m)^\s*Value:\s*\d+') { throw "Value field missing in $($globalYaml.FullName)" }
    $updated = [regex]::Replace($text, '(?m)^(\s*Value:\s*)\d+', "`${1}$Count", 1)
    [IO.File]::WriteAllText($globalYaml.FullName, $updated)
}

function Copy-SpriggitStaging {
    param(
        [string]$SourceFolder,
        [string]$DestFolder,
        [int]$LockpickCount
    )
    if (Test-Path $DestFolder) { Remove-Item $DestFolder -Recurse -Force }
    Copy-Item -Path $SourceFolder -Destination $DestFolder -Recurse -Force
    Set-LockpickGlobalYaml -SpriggitFolder $DestFolder -Count $LockpickCount
}

function New-CarePackageIni {
    param(
        [string]$TemplatePath,
        [string]$OutPath,
        [int]$LockpickCount
    )
    $dir = Split-Path $OutPath -Parent
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $written = $false
    $outLines = foreach ($line in Get-Content $TemplatePath) {
        if ($line -match '^(?<pfx>\s*Lockpick\s*=\s*)\d+(?<sfx>\s*)$') {
            $written = $true
            "{0}{1}{2}" -f $Matches.pfx, $LockpickCount, $Matches.sfx
        }
        else {
            $line
        }
    }
    if (-not $written) { throw "Lockpick= line not found in $TemplatePath" }
    Set-Content -Path $OutPath -Value $outLines -Encoding UTF8
}

function Invoke-SpriggitDeserialize {
    param(
        [string]$SpriggitExe,
        [string]$InputPath,
        [string]$OutputPath
    )
    & $SpriggitExe deserialize --InputPath $InputPath --OutputPath $OutputPath
    if ($LASTEXITCODE -ne 0) { throw "Spriggit deserialize failed ($InputPath)" }
}

New-Item -ItemType Directory -Force -Path $dist, $scriptsOut | Out-Null

$spriggit = Join-Path $RepoRoot '.tools\SpriggitCLI\Spriggit.CLI.exe'
$spriggitIn = Join-Path $RepoRoot "mods\$ModId\$($modJson.spriggitInput)"
$spriggitDeserializePath = $spriggitIn
$lockpickForMain = 2
if ($modJson.configIni) {
    $iniPath = Join-Path $RepoRoot "mods\$ModId\$($modJson.configIni)"
    $parsed = Get-IniKeyValue -Path $iniPath -Section 'Items' -Key 'Lockpick' -Default '2'
    if ($parsed -match '^\d+$') { $lockpickForMain = [int]$parsed }
    $stageYaml = Join-Path $dist 'spriggit-main'
    Copy-SpriggitStaging -SourceFolder $spriggitIn -DestFolder $stageYaml -LockpickCount $lockpickForMain
    $spriggitDeserializePath = $stageYaml
}
Invoke-SpriggitDeserialize -SpriggitExe $spriggit -InputPath $spriggitDeserializePath -OutputPath $pluginOut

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
if ($modJson.configIni) {
    $iniTemplate = Join-Path $RepoRoot "mods\$ModId\$($modJson.configIni)"
    $iniOut = Join-Path $stage 'Data\CarePackage\CarePackage.ini'
    New-CarePackageIni -TemplatePath $iniTemplate -OutPath $iniOut -LockpickCount $lockpickForMain
}
Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zipPath -Force
Write-Host "Built $zipPath"

if ($modJson.fomodArtifactZip) {
    $fomodSrc = Join-Path $RepoRoot "mods\$ModId\fomod"
    if (-not (Test-Path $fomodSrc)) { throw "FOMOD source missing at $fomodSrc" }
    $iniTemplate = Join-Path $RepoRoot "mods\$ModId\$($modJson.configIni)"
    $fomodStage = Join-Path $dist 'fomod-stage'
    if (Test-Path $fomodStage) { Remove-Item $fomodStage -Recurse -Force }
    Copy-Item $fomodSrc (Join-Path $fomodStage 'fomod') -Recurse -Force
    $baseData = Join-Path $fomodStage 'base\Data'
    New-Item -ItemType Directory -Force -Path (Join-Path $baseData 'Scripts\User'), (Join-Path $baseData 'CarePackage') | Out-Null
    Copy-Item $pluginOut (Join-Path $baseData $modJson.pluginFile)
    Copy-Item "$scriptsOut\*.pex" (Join-Path $baseData 'Scripts\User\')
    New-CarePackageIni -TemplatePath $iniTemplate -OutPath (Join-Path $baseData 'CarePackage\CarePackage.ini') -LockpickCount $lockpickForMain
    $presets = @($modJson.fomodPresetCounts)
    if ($presets.Count -eq 0) { $presets = @($lockpickForMain) }
    foreach ($n in $presets) {
        $presetRoot = Join-Path $fomodStage "presets\$n\Data"
        New-Item -ItemType Directory -Force -Path (Join-Path $presetRoot 'CarePackage') | Out-Null
        $presetYaml = Join-Path $dist "spriggit-preset-$n"
        Copy-SpriggitStaging -SourceFolder $spriggitIn -DestFolder $presetYaml -LockpickCount $n
        $presetEsp = Join-Path $dist "CarePackage-preset-$n.esp"
        Invoke-SpriggitDeserialize -SpriggitExe $spriggit -InputPath $presetYaml -OutputPath $presetEsp
        Copy-Item $presetEsp (Join-Path $presetRoot $modJson.pluginFile)
        New-CarePackageIni -TemplatePath $iniTemplate -OutPath (Join-Path $presetRoot 'CarePackage\CarePackage.ini') -LockpickCount $n
    }
    $fomodZip = Join-Path $dist $modJson.fomodArtifactZip
    if (Test-Path $fomodZip) { Remove-Item $fomodZip -Force }
    Compress-Archive -Path (Join-Path $fomodStage '*') -DestinationPath $fomodZip -Force
    Write-Host "Built $fomodZip"
}