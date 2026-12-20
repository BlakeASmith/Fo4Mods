# Eyebot Hauler — travel & locations

## Behavior

- The hauler does **not** follow the player. It **waits** at destinations.
- Release zip ships `Data/Scripts/*.pex` (not under `Scripts/Source` or a `User` subfolder); plugin script names are un-namespaced (`EH_MainQuest`, etc.). See [CK Papyrus FAQs — compiled script location](https://fallout.wiki/wiki/Resource:Creation_Kit/Papyrus_FAQs#Where_should_compiled_scripts_be_placed?).
- Commands from favoritable **Aid** item **Eyebot Hauler Remote** (`000800`): ingestible → MGEF `EH_ControlUseME` (`CastType: FireAndForget`, archetype **Script**) → `EH_ControlUseEffect` (VMAD: `PlayerRef`, `ControlRemote`, quest + messages) waits out UI with `Utility.WaitMenuMode`, `Message.Show` on root, `EH_MainQuest.ApplyRootMenuChoice`, then **only then** re-adds the remote via `PlayerRef.AddItem` (do not call `Startup()` from the effect—it would re-grant while count is 0 mid-use). **Reference:** [Portable Junk Recycler Mk 2](https://github.com/rux616/Portable-Junk-Recycler-Mk-2) (`PJRM2_EffectManager.psc`). Auto-granted by `EH_MainQuest` on bootstrap/location change.
- First spawn happens when you **send** the hauler somewhere.
- **Travel** uses game-time timers (`EH_TravelGameTimeHours`, default 4h). While traveling the actor is **disabled** (hidden); optional brief `MoveTo` away from the player first.
- **No new commands** (send, mark, workshop unload) while `IsTraveling()`.
- **Workshop unload**: travels to the settlement workbench container, deposits (keeps weapon/ammo), then **stays there** waiting.

## Built-in wait points

- **Diamond City** — `Fallout4.esm` ref `00148B66` (market gate area; tune in CK).
- **Goodneighbor** — `Fallout4.esm` ref `000625DA` (alley entrance area; tune in CK).

Replace with editor-placed `ObjectReference` markers in the plugin when you want exact “Piper speaker” / fast-travel spots.

## Custom wait points

- Remote menu: **Mark wait point here** → places `EH_WaitMarker` at the player, stores up to **8** in quest arrays (`CustomWaitMarkers` / `CustomWaitLabels`).
- **Send** → **Last marked wait point** uses the most recently added marker.

To expose every marked point in the menu, add more `Message` menus or a small MCM later.

## Quest marker

- Remote menu: **Toggle hauler quest marker** → `SetObjectiveDisplayed(10, …)` on quest **EH_MainQuest**.
- Wire objective **10** in the Creation Kit to target the hauler (alias or `Hauler` ref property). Hidden while traveling or when the hauler is disabled.

## Diagnose “remote use, no menu”

Do these before more code changes; each answers a different layer.

1. **Quest + messages (skip ingestible/MGEF)**  
   Console: `startquest EH_MainQuest` then `sqv EH_MainQuest` (running?).  
   With SKSE/Use `CallFunction`: run `EH_MainQuest.ShowHolotapeCommandMenu()`.  
   Menu appears → messages/quest script OK; fault is aid use → MGEF/`EH_ControlUseEffect`.  
   No menu → plugin messages, quest VMAD, or stale `Data/Scripts/*.pex`.

2. **Papyrus log (did the effect script run?)**  
   Enable `Papyrus.1=1` in Fallout4Custom.ini, load, use remote once.  
   Look for `EH_ControlUseEffect` / `EnqueueCommandMenu` / `ShowHolotapeCommandMenu`.  
   No lines → script MGEF likely not firing or PEX not loaded; re-grant may be `GrantControlHolotapeIfNeeded` only.

3. **Stale holotape → aid on same FormID `000800`**  
   PR #14 reused `000800` (was holotape, now ingestible). Favorites/saves can keep old behavior.  
   Drop favorite, `removeitem 800`, install matching zip, `additem 800 1`, re-favorite, retry.

Install tag **`EyebotHauler-pre-<mod.json version>`** from [Releases](https://github.com/BlakeASmith/Fo4Mods/releases) (enable Pre-releases). Confirm `mods/EyebotHauler/mod.json` **version** matches the tag you downloaded.

## Testing (skip intro)

- Remote menu (debug when **`EH_EnableDebugSpawn`** `000811` is missing or &gt; 0): **Spawn hauler here (skip intro)**.
- Sets **`EH_HaulerUnlocked`** (`000812`) and places the eyebot on the player (enabled, waiting).
- Add both globals in CK; until then scripts default to debug menu on and unlocked.
- Console: `set EH_EnableDebugSpawn to 0` to hide debug; intro quest sets **`EH_HaulerUnlocked`** to 0 until repair.

## Plugin follow-ups (CK / Spriggit)

- Quest objective 10 + alias for hauler compass marker.
- Fill `MainQuest` properties (`MsgTravelBusy`, etc.) or rely on form IDs `80C` / `80D` / `810`.
- Refine DC/GN wait refs or add mod-owned marker refs in the plugin.