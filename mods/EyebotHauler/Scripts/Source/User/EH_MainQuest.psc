Scriptname EH_MainQuest extends Quest

EH_Constants Property Consts Auto

ReferenceAlias Property HaulerAlias Auto
Message Property MsgDropStarted Auto
Message Property MsgRecallStarted Auto
Message Property MsgNoHauler Auto

int Property HaulerState = 0 Auto hidden
ObjectReference Property DropWorkshopContainer Auto hidden

Event OnInit()
    RegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
    SetStage(Consts.EH_StageInit)
    SetStage(Consts.EH_StageRunning)
    Startup()
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    Startup()
EndEvent

Function Startup()
    Actor player = Game.GetPlayer()
    Form holotape = Game.GetFormFromFile(0x00000800, "EyebotHauler.esp")
    if holotape && player.GetItemCount(holotape, false) == 0
        player.AddItem(holotape, 1, true)
    endif
    EnsureHauler()
EndFunction

Function EnsureHauler()
    Actor hauler = HaulerAlias.GetActorRef()
    if hauler
        return
    endif
    Actor player = Game.GetPlayer()
    Form npc = Game.GetFormFromFile(0x00000801, "EyebotHauler.esp")
    if !npc
        return
    endif
    hauler = player.PlaceAtMe(npc, 1, false, true, false) as Actor
    if hauler
        HaulerAlias.ForceRefTo(hauler)
        SetHaulerState(Consts.EH_StateFollow)
    endif
EndFunction

Function RequestWorkshopDrop()
    WorkshopParentScript workshopParent = WorkshopParentScript.GetWorkshopParentScript()
    if !workshopParent
        return
    endif
    Location here = Game.GetPlayer().GetCurrentLocation()
    if !here
        return
    endif
    WorkshopScript workshop = workshopParent.GetWorkshopAtLocation(here)
    if workshop
        SetDropWorkshop(workshop.GetContainer())
    endif
EndFunction

Function SetDropWorkshop(ObjectReference akWorkshopContainer)
    DropWorkshopContainer = akWorkshopContainer
    Actor hauler = HaulerAlias.GetActorRef()
    if !hauler || !akWorkshopContainer
        return
    endif
    SetHaulerState(Consts.EH_StateEnRouteDrop)
    if MsgDropStarted
        MsgDropStarted.Show()
    endif
    hauler.MoveTo(akWorkshopContainer)
    StartTimerGameTime(Consts.EH_TravelGameTimeHours, 1)
EndFunction

Function BeginRecall(int aiTarget)
    Actor hauler = HaulerAlias.GetActorRef()
    if !hauler
        if MsgNoHauler
            MsgNoHauler.Show()
        endif
        return
    endif
    ObjectReference dest = GetRecallMarker(aiTarget)
    if !dest
        return
    endif
    SetHaulerState(Consts.EH_StateEnRouteRecall)
    if MsgRecallStarted
        MsgRecallStarted.Show()
    endif
    hauler.MoveTo(dest)
    StartTimerGameTime(Consts.EH_TravelGameTimeHours, 1)
EndFunction

Event OnTimerGameTime(int aiTimerID)
    if aiTimerID != 1
        return
    endif
    CancelTimerGameTime(1)
    OnTravelTimerComplete()
EndEvent

Function OnTravelTimerComplete()
    int haulerPhase = HaulerState
    Actor hauler = HaulerAlias.GetActorRef()
    if haulerPhase == Consts.EH_StateEnRouteDrop
        if hauler && DropWorkshopContainer
            EH_Util.TransferHaulerCargo(hauler, DropWorkshopContainer)
        endif
        SetHaulerState(Consts.EH_StateFollow)
        if hauler
            hauler.MoveTo(Game.GetPlayer())
        endif
        return
    endif
    if haulerPhase == Consts.EH_StateEnRouteRecall
        SetHaulerState(Consts.EH_StateWaitingRecall)
        return
    endif
EndFunction

Function SetHaulerState(int aiState)
    HaulerState = aiState
EndFunction

ObjectReference Function GetRecallMarker(int aiTarget)
    if aiTarget == Consts.EH_RecallDiamondCity
        return Game.GetFormFromFile(0x00148B66, "Fallout4.esm") as ObjectReference
    endif
    if aiTarget == Consts.EH_RecallGoodneighbor
        return Game.GetFormFromFile(0x000625DA, "Fallout4.esm") as ObjectReference
    endif
    return None
EndFunction
