Scriptname SL_MainQuest extends Quest

bool Property SL_DeliveryLocked auto hidden
bool Property SL_LoadHookRegistered auto hidden

Event OnInit()
    RegisterForSingleUpdate(3.0)
EndEvent

Event OnUpdate()
    EnsurePlayerLoadHook()
    TryDeliver()
    if !SL_DeliveryLocked && !SL_Util.IsDeliveryDone()
        RegisterForSingleUpdate(3.0)
    else
        UnregisterForUpdate()
    endif
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    EnsurePlayerLoadHook()
    TryDeliver()
EndEvent

Function EnsurePlayerLoadHook()
    if SL_LoadHookRegistered
        return
    endif
    Actor player = Game.GetPlayer()
    if !player
        return
    endif
    RegisterForRemoteEvent(player, "OnPlayerLoadGame")
    SL_LoadHookRegistered = true
EndFunction

Function TryDeliver()
    if SL_DeliveryLocked
        return
    endif
    if SL_Util.IsDeliveryDone()
        return
    endif
    if !SL_Util.IsPlayerReadyForGrant()
        return
    endif
    Actor player = Game.GetPlayer()
    if !player
        return
    endif
    SL_DeliveryLocked = true
    SL_Util.MarkDeliveryDone()
    SL_Util.DeliverConfiguredItems(player)
EndFunction