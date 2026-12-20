Scriptname EH_Holotape extends Holotape

Event OnHolotapePlay(ObjectReference aTerminalRef)
    OpenCommandMenu()
EndEvent

Function OpenCommandMenu()
    EH_MainQuest mq = GetMainQuest()
    if !mq
        return
    endif
    mq.CommandMenuQueued = true
    Utility.WaitMenuMode(0.35)
    mq.ShowHolotapeCommandMenu()
    mq.CommandMenuQueued = false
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