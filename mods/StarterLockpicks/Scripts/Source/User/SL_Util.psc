Scriptname SL_Util extends ScriptObject Hidden

int Function GetItemCount(string asItemKey) global
    if asItemKey == "" || asItemKey == "None"
        return 0
    endif
    if asItemKey == "Lockpick" || asItemKey == "BobbyPin" || asItemKey == "Bobbypin"
        return GetLockpickCount()
    endif
    if asItemKey == "PreWarMoney" || asItemKey == "PrewarMoney" || asItemKey == "Pre-WarMoney"
        return GetPreWarMoneyCount()
    endif
    if asItemKey == "Multitool" || asItemKey == "ArmyMultitool"
        return GetMultitoolGrant()
    endif
    return 0
EndFunction

Form Function GetItemForm(string asItemKey) global
    if asItemKey == "Lockpick" || asItemKey == "BobbyPin" || asItemKey == "Bobbypin"
        return Game.GetFormFromFile(0x0000000A, "Fallout4.esm")
    endif
    if asItemKey == "PreWarMoney" || asItemKey == "PrewarMoney" || asItemKey == "Pre-WarMoney"
        return Game.GetFormFromFile(0x0000037F, "Fallout4.esm")
    endif
    if asItemKey == "Multitool" || asItemKey == "ArmyMultitool"
        return Game.GetFormFromFile(0x00000803, "StarterLockpicks.esp")
    endif
    return None
EndFunction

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

bool Function IsDeliveryDone() global
    GlobalVariable g = Game.GetFormFromFile(0x00000805, "StarterLockpicks.esp") as GlobalVariable
    if g
        return g.GetValue() >= 1.0
    endif
    return false
EndFunction

Function MarkDeliveryDone() global
    GlobalVariable g = Game.GetFormFromFile(0x00000805, "StarterLockpicks.esp") as GlobalVariable
    if g
        g.SetValue(1.0)
    endif
EndFunction

Function DeliverConfiguredItems(Actor akPlayer) global
    if !akPlayer
        return
    endif
    GiveConfiguredItem(akPlayer, "Lockpick")
    GiveConfiguredItem(akPlayer, "PreWarMoney")
    GiveConfiguredItem(akPlayer, "Multitool")
EndFunction

Function GiveConfiguredItem(Actor akPlayer, string asItemKey) global
    int count = GetItemCount(asItemKey)
    if count <= 0
        return
    endif
    Form item = GetItemForm(asItemKey)
    if item
        akPlayer.AddItem(item, count, true)
    endif
EndFunction

int Function GetLockpickCount() global
    GlobalVariable g = Game.GetFormFromFile(0x00000800, "StarterLockpicks.esp") as GlobalVariable
    if g
        return g.GetValue() as int
    endif
    return 2
EndFunction

int Function GetPreWarMoneyCount() global
    GlobalVariable g = Game.GetFormFromFile(0x00000801, "StarterLockpicks.esp") as GlobalVariable
    if g
        return g.GetValue() as int
    endif
    return 0
EndFunction

int Function GetMultitoolGrant() global
    GlobalVariable g = Game.GetFormFromFile(0x00000804, "StarterLockpicks.esp") as GlobalVariable
    if g
        return g.GetValue() as int
    endif
    return 0
EndFunction