Scriptname EH_Holotape extends Holotape

Event OnHolotapePlay(ObjectReference aTerminalRef)
    DispatchCommandMenu()
EndEvent

Event OnRead()
    DispatchCommandMenu()
EndEvent

Function DispatchCommandMenu()
    EH_MainQuest mq = GetMainQuest()
    if mq
        mq.OpenHolotapeCommandMenu()
    endif
EndFunction

EH_MainQuest Function GetMainQuest()
    Quest q = Game.GetFormFromFile(0x00000802, "EyebotHauler.esp") as Quest
    if !q
        return None
    endif
    if !q.IsRunning()
        q.Start()
    endif
    return q as EH_MainQuest
EndFunction