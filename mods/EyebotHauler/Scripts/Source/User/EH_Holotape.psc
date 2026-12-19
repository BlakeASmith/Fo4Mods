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
    Message root = Game.GetFormFromFile(0x0000080A, "EyebotHauler.esp") as Message
    if !root
        return
    endif
    int choice = root.Show()
    if choice == 0
        ShowSendMenu()
    elseif choice == 1
        ShowPlanTripMenus()
    elseif choice == 2
        MainQuest.AddWaitLocationAtPlayer()
    elseif choice == 3
        MainQuest.ToggleQuestMarker()
    elseif choice == 4
        MainQuest.RequestWorkshopDrop()
    endif
EndFunction

Function ShowPlanTripMenus()
    if MainQuest.IsTraveling()
        MainQuest.ShowTravelBusy()
        return
    endif
    Message deposit = Game.GetFormFromFile(0x0000080E, "EyebotHauler.esp") as Message
    if !deposit
        return
    endif
    int depChoice = deposit.Show()
    if depChoice == 4
        return
    endif
    int depositIndex = Consts.EH_DepositSkip
    if depChoice == 0
        depositIndex = Consts.EH_DepositSkip
    elseif depChoice == 1
        depositIndex = Consts.EH_DepositCurrent
    elseif depChoice == 2
        depositIndex = Consts.EH_DepositSanctuary
    elseif depChoice == 3
        depositIndex = Consts.EH_DepositRedRocket
    endif
    ShowPlanWaitMenu(depositIndex)
EndFunction

Function ShowPlanWaitMenu(int aiDepositIndex)
    Message send = Game.GetFormFromFile(0x0000080B, "EyebotHauler.esp") as Message
    if !send
        return
    endif
    int choice = send.Show()
    ObjectReference wait = None
    if choice == 0
        wait = MainQuest.GetBuiltInWaitMarker(Consts.EH_SendDiamondCity)
    elseif choice == 1
        wait = MainQuest.GetBuiltInWaitMarker(Consts.EH_SendGoodneighbor)
    elseif choice == 2
        int last = MainQuest.CustomWaitMarkers.Length - 1
        if last >= 0
            wait = MainQuest.GetCustomWaitMarker(last)
        endif
    else
        return
    endif
    MainQuest.BeginPlannedTrip(aiDepositIndex, wait)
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