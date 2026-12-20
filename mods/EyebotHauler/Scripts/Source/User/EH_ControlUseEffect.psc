Scriptname EH_ControlUseEffect extends ActiveMagicEffect
{ PJRM2-style: messages + quest refs on MGEF script properties, Show() from OnEffectStart. }

Quest Property EH_MainQuestRef Auto Mandatory
Message Property MsgRoot Auto Mandatory
Message Property MsgRootDebug Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)
    if !akTarget
        return
    endif
    Form remote = Game.GetFormFromFile(0x00000800, "EyebotHauler.esp")
    EH_MainQuest mq = EH_MainQuestRef as EH_MainQuest
    if !mq
        mq = GetMainQuest()
    endif
    if mq
        mq.Startup()
        While Utility.IsInMenuMode()
            Utility.WaitMenuMode(0.1)
        EndWhile
        Utility.Wait(0.25)
        Message root = MsgRoot
        if mq.IsDebugMenuEnabled() && MsgRootDebug
            root = MsgRootDebug
        endif
        if root
            int choice = root.Show()
            mq.ApplyRootMenuChoice(choice, mq.IsDebugMenuEnabled())
        endif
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