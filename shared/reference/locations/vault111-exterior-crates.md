# Vault 111 exterior — prewar wooden crates

Two vanilla wooden loot crates just outside the Vault 111 entrance. Same base object; distinct placed references and positions.

**Captured:** 2026-12-19 (Crash And Diagnostic in-game overlay)

## World / cell

| Field | Value |
|-------|--------|
| Worldspace | Commonwealth `0000003C` |
| Cell EditorID | `Vault111Ext` |
| Cell FormID | `00000D41` *(screenshot 1 showed `0000DD41`; treat as `00000D41` unless re-verified in CK/xEdit)* |
| Precombine / PreVis | Active; combined refs, PreVis refs, CDX present |

## Shared container template

| Field | Value |
|-------|--------|
| Display name | Wooden Crate |
| Base plugin | `Fallout4.esm` |
| Base FormID | `000655D6` |
| EditorID | `Loot_Prewar_WoodCrate` |
| Form type | Reference / Container |
| Model | `SetDressing\WoodCrate\WoodCrate.nif` |

Loot is driven by the container/leveled list on the base form; change default contents via xEdit/Spriggit on `Loot_Prewar_WoodCrate` or override per-ref.

---

## Crate A (northeast-ish of pair)

**Screenshot:** [vault111-crate-a.jpg](../screenshots/vault111-crate-a.jpg)

### Reference

| Field | Value |
|-------|--------|
| Ref FormID | `0006A526` |
| Memory address *(session)* | `0x000000002C5B9440` |

### Position (worldspace)

| Axis | Value |
|------|-------|
| X | -89494.6 |
| Y | 91705.5 |
| Z | 8862.5 |

### Items visible in container UI *(at capture)*

- RadAway
- Basketball

---

## Crate B

**Screenshot:** [vault111-crate-b.jpg](../screenshots/vault111-crate-b.jpg)

### Reference

| Field | Value |
|-------|--------|
| Ref FormID | `0008A529` |
| Memory address *(session)* | `0x00000002D5B0550` |

### Position (worldspace)

| Axis | Value |
|------|-------|
| X | -89566.5 |
| Y | 91776.0 |
| Z | 8870.9 |

### Items visible in container UI *(at capture)*

- Rad-X
- Nuka-Cola Bottle

---

## Relative placement (B − A)

Use when placing new refs near these crates or mirroring spacing.

| Delta | Value |
|-------|-------|
| ΔX | -71.9 |
| ΔY | +70.5 |
| ΔZ | +8.4 |
| Horizontal distance | ~100.5 units (√(ΔX² + ΔY²)) |

## Modding notes

- Target **ref FormIDs** `0006A526` / `0008A529` for cell-specific overrides (disable, move, swap base, attach script).
- Target **`Loot_Prewar_WoodCrate` (`000655D6`)** only if changing all instances of this crate type.
- Papyrus lookup example: `Game.GetFormFromFile(0x0006A526, "Fallout4.esm") as ObjectReference` *(verify ref still resolves after load-order patches)*.