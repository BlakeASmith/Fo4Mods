# Starter Lockpicks — lore and item policy

## Story framing (canonical intent)

When Nate and Nora entered Vault 111, they changed into cryo jumpsuits. **Personal effects** from their pockets (wallet, keys, a couple of bobby pins, etc.) went into a **labeled box**. Nate’s **bug-out bag**—about the size of a **small backpack**, packed because he’s an Army vet—was **stowed with their gear** and held by Vault-Tec until retrieval. Everything is **pre-War**, **well preserved** in vault storage, not wasteland loot.

**Future** implementation may show this in-game: grab the bag before leaving the Sanctuary house, then pick it up from a **holding area just outside the cryo pods** after thawing. **Today**, delivery is abstracted as “you recover your stowed personal effects and bug-out bag contents.”

## What may be granted

Items must pass **all** of:

1. **Lore-plausible** — on their person Oct 23, 2077, or packed in Nate’s **small backpack–sized** bug-out bag (not a full ruck or vehicle kit).
2. **Small / personal scale** — pocket items or modest bag contents; **not** armor or bulky field gear.
3. **Less annoying, not easier** — reduces tedium (locks, tiny fix-it gaps), not combat or survival power (no stimpaks, ammo stacks, chems, **post-War caps**, etc.).
4. **Pre-War personal effects** — vault storage explains good condition.

**Bug-out bag mental model:** room for **personal preparedness**, not loadout—e.g. a single tube of glue, a folding multitool, spare batteries, not a rifle or armor set.

**Examples that fit today**

| Item            | Rationale                                                                 |
| --------------- | ------------------------------------------------------------------------- |
| Bobby pins      | Pocket / purse; also reasonable loose in the bag                          |
| Pre-War Money   | Wallet / bag cash on Oct 23; **not** spendable as caps (FO4 junk/flavor) |
| Army Multitool  | Bug-out bag tool; weak knife-tier melee (see below)                       |

**Pre-War Money (FO4):** `Fallout4.esm` junk bill (`PreWarMoney` / **0000037F**). Vendors use **caps**, so this is **lore and inventory clutter**, not shopping power. Scrapping yields a little **cloth**—minor at sane stacks (e.g. 5–20 bills), not a crafting windfall.

## Army Multitool (`SL_Multitool`)

- **Base:** Switchblade template (`Fallout4.esm`) for model and animations.
- **Combat:** switchblade-tier (template stats); custom damage/speed later via object-template overrides once generator can load masters in CI.
- **Grant:** `[Items] Multitool=1` (or `0` off) → global `SL_MultitoolGrant` → one weapon at new-game delivery.
- **Scrap:** inherits switchblade workbench breakdown (knife-tier). Custom multitool component mix still TBD in generator once we wire Destructible without a master esm in CI.

**Examples that do not fit**

- Firearms, serious melee weapons, armor
- Stimpaks, food, water, RadAway, chems
- Meaningful ammo, grenades, fusion cores
- Large crafting hauls or “survival crate” quantities

New `[Items]` keys must be documented here before implementation.

## How delivery works today (implementation)

- A **start-enabled quest** grants after MQ101 pre-war clears (`IsPlayerReadyForGrant`), not during mirror startup. Idempotency: quest `SL_DeliveryLocked` plus global `SL_DeliveryDone` (`0x805`) before `AddItem` (no quest stages — `SetStage` is latent and unsafe at startup).
- Counts come from **`StarterLockpicks.ini`** at build time (synced into plugin globals) and from **FOMOD presets** for lockpicks / pre-War money.
- Release **`StarterLockpicks.zip`** is a FOMOD with **`Data/` at the zip root** (not nested under `base/`) so MO2/Vortex recognize valid game content before install.

## Alternate starts and mid-save install

Vault retrieval is not scripted yet:

- **SKK Fast Start**, **other alternate openings**, or **first load on an existing save**: items **go straight to inventory**. Lore still treats them as bag/box contents; timing is abstracted.

## Future work (not in scope yet)

- Intro hook + holding-area pickup for the bug-out bag
- Additional INI items that obey the policy above (bag-scale, annoyance-only)
- Custom multitool scrap component mix in the plugin generator