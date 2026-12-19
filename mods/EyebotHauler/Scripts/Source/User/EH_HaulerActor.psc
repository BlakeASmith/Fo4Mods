Scriptname EH_HaulerActor extends Actor

EH_MainQuest Property OwnerQuest Auto

Event OnLoad()
    if OwnerQuest
        OwnerQuest.EnsureHauler()
    endif
EndEvent