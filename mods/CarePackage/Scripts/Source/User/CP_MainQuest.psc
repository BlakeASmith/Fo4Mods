Scriptname CP_MainQuest extends Quest

bool Property Delivered = false Auto

Event OnInit()
    RegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
    TryDeliver()
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    TryDeliver()
EndEvent

Function TryDeliver()
    if Delivered
        return
    endif
    CP_Util.DeliverConfiguredItems(Game.GetPlayer())
    Delivered = true
EndFunction