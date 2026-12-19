# Fo4Mods

Headless Fallout 4 mod monorepo: Papyrus (`Caprica`), plugins (`Mutagen` / `Spriggit YAML`), and GitHub Actions packaging.

## Layout

```
mods/
  <ModId>/
    mod.json              # build manifest
    Scripts/Source/User/  # .psc sources (Caprica)
    Plugin/<Mod>.esp/     # Spriggit YAML (source of truth for .esp)
build/
  PluginGenerator/        # optional Mutagen C# to regenerate a binary .esp
shared/
  papyrus/                # Institute flags + minimal compile stubs for CI
mods.json                 # mods included in CI matrix
```

## Eyebot Hauler

Standalone Eyebot pack-mule: follows the player, unloads cargo to a workshop container (weapon/ammo kept), uses `OnTimerGameTime` for travel while settlements are unloaded, and recalls via holotape (Diamond City / Goodneighbor).

Rebuild plugin YAML from C# (optional):

```powershell
dotnet run --project build/PluginGenerator/PluginGenerator -- --output mods/EyebotHauler/dist/EyebotHauler.esp
.tools/SpriggitCLI/Spriggit.CLI.exe serialize -i mods/EyebotHauler/dist/EyebotHauler.esp -o mods/EyebotHauler/Plugin/EyebotHauler.esp --GameRelease Fallout4 --PackageName Spriggit.Yaml --PackageVersion 0.41.0
```

Local build (after fetching tools into `.tools/` as in CI):

```powershell
.github/scripts/Build-Mod.ps1 -ModId EyebotHauler
```

Output: `mods/EyebotHauler/dist/EyebotHauler.zip` (`Data/`, Scripts under `Data/Scripts/User/`).

## Adding another mod

1. Copy `mods/EyebotHauler` structure and `mod.json`.
2. Add the id to `mods.json` and the `matrix.mod` list in `.github/workflows/build.yml`.