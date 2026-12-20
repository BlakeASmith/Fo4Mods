# Shared reference

Captured in-game diagnostics, world refs, and coordinates for mod work (placement, patches, container edits). Not shipped with mods; safe to extend anytime.

## Locations

| Doc | Summary |
|-----|---------|
| [Vault 111 exterior — prewar wooden crates](locations/vault111-exterior-crates.md) | Two `Loot_Prewar_WoodCrate` refs outside the vault entrance |
| [Wilderness — desk fan](locations/wilderness-desk-fan.md) | `DeskFanOffice01` ref in wilderness cell `0000DD20` |
| [Wilderness — 10mm ammo](locations/wilderness-10mm-ammo.md) | `Ammo10mm` world stack (7 rounds at capture) |

## Conventions

- **Ref FormID** — loaded reference in the save; patch with `Record`/`Reference` in xEdit or Spriggit when targeting that placed object.
- **Base FormID** — container leveled-list template (`000655D6` = `Loot_Prewar_WoodCrate`).
- **Coordinates** — worldspace units in cell `Vault111Ext`; use deltas between refs for relative placement.
- **Screenshots** — originals under `screenshots/` (source captures from Crash And Diagnostic).