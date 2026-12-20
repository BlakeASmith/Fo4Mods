Scriptname EH_Util extends ScriptObject Hidden

; Same gate as StarterLockpicks SL_Util — do not AddItem during MQ101 pre-war mirror (player ref exists but delivery fails).
bool Function IsPlayerReadyForGrant() global
    if !Game.GetPlayer()
        return false
    endif
    Quest mq101 = Game.GetFormFromFile(0x0001ED86, "Fallout4.esm") as Quest
    if !mq101 || !mq101.IsRunning()
        return true
    endif
    return mq101.GetCurrentStageID() > 0
EndFunction

bool Function ShouldKeepInHauler(Form akItem, Actor akActor) global
    if !akItem
        return false
    endif
    Weapon wpn = akItem as Weapon
    if wpn
        if akActor.IsEquipped(wpn)
            return true
        endif
        return true
    endif
    Ammo ammo = akItem as Ammo
    if ammo
        return true
    endif
    return false
EndFunction

Function TransferHaulerCargo(Actor akFrom, ObjectReference akTo) global
    if !akFrom || !akTo
        return
    endif
    int total = akFrom.GetNumItems(false)
    int i = total - 1
    while i >= 0
        Form item = akFrom.GetNthItem(i, false)
        if item && !ShouldKeepInHauler(item, akFrom)
            int cnt = akFrom.GetItemCount(item, false)
            if cnt > 0
                akFrom.RemoveItem(item, cnt, true, akTo)
            endif
        endif
        i -= 1
    endwhile
EndFunction