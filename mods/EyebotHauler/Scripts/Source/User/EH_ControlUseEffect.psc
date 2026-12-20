Scriptname EH_ControlUseEffect extends ActiveMagicEffect

bool Property MenuQueued = false Auto hidden

Event OnEffectStart(Actor akTarget, Actor akCaster)
    if !akTarget
        return
    endif
    Form remote = Game.GetFormFromFile(0x00000800, "EyebotHauler.esp")
    if remote && akTarget.GetItemCount(remote, false) == 0
        akTarget.AddItem(remote, 1, true)
    endif
    EH_MainQuest mq = GetMainQuest()
    if mq
        mq.OpenHolotapeCommandMenu()
    else
        MenuQueued = true
        RegisterForSingleUpdate(3.0)
    endif
EndEvent

Event OnUpdate()
    UnregisterForUpdate()
    if !MenuQueued
        return
    endif
    MenuQueued = false
    EH_MainQuest mq = GetMainQuest()
    if mq
        mq.OpenHolotapeCommandMenu()
    endif
EndEvent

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