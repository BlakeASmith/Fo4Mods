# Starter Lockpicks — lore and item policy

## Story framing (canonical intent)

When Nate and Nora entered Vault 111, they changed into cryo jumpsuits. **Personal effects** (wallet, keys, hairpins, etc.) were **stowed in a labeled box** and held by Vault-Tec until retrieval. Those items are **pre-War**, small, and **well preserved** in storage—not loot from the wasteland.

**Nate** (Army vet) would also have kept a **bug-out bag** at home; a **future** version of this mod may extend the intro so the player grabs that bag before leaving the house, then collects it from a **holding area just outside the cryo pods** after thawing. Until then, delivery is abstracted as “your stored personal effects.”

## What may be granted

Items must pass **all** of:

1. **Lore-plausible** — something Nate or Nora could have had **on their person** (or in that bag) on Oct 23, 2077.
2. **Small** — fits a pocket, purse, or daypack / duffel; **not** weapons, armor, or bulky gear.
3. **Less annoying, not easier** — reduces tedium (e.g. lockpicks for doors), not combat or survival power (no stimpaks, ammo stacks, chems, caps, etc.).
4. **Pre-War personal effects** — not post-War salvage; vault storage explains good condition.

**Examples that fit today**

| Item        | Rationale                                      |
| ----------- | ---------------------------------------------- |
| Bobby pins  | Nora/Nate plausibly had one or two in a purse |

**Examples that do not fit**

- Firearms, melee weapons, armor
- Stimpaks, food, water, RadAway, chems
- Meaningful ammo, grenades, fusion cores (unless a later, highly scoped exception is designed in lore)
- Large crafting hauls

New `[Items]` keys must be documented here before implementation.

## How delivery works today (implementation)

- A **start-enabled quest** runs once per save and calls `AddItem` (see `SL_MainQuest.psc` / `SL_Util.psc`).
- Counts come from **`StarterLockpicks.ini`** at build time (synced into plugin globals) and from **FOMOD presets** for lockpicks.

## Alternate starts and mid-save install

Not modeled in the vault sequence yet; behavior is intentional:

- **SKK Fast Start**, **other alternate openings**, or **first load on an existing save**: items **go straight to inventory** (same as now). Lore above still describes *what* the items are meant to be; *when* you receive them is abstracted.

A future intro/holding-area beat would align vanilla new-game timing with the box / bug-out bag fiction.

## Future work (not in scope yet)

- Vault 111 holding-area container or scripted beat after cryo
- Optional Nate bug-out bag prop + intro animation hook
- Additional INI items that obey the policy table above