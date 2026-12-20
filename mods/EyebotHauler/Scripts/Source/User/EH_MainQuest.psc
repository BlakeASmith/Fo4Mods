Scriptname EH_MainQuest extends Quest

int Property EH_StateWaiting = 0 AutoReadOnly
int Property EH_StateTraveling = 1 AutoReadOnly
int Property EH_StateEnRouteDrop = 2 AutoReadOnly
int Property EH_SendDiamondCity = 0 AutoReadOnly
int Property EH_SendGoodneighbor = 1 AutoReadOnly
int Property EH_MaxCustomWaits = 8 AutoReadOnly
int Property EH_ObjectiveHaulerMarker = 10 AutoReadOnly
int Property EH_FormControlRemote = 0x00000815 AutoReadOnly
int Property EH_FormControlHolotape = 0x00000816 AutoReadOnly
int Property EH_FormLegacyControlRemote = 0x00000800 AutoReadOnly
int Property EH_FormEnableDebugSpawn = 0x00000811 AutoReadOnly
int Property EH_FormHaulerUnlocked = 0x00000812 AutoReadOnly
int Property EH_FormMsgRootDebug = 0x0000080F AutoReadOnly
int Property EH_FormMsgDebugSpawned = 0x00000813 AutoReadOnly
float Property EH_TravelGameTimeHours = 4.0 AutoReadOnly

Actor Property Hauler Auto hidden
ObjectReference Property TravelDestination Auto hidden
ObjectReference Property DropWorkshopContainer Auto hidden
bool Property QuestMarkerEnabled = false Auto hidden
int Property HaulerState = 0 Auto hidden

ObjectReference[] Property CustomWaitMarkers Auto
string[] Property CustomWaitLabels Auto

Activator Property WaitMarkerBase Auto
Message Property MsgRoot Auto
Message Property MsgRootDebug Auto
Message Property MsgSendTo Auto
Message Property MsgTravelBusy Auto
Message Property MsgAddedLocation Auto
Message Property MsgNoHauler Auto
Message Property MsgDropStarted Auto

int Property BootPasses = 0 Auto hidden
bool Property CommandMenuQueued = false Auto hidden
bool Property PlayerEventsHooked = false Auto hidden
int Property EH_MaxBootPasses = 45 AutoReadOnly

Event OnInit()
    BootPasses = 0
    RegisterPlayerEvents()
    Startup()
    RegisterForSingleUpdate(2.0)
EndEvent

Event OnUpdate()
    if CommandMenuQueued
        TryShowQueuedCommandMenu()
        return
    endif
    RegisterPlayerEvents()
    BootPasses += 1
    if !IsRunning()
        Start()
    endif
    GrantControlHolotapeIfNeeded()
    if PlayerHasControlRemote()
        UnregisterForUpdate()
    elseif BootPasses < EH_MaxBootPasses
        RegisterForSingleUpdate(2.0)
    else
        RegisterForSingleUpdate(10.0)
    endif
EndEvent

Function EnqueueCommandMenu()
    CommandMenuQueued = true
    RegisterForSingleUpdate(0.3)
EndFunction

Function TryShowQueuedCommandMenu()
    if !CommandMenuQueued
        return
    endif
    if Utility.IsInMenuMode()
        RegisterForSingleUpdate(0.2)
        return
    endif
    CommandMenuQueued = false
    Utility.WaitMenuMode(0.25)
    ShowHolotapeCommandMenu()
EndFunction

Event Actor.OnPlayerLoadGame(Actor akSender)
    BootPasses = 0
    PlayerEventsHooked = false
    if !IsRunning()
        Start()
    endif
    RegisterPlayerEventsFromAlias(akSender)
    GrantControlHolotapeToActor(akSender)
    RegisterForSingleUpdate(1.0)
EndEvent

Function RegisterPlayerEvents()
    RegisterPlayerEventsFromAlias(Game.GetPlayer())
EndFunction

Function RegisterPlayerEventsFromAlias(Actor player)
    if PlayerEventsHooked
        return
    endif
    if !player
        return
    endif
    RegisterForRemoteEvent(player, "OnPlayerLoadGame")
    RegisterForRemoteEvent(player, "OnLocationChange")
    PlayerEventsHooked = true
EndFunction

bool Function PlayerHasControlRemote()
    return PlayerHasControlRemoteActor(Game.GetPlayer())
EndFunction

bool Function PlayerHasControlRemoteActor(Actor player)
    if !player
        return false
    endif
    Form remote = Game.GetFormFromFile(EH_FormControlRemote, "EyebotHauler.esp")
    if remote && player.GetItemCount(remote, false) > 0
        return true
    endif
    Form holotape = Game.GetFormFromFile(EH_FormControlHolotape, "EyebotHauler.esp")
    if holotape && player.GetItemCount(holotape, false) > 0
        return true
    endif
    return false
EndFunction

Function Startup()
    EnsureRunningAndGrantRemote()
EndFunction

Function EnsureRunningAndGrantRemote()
    if !IsRunning()
        Start()
    endif
    GrantControlHolotapeIfNeeded()
EndFunction

Function EnsureRunningOnly()
    if !IsRunning()
        Start()
    endif
EndFunction

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
    GrantControlHolotapeToActor(akSender)
EndEvent

Function GrantControlHolotapeIfNeeded()
    GrantControlHolotapeToActor(Game.GetPlayer())
EndFunction

Function GrantControlHolotapeToActor(Actor player)
    if CommandMenuQueued
        return
    endif
    if !player
        return
    endif
    MigrateLegacyControlRemote(player)
    GrantControlItemIfMissing(player, EH_FormControlHolotape)
    GrantControlItemIfMissing(player, EH_FormControlRemote)
EndFunction

Function GrantControlItemIfMissing(Actor player, int aiFormId)
    Form item = Game.GetFormFromFile(aiFormId, "EyebotHauler.esp")
    if item && player.GetItemCount(item, false) == 0
        player.AddItem(item, 1, true)
    endif
EndFunction

Function MigrateLegacyControlRemote(Actor player)
    Form legacy = Game.GetFormFromFile(EH_FormLegacyControlRemote, "EyebotHauler.esp")
    if !legacy
        return
    endif
    int n = player.GetItemCount(legacy, false)
    if n > 0
        player.RemoveItem(legacy, n, true)
    endif
EndFunction

Function ShowHolotapeCommandMenu()
    bool debugMenu = IsDebugMenuEnabled()
    Message root = None
    if debugMenu && MsgRootDebug
        root = MsgRootDebug
    endif
    if !root && MsgRoot
        root = MsgRoot
    endif
    if !root
        if debugMenu
            root = Game.GetFormFromFile(0x0000080F, "EyebotHauler.esp") as Message
        endif
        if !root
            root = Game.GetFormFromFile(0x0000080A, "EyebotHauler.esp") as Message
        endif
    endif
    if !root
        return
    endif
    ApplyRootMenuChoice(root.Show(), debugMenu)
EndFunction

Function ApplyRootMenuChoice(int choice, bool debugMenu)
    if debugMenu
        if choice == 4
            DebugSpawnHaulerAtPlayer()
            return
        elseif choice == 5
            return
        endif
    elseif choice == 4
        return
    endif
    if choice == 0
        ShowHolotapeSendMenu()
    elseif choice == 1
        AddWaitLocationAtPlayer()
    elseif choice == 2
        ToggleQuestMarker()
    elseif choice == 3
        RequestWorkshopDrop()
    endif
EndFunction

Function ShowHolotapeSendMenu()
    if IsTraveling()
        ShowTravelBusy()
        return
    endif
    Message send = MsgSendTo
    if !send
        send = Game.GetFormFromFile(0x0000080B, "EyebotHauler.esp") as Message
    endif
    if !send
        return
    endif
    int choice = send.Show()
    if choice == 0
        SendToBuiltIn(EH_SendDiamondCity)
    elseif choice == 1
        SendToBuiltIn(EH_SendGoodneighbor)
    elseif choice == 2
        int last = CustomWaitMarkers.Length - 1
        if last >= 0
            SendToCustom(last)
        endif
    endif
EndFunction

bool Function IsTraveling()
    return HaulerState == EH_StateTraveling || HaulerState == EH_StateEnRouteDrop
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
    GlobalVariable flag = Game.GetFormFromFile(EH_FormEnableDebugSpawn, "EyebotHauler.esp") as GlobalVariable
    if !flag
        return false
    endif
    return flag.GetValue() > 0.0
EndFunction

bool Function IsHaulerUnlocked()
    GlobalVariable flag = Game.GetFormFromFile(EH_FormHaulerUnlocked, "EyebotHauler.esp") as GlobalVariable
    if !flag
        return true
    endif
    return flag.GetValue() >= 1.0
EndFunction

Function SetHaulerUnlocked(bool abUnlocked = true)
    GlobalVariable flag = Game.GetFormFromFile(EH_FormHaulerUnlocked, "EyebotHauler.esp") as GlobalVariable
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
    HaulerState = EH_StateWaiting
    TravelDestination = None
    SetHaulerUnlocked(true)
    GrantControlHolotapeIfNeeded()
    Message spawned = Game.GetFormFromFile(EH_FormMsgDebugSpawned, "EyebotHauler.esp") as Message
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
    if aiSendIndex == EH_SendDiamondCity
        return Game.GetFormFromFile(0x00148B66, "Fallout4.esm") as ObjectReference
    endif
    if aiSendIndex == EH_SendGoodneighbor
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
    if CustomWaitMarkers.Length >= EH_MaxCustomWaits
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
    HaulerState = EH_StateTraveling
    StartTravelVisual()
    StartTimerGameTime(EH_TravelGameTimeHours, 1)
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
    SetObjectiveDisplayed(EH_ObjectiveHaulerMarker, show)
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
    HaulerState = EH_StateEnRouteDrop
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
        HaulerState = EH_StateWaiting
        return
    endif
    Hauler.MoveTo(TravelDestination)
    Hauler.Enable()
    if phase == EH_StateEnRouteDrop
        if DropWorkshopContainer
            EH_Util.TransferHaulerCargo(Hauler, DropWorkshopContainer)
        endif
        DropWorkshopContainer = None
    endif
    HaulerState = EH_StateWaiting
    UpdateQuestMarkerDisplay()
EndFunction