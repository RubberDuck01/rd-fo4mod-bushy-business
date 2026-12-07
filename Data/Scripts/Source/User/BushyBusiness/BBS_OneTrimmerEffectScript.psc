Scriptname BBS_OneTrimmerEffectScript extends ActiveMagicEffect

Group ModScripts
    BBS_MainQuest Property MainQuest Auto Const Mandatory
    Potion Property OneTrimmerPotion Auto Const Mandatory
EndGroup

Event OnEffectStart(Actor akTarget, Actor akCaster)
    If MainQuest != None
        MainQuest.ShowTrimmerMenu()
    EndIf

    Actor p = Game.GetPlayer()
    If p != None && OneTrimmerPotion != None
        p.AddItem(OneTrimmerPotion, 1, True)
    EndIf
EndEvent
