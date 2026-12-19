Scriptname EH_MainQuest extends Quest

EH_Constants Property Consts Auto

Actor Property Hauler Auto hidden
ObjectReference Property TravelDestination Auto hidden
ObjectReference Property DropWorkshopContainer Auto hidden
ObjectReference Property AfterDropWaitDestination Auto hidden
bool Property QuestMarkerEnabled = false Auto hidden
int Property HaulerState = 0 Auto hidden

ObjectReference[] Property CustomWaitMarkers Auto
string[] Property CustomWaitLabels Auto

Activator Property WaitMarkerBase Auto
Message Property MsgTravelBusy Auto
Message Property MsgAddedLocation Auto
Message Property MsgNoHauler Auto
Message Property MsgDropStarted Auto

Event OnInit()
    RegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
    Startup()
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    Startup()
EndEvent

Function Startup()
    if !IsRunning()
        Start()
    endif
    Actor player = Game.GetPlayer()
    Form holotape = Game.GetFormFromFile(0x00000800, "EyebotHauler.esp")
    if holotape && player.GetItemCount(holotape, false) == 0
        player.AddItem(holotape, 1, true)
    endif
EndFunction

bool Function IsTraveling()
    return HaulerState == Consts.EH_StateTraveling || HaulerState == Consts.EH_StateEnRouteDrop
EndFunction

bool Function CanIssueCommand()
    return !IsTraveling()
EndFunction

Function ShowTravelBusy()
    Message busy = MsgTravelBusy
    if !busy
        busy = Game.GetFormFromFile(0x0000080C, "EyebotHauler.esp") as Message
    endif
    if busy
        busy.Show()
    endif
EndFunction

bool Function EnsureHaulerExists()
    if Hauler
        return true
    endif
    Actor player = Game.GetPlayer()
    Form npc = Game.GetFormFromFile(0x00000801, "EyebotHauler.esp")
    if !npc
        return false
    endif
    Hauler = player.PlaceAtMe(npc, 1, false, true, false) as Actor
    return Hauler as bool
EndFunction

ObjectReference Function GetBuiltInWaitMarker(int aiSendIndex)
    if aiSendIndex == Consts.EH_SendDiamondCity
        return Game.GetFormFromFile(0x00148B66, "Fallout4.esm") as ObjectReference
    endif
    if aiSendIndex == Consts.EH_SendGoodneighbor
        return Game.GetFormFromFile(0x000625DA, "Fallout4.esm") as ObjectReference
    endif
    return None
EndFunction

ObjectReference Function GetCustomWaitMarker(int aiCustomIndex)
    if aiCustomIndex < 0 || aiCustomIndex >= CustomWaitMarkers.Length
        return None
    endif
    return CustomWaitMarkers[aiCustomIndex]
EndFunction

Function AddWaitLocationAtPlayer()
    if !CanIssueCommand()
        ShowTravelBusy()
        return
    endif
    if CustomWaitMarkers.Length >= Consts.EH_MaxCustomWaits
        return
    endif
    if !WaitMarkerBase
        WaitMarkerBase = Game.GetFormFromFile(0x00000810, "EyebotHauler.esp") as Activator
    endif
    if !WaitMarkerBase
        return
    endif
    Actor player = Game.GetPlayer()
    ObjectReference marker = player.PlaceAtMe(WaitMarkerBase, 1, false, true, false)
    if !marker
        return
    endif
    int n = CustomWaitMarkers.Length + 1
    CustomWaitLabels.Add("Marked " + n)
    CustomWaitMarkers.Add(marker)
    Message added = MsgAddedLocation
    if !added
        added = Game.GetFormFromFile(0x0000080D, "EyebotHauler.esp") as Message
    endif
    if added
        added.Show()
    endif
EndFunction

bool Function BeginTravelToMarker(ObjectReference akMarker)
    return BeginEnRouteTo(akMarker, Consts.EH_StateTraveling, true)
EndFunction

bool Function BeginEnRouteTo(ObjectReference akDest, int aiState, bool abDepartFromPlayer)
    if !akDest
        return false
    endif
    if !CanIssueCommand()
        ShowTravelBusy()
        return false
    endif
    if !EnsureHaulerExists()
        if MsgNoHauler
            MsgNoHauler.Show()
        endif
        return false
    endif
    TravelDestination = akDest
    HaulerState = aiState
    if abDepartFromPlayer
        StartTravelVisualDepartPlayer()
    else
        StartTravelVisualHideInPlace()
    endif
    StartTimerGameTime(Consts.EH_TravelGameTimeHours, 1)
    UpdateQuestMarkerDisplay()
    return true
EndFunction

ObjectReference Function ResolveDepositContainer(int aiDepositChoice)
    if aiDepositChoice == Consts.EH_DepositSkip
        return None
    endif
    WorkshopParentScript workshopParent = WorkshopParentScript.GetWorkshopParentScript()
    if !workshopParent
        return None
    endif
    Location loc = None
    if aiDepositChoice == Consts.EH_DepositCurrent
        loc = Game.GetPlayer().GetCurrentLocation()
    elseif aiDepositChoice == Consts.EH_DepositSanctuary
        loc = Game.GetFormFromFile(0x0001DB87, "Fallout4.esm") as Location
    elseif aiDepositChoice == Consts.EH_DepositRedRocket
        loc = Game.GetFormFromFile(0x00020426, "Fallout4.esm") as Location
    endif
    if !loc
        return None
    endif
    WorkshopScript workshop = workshopParent.GetWorkshopAtLocation(loc)
    if !workshop
        return None
    endif
    return workshop.GetContainer()
EndFunction

bool Function BeginPlannedTrip(int aiDepositChoice, ObjectReference akWaitMarker)
    if !akWaitMarker
        return false
    endif
    if !CanIssueCommand()
        ShowTravelBusy()
        return false
    endif
    ObjectReference container = ResolveDepositContainer(aiDepositChoice)
    if !container
        return BeginTravelToMarker(akWaitMarker)
    endif
    AfterDropWaitDestination = akWaitMarker
    DropWorkshopContainer = container
    bool ok = BeginEnRouteTo(container, Consts.EH_StateEnRouteDrop, true)
    if ok && MsgDropStarted
        MsgDropStarted.Show()
    endif
    return ok
EndFunction

Function StartTravelVisualDepartPlayer()
    Actor player = Game.GetPlayer()
    if !Hauler
        return
    endif
    Hauler.MoveTo(player, 120.0, 0.0, 0.0)
    Hauler.Disable()
EndFunction

Function StartTravelVisualHideInPlace()
    if Hauler
        Hauler.Disable()
    endif
EndFunction

Function SendToBuiltIn(int aiSendIndex)
    ObjectReference dest = GetBuiltInWaitMarker(aiSendIndex)
    BeginTravelToMarker(dest)
EndFunction

Function SendToCustom(int aiCustomIndex)
    ObjectReference dest = GetCustomWaitMarker(aiCustomIndex)
    BeginTravelToMarker(dest)
EndFunction

Function ToggleQuestMarker()
    QuestMarkerEnabled = !QuestMarkerEnabled
    UpdateQuestMarkerDisplay()
EndFunction

Function UpdateQuestMarkerDisplay()
    bool show = QuestMarkerEnabled && Hauler && !Hauler.IsDisabled() && !IsTraveling()
    SetObjectiveDisplayed(Consts.EH_ObjectiveHaulerMarker, show)
EndFunction

Function RequestWorkshopDrop()
    ObjectReference container = ResolveDepositContainer(Consts.EH_DepositCurrent)
    if !container
        return
    endif
    AfterDropWaitDestination = None
    DropWorkshopContainer = container
    if !BeginEnRouteTo(container, Consts.EH_StateEnRouteDrop, true)
        return
    endif
    if MsgDropStarted
        MsgDropStarted.Show()
    endif
EndFunction

Event OnTimerGameTime(int aiTimerID)
    if aiTimerID != 1
        return
    endif
    CancelTimerGameTime(1)
    OnTravelTimerComplete()
EndEvent

Function OnTravelTimerComplete()
    int phase = HaulerState
    if !Hauler || !TravelDestination
        HaulerState = Consts.EH_StateWaiting
        return
    endif
    Hauler.MoveTo(TravelDestination)
    Hauler.Enable()
    if phase == Consts.EH_StateEnRouteDrop
        if DropWorkshopContainer
            EH_Util.TransferHaulerCargo(Hauler, DropWorkshopContainer)
        endif
        DropWorkshopContainer = None
        if AfterDropWaitDestination
            TravelDestination = AfterDropWaitDestination
            AfterDropWaitDestination = None
            HaulerState = Consts.EH_StateTraveling
            StartTravelVisualHideInPlace()
            StartTimerGameTime(Consts.EH_TravelGameTimeHours, 1)
            UpdateQuestMarkerDisplay()
            return
        endif
    endif
    HaulerState = Consts.EH_StateWaiting
    UpdateQuestMarkerDisplay()
EndFunction