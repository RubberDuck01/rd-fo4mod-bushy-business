Scriptname BBS_PlayerEventsScript extends ReferenceAlias
{Forwards player item events to the Bushy Business quest.}

Group ModScripts
    BBS_MainQuest Property MainQuest Auto Const Mandatory
EndGroup

Event OnAliasInit()
    If GetReference() == Game.GetPlayer()
        Debug.Trace("BushyBusiness: player alias init, player attached")
    ElseIf GetReference() == None
        Debug.Trace("BushyBusiness: player alias init, empty")
    Else
        Debug.Trace("BushyBusiness: player alias init, another reference")
    EndIf
    ArmFilter()
EndEvent

Event OnAliasReset()
    ArmFilter()
EndEvent

Event OnPlayerLoadGame()
    ArmFilter()
EndEvent

Event OnAliasShutdown()
    DisarmFilter()
EndEvent

Function ArmFilter()
    {FO4 only delivers OnItemAdded/OnItemRemoved to scripts that have an
     inventory event filter. Re-armed on every load because filters are runtime-only.}
    Form f = GetTrimmer()
    If f == None
        Return
    EndIf
    AddInventoryEventFilter(f)
    Debug.Trace("BushyBusiness: inventory filter armed")
EndFunction

Function DisarmFilter()
    Form f = GetTrimmer()
    If f == None
        Return
    EndIf
    RemoveInventoryEventFilter(f)
EndFunction

Form Function GetTrimmer()
    If MainQuest == None
        Return None
    EndIf
    Return MainQuest.GetTrimmerItem()
EndFunction

Event OnItemRemoved(Form akBaseItem, Int aiItemCount, ObjectReference akItemReference, ObjectReference akDestContainer)
    If MainQuest != None
        If MainQuest.IsTrimmer(akBaseItem)
            Debug.Trace("BushyBusiness: alias saw trimmer removed")
        EndIf
        MainQuest.NoteTrimmerRemoved(akBaseItem)
    EndIf
EndEvent

Event OnItemAdded(Form akBaseItem, Int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
    If MainQuest != None
        If MainQuest.IsTrimmer(akBaseItem)
            Debug.Trace("BushyBusiness: alias saw trimmer added")
        EndIf
        MainQuest.NoteTrimmerAdded(akBaseItem, akSourceContainer)
    EndIf
EndEvent
