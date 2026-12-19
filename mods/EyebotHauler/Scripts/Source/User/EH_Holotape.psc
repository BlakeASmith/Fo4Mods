Scriptname EH_Holotape extends Holotape

EH_MainQuest Property MainQuest Auto
EH_Constants Property Consts Auto

Event OnRead()
    if !MainQuest
        return
    endif
    int choice = ShowRecallMenu()
    if choice == 0
        MainQuest.BeginRecall(Consts.EH_RecallDiamondCity)
    elseif choice == 1
        MainQuest.BeginRecall(Consts.EH_RecallGoodneighbor)
    elseif choice == 2
        MainQuest.RequestWorkshopDrop()
    elseif choice == 3
        MainQuest.EnsureHauler()
    endif
EndEvent

int Function ShowRecallMenu()
    Message msg = Game.GetFormFromFile(0x00000803, "EyebotHauler.esp") as Message
    if msg
        return msg.Show()
    endif
    return -1
EndFunction