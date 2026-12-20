Scriptname ObjectReference extends Form Hidden

Function MoveTo(ObjectReference akTarget, float afXOffset=0.0, float afYOffset=0.0, float afZOffset=0.0, bool abMatchDirection=false) native
ObjectReference Function PlaceAtMe(Form akFormToPlace, int aiCount=1, bool abForcePersist=false, bool abInitiallyDisabled=false, bool abDeleted=false) native
Function Disable(bool abFadeOut=false) native
Function Enable(bool abFadeIn=false) native
bool Function IsDisabled() native
Form Function GetWorldSpace() native