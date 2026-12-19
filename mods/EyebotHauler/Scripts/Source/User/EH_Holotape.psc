Scriptname EH_Holotape extends Holotape

EH_MainQuest Property MainQuest Auto
EH_Constants Property Consts Auto

Event OnRead()
    EH_MainQuest mq = GetMainQuest()
    if !mq
        return
    endif
    ShowRootMenu(mq)
EndEvent

EH_MainQuest Function GetMainQuest()
    if MainQuest
        return MainQuest
    endif
    Quest q = Game.GetFormFromFile(0x00000802, "EyebotHauler.esp") as Quest
    if !q
        return None
    endif
    if !q.IsRunning()
        q.Start()
    endif
    return q as EH_MainQuest
EndFunction

Function ShowRootMenu(EH_MainQuest mq)
    Message root = None
    if mq.IsDebugMenuEnabled()
        root = Game.GetFormFromFile(0x0000080F, "EyebotHauler.esp") as Message
    endif
    if !root
        root = Game.GetFormFromFile(0x0000080A, "EyebotHauler.esp") as Message
    endif
    if !root
        return
    endif
    bool debugMenu = mq.IsDebugMenuEnabled()
    int choice = root.Show()
    if debugMenu
        if choice == 4
            mq.DebugSpawnHaulerAtPlayer()
            return
        elseif choice == 5
            return
        endif
    elseif choice == 4
        return
    endif
    if choice == 0
        ShowSendMenu(mq)
    elseif choice == 1
        mq.AddWaitLocationAtPlayer()
    elseif choice == 2
        mq.ToggleQuestMarker()
    elseif choice == 3
        mq.RequestWorkshopDrop()
    endif
EndFunction

Function ShowSendMenu(EH_MainQuest mq)
    if mq.IsTraveling()
        mq.ShowTravelBusy()
        return
    endif
    EH_Constants constants = Consts
    if !constants
        constants = mq.Consts
    endif
    if !constants
        return
    endif
    Message send = Game.GetFormFromFile(0x0000080B, "EyebotHauler.esp") as Message
    if !send
        return
    endif
    int choice = send.Show()
    if choice == 0
        mq.SendToBuiltIn(constants.EH_SendDiamondCity)
    elseif choice == 1
        mq.SendToBuiltIn(constants.EH_SendGoodneighbor)
    elseif choice == 2
        int last = mq.CustomWaitMarkers.Length - 1
        if last >= 0
            mq.SendToCustom(last)
        endif
    endif
EndFunction