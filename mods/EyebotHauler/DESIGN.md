# Eyebot Hauler — travel & locations

## Behavior

- The hauler does **not** follow the player. It **waits** at destinations.
- Commands come from the **holotape** (auto-granted on load). First spawn happens when you **send** the hauler somewhere.
- **Travel** uses game-time timers (`EH_TravelGameTimeHours`, default 4h). While traveling the actor is **disabled** (hidden); optional brief `MoveTo` away from the player first.
- **No new commands** (send, mark, workshop unload) while `IsTraveling()`.
- **Workshop unload**: travels to a workshop workbench container, deposits (keeps weapon/ammo). Deposit-only commands leave the hauler **waiting at that workshop**.
- **Plan trip (2-step)**: holotape picks **deposit workshop** (skip / current / Sanctuary / Red Rocket) then **wait location** (DC / GN / last marked). After deposit, a second travel leg runs to the wait point (still blocked as traveling).

## Built-in wait points

- **Diamond City** — `Fallout4.esm` ref `00148B66` (market gate area; tune in CK).
- **Goodneighbor** — `Fallout4.esm` ref `000625DA` (alley entrance area; tune in CK).

Replace with editor-placed `ObjectReference` markers in the plugin when you want exact “Piper speaker” / fast-travel spots.

## Custom wait points

- Holotape: **Mark wait point here** → places `EH_WaitMarker` at the player, stores up to **8** in quest arrays (`CustomWaitMarkers` / `CustomWaitLabels`).
- **Send** → **Last marked wait point** uses the most recently added marker.

To expose every marked point in the menu, add more `Message` menus or a small MCM later.

## Quest marker

- Holotape: **Toggle hauler quest marker** → `SetObjectiveDisplayed(10, …)` on quest **EH_MainQuest**.
- Wire objective **10** in the Creation Kit to target the hauler (alias or `Hauler` ref property). Hidden while traveling or when the hauler is disabled.

## Plugin follow-ups (CK / Spriggit)

- Quest objective 10 + alias for hauler compass marker.
- Fill `MainQuest` properties (`MsgTravelBusy`, etc.) or rely on form IDs `80C` / `80D` / `810`.
- Refine DC/GN wait refs or add mod-owned marker refs in the plugin.