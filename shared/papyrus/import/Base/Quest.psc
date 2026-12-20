Scriptname Quest extends Form Hidden

Function SetStage(int aiStage) native
int Function GetCurrentStageID() native
bool Function IsStageDone(int aiStage) native
Function StartTimerGameTime(float afDuration, int aiTimerID=0) native
Function CancelTimerGameTime(int aiTimerID=0) native
Function RegisterForRemoteEvent(ObjectReference akSender, string asEventName) native
Function Start() native
bool Function IsRunning() native
bool Function IsCompleted() native
Function SetObjectiveDisplayed(int aiObjective, bool abDisplayed) native
Function RegisterForSingleUpdate(float afInterval) native
Function UnregisterForUpdate() native
Function RegisterForMenuOpenCloseEvent(string asMenuName = "") native
Function UnregisterForMenuOpenCloseEvent(string asMenuName = "") native
Event OnInit()
EndEvent
Event OnUpdate()
EndEvent
Event OnTimerGameTime(int aiTimerID)
EndEvent
Event OnMenuOpenCloseEvent(string asMenuName, bool abOpening)
EndEvent