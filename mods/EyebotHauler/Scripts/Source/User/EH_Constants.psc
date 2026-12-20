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

; Game-time timers (hours)
float Property EH_TravelGameTimeHours = 4.0 AutoReadOnly
float Property EH_DepositGameTimeHours = 1.0 AutoReadOnly

int Property EH_MaxCustomWaits = 8 AutoReadOnly

int Property EH_ObjectiveHaulerMarker = 10 AutoReadOnly

int Property EH_FormControlRemote = 0x00000815 AutoReadOnly
int Property EH_FormControlHolotape = 0x00000816 AutoReadOnly
int Property EH_FormLegacyControlRemote = 0x00000800 AutoReadOnly
int Property EH_FormEnableDebugSpawn = 0x00000811 AutoReadOnly
int Property EH_FormHaulerUnlocked = 0x00000812 AutoReadOnly
int Property EH_FormMsgRootDebug = 0x0000080F AutoReadOnly
int Property EH_FormMsgDebugSpawned = 0x00000813 AutoReadOnly

Event OnInit()
EndEvent