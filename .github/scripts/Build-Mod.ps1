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

function Get-BuiltPluginGeneratorExe {
    param([string]$GeneratorProject)
    $projectPath = (Resolve-Path $GeneratorProject).Path
    if ($script:PluginGeneratorExeByProject.ContainsKey($projectPath)) {
        return $script:PluginGeneratorExeByProject[$projectPath]
    }
    & dotnet build $projectPath -c Release --nologo -v:q *> $null
    if ($LASTEXITCODE -ne 0) { throw "PluginGenerator build failed ($projectPath)" }
    $projDir = Split-Path $projectPath -Parent
    $projName = [IO.Path]::GetFileNameWithoutExtension($projectPath)
    $tfm = 'net10.0'
    foreach ($line in Get-Content $projectPath) {
        if ($line -match '<TargetFramework>\s*(?<tfm>[^<]+)\s*</TargetFramework>') {
            $tfm = $Matches.tfm.Trim()
            break
        }
    }
    $exePath = Join-Path $projDir "bin\Release\$tfm\$projName.exe"
    if (-not (Test-Path $exePath)) { throw "PluginGenerator exe not found after build ($exePath)" }
    $script:PluginGeneratorExeByProject[$projectPath] = $exePath
    return $exePath
}

$script:PluginGeneratorExeByProject = @{}

function Invoke-PluginGenerator {
    param(
        [string]$GeneratorProject,
        [string]$OutputPath,
        [hashtable]$ExtraArgs = @{},
        [switch]$Quiet
    )
    $exe = Get-BuiltPluginGeneratorExe -GeneratorProject $GeneratorProject
    $genArgs = @('--output', $OutputPath)
    foreach ($key in $ExtraArgs.Keys) {
        $genArgs += @("--$key", "$($ExtraArgs[$key])")
    }
    if ($Quiet) {
        & $exe @genArgs *> $null
    }
    else {
        & $exe @genArgs
    }
    if ($LASTEXITCODE -ne 0) { throw "PluginGenerator failed ($GeneratorProject)" }
}

function New-ConfigIniFromTemplate {
    param(
        [string]$TemplatePath,
        [string]$OutPath,
        [int]$LockpickCount,
        [int]$PreWarMoneyCount,
        [int]$MultitoolGrant
    )
    $dir = Split-Path $OutPath -Parent
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $wLock = $false
    $wMoney = $false
    $wTool = $false
    $outLines = foreach ($line in Get-Content $TemplatePath) {
        if ($line -match '^(?<pfx>\s*Lockpick\s*=\s*)\d+(?<sfx>\s*)$') {
            $wLock = $true
            "{0}{1}{2}" -f $Matches.pfx, $LockpickCount, $Matches.sfx
        }
        elseif ($line -match '^(?<pfx>\s*PreWarMoney\s*=\s*)\d+(?<sfx>\s*)$') {
            $wMoney = $true
            "{0}{1}{2}" -f $Matches.pfx, $PreWarMoneyCount, $Matches.sfx
        }
        elseif ($line -match '^(?<pfx>\s*Multitool\s*=\s*)\d+(?<sfx>\s*)$') {
            $wTool = $true
            "{0}{1}{2}" -f $Matches.pfx, $MultitoolGrant, $Matches.sfx
        }
        else {
            $line
        }
    }
    if (-not $wLock) { throw "Lockpick= line not found in $TemplatePath" }
    if (-not $wMoney) { throw "PreWarMoney= line not found in $TemplatePath" }
    if (-not $wTool) { throw "Multitool= line not found in $TemplatePath" }
    Set-Content -Path $OutPath -Value $outLines -Encoding UTF8
}

function Write-StarterLockpicksFomodModuleConfig {
    param(
        [string]$OutPath,
        [int[]]$LockpickCounts,
        [int[]]$PreWarMoneyCounts
    )
    $lpPlugins = ($LockpickCounts | ForEach-Object {
        $desc = switch ($_) { 2 { "$_ — default" } default { "$_" } }
        "            <plugin name=`"$_`"><description>$desc</description></plugin>"
    }) -join "`n"
    $pmPlugins = ($PreWarMoneyCounts | ForEach-Object {
        $desc = switch ($_) { 15 { "$_ — default (wallet)" } default { "$_" } }
        "            <plugin name=`"$_`"><description>$desc</description></plugin>"
    }) -join "`n"
    $folders = foreach ($lp in $LockpickCounts) {
        foreach ($pm in $PreWarMoneyCounts) {
            @"
        <folder source="presets\$lp-$pm" destination="" priority="2">
          <condition>
            <dependencies>
              <dependency descriptor="BobbyPinCount" value="$lp"/>
              <dependency descriptor="PreWarMoney" value="$pm"/>
            </dependencies>
          </condition>
        </folder>
"@
        }
    }
    $folderBlock = $folders -join "`n"
    $xml = @"
<?xml version="1.0" encoding="UTF-8"?>
<config xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="https://raw.githubusercontent.com/ModOrganizer2/modorganizer-basic_installer/master/dtd/ModuleConfig3.0.xsd">
  <moduleName>Starter Lockpicks</moduleName>
  <installSteps order="Explicit">
    <installStep name="Bobby pin count">
      <optionalFileGroups order="Explicit">
        <group name="BobbyPinCount" type="SelectExactlyOne">
          <plugins order="Explicit">
$lpPlugins
          </plugins>
        </group>
      </optionalFileGroups>
    </installStep>
    <installStep name="Pre-War money">
      <optionalFileGroups order="Explicit">
        <group name="PreWarMoney" type="SelectExactlyOne">
          <plugins order="Explicit">
$pmPlugins
          </plugins>
        </group>
      </optionalFileGroups>
    </installStep>
    <installStep name="Install">
      <files>
        <folder source="base" destination="" priority="1" />
$folderBlock
      </files>
    </installStep>
  </installSteps>
</config>
"@
    Set-Content -Path $OutPath -Value $xml -Encoding UTF8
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
$lockpickForMain = 2
$preWarMoneyForMain = 15
$multitoolForMain = 1
if ($modJson.configIni) {
    $iniPath = Join-Path $RepoRoot "mods\$ModId\$($modJson.configIni)"
    $parsed = Get-IniKeyValue -Path $iniPath -Section 'Items' -Key 'Lockpick' -Default '2'
    if ($parsed -match '^\d+$') { $lockpickForMain = [int]$parsed }
    $parsed = Get-IniKeyValue -Path $iniPath -Section 'Items' -Key 'PreWarMoney' -Default '15'
    if ($parsed -match '^\d+$') { $preWarMoneyForMain = [int]$parsed }
    $parsed = Get-IniKeyValue -Path $iniPath -Section 'Items' -Key 'Multitool' -Default '1'
    if ($parsed -match '^\d+$') { $multitoolForMain = [int]$parsed }
}
$generatorProject = $modJson.pluginGeneratorProject
if ($generatorProject) {
    $generatorProject = Join-Path $RepoRoot "mods\$ModId\$generatorProject"
    $extra = @{}
    if ($modJson.configIni) {
        $extra['lockpick'] = $lockpickForMain
        $extra['prewarmoney'] = $preWarMoneyForMain
        $extra['multitool'] = $multitoolForMain
    }
    Invoke-PluginGenerator -GeneratorProject $generatorProject -OutputPath $pluginOut -ExtraArgs $extra
}
elseif ($modJson.spriggitInput) {
    $spriggitIn = Join-Path $RepoRoot "mods\$ModId\$($modJson.spriggitInput)"
    Invoke-SpriggitDeserialize -SpriggitExe $spriggit -InputPath $spriggitIn -OutputPath $pluginOut
}
else {
    throw "mod.json for $ModId needs spriggitInput or pluginGeneratorProject"
}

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
$fomodSrc = Join-Path $RepoRoot "mods\$ModId\fomod"
$buildFomod = (Test-Path $fomodSrc) -and ($null -ne $modJson.fomodPresetCounts)

if (-not $buildFomod) {
    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
    $stage = Join-Path $dist 'package'
    if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
    # Compiled scripts must match plugin script names at Data/Scripts/*.pex (not Source/User).
    # See https://fallout.wiki/wiki/Resource:Creation_Kit/Papyrus_FAQs#Where_should_compiled_scripts_be_placed?
    New-Item -ItemType Directory -Force -Path (Join-Path $stage 'Data\Scripts') | Out-Null
    Copy-Item $pluginOut (Join-Path $stage "Data\$($modJson.pluginFile)")
    Copy-Item "$scriptsOut\*.pex" (Join-Path $stage 'Data\Scripts\')
    if ($modJson.configIni -and $modJson.configIniDataPath) {
        $iniTemplate = Join-Path $RepoRoot "mods\$ModId\$($modJson.configIni)"
        $iniOut = Join-Path $stage "Data\$($modJson.configIniDataPath)"
        New-ConfigIniFromTemplate -TemplatePath $iniTemplate -OutPath $iniOut -LockpickCount $lockpickForMain -PreWarMoneyCount $preWarMoneyForMain -MultitoolGrant $multitoolForMain
    }
    Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zipPath -Force
    Write-Host "Built $zipPath"
}

if ($buildFomod) {
    if (-not (Test-Path $fomodSrc)) { throw "FOMOD source missing at $fomodSrc" }
    $iniTemplate = Join-Path $RepoRoot "mods\$ModId\$($modJson.configIni)"
    $fomodStage = Join-Path $dist 'fomod-stage'
    if (Test-Path $fomodStage) { Remove-Item $fomodStage -Recurse -Force }
    Copy-Item $fomodSrc (Join-Path $fomodStage 'fomod') -Recurse -Force
    $moneyPresets = @($modJson.fomodPreWarMoneyCounts)
    if ($moneyPresets.Count -eq 0) { $moneyPresets = @(0, 15, 30, 60) }
    if ($modJson.fomodPreWarMoneyCounts) {
        Write-StarterLockpicksFomodModuleConfig -OutPath (Join-Path $fomodStage 'fomod\ModuleConfig.xml') -LockpickCounts @($modJson.fomodPresetCounts) -PreWarMoneyCounts $moneyPresets
    }
    $iniDataRel = $modJson.configIniDataPath
    $iniDataDir = if ($iniDataRel) { Split-Path $iniDataRel -Parent } else { '' }
    $baseData = Join-Path $fomodStage 'base\Data'
    $baseDirs = @(Join-Path $baseData 'Scripts')
    if ($iniDataDir) { $baseDirs += Join-Path $baseData $iniDataDir }
    New-Item -ItemType Directory -Force -Path $baseDirs | Out-Null
    Copy-Item $pluginOut (Join-Path $baseData $modJson.pluginFile)
    Copy-Item "$scriptsOut\*.pex" (Join-Path $baseData 'Scripts\')
    if ($iniDataRel) {
        New-ConfigIniFromTemplate -TemplatePath $iniTemplate -OutPath (Join-Path $baseData $iniDataRel) -LockpickCount $lockpickForMain -PreWarMoneyCount $preWarMoneyForMain -MultitoolGrant $multitoolForMain
    }
    $presets = @($modJson.fomodPresetCounts)
    if ($presets.Count -eq 0) { $presets = @($lockpickForMain) }
    $presetTotal = $presets.Count * $moneyPresets.Count
    Write-Host "StarterLockpicks FOMOD: generating $presetTotal preset ESPs ($($presets.Count) pin x $($moneyPresets.Count) money); multitool=$multitoolForMain from repo ini"
    foreach ($lp in $presets) {
        foreach ($pm in $moneyPresets) {
            $presetRoot = Join-Path $fomodStage "presets\$lp-$pm\Data"
            if ($iniDataDir) {
                New-Item -ItemType Directory -Force -Path (Join-Path $presetRoot $iniDataDir) | Out-Null
            }
            else {
                New-Item -ItemType Directory -Force -Path $presetRoot | Out-Null
            }
            $presetEspDir = Join-Path $dist "preset-$lp-$pm"
            New-Item -ItemType Directory -Force -Path $presetEspDir | Out-Null
            $presetEsp = Join-Path $presetEspDir $modJson.pluginFile
            Invoke-PluginGenerator -GeneratorProject $generatorProject -OutputPath $presetEsp -ExtraArgs @{ lockpick = $lp; prewarmoney = $pm; multitool = $multitoolForMain } -Quiet
            Copy-Item $presetEsp (Join-Path $presetRoot $modJson.pluginFile)
            if ($iniDataRel) {
                New-ConfigIniFromTemplate -TemplatePath $iniTemplate -OutPath (Join-Path $presetRoot $iniDataRel) -LockpickCount $lp -PreWarMoneyCount $pm -MultitoolGrant $multitoolForMain
            }
        }
    }
    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
    Compress-Archive -Path (Join-Path $fomodStage '*') -DestinationPath $zipPath -Force
    Write-Host "Built FOMOD $zipPath"
}