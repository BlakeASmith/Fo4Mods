Scriptname EH_ControlUseEffect extends ActiveMagicEffect
{ Aid use handler — patterned after rux616/Portable-Junk-Recycler-Mk-2 PJRM2_EffectManager. }

Form Property EH_FormRemote = None Auto hidden

Event OnEffectStart(Actor akTarget, Actor akCaster)
    if !akTarget
        return
    endif
    Form remote = EH_FormRemote
    if !remote
        remote = Game.GetFormFromFile(0x00000800, "EyebotHauler.esp")
    endif
    EH_MainQuest mq = GetMainQuest()
    if !mq
        if remote
            akTarget.AddItem(remote, 1, true)
        endif
        return
    endif
    While Utility.IsInMenuMode()
        Utility.WaitMenuMode(0.1)
    EndWhile
    mq.ShowHolotapeCommandMenu()
    if remote
        akTarget.AddItem(remote, 1, true)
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