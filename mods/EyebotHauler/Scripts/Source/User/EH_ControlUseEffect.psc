Scriptname EH_ControlUseEffect extends ActiveMagicEffect

Event OnEffectStart(Actor akTarget, Actor akCaster)
    if !akTarget
        return
    endif
    Form remote = Game.GetFormFromFile(0x00000800, "EyebotHauler.esp")
    if remote && akTarget.GetItemCount(remote, false) == 0
        akTarget.AddItem(remote, 1, true)
    endif
    Quest q = Game.GetFormFromFile(0x00000802, "EyebotHauler.esp") as Quest
    if !q
        return
    endif
    if !q.IsRunning()
        q.Start()
    endif
    EH_MainQuest mq = q as EH_MainQuest
    if mq
        mq.OpenHolotapeCommandMenu()
    endif
EndEvent