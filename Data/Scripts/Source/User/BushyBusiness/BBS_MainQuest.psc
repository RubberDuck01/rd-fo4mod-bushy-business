Scriptname BBS_MainQuest extends Quest
{Configurable pubic-hair growth. Sources: PorcPubes (three tints) and Pubes Forever.}

Import MCM
Import Overlays

Group Constants
    String Property MOD_NAME = "BushyBusiness" AutoReadOnly
    Int Property GROWTH_TIMER = 1 AutoReadOnly
    Int Property FUSION_CELL_FORM = 792727 AutoReadOnly
    {AmmoFusionCell (0x000C1897) in Fallout4.esm}
    Int Property SHAVE_ITEM_FORM = 401319 AutoReadOnly
    {CookingOil (0x00061FA7); consumed for a clean shave}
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
Bool bUninstalled = False
Int batteryCost = 1
Bool bShaveItem = False
Float growthDeadline = 0.0
Int detectedStep = -1
Int detectedLen = 0

String[] knownAll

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

    Int oldStep = step
    Int oldLen = GetStepCount()

    ReadSettings()

    If id == "iSource:Growth"
        step = MapStep(oldStep, oldLen, GetStepCount())
        ApplyCurrentStep()
        StartGrowthTimer()
    ElseIf id == "iHoursPerStep:Growth"
        StartGrowthTimer()
    ElseIf id == "bEnable:Growth"
        If bEnable
            bUninstalled = False
            StartGrowthTimer()
        Else
            CancelTimerGameTime(GROWTH_TIMER)
        EndIf
    EndIf
EndFunction

Function GrowNow()
    If bUninstalled || !bEnable
        Return
    EndIf

    Actor p = Game.GetPlayer()
    If p == None || p.GetActorBase().GetSex() != 1
        Return
    EndIf

    String plugin = BBS_SourceData.Plugin(sourceIndex)
    If !Game.IsPluginInstalled(plugin)
        Notify(BBS_SourceData.Name(sourceIndex) + " is not installed")
        Return
    EndIf

    If step >= GetStepCount()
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
    NotifyFlavor(FlavorMessage())
    StartGrowthTimer()
EndFunction

Function ApplyCurrentStep()
    If bUninstalled
        Return
    EndIf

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
        NotifyFlavor(FlavorMessage())
        Return
    EndIf

    If !Game.IsPluginInstalled(BBS_SourceData.Plugin(sourceIndex))
        Notify(BBS_SourceData.Name(sourceIndex) + " is not installed")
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
    NotifyFlavor(FlavorMessage())
EndFunction

String[] Function GetSelectedList()
    Return BBS_SourceData.Playlist(sourceIndex)
EndFunction

Bool Function IsKnown(String t)
    If t == "" || knownAll == None
        Return False
    EndIf
    Return knownAll.Find(t) >= 0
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
    If bUninstalled
        growthDeadline = 0.0
        Return
    EndIf
    If bEnable && hoursPerStep > 0 && step < GetStepCount()
        growthDeadline = Utility.GetCurrentGameTime() + ((hoursPerStep as Float) / 24.0)
        StartTimerGameTime(hoursPerStep as Float, GROWTH_TIMER)
    Else
        growthDeadline = 0.0
    EndIf
EndFunction

Function ResumeGrowthTimer()
    CancelTimerGameTime(GROWTH_TIMER)
    If bUninstalled || !bEnable || hoursPerStep <= 0 || step >= GetStepCount()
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
    If knownAll == None
        knownAll = BBS_SourceData.KnownAll()
    EndIf
EndFunction

Function ReadSettings()
    If MCM.IsInstalled()
        bEnable = MCM.GetModSettingBool(MOD_NAME, "bEnable:Growth")
        sourceIndex = MCM.GetModSettingInt(MOD_NAME, "iSource:Growth")
        hoursPerStep = MCM.GetModSettingInt(MOD_NAME, "iHoursPerStep:Growth")
        bNotify = MCM.GetModSettingBool(MOD_NAME, "bNotify:Debug")
        batteryCost = MCM.GetModSettingInt(MOD_NAME, "iBatteryCost:Trimmer")
        bShaveItem = MCM.GetModSettingBool(MOD_NAME, "bShaveItem:Trimmer")
    Else
        bEnable = True
        sourceIndex = 0
        hoursPerStep = 24
        bNotify = True
        batteryCost = 1
        bShaveItem = True
    EndIf

    If sourceIndex < 0 || sourceIndex >= BBS_SourceData.Count()
        sourceIndex = 0
    EndIf
    If hoursPerStep < 1
        hoursPerStep = 24
    EndIf
    If batteryCost < 0
        batteryCost = 0
    ElseIf batteryCost > 5
        batteryCost = 5
    EndIf
EndFunction

Function GiveTrimmer()
    If bUninstalled
        Return
    EndIf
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

    String head = "=== OneTrimmer by Red Star Ltd. ===\n\"Time to tend the garden!\"\n\n"

    If step <= 0
        Debug.MessageBox(head + "Nothing to trim - you're already smooth.")
        Return
    EndIf

    Ammo cellForm = GetFusionCell()
    Form shaveItem = GetShaveItem()
    String status = head + "My pubic hair growth: " + DescribeStep(step) + " (" + Percent() + "%)"
    If batteryCost > 0 && cellForm != None
        status = status + "\nCharge: " + FusionCells(p.GetItemCount(cellForm))
    EndIf
    Debug.MessageBox(status)

    Int choice = OneTrimmerMenu.Show()
    If choice < 0 || choice > 4
        Return
    EndIf

    Int target = step
    If choice == 0
        target = step - 1
    ElseIf choice == 1
        target = step - 3
    ElseIf choice == 2
        target = step - 6
    ElseIf choice == 3
        target = 0
    Else
        Return
    EndIf

    If choice < 3 && target < 1
        target = 1
    EndIf
    If target < 0
        target = 0
    EndIf

    If target >= step
        Debug.MessageBox(head + "That's already as short as it gets. Use Clean shave to take it all off.")
        Return
    EndIf

    If choice == 3 && bShaveItem && shaveItem != None
        If p.GetItemCount(shaveItem) == 0
            Debug.MessageBox(head + "To perform a clean shave, I will need to find some " + shaveItem.GetName() + ". It should make everything glide easily. (For shaving purposes, obviously.)")
            Return
        EndIf
    EndIf

    Int cost = (step - target) * batteryCost
    If cost > 0 && cellForm != None
        If p.GetItemCount(cellForm) < cost
            Debug.MessageBox(head + "The trimmer doesn't work. I need " + FusionCells(cost) + " for it.")
            Return
        EndIf
        p.RemoveItem(cellForm, cost, True)
    EndIf

    If choice == 3 && bShaveItem && shaveItem != None
        p.RemoveItem(shaveItem, 1, True)
    EndIf

    If choice == 3
        ShaveAll()
    Else
        ShaveSteps(step - target)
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
EndFunction

Function ShaveAll()
    step = 0
    ApplyCurrentStep()
    StartGrowthTimer()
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
    String[] list = GetSelectedList()
    If list == None
        Return 0
    EndIf
    Return list.Length
EndFunction

Function QuickStart()
    If bUninstalled
        Return
    EndIf

    Actor p = Game.GetPlayer()
    If p == None || p.GetActorBase().GetSex() != 1
        Return
    EndIf

    If !Game.IsPluginInstalled(BBS_SourceData.Plugin(sourceIndex))
        Notify(BBS_SourceData.Name(sourceIndex) + " is not installed")
        Return
    EndIf

    Int maxSteps = GetStepCount()
    If maxSteps <= 0
        Return
    EndIf

    DetectExistingStyle()
    If detectedStep > 0
        step = MapStep(detectedStep, detectedLen, maxSteps)
        Debug.Trace("BushyBusiness: QuickStart adopted " + detectedStep + "/" + detectedLen + " -> " + step + "/" + maxSteps)
    Else
        step = Utility.RandomInt(1, maxSteps)
        Debug.Trace("BushyBusiness: QuickStart random " + step + "/" + maxSteps)
    EndIf

    ApplyCurrentStep()
    StartGrowthTimer()
EndFunction

Function DetectExistingStyle()
    detectedStep = -1
    detectedLen = 0

    Actor p = Game.GetPlayer()
    If p == None
        Return
    EndIf

    Overlays:Entry[] all = Overlays.GetAll(p, True)
    Float bestRatio = -1.0
    Int i = 0
    While i < all.Length
        String t = all[i].template
        Int s = 0
        While s < BBS_SourceData.Count()
            String[] list = BBS_SourceData.Playlist(s)
            Int idx = list.Find(t)
            If idx >= 0
                Float ratio = ((idx + 1) as Float) / (list.Length as Float)
                If ratio > bestRatio
                    bestRatio = ratio
                    detectedStep = idx + 1
                    detectedLen = list.Length
                EndIf
            EndIf
            s += 1
        EndWhile
        i += 1
    EndWhile
EndFunction

Function DebugNext()
    If bUninstalled
        Return
    EndIf

    If step < GetStepCount()
        step += 1
        ApplyCurrentStep()
        StartGrowthTimer()
    EndIf
EndFunction

Function DebugPrev()
    If bUninstalled
        Return
    EndIf

    If step > 0
        step -= 1
        ApplyCurrentStep()
        StartGrowthTimer()
    EndIf
EndFunction

Function ShowStatus()
    Int maxSteps = GetStepCount()
    String[] list = GetSelectedList()

    String template = "none"
    If step > 0 && list != None && step <= list.Length
        template = list[step - 1]
    EndIf

    String sTimer
    If bUninstalled
        sTimer = "uninstalled"
    ElseIf !bEnable
        sTimer = "growth disabled"
    ElseIf growthDeadline <= 0.0
        sTimer = "timer stopped"
    Else
        Float hours = (growthDeadline - Utility.GetCurrentGameTime()) * 24.0
        If hours <= 0.0
            sTimer = "due now"
        Else
            sTimer = "next in " + (hours as Int) + "h"
        EndIf
    EndIf

    Debug.Notification("Bushy Business: " + BBS_SourceData.Name(sourceIndex) + " | " + Percent() + "% | style " + step + "/" + maxSteps + " | " + template + " | " + sTimer)
EndFunction

Function Uninstall()
    Actor p = Game.GetPlayer()
    If p == None
        Return
    EndIf

    ClearKnownOverlays()
    uid = -1
    Overlays.Update(p)
    p.QueueUpdate(flags = 0xC)

    If OneTrimmerPotion != None
        Int count = p.GetItemCount(OneTrimmerPotion)
        If count > 0
            p.RemoveItem(OneTrimmerPotion, count, True)
        EndIf
    EndIf

    CancelTimerGameTime(GROWTH_TIMER)
    growthDeadline = 0.0
    bUninstalled = True

    Debug.MessageBox("=== Rubber Duck's Bushy Business ===\nUninstallation finished. Save your game, then remove RD_BushyBusiness.esp from your load order.")
EndFunction

Int Function Percent()
    Int maxSteps = GetStepCount()
    If maxSteps <= 0 || step <= 0
        Return 0
    EndIf

    Int pct = ((step * 100) + (maxSteps / 2)) / maxSteps
    If pct > 100
        pct = 100
    EndIf
    Return pct
EndFunction

Int Function BandIndex(Int pct)
    If pct <= 0
        Return 0
    ElseIf pct <= 20
        Return 1
    ElseIf pct <= 40
        Return 2
    ElseIf pct <= 60
        Return 3
    ElseIf pct <= 80
        Return 4
    ElseIf pct < 100
        Return 5
    EndIf
    Return 6
EndFunction

String[] Function BandLines(Int band)
    If band == 0
        String[] b0 = new String[3]
        b0[0] = "Smoother than a billiard ball down there."
        b0[1] = "Not a single hair. Fresh as a daisy."
        b0[2] = "Bare as the day I was born."
        Return b0
    ElseIf band == 1
        String[] b1 = new String[3]
        b1[0] = "Uggh! My pubic area is getting itchy!"
        b1[1] = "Something's definitely growing down there..."
        b1[2] = "Just a bit of stubble. Barely worth noticing."
        Return b1
    ElseIf band == 2
        String[] b2 = new String[3]
        b2[0] = "Hey, there's actually something down there now."
        b2[1] = "Neat and short. I could live with this."
        b2[2] = "It's starting to look intentional."
        Return b2
    ElseIf band == 3
        String[] b3 = new String[3]
        b3[0] = "Hey look! My bush is shaping up quite nicely!"
        b3[1] = "A decent patch now. Maybe time for a trim?"
        b3[2] = "Halfway there. The garden is coming along."
        Return b3
    ElseIf band == 4
        String[] b4 = new String[3]
        b4[0] = "This is getting... substantial."
        b4[1] = "Natural look achieved. Maybe a bit too natural."
        b4[2] = "The garden is filling in nicely."
        Return b4
    ElseIf band == 5
        String[] b5 = new String[3]
        b5[0] = "I should probably shave this jungle that I have down there..."
        b5[1] = "This is approaching rainforest territory."
        b5[2] = "Scissors are starting to look tempting."
        Return b5
    EndIf

    String[] b6 = new String[3]
    b6[0] = "Yeah, I should definitely shave now..."
    b6[1] = "Full jungle. I can't even see the ground anymore."
    b6[2] = "Peak bush. Nothing left to grow."
    Return b6
EndFunction

String Function FlavorMessage()
    Int pct = Percent()
    String[] lines = BandLines(BandIndex(pct))
    String line = lines[Utility.RandomInt(0, lines.Length - 1)]
    Return line + " (" + pct + "%)"
EndFunction

Function NotifyFlavor(String s)
    Debug.Trace("BushyBusiness: " + s)
    If bNotify
        Debug.Notification(s)
    EndIf
EndFunction

Int Function MapStep(Int currentStep, Int currentLen, Int newLen)
    If currentStep <= 0 || currentLen <= 0 || newLen <= 0
        Return 0
    EndIf

    Int mapped = ((currentStep * newLen) + (currentLen / 2)) / currentLen
    If mapped < 1
        mapped = 1
    EndIf
    If mapped > newLen
        mapped = newLen
    EndIf
    Return mapped
EndFunction

Ammo Function GetFusionCell()
    Return Game.GetForm(FUSION_CELL_FORM) as Ammo
EndFunction

Form Function GetShaveItem()
    Return Game.GetForm(SHAVE_ITEM_FORM)
EndFunction

String Function FusionCells(Int n)
    If n == 1
        Return "1 fusion cell"
    EndIf
    Return "" + n + " fusion cells"
EndFunction

Function Notify(String s)
    Debug.Trace("BushyBusiness: " + s)
    If bNotify
        Debug.Notification("Bushy Business: " + s)
    EndIf
EndFunction
