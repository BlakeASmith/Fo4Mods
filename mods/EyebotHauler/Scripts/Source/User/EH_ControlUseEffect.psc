Scriptname EH_ControlUseEffect extends ActiveMagicEffect
{ Ingestible use: queue menu on EH_MainQuest; re-add aid here (never Startup — avoids mid-use re-grant). }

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
        mq.EnqueueCommandMenu()
    endif

    Form remote = ControlRemote
    if !remote
        remote = Game.GetFormFromFile(0x00000800, "EyebotHauler.esp")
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