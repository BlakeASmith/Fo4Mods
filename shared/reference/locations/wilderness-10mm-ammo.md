# Wilderness — 10mm ammo stack

Placed world reference for loose 10mm rounds (not a container).

**Captured:** 2026-12-19 (Crash And Diagnostic in-game overlay)

## World / cell

| Field | Value |
|-------|--------|
| Worldspace | Commonwealth `0000003C` |
| Cell EditorID | `Wilderness` |
| Cell FormID | `0000DD20` |
| Precombine / PreVis | Active; combined refs, PreVis refs, CDX present |

## Reference

**Screenshot:** [wilderness-10mm-ammo.jpg](../screenshots/wilderness-10mm-ammo.jpg)

| Field | Value |
|-------|--------|
| Display name | 10mm Round |
| Base plugin | `Fallout4.esm` |
| Ref FormID | `000359B3` |
| Base FormID | `0001F276` |
| EditorID | `Ammo10mm` |
| Form type | Reference / Other |
| Model | `Ammo\10mm\10mmAmmo.nif` |
| Memory address *(session)* | `0x00000002D5C6880` |

## Position (worldspace)

| Axis | Value |
|------|-------|
| X | -89543.0 |
| Y | 94284.0 |
| Z | 8661.9 |

## Quantity *(UI at capture)*

7 rounds — “(A) TAKE (7)”

## Relative placement

| From | ΔX | ΔY | ΔZ |
|------|-----|-----|-----|
| [Vault 111 crate A](vault111-exterior-crates.md) (`0008A528`) | -48.4 | +2578.5 | -200.6 |
| [Vault 111 crate B](vault111-exterior-crates.md) (`0008A529`) | +23.5 | +2508.0 | -209.0 |
| [Wilderness desk fan](wilderness-desk-fan.md) (`000A2CC8`) | -8824.3 | -119.6 | +3.0 |

Same wilderness cell as the desk fan ref; much closer in X/Y to the Vault 111 exterior crates than to that fan.

## Modding notes

- World **ammo ref**; edit count via ref data or disable/replace ref in xEdit/Spriggit.
- Item form: `Ammo10mm` (`0001F276`).