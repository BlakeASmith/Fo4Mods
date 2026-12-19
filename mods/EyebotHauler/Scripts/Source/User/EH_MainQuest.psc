Scriptname EH_MainQuest extends Quest

EH_Constants Property Consts Auto

Actor Property Hauler Auto hidden
ObjectReference Property TravelDestination Auto hidden
ObjectReference Property DropWorkshopContainer Auto hidden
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
    RegisterForRemoteEvent(Game.GetPlayer(), "OnLocationChange")
    GrantControlHolotapeIfNeeded()
EndFunction

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
    GrantControlHolotapeIfNeeded()
EndEvent

Function GrantControlHolotapeIfNeeded()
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

bool Function IsDebugMenuEnabled()
    GlobalVariable flag = Game.GetFormFromFile(Consts.EH_FormEnableDebugSpawn, "EyebotHauler.esp") as GlobalVariable
    if !flag
        return true
    endif
    return flag.GetValue() > 0.0
EndFunction

bool Function IsHaulerUnlocked()
    GlobalVariable flag = Game.GetFormFromFile(Consts.EH_FormHaulerUnlocked, "EyebotHauler.esp") as GlobalVariable
    if !flag
        return true
    endif
    return flag.GetValue() >= 1.0
EndFunction

Function SetHaulerUnlocked(bool abUnlocked = true)
    GlobalVariable flag = Game.GetFormFromFile(Consts.EH_FormHaulerUnlocked, "EyebotHauler.esp") as GlobalVariable
    if flag
        if abUnlocked
            flag.SetValue(1.0)
        else
            flag.SetValue(0.0)
        endif
    endif
EndFunction

Function DebugSpawnHaulerAtPlayer()
    if !EnsureHaulerExists()
        if MsgNoHauler
            MsgNoHauler.Show()
        endif
        return
    endif
    Actor player = Game.GetPlayer()
    Hauler.MoveTo(player)
    Hauler.Enable()
    HaulerState = Consts.EH_StateWaiting
    TravelDestination = None
    SetHaulerUnlocked(true)
    Form holotape = Game.GetFormFromFile(0x00000800, "EyebotHauler.esp")
    if holotape && player.GetItemCount(holotape, false) == 0
        player.AddItem(holotape, 1, true)
    endif
    Message spawned = Game.GetFormFromFile(Consts.EH_FormMsgDebugSpawned, "EyebotHauler.esp") as Message
    if spawned
        spawned.Show()
    endif
    UpdateQuestMarkerDisplay()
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
    if !akMarker
        return false
    endif
    if !CanIssueCommand()
        ShowTravelBusy()
        return false
    endif
    if !IsHaulerUnlocked()
        if MsgNoHauler
            MsgNoHauler.Show()
        endif
        return false
    endif
    if !EnsureHaulerExists()
        if MsgNoHauler
            MsgNoHauler.Show()
        endif
        return false
    endif
    TravelDestination = akMarker
    HaulerState = Consts.EH_StateTraveling
    StartTravelVisual()
    StartTimerGameTime(Consts.EH_TravelGameTimeHours, 1)
    UpdateQuestMarkerDisplay()
    return true
EndFunction

Function StartTravelVisual()
    Actor player = Game.GetPlayer()
    if !Hauler
        return
    endif
    Hauler.MoveTo(player, 120.0, 0.0, 0.0)
    Hauler.Disable()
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
    if !CanIssueCommand()
        ShowTravelBusy()
        return
    endif
    WorkshopParentScript workshopParent = WorkshopParentScript.GetWorkshopParentScript()
    if !workshopParent
        return
    endif
    Location here = Game.GetPlayer().GetCurrentLocation()
    if !here
        return
    endif
    WorkshopScript workshop = workshopParent.GetWorkshopAtLocation(here)
    if !workshop
        return
    endif
    ObjectReference container = workshop.GetContainer()
    if !container
        return
    endif
    DropWorkshopContainer = container
    if !BeginTravelToMarker(container)
        return
    endif
    HaulerState = Consts.EH_StateEnRouteDrop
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
    endif
    HaulerState = Consts.EH_StateWaiting
    UpdateQuestMarkerDisplay()
EndFunction