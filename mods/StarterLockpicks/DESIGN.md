# Starter Lockpicks — item notes

## Army Multitool (`SL_Multitool`)

- **Lore:** Fold-out blade and drivers from Nate's bug-out bag (vault-stowed).
- **Base:** Switchblade template (`Fallout4.esm`) for model and animations.
- **Combat:** 7 base damage, fast — below switchblade (8) and club-tier weapons (11).
- **Grant:** `[Items] Multitool=1` (or `0` off) → global `SL_MultitoolGrant` → one weapon at new-game delivery.
- **Scrap:** inherits switchblade workbench breakdown (knife-tier). Custom multitool component mix still TBD in generator once we wire Destructible without a master esm in CI.

## How delivery works today (implementation)

- A **start-enabled quest** runs once per save and calls `AddItem` (see `SL_MainQuest.psc` / `SL_Util.psc`). Idempotency uses plugin global `SL_DeliveryDone` (`0x805`), not quest script properties.
- Counts come from **`StarterLockpicks.ini`** at build time (synced into plugin globals) and from **FOMOD presets** for lockpicks / pre-War money.

## Alternate starts and mid-save install

Vault retrieval is not scripted yet:

- **SKK Fast Start**, **other alternate openings**, or **first load on an existing save**: items **go straight to inventory**. Lore still treats them as bag/box contents; timing is abstracted.