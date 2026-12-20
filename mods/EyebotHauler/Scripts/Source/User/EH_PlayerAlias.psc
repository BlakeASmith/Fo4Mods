Scriptname EH_PlayerAlias extends ReferenceAlias

Event OnInit()
    Actor player = GetActorRef()
    if !player
        player = GetReference() as Actor
    endif
    if player
        RegisterForRemoteEvent(player, "OnPlayerLoadGame")
        RegisterForRemoteEvent(player, "OnLocationChange")
        Bootstrap(player)
    else
        ScheduleGrantPolling()
    endif
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    RegisterForRemoteEvent(akSender, "OnPlayerLoadGame")
    RegisterForRemoteEvent(akSender, "OnLocationChange")
    Bootstrap(akSender)
EndEvent

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
    Bootstrap(akSender)
EndEvent

Function ScheduleGrantPolling()
    Quest q = GetOwningQuest()
    if q
        q.RegisterForSingleUpdate(1.0)
        return
    endif
    q = Game.GetFormFromFile(0x00000802, "EyebotHauler.esp") as Quest
    if q
        q.RegisterForSingleUpdate(1.0)
    endif
EndFunction

Function Bootstrap(Actor player)
    if !player
        ScheduleGrantPolling()
        return
    endif
    EH_MainQuest mq = GetOwningQuest() as EH_MainQuest
    if mq
        mq.EnsureRunningOnly()
        mq.GrantControlRemoteToActor(player)
        mq.RegisterPlayerEventsFromAlias(player)
        mq.EnsureGrantPolling()
        return
    endif
    Quest q = Game.GetFormFromFile(0x00000802, "EyebotHauler.esp") as Quest
    if !q
        return
    endif
    if !q.IsRunning()
        q.Start()
    endif
    mq = q as EH_MainQuest
    if mq
        mq.EnsureRunningOnly()
        mq.GrantControlRemoteToActor(player)
        mq.RegisterPlayerEventsFromAlias(player)
        mq.EnsureGrantPolling()
    endif
EndFunction