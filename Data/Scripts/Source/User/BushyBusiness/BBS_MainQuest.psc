Scriptname BBS_MainQuest extends Quest
{Configurable pubic-hair growth. Sources: PorcPubes (three tints) and Pubes Forever.}

Import MCM
Import Overlays

Group Constants
    String Property MOD_NAME = "BushyBusiness" AutoReadOnly
    String Property MOD_VERSION_TEXT = "1.1.0" AutoReadOnly
    Int Property MOD_VERSION = 1 AutoReadOnly
    {MOD_VERSION drives the save-upgrade reconcile; MOD_VERSION_TEXT is display only.}
    Int Property GROWTH_TIMER = 1 AutoReadOnly
    Int Property TRIM_TIMER = 2 AutoReadOnly
    Int Property END_TIMER = 3 AutoReadOnly
    Int Property FUSION_CELL_FORM = 792727 AutoReadOnly
    {AmmoFusionCell (0x000C1897) in Fallout4.esm}
    Int Property SHAVE_ITEM_FORM = 401319 AutoReadOnly
    {CookingOil (0x00061FA7); consumed for a clean shave}
    Int Property RADS_FORM = 737 AutoReadOnly
    {Rads actor value (0x000002E1); 10 rads = 1% max HP, 1000 = lethal}
    Float Property SHED_BASE = 0.25 AutoReadOnly
    {Fraction of the current style that can shed at the threshold}
    Float Property SHED_MAX_PCT = 95.0 AutoReadOnly
    {Rads percent where shed severity reaches its maximum (100% is lethal)}
EndGroup

Group ModAssets
    Message Property OneTrimmerMenu Auto Const Mandatory
    Message Property OneTrimmerPrompt Auto Const Mandatory
    MiscObject Property OneTrimmerItem Auto Const Mandatory
EndGroup

Group ModSounds
    Sound Property SndTrimmerTidy Auto Const
    Sound Property SndTrimmerBit Auto Const
    Sound Property SndTrimmerLot Auto Const
    Sound Property SndTrimmerClean Auto Const
EndGroup

Group ModScripts
    Quest Property PlayerEventsQuest Auto Const
    {BBS_PlayerEvents; carries the player's item-added/removed alias.}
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
Bool bTrimmerDropped = False
Int pendingTarget = -1
Int pendingChoice = -1
Bool pendingEndLine = False
Int trimDelay = 5
Int savedVersion = 0
Float growthDeadline = 0.0
Int detectedStep = -1
Int detectedLen = 0
Bool bRadShed = False
Int radShedThreshold = 10
ActorValue radsAV

String[] knownAll

Event OnQuestInit()
    Debug.Trace("BushyBusiness: quest init")
    RegisterForExternalEvent("OnMCMSettingChange|" + MOD_NAME, "OnMCMSettingChange")
    RegisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
    EnsurePlayerEvents()
    InitData()
    ReadSettings()
    savedVersion = MOD_VERSION
    uid = -1
    StartGrowthTimer()
EndEvent

Event OnQuestShutdown()
    UnregisterForExternalEvent("OnMCMSettingChange|" + MOD_NAME)
    UnregisterForRemoteEvent(Game.GetPlayer(), "OnPlayerLoadGame")
    CancelTimerGameTime(GROWTH_TIMER)
    CancelTimer(TRIM_TIMER)
    CancelTimer(END_TIMER)
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    Debug.Trace("BushyBusiness: player load")
    EnsurePlayerEvents()
    ReadSettings()
    RebuildKnown()
    Bool hadPending = pendingTarget >= 0
    CancelTimer(END_TIMER)
    FinishPendingTrim()
    If !hadPending && pendingEndLine
        FinishTrimEndLine()
    EndIf

    Int maxSteps = GetStepCount()
    If step > maxSteps
        step = maxSteps
    EndIf

    If savedVersion != MOD_VERSION
        savedVersion = MOD_VERSION
        Reconcile()
    EndIf

    ResumeGrowthTimer()
EndEvent

Event OnTimerGameTime(Int aiTimerId)
    If aiTimerId == GROWTH_TIMER
        GrowthTick()
    EndIf
EndEvent

Event OnTimer(Int aiTimerId)
    If aiTimerId == TRIM_TIMER
        FinishPendingTrim()
    ElseIf aiTimerId == END_TIMER
        FinishTrimEndLine()
    EndIf
EndEvent

Function OnMCMSettingChange(String asModName, String id)
    If asModName != MOD_NAME
        Return
    EndIf

    If id == "iSource:Growth" && pendingTarget >= 0
        FinishPendingTrim()
    EndIf

    Int oldStep = step
    Int oldLen = GetStepCount()

    ReadSettings()

    If id == "iSource:Growth"
        step = MapStep(oldStep, oldLen, GetStepCount())
        If step > 0
            ApplyCurrentStep()
        EndIf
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
    ElseIf id == "bRadShed:Radiation" || id == "iRadShedThreshold:Radiation"
        StartGrowthTimer()
    EndIf
EndFunction

Bool Function IsSourceInstalled()
    {True when any accepted plugin for the selected source is installed.}
    String[] plugins = BBS_SourceData.Plugins(sourceIndex)
    Int i = 0
    While i < plugins.Length
        If Game.IsPluginInstalled(plugins[i])
            Return True
        EndIf
        i += 1
    EndWhile
    Return False
EndFunction

Function GrowNow()
    If bUninstalled || !bEnable || pendingTarget >= 0
        Return
    EndIf

    Actor p = Game.GetPlayer()
    If p == None || p.GetActorBase().GetSex() != 1
        Return
    EndIf

    If !IsSourceInstalled()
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

Function GrowthTick()
    {Timer decision: shed when irradiated, otherwise grow one step. Rads are read once.}
    If bUninstalled || !bEnable || pendingTarget >= 0
        Return
    EndIf

    Actor p = Game.GetPlayer()
    If p == None || p.GetActorBase().GetSex() != 1
        Return
    EndIf

    If !IsSourceInstalled()
        Notify(BBS_SourceData.Name(sourceIndex) + " is not installed")
        StartGrowthTimer()
        Return
    EndIf

    Float radsPct = RadsPercent()

    If bRadShed && radShedThreshold > 0 && radsPct >= (radShedThreshold as Float)
        If step > 0
            ShedStep(radsPct)
        Else
            NotifyFlavor(RadBaldLine())
        EndIf
    ElseIf step < GetStepCount()
        step += 1
        ApplyCurrentStep()
    EndIf

    StartGrowthTimer()
EndFunction

Float Function RadsPercent()
    {Rads are 0-1000, where 1000 is lethal; 10 rads = 1% max HP.}
    Actor p = Game.GetPlayer()
    ActorValue av = GetRadsAV()
    If p == None || av == None
        Return 0.0
    EndIf

    Float pct = p.GetValue(av) / 10.0
    If pct < 0.0
        pct = 0.0
    ElseIf pct > 100.0
        pct = 100.0
    EndIf
    Return pct
EndFunction

ActorValue Function GetRadsAV()
    If radsAV == None
        radsAV = Game.GetForm(RADS_FORM) as ActorValue
    EndIf
    Return radsAV
EndFunction

Function ShedStep(Float afRadsPct)
    If step <= 0
        Return
    EndIf

    Float span = SHED_MAX_PCT - (radShedThreshold as Float)
    If span < 1.0
        span = 1.0
    EndIf

    Float severity = (afRadsPct - (radShedThreshold as Float)) / span
    If severity < 0.0
        severity = 0.0
    ElseIf severity > 1.0
        severity = 1.0
    EndIf

    Float fraction = SHED_BASE + ((1.0 - SHED_BASE) * severity)
    Float exact = (step as Float) * fraction
    Int maxDrop = exact as Int
    If exact > (maxDrop as Float)
        maxDrop += 1
    EndIf
    If maxDrop < 1
        maxDrop = 1
    ElseIf maxDrop > step
        maxDrop = step
    EndIf

    Int drop = Utility.RandomInt(1, maxDrop)
    step = step - drop
    If step < 0
        step = 0
    EndIf

    Debug.Trace("BushyBusiness: shed " + drop + " at " + (afRadsPct as Int) + "% rads, style " + step)
    ApplyCurrentStep(False)
    NotifyFlavor(ShedFlavorMessage())
EndFunction

Function ResetGrowth()
    CancelTimer(TRIM_TIMER)
    CancelTimer(END_TIMER)
    pendingTarget = -1
    pendingChoice = -1
    pendingEndLine = False
    step = 0
    ClearKnownOverlays()
    uid = -1
    Actor p = Game.GetPlayer()
    Overlays.Update(p)
    p.QueueUpdate(flags = 0xC)
    NotifyFlavor(FlavorMessage())
    StartGrowthTimer()
EndFunction

Function ApplyCurrentStep(Bool abNotify = True)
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
        If abNotify
            NotifyFlavor(FlavorMessage())
        EndIf
        Return
    EndIf

    If !IsSourceInstalled()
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
    If abNotify
        NotifyFlavor(FlavorMessage())
    EndIf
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
    Bool canGrow = step < GetStepCount()
    If bEnable && hoursPerStep > 0 && (canGrow || bRadShed)
        growthDeadline = Utility.GetCurrentGameTime() + ((hoursPerStep as Float) / 24.0)
        StartTimerGameTime(hoursPerStep as Float, GROWTH_TIMER)
    Else
        growthDeadline = 0.0
    EndIf
EndFunction

Function ResumeGrowthTimer()
    CancelTimerGameTime(GROWTH_TIMER)
    If bUninstalled || !bEnable || hoursPerStep <= 0
        Return
    EndIf
    If step >= GetStepCount() && !bRadShed
        Return
    EndIf

    If growthDeadline <= 0.0
        StartGrowthTimer()
        Return
    EndIf

    Float remaining = (growthDeadline - Utility.GetCurrentGameTime()) * 24.0
    If remaining <= 0.0
        GrowthTick()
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

Function RebuildKnown()
    knownAll = BBS_SourceData.KnownAll()
EndFunction

Function EnsurePlayerEvents()
    {The item events live on a player alias in BBS_PlayerEvents. Start the
     quest if a save never ran it, and fill the alias if it came up empty
     (e.g. saves that loaded the mod with an older fill type).}
    If PlayerEventsQuest == None
        Return
    EndIf

    If !PlayerEventsQuest.IsRunning()
        PlayerEventsQuest.Start()
        Debug.Trace("BushyBusiness: started player events quest")
    EndIf

    ReferenceAlias a = PlayerEventsQuest.GetAlias(0) as ReferenceAlias
    If a == None
        Return
    EndIf

    Actor p = Game.GetPlayer()
    If p == None
        Return
    EndIf

    If a.GetReference() != p
        a.ForceRefTo(p)
        Debug.Trace("BushyBusiness: force-filled player alias")
    EndIf
EndFunction

String Function EventsState()
    If PlayerEventsQuest == None
        Return "no quest"
    EndIf

    String s = "quest "
    If PlayerEventsQuest.IsRunning()
        s += "running"
    Else
        s += "stopped"
    EndIf

    ReferenceAlias a = PlayerEventsQuest.GetAlias(0) as ReferenceAlias
    If a == None
        Return s + ", no alias"
    ElseIf a.GetReference() == None
        Return s + ", alias empty"
    ElseIf a.GetReference() == Game.GetPlayer()
        Return s + ", alias ok"
    EndIf
    Return s + ", alias on another ref"
EndFunction

Function Reconcile()
    If bUninstalled
        Return
    EndIf

    DetectExistingStyle()
    If detectedStep > 0
        step = MapStep(detectedStep, detectedLen, GetStepCount())
        ApplyCurrentStep(False)
        Debug.Notification("Bushy Business: updated, style refreshed.")
        StartGrowthTimer()
    EndIf
EndFunction

Function RefreshData()
    If bUninstalled
        Notify("Uninstalled - re-enable growth first.")
        Return
    EndIf

    RebuildKnown()
    DetectExistingStyle()
    If detectedStep > 0
        step = MapStep(detectedStep, detectedLen, GetStepCount())
    EndIf

    Int maxSteps = GetStepCount()
    If step > maxSteps
        step = maxSteps
    EndIf

    If step > 0
        ApplyCurrentStep(False)
    EndIf
    Debug.Notification("Bushy Business: data refreshed.")
    StartGrowthTimer()
EndFunction

Function ReadSettings()
    If MCM.IsInstalled()
        bEnable = MCM.GetModSettingBool(MOD_NAME, "bEnable:Growth")
        sourceIndex = MCM.GetModSettingInt(MOD_NAME, "iSource:Growth")
        hoursPerStep = MCM.GetModSettingInt(MOD_NAME, "iHoursPerStep:Growth")
        bNotify = MCM.GetModSettingBool(MOD_NAME, "bNotify:Debug")
        batteryCost = MCM.GetModSettingInt(MOD_NAME, "iBatteryCost:Trimmer")
        bShaveItem = MCM.GetModSettingBool(MOD_NAME, "bShaveItem:Trimmer")
        trimDelay = MCM.GetModSettingInt(MOD_NAME, "iTrimDelay:Trimmer")
        bRadShed = MCM.GetModSettingBool(MOD_NAME, "bRadShed:Radiation")
        radShedThreshold = MCM.GetModSettingInt(MOD_NAME, "iRadShedThreshold:Radiation")
    Else
        bEnable = True
        sourceIndex = 0
        hoursPerStep = 24
        bNotify = True
        batteryCost = 1
        bShaveItem = True
        trimDelay = 5
        bRadShed = False
        radShedThreshold = 10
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
    If trimDelay < 0
        trimDelay = 0
    ElseIf trimDelay > 10
        trimDelay = 10
    EndIf
    If radShedThreshold < 1
        radShedThreshold = 1
    ElseIf radShedThreshold > 95
        radShedThreshold = 95
    EndIf
EndFunction

Function GiveTrimmer()
    If bUninstalled
        Return
    EndIf
    Actor p = Game.GetPlayer()
    If p == None || OneTrimmerItem == None
        Return
    EndIf
    If p.GetItemCount(OneTrimmerItem) == 0
        bTrimmerDropped = False
        p.AddItem(OneTrimmerItem, 1, False)
    EndIf
EndFunction

Bool Function IsTrimmer(Form f)
    Return OneTrimmerItem != None && f == OneTrimmerItem
EndFunction

MiscObject Function GetTrimmerItem()
    Return OneTrimmerItem
EndFunction

Function NoteTrimmerRemoved(Form akBaseItem)
    If IsTrimmer(akBaseItem)
        bTrimmerDropped = True
        Debug.Trace("BushyBusiness: trimmer removed, pickup armed")
    EndIf
EndFunction

Function NoteTrimmerAdded(Form akBaseItem, ObjectReference akSourceContainer)
    If !IsTrimmer(akBaseItem)
        Return
    EndIf

    Bool wasDropped = bTrimmerDropped
    bTrimmerDropped = False

    If wasDropped
        If akSourceContainer == None
            Debug.Trace("BushyBusiness: trimmer added from world, was dropped")
        Else
            Debug.Trace("BushyBusiness: trimmer added from a container, ignoring")
        EndIf
    Else
        Debug.Trace("BushyBusiness: trimmer added, not a drop pickup")
    EndIf

    If bUninstalled || !wasDropped || akSourceContainer != None
        Return
    EndIf

    If pendingTarget >= 0
        Return
    EndIf

    Actor p = Game.GetPlayer()
    If p == None || p.GetActorBase().GetSex() != 1
        Return
    EndIf

    If OneTrimmerPrompt == None
        ShowTrimmerMenu()
        Return
    EndIf

    Int choice = OneTrimmerPrompt.Show()
    If choice == 0
        ShowTrimmerMenu()
    EndIf
EndFunction

Function ShowTrimmerMenu()
    Actor p = Game.GetPlayer()
    If p == None || p.GetActorBase().GetSex() != 1 || OneTrimmerMenu == None
        Return
    EndIf

    If pendingTarget >= 0
        Debug.Notification("No rush, I'm already trimming.")
        Return
    EndIf

    String head = "=== OneTrimmer by Red Star Ltd. ===\n\"Time to tend the garden!\"\n\n"

    If step <= 0
        Debug.MessageBox(head + "Nothing to trim - it's already as smooth as it gets!")
        Return
    EndIf

    Ammo cellForm = GetFusionCell()
    Form shaveItem = GetShaveItem()
    String status = head + "My current pubic hair status: " + DescribeStep(step) + " (" + Percent() + "%)"
    If batteryCost > 0 && cellForm != None
        status = status + "\nCharge: " + FusionCells(p.GetItemCount(cellForm))
    EndIf
    Debug.MessageBox(status)

    Int choice = OneTrimmerMenu.Show()
    If choice < 0 || choice > 4
        Return
    EndIf

    Int maxSteps = GetStepCount()
    Int bitMax = (maxSteps * 25 + 50) / 100
    If bitMax < 3
        bitMax = 3
    EndIf
    Int lotMax = (maxSteps * 45 + 50) / 100
    If lotMax < 6
        lotMax = 6
    EndIf
    If lotMax <= bitMax
        lotMax = bitMax + 1
    EndIf

    Int target = step
    If choice == 0
        target = step - 1
    ElseIf choice == 1
        target = step - Utility.RandomInt(2, bitMax)
    ElseIf choice == 2
        target = step - Utility.RandomInt(bitMax + 1, lotMax)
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
        Debug.MessageBox(head + "If I shave more, I will cut and hurt myself. To really shave it all off, I should perform a clean shave.")
        Return
    EndIf

    If choice == 3 && bShaveItem && shaveItem != None
        If p.GetItemCount(shaveItem) == 0
            Debug.MessageBox(head + "To perform a clean shave, I will need to find some " + shaveItem.GetName() + ". It should make everything glide easily. (Am I still thinking about shaving...? Or something else...?)")
            Return
        EndIf
    EndIf

    Int cost = (step - target) * batteryCost
    If cost > 0 && cellForm != None
        If p.GetItemCount(cellForm) < cost
            Debug.MessageBox(head + "The trimmer doesn't work. I need " + FusionCells(cost) + " for it.")
            Return
        EndIf
    EndIf

    Debug.Notification(TrimStartLine())

    If cost > 0 && cellForm != None
        p.RemoveItem(cellForm, cost, False)
    EndIf

    If choice == 3 && bShaveItem && shaveItem != None
        p.RemoveItem(shaveItem, 1, False)
    EndIf

    CancelTimer(END_TIMER)
    pendingEndLine = False

    pendingTarget = target
    pendingChoice = choice
    If trimDelay > 0
        StartTimer(trimDelay as Float, TRIM_TIMER)
    Else
        FinishPendingTrim()
    EndIf
EndFunction

Function FinishPendingTrim()
    CancelTimer(TRIM_TIMER)
    If pendingTarget < 0 || bUninstalled
        pendingTarget = -1
        pendingChoice = -1
        If bUninstalled
            pendingEndLine = False
            CancelTimer(END_TIMER)
        EndIf
        Return
    EndIf
    Int choice = pendingChoice
    pendingChoice = -1
    step = pendingTarget
    pendingTarget = -1
    ApplyCurrentStep(False)
    StartGrowthTimer()

    Sound snd = TrimmerSoundForChoice(choice)
    Float clipLength = TrimmerSoundLength(choice)
    Actor p = Game.GetPlayer()
    If snd != None && clipLength > 0.0
        If p != None
            snd.Play(p)
        EndIf
        pendingEndLine = True
        StartTimer(clipLength, END_TIMER)
    Else
        Debug.Notification(TrimEndLine())
    EndIf
EndFunction

Function FinishTrimEndLine()
    CancelTimer(END_TIMER)
    If !pendingEndLine
        Return
    EndIf
    pendingEndLine = False
    Debug.Notification(TrimEndLine())
EndFunction

String Function TrimStartLine()
    String[] lines = new String[5]
    lines[0] = "Hopefully I don't cut myself..."
    lines[1] = "Steady hands, steady hands..."
    lines[2] = "Just a little off the top... and the sides... maybe everything?"
    lines[3] = "Heh, time to go, sweet little garden of mine..."
    lines[4] = "This is either going to look great or be a disaster..."
    Return lines[Utility.RandomInt(0, lines.Length - 1)]
EndFunction

String Function TrimEndLine()
    String[] lines = new String[5]
    lines[0] = "Yay, it feels fresh!"
    lines[1] = "Sweet! I feel like my lower half can breathe again!"
    lines[2] = "Yeah, it's smooth. Very smooth!"
    lines[3] = "Whew! The garden is under control! For now..."
    lines[4] = "Huh, not bad. Not bad at all!"
    Return lines[Utility.RandomInt(0, lines.Length - 1)]
EndFunction

Sound Function TrimmerSoundForChoice(Int aiChoice)
    If aiChoice == 0
        Return SndTrimmerTidy
    ElseIf aiChoice == 1
        Return SndTrimmerBit
    ElseIf aiChoice == 2
        Return SndTrimmerLot
    ElseIf aiChoice == 3
        Return SndTrimmerClean
    EndIf
    Return None
EndFunction

Float Function TrimmerSoundLength(Int aiChoice)
    If aiChoice == 0
        Return 0.75
    ElseIf aiChoice == 1
        Return 0.95
    ElseIf aiChoice == 2
        Return 1.50
    ElseIf aiChoice == 3
        Return 2.22
    EndIf
    Return 0.0
EndFunction

String Function ShedFlavorMessage()
    String[] lines = new String[7]
    lines[0] = "Ugh... my hair is falling out in clumps..."
    lines[1] = "What the...? My pubes are coming off..."
    lines[2] = "Radiation is making me sick... And it's shedding my garden..."
    lines[3] = "Please, make it stop!"
    lines[4] = "Oh no, my bush is thinning out... this can't be good."
    lines[5] = "Why does it keep falling off?!"
    lines[6] = "This is what I get for glowing in the dark..."
    String line = lines[Utility.RandomInt(0, lines.Length - 1)]
    Return line + " (" + Percent() + "%)"
EndFunction

String Function RadBaldLine()
    String[] lines = new String[6]
    lines[0] = "Why doesn't it want to grow back...?"
    lines[1] = "It's been a while since I felt my pubes down there..."
    lines[2] = "Still nothing... maybe it's the radiation?"
    lines[3] = "Is it ever going to grow back?"
    lines[4] = "It's smooth, sure, but... I miss my bush..."
    lines[5] = "Maybe I should flush the rads out of my system..."
    Return lines[Utility.RandomInt(0, lines.Length - 1)]
EndFunction

String Function DescribeStep(Int s)
    If s <= 0
        Return "smooth and bare"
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
    Return "properly bushy"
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

    If !IsSourceInstalled()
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
    If bUninstalled || pendingTarget >= 0
        Return
    EndIf

    If step < GetStepCount()
        step += 1
        ApplyCurrentStep()
        StartGrowthTimer()
    EndIf
EndFunction

Function DebugPrev()
    If bUninstalled || pendingTarget >= 0
        Return
    EndIf

    If step > 0
        step -= 1
        ApplyCurrentStep()
        StartGrowthTimer()
    EndIf
EndFunction

Function ShowStatus()
    EnsurePlayerEvents()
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
            sTimer = (hours as Int) + "h"
        EndIf
    EndIf

    String nextLabel = "Next growth in: "
    If step >= maxSteps && bRadShed
        nextLabel = "Next radiation check: "
    EndIf

    String msg = "Bushy Business v" + MOD_VERSION_TEXT + "\n\n"
    msg += "Pack: " + BBS_SourceData.Name(sourceIndex) + "\n"
    msg += "Style: " + step + "/" + maxSteps + " (" + Percent() + "%)\n"
    msg += "Template: " + template + "\n"
    msg += nextLabel + sTimer + "\n\n"
    msg += "Player events: " + EventsState()
    If bRadShed
        msg += "\nRadiation: " + (RadsPercent() as Int) + "% (sheds at " + radShedThreshold + "%+)"
    EndIf
    Debug.MessageBox(msg)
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

    If OneTrimmerItem != None
        Int count = p.GetItemCount(OneTrimmerItem)
        If count > 0
            p.RemoveItem(OneTrimmerItem, count, True)
        EndIf
    EndIf
    bTrimmerDropped = False

    CancelTimerGameTime(GROWTH_TIMER)
    CancelTimer(TRIM_TIMER)
    CancelTimer(END_TIMER)
    pendingTarget = -1
    pendingChoice = -1
    pendingEndLine = False
    growthDeadline = 0.0
    bUninstalled = True

    Debug.MessageBox("=== Rubber Duck's Bushy Business v" + MOD_VERSION_TEXT + " ===\nUninstallation finished. Save your game, then remove RD_BushyBusiness.esp from your load order.")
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
        b1[1] = "I feel the tiny hairs growing..."
        b1[2] = "Just a bit of stubble. Barely worth noticing."
        Return b1
    ElseIf band == 2
        String[] b2 = new String[3]
        b2[0] = "Hey, there's actually something down there now!"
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
        b4[0] = "Uhh... This is getting... substantial."
        b4[1] = "Natural look achieved! Or maybe a bit too natural..?"
        b4[2] = "The garden is filling in quite nicely."
        Return b4
    ElseIf band == 5
        String[] b5 = new String[3]
        b5[0] = "I should probably shave this jungle that I have down there..."
        b5[1] = "This is approaching rainforest territory."
        b5[2] = "That trimmer is starting to look tempting...."
        Return b5
    EndIf

    String[] b6 = new String[3]
    b6[0] = "Yeah, I should definitely shave now... Or do I?"
    b6[1] = "Full jungle. I can't even see the ground anymore."
    b6[2] = "Peak bush achieved! Now, do I leave it... Or shave it?"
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
