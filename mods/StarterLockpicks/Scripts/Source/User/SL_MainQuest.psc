Scriptname SL_MainQuest extends Quest

Event OnInit()
    RegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
    RegisterForSingleUpdate(1.0)
    TryDeliver()
EndEvent

Event OnUpdate()
    TryDeliver()
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    TryDeliver()
EndEvent

Function TryDeliver()
    if SL_Util.IsDeliveryDone()
        return
    endif
    Actor player = Game.GetPlayer()
    if !player
        return
    endif
    SL_Util.DeliverConfiguredItems(player)
    SL_Util.MarkDeliveryDone()
EndFunction