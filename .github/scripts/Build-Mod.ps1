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

New-Item -ItemType Directory -Force -Path $dist, $scriptsOut | Out-Null

$spriggit = Join-Path $RepoRoot '.tools\SpriggitCLI\Spriggit.CLI.exe'
$spriggitIn = Join-Path $RepoRoot "mods\$ModId\$($modJson.spriggitInput)"
& $spriggit deserialize --InputPath $spriggitIn --OutputPath $pluginOut
if ($LASTEXITCODE -ne 0) { throw "Spriggit deserialize failed for $ModId" }

$caprica = Join-Path $RepoRoot '.tools\Caprica\Caprica.exe'
$flags = Join-Path $RepoRoot 'shared\papyrus\Institute_Papyrus_Flags.flg'
$importBase = Join-Path $RepoRoot 'shared\papyrus\import\Base'

Push-Location $src
try {
    Get-ChildItem -Filter '*.psc' | ForEach-Object {
        & $caprica --game fallout4 --flags $flags --import $importBase --output $scriptsOut --ignorecwd -r -q $_.Name
        if ($LASTEXITCODE -ne 0) { throw "Caprica failed on $($_.Name)" }
    }
}
finally {
    Pop-Location
}

$zipPath = Join-Path $dist $modJson.artifactZip
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
$stage = Join-Path $dist 'package'
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Force -Path (Join-Path $stage 'Data\Scripts\User') | Out-Null
Copy-Item $pluginOut (Join-Path $stage "Data\$($modJson.pluginFile)")
Copy-Item "$scriptsOut\*.pex" (Join-Path $stage 'Data\Scripts\User\') -ErrorAction SilentlyContinue
Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zipPath -Force
Write-Host "Built $zipPath"