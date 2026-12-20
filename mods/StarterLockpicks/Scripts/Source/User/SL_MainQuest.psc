Scriptname SL_MainQuest extends Quest

Event OnInit()
    RegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
    RegisterForSingleUpdate(2.0)
EndEvent

Event OnUpdate()
    TryDeliver()
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    TryDeliver()
EndEvent

Function TryDeliver()
    if GetCurrentStageID() >= 10
        return
    endif
    if SL_Util.IsDeliveryDone()
        return
    endif
    Actor player = Game.GetPlayer()
    if !player
        return
    endif
    SetStage(10)
    SL_Util.MarkDeliveryDone()
    SL_Util.DeliverConfiguredItems(player)
EndFunction