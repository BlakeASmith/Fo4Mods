Scriptname EH_Util extends ScriptObject Hidden

; New-game grant gate: vanilla mirror (MQ101 stage 0), vault exit, and SKK Fast Start.
; References: SKK "New game quest and inventory problems" + SKK_ModelQuestScript (Commonwealth / MQ102).
bool Function IsPlayerReadyForGrant() global
    Actor player = Game.GetPlayer()
    if !player
        return false
    endif
    Quest mq101 = Game.GetFormFromFile(0x0001ED86, "Fallout4.esm") as Quest
    Quest mq102 = Game.GetFormFromFile(0x0001CC2A, "Fallout4.esm") as Quest
    Form commonwealth = Game.GetFormFromFile(0x0000003C, "Fallout4.esm")

    if mq101 && mq101.IsCompleted()
        return true
    endif
    if mq102
        if mq102.GetCurrentStageID() >= 10
            return true
        endif
        if mq102.IsStageDone(10)
            return true
        endif
    endif
    if commonwealth && player.GetWorldSpace() == commonwealth
        return true
    endif
    if !mq101 || !mq101.IsRunning()
        return true
    endif
    if mq101.GetCurrentStageID() > 0
        return true
    endif
    return false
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