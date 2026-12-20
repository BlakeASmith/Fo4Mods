Scriptname EH_ControlUseEffect extends ActiveMagicEffect
{ PJRM2-style: VMAD properties, menu from OnEffectStart, re-add aid only at end. }

Actor Property PlayerRef Auto Mandatory
Potion Property ControlRemote Auto Mandatory
Quest Property EH_MainQuestRef Auto Mandatory
Message Property MsgRoot Auto Mandatory
Message Property MsgRootDebug Auto

EH_MainQuest Property CachedMainQuest Auto hidden

Event OnInit()
    CachedMainQuest = EH_MainQuestRef as EH_MainQuest
EndEvent

Event OnEffectStart(Actor akTarget, Actor akCaster)
    Actor player = PlayerRef
    if !player && akTarget
        player = akTarget
    endif
    if !player
        return
    endif

    EH_MainQuest mq = CachedMainQuest
    if !mq
        mq = EH_MainQuestRef as EH_MainQuest
    endif
    if !mq
        mq = GetMainQuest()
    endif
    if mq && !mq.IsRunning()
        mq.Start()
    endif

    While Utility.IsInMenuMode()
        Utility.WaitMenuMode(0.1)
    EndWhile
    Utility.WaitMenuMode(0.15)

    Message root = ResolveRootMenu(mq)
    if root && mq
        int choice = root.Show()
        mq.ApplyRootMenuChoice(choice, mq.IsDebugMenuEnabled())
    elseif root
        root.Show()
    endif

    Potion remote = ControlRemote
    if !remote
        remote = Game.GetFormFromFile(0x00000800, "EyebotHauler.esp") as Potion
    endif
    if remote
        player.AddItem(remote as Form, 1, true)
    endif
EndEvent

Message Function ResolveRootMenu(EH_MainQuest mq)
    bool debugMenu = mq && mq.IsDebugMenuEnabled()
    if debugMenu && MsgRootDebug
        return MsgRootDebug
    endif
    if MsgRoot
        return MsgRoot
    endif
    if debugMenu
        return Game.GetFormFromFile(0x0000080F, "EyebotHauler.esp") as Message
    endif
    return Game.GetFormFromFile(0x0000080A, "EyebotHauler.esp") as Message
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