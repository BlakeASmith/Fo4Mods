Scriptname EH_Constants extends Quest Hidden

; Actor / quest state
int Property EH_StateFollow = 0 AutoReadOnly
int Property EH_StateEnRouteDrop = 1 AutoReadOnly
int Property EH_StateDepositing = 2 AutoReadOnly
int Property EH_StateEnRouteRecall = 3 AutoReadOnly
int Property EH_StateWaitingRecall = 4 AutoReadOnly

; Recall targets (holotape menu indices)
int Property EH_RecallDiamondCity = 0 AutoReadOnly
int Property EH_RecallGoodneighbor = 1 AutoReadOnly

; Game-time timers (hours)
float Property EH_TravelGameTimeHours = 6.0 AutoReadOnly
float Property EH_DepositGameTimeHours = 1.0 AutoReadOnly

int Property EH_StageInit = 10 AutoReadOnly
int Property EH_StageRunning = 20 AutoReadOnly

Event OnInit()
EndEvent