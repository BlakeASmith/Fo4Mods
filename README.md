# Fo4Mods

Headless Fallout 4 mod monorepo: Papyrus (`Caprica`), plugins (`Mutagen` / `Spriggit YAML`), and GitHub Actions packaging.

## Layout

```
mods/
  <ModId>/
    mod.json              # build manifest
    Scripts/Source/User/  # .psc sources (Caprica)
    Plugin/<Mod>.esp/     # Spriggit YAML (source of truth for .esp), or per-mod build/PluginGenerator/
build/
  PluginGenerator/        # optional Mutagen C# for Eyebot Hauler plugin regeneration
shared/
  papyrus/                # Institute flags + minimal compile stubs for CI
  reference/              # shared modding refs (coords, FormIDs, screenshots)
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

Output: `mods/EyebotHauler/dist/EyebotHauler.zip` (`Data/EyebotHauler.esp`, compiled scripts as loose `Data/Scripts/*.pex`).

## Starter Lockpicks

Separate mod under `mods/StarterLockpicks/` (see **`mods/StarterLockpicks/DESIGN.md`** for lore: vault personal-effects box / future bug-out bag; small pre-War items only). On a new game, adds **bobby pins** (default **2**). Configure via `Config/StarterLockpicks.ini` (`[Items] Lockpick=`); the build syncs that value into the plugin global. Ships as one **`StarterLockpicks.zip`** FOMOD package (MO2/Vortex).

## Downloads (GitHub Releases)

Published zips are on [GitHub Releases](https://github.com/BlakeASmith/Fo4Mods/releases). **Eyebot Hauler:** merge the zip’s `Data/` into your game folder. **Starter Lockpicks:** install the zip via your mod manager (FOMOD); the archive contains `fomod/`, `base/`, and `presets/`.

**Prereleases (automatic on `main`)**

- Set `version` in `mods/<ModId>/mod.json`.
- After a successful build, CI publishes or refreshes a rolling prerelease tagged `<ModId>-pre-<version>` (only when that mod’s folder changed).
- Download the latest zip from [Releases](https://github.com/BlakeASmith/Fo4Mods/releases); prereleases stay marked as prerelease on GitHub.

**Tagged release**

- Push a tag: `StarterLockpicks-v0.1.0` or `EyebotHauler-v0.2.2` (pattern `<ModId>-v<semver>`).
- Or run **Release mod zip** (workflow_dispatch) with mod id + version.
- Versions starting with `0.` or containing `-` are published as prerelease; use `1.0.0` when you want a stable release.

Each release includes the zip built under `mods/<ModId>/dist/` (FOMOD installer package for Starter Lockpicks).

## Adding another mod

1. Copy `mods/EyebotHauler` structure and `mod.json`.
2. Add the id to `mods.json`, the `matrix.mod` list in `.github/workflows/build.yml`, and the release workflow `choice` options in `.github/workflows/release.yml`.