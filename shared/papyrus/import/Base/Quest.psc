Scriptname Quest extends Form Hidden

Function SetStage(int aiStage) native
Function StartTimerGameTime(float afDuration, int aiTimerID=0) native
Function CancelTimerGameTime(int aiTimerID=0) native
Function RegisterForRemoteEvent(ObjectReference akSender, string asEventName) native
Event OnInit()
EndEvent
Event OnTimerGameTime(int aiTimerID)
EndEvent