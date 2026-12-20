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

Function Bootstrap(Actor player)
    if !player
        return
    endif
    EH_MainQuest mq = GetOwningQuest() as EH_MainQuest
    if mq
        mq.EnsureRunningOnly()
        mq.GrantControlHolotapeToActor(player)
        mq.RegisterPlayerEventsFromAlias(player)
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
        mq.GrantControlHolotapeToActor(player)
        mq.RegisterPlayerEventsFromAlias(player)
    endif
EndFunction