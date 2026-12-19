param(
    [Parameter(Mandatory = $true)]
    [string]$ModId,
    [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path,
    [string]$ForgeRoot = $env:F4FORGE_ROOT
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

if (-not $ForgeRoot) { throw 'F4FORGE_ROOT must point to a Fallout4-Forge checkout' }
$toolsRoot = if ($env:F4FORGE_TOOLS) { $env:F4FORGE_TOOLS } else { Join-Path $env:RUNNER_TEMP 'f4forge-tools' }
$importBase = Join-Path $RepoRoot 'shared\papyrus\import\Base'

$compileJson = python -m f4forge papyrus compile caprica $src --out $scriptsOut --import-dir $importBase --compiler caprica --no-cache --pretty 2>&1 | Out-String
if ($LASTEXITCODE -ne 0) {
    Write-Host $compileJson
    throw "f4forge papyrus compile failed"
}
$report = $compileJson | ConvertFrom-Json
if ($report.errors -and $report.errors.Count -gt 0) {
    Write-Host $compileJson
    throw "Papyrus compile errors"
}

$zipPath = Join-Path $dist $modJson.artifactZip
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
$stage = Join-Path $dist 'package'
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Force -Path (Join-Path $stage 'Data\Scripts\User') | Out-Null
Copy-Item $pluginOut (Join-Path $stage "Data\$($modJson.pluginFile)")
Copy-Item "$scriptsOut\*.pex" (Join-Path $stage 'Data\Scripts\User\')
Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zipPath -Force
Write-Host "Built $zipPath"