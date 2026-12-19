Scriptname Actor extends ObjectReference Hidden

Function AddItem(Form akItemToAdd, int aiNumber=1, bool abSilent=false) native
int Function GetItemCount(Form akItem, bool abUseEquipped=true) native
Form Function GetNthItem(int aiIndex, bool abEquipped=false) native
int Function GetNumItems(bool abEquipped=false) native
Function RemoveItem(Form akItem, int aiCount=1, bool abSilent=false, ObjectReference akOtherContainer=none) native
bool Function IsEquipped(Form akForm) native
Location Function GetCurrentLocation() native
bool Function MoveTo(ObjectReference akTarget, float afXOffset=0.0, float afYOffset=0.0, float afZOffset=0.0, bool abMatchDirection=false) native
ObjectReference Function GetLinkedRef(KeyWord apKeyword) native
Function SetLinkedRef(ObjectReference akLink, KeyWord apKeyword) native
Event OnLoad()
EndEvent