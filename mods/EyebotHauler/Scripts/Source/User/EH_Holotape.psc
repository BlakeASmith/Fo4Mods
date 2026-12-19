Scriptname EH_Holotape extends Holotape

EH_MainQuest Property MainQuest Auto
EH_Constants Property Consts Auto

Event OnRead()
    if !MainQuest
        return
    endif
    if !MainQuest.IsRunning()
        MainQuest.Start()
    endif
    ShowRootMenu()
EndEvent

Function ShowRootMenu()
    Message root = None
    if MainQuest.IsDebugMenuEnabled()
        root = Game.GetFormFromFile(Consts.EH_FormMsgRootDebug, "EyebotHauler.esp") as Message
    endif
    if !root
        root = Game.GetFormFromFile(0x0000080A, "EyebotHauler.esp") as Message
    endif
    if !root
        return
    endif
    bool debugMenu = MainQuest.IsDebugMenuEnabled()
    int choice = root.Show()
    if debugMenu
        if choice == 4
            MainQuest.DebugSpawnHaulerAtPlayer()
            return
        elseif choice == 5
            return
        endif
    elseif choice == 4
        return
    endif
    if choice == 0
        ShowSendMenu()
    elseif choice == 1
        MainQuest.AddWaitLocationAtPlayer()
    elseif choice == 2
        MainQuest.ToggleQuestMarker()
    elseif choice == 3
        MainQuest.RequestWorkshopDrop()
    endif
EndFunction

Function ShowSendMenu()
    if MainQuest.IsTraveling()
        MainQuest.ShowTravelBusy()
        return
    endif
    Message send = Game.GetFormFromFile(0x0000080B, "EyebotHauler.esp") as Message
    if !send
        return
    endif
    int choice = send.Show()
    if choice == 0
        MainQuest.SendToBuiltIn(Consts.EH_SendDiamondCity)
    elseif choice == 1
        MainQuest.SendToBuiltIn(Consts.EH_SendGoodneighbor)
    elseif choice == 2
        int last = MainQuest.CustomWaitMarkers.Length - 1
        if last >= 0
            MainQuest.SendToCustom(last)
        endif
    endif
EndFunction