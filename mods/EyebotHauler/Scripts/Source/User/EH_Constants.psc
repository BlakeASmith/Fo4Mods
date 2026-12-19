Scriptname EH_Constants extends Quest Hidden

; Hauler lifecycle
int Property EH_StateWaiting = 0 AutoReadOnly
int Property EH_StateTraveling = 1 AutoReadOnly
int Property EH_StateEnRouteDrop = 2 AutoReadOnly
int Property EH_StateDepositing = 3 AutoReadOnly

; Built-in wait destinations (Send menu indices)
int Property EH_SendDiamondCity = 0 AutoReadOnly
int Property EH_SendGoodneighbor = 1 AutoReadOnly
int Property EH_SendCustomBase = 10 AutoReadOnly

; Deposit targets (plan-trip menu); EH_DepositSkip = skip unload
int Property EH_DepositSkip = -1 AutoReadOnly
int Property EH_DepositCurrent = 0 AutoReadOnly
int Property EH_DepositSanctuary = 1 AutoReadOnly
int Property EH_DepositRedRocket = 2 AutoReadOnly

; Game-time timers (hours)
float Property EH_TravelGameTimeHours = 4.0 AutoReadOnly
float Property EH_DepositGameTimeHours = 1.0 AutoReadOnly

int Property EH_MaxCustomWaits = 8 AutoReadOnly

int Property EH_ObjectiveHaulerMarker = 10 AutoReadOnly

Event OnInit()
EndEvent