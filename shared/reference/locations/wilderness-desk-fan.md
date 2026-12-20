# Wilderness — desk fan

Vanilla office desk fan placed in a wilderness exterior cell.

**Captured:** 2026-12-19 (Crash And Diagnostic in-game overlay)

## World / cell

| Field | Value |
|-------|--------|
| Worldspace | Commonwealth `0000003C` |
| Cell EditorID | `Wilderness` |
| Cell FormID | `0000DD20` |
| Precombine / PreVis | Active; combined refs, PreVis refs, CDX present |

## Reference

**Screenshot:** [wilderness-desk-fan.jpg](../screenshots/wilderness-desk-fan.jpg)

| Field | Value |
|-------|--------|
| Display name | Desk Fan |
| Base plugin | `Fallout4.esm` |
| Ref FormID | `000A2CC8` |
| Base FormID | `0001F905` |
| EditorID | `DeskFanOffice01` |
| Form type | Reference / Misc |
| Model | `SetDressing\Building\DeskFanOffice01.nif` |
| Memory address *(session)* | `0x000000002D5C6CC0` |

## Position (worldspace)

| Axis | Value |
|------|-------|
| X | -80718.7 |
| Y | 94403.6 |
| Z | 8658.9 |

## Relative to Vault 111 exterior crates

Approximate vector from [crate A](vault111-exterior-crates.md) (ref `0006A526`): ΔX +8776, ΔY +2698, ΔZ -203.6 (~9180 units straight-line in XY — different area, same worldspace).

## Modding notes

- Misc object ref; no container contents.
- Papyrus lookup example: `Game.GetFormFromFile(0x000A2CC8, "Fallout4.esm") as ObjectReference`.