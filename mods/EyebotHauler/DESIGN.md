# Eyebot Hauler — travel & locations

## Behavior

- The hauler does **not** follow the player. It **waits** at destinations.
- Release zip ships `Data/Scripts/*.pex` (not under `Scripts/Source` or a `User` subfolder); plugin script names are un-namespaced (`EH_MainQuest`, etc.). See [CK Papyrus FAQs — compiled script location](https://fallout.wiki/wiki/Resource:Creation_Kit/Papyrus_FAQs#Where_should_compiled_scripts_be_placed?).
- Commands from favoritable **Aid** **Eyebot Hauler Remote** (`000800`): ingestible record shaped like [PJRM2_Item](https://github.com/rux616/Portable-Junk-Recycler-Mk-2/blob/main/spriggit/Portable%20Junk%20Recycler%20Mk%202.esp/Ingestibles/PJRM2_Item.yaml) (bounds, preview, model, `NoAutoCalc`) → MGEF `EH_ControlUseME` (archetype **Script**, `FireAndForget`, VMAD props per [PJRM2_Effect](https://github.com/rux616/Portable-Junk-Recycler-Mk-2/blob/main/spriggit/Portable%20Junk%20Recycler%20Mk%202.esp/MagicEffects/PJRM2_Effect.yaml)) → `EH_ControlUseEffect`: `While Utility.IsInMenuMode` (same as commit `13d8506` / repo before #29), then `EH_MainQuest.ShowHolotapeCommandMenu`, re-add `000800`. **Do not** call `Startup()` from the effect. Grant: `OnUpdate` (1s), player alias, **`OnLocationChange`** (SKK teleports); **`EH_Util.IsPlayerReadyForGrant`** blocks MQ101 mirror stage 0 only — allows **SKK Fast Start** (MQ101 done, MQ102 ≥10, or **Commonwealth**; [SKK article 1038](https://www.nexusmods.com/fallout4/articles/1038)); VMAD `ControlRemote` → `800`.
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
   Look for `EH_ControlUseEffect` / `ShowHolotapeCommandMenu`.  
   No lines → MGEF not firing or PEX not loaded; grant path is `GrantControlRemoteToActor` on alias/`OnUpdate`.

3. **Stale favorite on `000815` / holotape `000816`**  
   Those FormIDs were a bad split (#29/#32). `0.2.19` removes them from inventory and re-grants **`000800`**. Re-favorite **Eyebot Hauler Remote** (`000800`).

Install tag **`EyebotHauler-pre-<mod.json version>`** from [Releases](https://github.com/BlakeASmith/Fo4Mods/releases) (enable Pre-releases). Confirm `mods/EyebotHauler/mod.json` **version** matches the tag you downloaded.

**No remote on new game / after load:** confirm `EyebotHauler.esp` is enabled. Quest grants `000800` when the player exists (alias bootstrap + `OnUpdate` until granted). Console: `startquest EH_MainQuest` then `player.additem 800 1` if still missing (load-order test).

## Testing (skip intro)

- Remote menu (debug when **`EH_EnableDebugSpawn`** `000811` is missing or &gt; 0): **Spawn hauler here (skip intro)**.
- Sets **`EH_HaulerUnlocked`** (`000812`) and places the eyebot on the player (enabled, waiting).
- Add both globals in CK; until then scripts default to debug menu on and unlocked.
- Console: `set EH_EnableDebugSpawn to 0` to hide debug; intro quest sets **`EH_HaulerUnlocked`** to 0 until repair.

## Plugin follow-ups (CK / Spriggit)

- Quest objective 10 + alias for hauler compass marker.
- Fill `MainQuest` properties (`MsgTravelBusy`, etc.) or rely on form IDs `80C` / `80D` / `810`.
- Refine DC/GN wait refs or add mod-owned marker refs in the plugin.