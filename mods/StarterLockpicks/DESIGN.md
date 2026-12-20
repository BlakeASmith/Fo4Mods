# Starter Lockpicks — item notes

## Army Multitool (`SL_Multitool`)

- **Lore:** Fold-out blade and drivers from Nate's bug-out bag (vault-stowed).
- **Base:** Switchblade template (`Fallout4.esm`) for model and animations.
- **Combat:** 7 base damage, fast — below switchblade (8) and club-tier weapons (11).
- **Grant:** `[Items] Multitool=1` (or `0` off) → global `SL_MultitoolGrant` → one weapon at new-game delivery.
- **Scrap:** inherits switchblade workbench breakdown (knife-tier). Custom multitool component mix still TBD in generator once we wire Destructible without a master esm in CI.