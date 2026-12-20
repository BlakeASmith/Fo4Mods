Scriptname ActiveMagicEffect extends Form Hidden

Function RegisterForSingleUpdate(float afInterval) native
Function UnregisterForUpdate() native

Event OnEffectStart(Actor akTarget, Actor akCaster)
EndEvent

Event OnUpdate()
EndEvent