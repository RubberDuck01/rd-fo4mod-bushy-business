Scriptname BBS_MainQuest extends Quest
{Configurable pubic-hair growth. PorcPubes only.}

Import MCM
Import Overlays

Group Constants
    String Property MOD_NAME = "BushyBusiness" AutoReadOnly
    String Property PLUGIN = "porcPubes.esp" AutoReadOnly
    Int Property GROWTH_TIMER = 1 AutoReadOnly
    Int Property MAX_STEPS = 19 AutoReadOnly
EndGroup

Group ModAssets
    Message Property OneTrimmerMenu Auto Const Mandatory
    Potion Property OneTrimmerPotion Auto Const Mandatory
EndGroup

Int step = 0
Int uid = -1
Int sourceIndex = 0
Bool bEnable = True
Int hoursPerStep = 24
Bool bNotify = True
Float growthDeadline = 0.0

String[] blond
String[] brun
String[] ginger

Event OnQuestInit()
    Debug.Trace("BushyBusiness: quest init")
    RegisterForExternalEvent("OnMCMSettingChange|" + MOD_NAME, "OnMCMSettingChange")
    RegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
    InitData()
    ReadSettings()
    uid = -1
    GiveTrimmer()
    StartGrowthTimer()
EndEvent

Event OnQuestShutdown()
    UnregisterForExternalEvent("OnMCMSettingChange|" + MOD_NAME)
    UnregisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
    CancelTimerGameTime(GROWTH_TIMER)
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    Debug.Trace("BushyBusiness: player load")
    InitData()
    ReadSettings()
    ResumeGrowthTimer()
EndEvent

Event OnTimerGameTime(Int aiTimerId)
    If aiTimerId == GROWTH_TIMER
        GrowNow()
    EndIf
EndEvent

Function OnMCMSettingChange(String asModName, String id)
    If asModName != MOD_NAME
        Return
    EndIf

    ReadSettings()

    If id == "iSource:Growth"
        ApplyCurrentStep()
    ElseIf id == "iHoursPerStep:Growth"
        StartGrowthTimer()
    ElseIf id == "bEnable:Growth"
        If bEnable
            StartGrowthTimer()
        Else
            CancelTimerGameTime(GROWTH_TIMER)
        EndIf
    EndIf
EndFunction

Function GrowNow()
    If !bEnable
        Return
    EndIf

    Actor p = Game.GetPlayer()
    If p == None || p.GetActorBase().GetSex() != 1
        Return
    EndIf

    If !Game.IsPluginInstalled(PLUGIN)
        Notify("PorcPubes is not installed")
        Return
    EndIf

    If step >= MAX_STEPS
        Notify("Already at the final style")
        StartGrowthTimer()
        Return
    EndIf

    step += 1
    ApplyCurrentStep()
    StartGrowthTimer()
EndFunction

Function ResetGrowth()
    step = 0
    ClearKnownOverlays()
    uid = -1
    Actor p = Game.GetPlayer()
    Overlays.Update(p)
    p.QueueUpdate(flags = 0xC)
    Notify("Reset")
    StartGrowthTimer()
EndFunction

Function ApplyCurrentStep()
    Actor p = Game.GetPlayer()
    If p == None || p.GetActorBase().GetSex() != 1
        Return
    EndIf

    InitData()

    If step <= 0
        ClearKnownOverlays()
        uid = -1
        Overlays.Update(p)
        p.QueueUpdate(flags = 0xC)
        Return
    EndIf

    String[] list = GetSelectedList()
    If list == None || list.Length == 0
        Return
    EndIf

    Int index = step - 1
    If index >= list.Length
        index = list.Length - 1
    EndIf

    ClearKnownOverlays()

    Overlays:Entry e = new Overlays:Entry
    e.priority = 0
    e.template = list[index]
    e.red = 0.0
    e.green = 0.0
    e.blue = 0.0
    e.alpha = 0.0
    e.offset_u = 0.0
    e.offset_v = 0.0
    e.scale_u = 1.0
    e.scale_v = 1.0

    uid = Overlays.Add(p, True, e)
    Overlays.Update(p)
    p.QueueUpdate(flags = 0xC)
    Notify("Step " + step + "/" + MAX_STEPS + " " + e.template)
EndFunction

String[] Function GetSelectedList()
    If sourceIndex == 0
        Return blond
    ElseIf sourceIndex == 1
        Return brun
    EndIf
    Return ginger
EndFunction

Bool Function IsKnown(String t)
    If t == ""
        Return False
    EndIf
    Return blond.Find(t) >= 0 || brun.Find(t) >= 0 || ginger.Find(t) >= 0
EndFunction

Function ClearKnownOverlays()
    Actor p = Game.GetPlayer()
    If p == None
        Return
    EndIf

    InitData()

    Overlays:Entry[] all = Overlays.GetAll(p, True)
    Int i = 0
    While i < all.Length
        If IsKnown(all[i].template)
            Overlays.Remove(p, True, all[i].uid)
        EndIf
        i += 1
    EndWhile
EndFunction

Function StartGrowthTimer()
    CancelTimerGameTime(GROWTH_TIMER)
    If bEnable && hoursPerStep > 0 && step < MAX_STEPS
        growthDeadline = Utility.GetCurrentGameTime() + ((hoursPerStep as Float) / 24.0)
        StartTimerGameTime(hoursPerStep as Float, GROWTH_TIMER)
    Else
        growthDeadline = 0.0
    EndIf
EndFunction

Function ResumeGrowthTimer()
    CancelTimerGameTime(GROWTH_TIMER)
    If !bEnable || hoursPerStep <= 0 || step >= MAX_STEPS
        Return
    EndIf

    If growthDeadline <= 0.0
        StartGrowthTimer()
        Return
    EndIf

    Float remaining = (growthDeadline - Utility.GetCurrentGameTime()) * 24.0
    If remaining <= 0.0
        GrowNow()
    Else
        If remaining > (hoursPerStep as Float)
            remaining = hoursPerStep as Float
        EndIf
        StartTimerGameTime(remaining, GROWTH_TIMER)
    EndIf
EndFunction

Function InitData()
    If blond == None
        blond = BBS_PorcPubesData.Blonde()
        brun = BBS_PorcPubesData.Brunette()
        ginger = BBS_PorcPubesData.Ginger()
    EndIf
EndFunction

Function ReadSettings()
    If MCM.IsInstalled()
        bEnable = MCM.GetModSettingBool(MOD_NAME, "bEnable:Growth")
        sourceIndex = MCM.GetModSettingInt(MOD_NAME, "iSource:Growth")
        hoursPerStep = MCM.GetModSettingInt(MOD_NAME, "iHoursPerStep:Growth")
        bNotify = MCM.GetModSettingBool(MOD_NAME, "bNotify:Growth")
    Else
        bEnable = True
        sourceIndex = 0
        hoursPerStep = 24
        bNotify = True
    EndIf

    If sourceIndex < 0 || sourceIndex > 2
        sourceIndex = 0
    EndIf
    If hoursPerStep < 1
        hoursPerStep = 24
    EndIf
EndFunction

Function GiveTrimmer()
    Actor p = Game.GetPlayer()
    If p == None || OneTrimmerPotion == None
        Return
    EndIf
    If p.GetItemCount(OneTrimmerPotion) == 0
        p.AddItem(OneTrimmerPotion, 1, True)
    EndIf
EndFunction

Function ShowTrimmerMenu()
    Actor p = Game.GetPlayer()
    If p == None || p.GetActorBase().GetSex() != 1 || OneTrimmerMenu == None
        Return
    EndIf

    If step <= 0
        Debug.MessageBox("OneTrimmer\n\nYou're already smooth - nothing to trim.")
        Return
    EndIf

    Debug.MessageBox("OneTrimmer\n\nRight now: " + DescribeStep(step) + ".\n\nHow much are we taking off?")
    Int choice = OneTrimmerMenu.Show()
    If choice == 0
        ShaveSteps(1)
    ElseIf choice == 1
        ShaveSteps(3)
    ElseIf choice == 2
        ShaveSteps(6)
    ElseIf choice == 3
        ShaveAll()
    EndIf
EndFunction

Function ShaveSteps(Int n)
    If n <= 0
        Return
    EndIf
    step -= n
    If step < 0
        step = 0
    EndIf
    ApplyCurrentStep()
    StartGrowthTimer()
    If step <= 0
        Notify("Clean shave")
    Else
        Notify("Now: " + DescribeStep(step))
    EndIf
EndFunction

Function ShaveAll()
    step = 0
    ApplyCurrentStep()
    StartGrowthTimer()
    Notify("Clean shave")
EndFunction

String Function DescribeStep(Int s)
    If s <= 0
        Return "smooth"
    EndIf
    Int maxSteps = GetStepCount()
    If maxSteps <= 0
        Return "unknown"
    EndIf
    Float ratio = (s as Float) / (maxSteps as Float)
    If ratio <= 0.2
        Return "just stubble"
    ElseIf ratio <= 0.4
        Return "neat and short"
    ElseIf ratio <= 0.6
        Return "a decent patch"
    ElseIf ratio <= 0.8
        Return "natural"
    EndIf
    Return "proper bushy"
EndFunction

Int Function GetStepCount()
    InitData()
    String[] list = GetSelectedList()
    If list == None
        Return 0
    EndIf
    Return list.Length
EndFunction

Function Notify(String s)
    Debug.Trace("BushyBusiness: " + s)
    If bNotify
        Debug.Notification("Bushy Business: " + s)
    EndIf
EndFunction
