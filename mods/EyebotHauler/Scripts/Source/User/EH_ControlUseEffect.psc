Scriptname EH_ControlUseEffect extends ActiveMagicEffect
{ Ingestible use (PJRM2-style): wait out UI, show menu on quest, re-add aid. }

Actor Property PlayerRef Auto
Form Property ControlRemote Auto
Quest Property EH_MainQuestRef Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)
    Actor player = PlayerRef
    if !player && akTarget
        player = akTarget
    endif
    if !player
        return
    endif

    EH_MainQuest mq = ResolveMainQuest()
    if mq
        mq.CommandMenuQueued = true
        Utility.WaitMenuMode(0.35)
        mq.ShowHolotapeCommandMenu()
        mq.CommandMenuQueued = false
    endif

    Form remote = ControlRemote
    if !remote
        remote = Game.GetFormFromFile(0x00000815, "EyebotHauler.esp")
    endif
    if remote
        player.AddItem(remote, 1, true)
    endif
EndEvent

EH_MainQuest Function ResolveMainQuest()
    EH_MainQuest mq = None
    if EH_MainQuestRef
        mq = EH_MainQuestRef as EH_MainQuest
    endif
    if mq
        if !mq.IsRunning()
            mq.Start()
        endif
        return mq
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