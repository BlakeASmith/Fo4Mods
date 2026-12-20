Scriptname EH_ControlUseEffect extends ActiveMagicEffect
{ Aid use — PJRM2-style MGEF; menu deferred on quest until Pip-Boy/HUD is clear. }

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
    if mq
        mq.ScheduleCommandMenu()
    endif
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