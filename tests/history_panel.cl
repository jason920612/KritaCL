// Use a dictionary for every preference read and write. These tests do
// not touch the developer's settings or display a modal window.
unverified proc historyPreferenceTest(defaults) uses [msg1,msg2,ns,classOf,readHistorySettings,applyHistorySettings,historySteps,historyMiB,historyConfigure] {
    [ns] var key = ns("KritaCL.Undo.v1");
    [readHistorySettings,defaults] if (readHistorySettings(defaults)) { [] return 4101; }
    [applyHistorySettings,defaults,historyConfigure,readHistorySettings,historySteps,historyMiB] if (
        !applyHistorySettings(defaults,50,1024) || !historyConfigure(12,480) ||
        !readHistorySettings(defaults) || historySteps()!=50 || historyMiB()!=1024) { [] return 4102; }
    [msg1,defaults,key] var value = msg1(defaults,"objectForKey:",key);
    [applyHistorySettings,defaults,msg1,key,value,historySteps,historyMiB] if (
        applyHistorySettings(defaults,0,1) || applyHistorySettings(defaults,101,1) ||
        applyHistorySettings(defaults,1,0) || applyHistorySettings(defaults,1,4097) ||
        applyHistorySettings(0,1,1) || msg1(defaults,"objectForKey:",key)!=value ||
        historySteps()!=50 || historyMiB()!=1024) { [] return 4103; }
    [defaults,msg2,ns,key] msg2(defaults,"setObject:forKey:",ns("410624"),key);
    [readHistorySettings,defaults] if (readHistorySettings(defaults)) { [] return 4104; }
    [defaults,msg2,msg1,classOf,key] msg2(defaults,"setObject:forKey:",msg1(classOf("NSNumber"),"numberWithInteger:",8192+4097),key);
    [readHistorySettings,defaults,historySteps,historyMiB] if (readHistorySettings(defaults) ||
        historySteps()!=50 || historyMiB()!=1024) { [] return 4105; }
    [applyHistorySettings,defaults,historyConfigure,readHistorySettings,historySteps,historyMiB] if (
        !applyHistorySettings(defaults,100,4096) || !historyConfigure(1,1) || !readHistorySettings(defaults) ||
        historySteps()!=100 || historyMiB()!=4096) { [] return 4106; }
    [applyHistorySettings,defaults] return applyHistorySettings(defaults,50,480) ? 0 : 4107;
}

// Drive the installed Edit command to the mailbox. Pull its tag before
// eventAction would dispatch it, then inspect the same dialog offscreen.
unverified proc historyDialogTest() uses [installMenu,msg,msg1,host,ns,tr,oraIs,takeAction,historyDialog,transformNumber,historyPreview,memoryReport,historyTrimDialog] {
    [installMenu] if (!installMenu()) { [] return 4110; }
    [msg,msg1,host,ns,tr] var edit = msg(msg1(msg(host[0],"mainMenu"),"itemWithTitle:",ns(tr("編輯","Edit"))),"submenu");
    [msg1,edit] var index = msg1(edit,"indexOfItemWithTag:",472);
    [edit,index,oraIs,msg,msg1,tr] if (!edit || index<0 ||
        !oraIs(msg(msg1(edit,"itemAtIndex:",index),"title"),tr("復原紀錄…","Undo History…")) ||
        !oraIs(msg(msg1(edit,"itemWithTag:",12),"keyEquivalent"),"z") ||
        msg(msg1(edit,"itemWithTag:",12),"keyEquivalentModifierMask")!=1048576 ||
        !oraIs(msg(msg1(edit,"itemWithTag:",13),"keyEquivalent"),"z") ||
        msg(msg1(edit,"itemWithTag:",13),"keyEquivalentModifierMask")!=1179648) { [] return 4111; }
    [msg1,edit,index] msg1(edit,"performActionForItemAtIndex:",index);
    [takeAction] if (takeAction()!=472) { [] return 4112; }
    [historyDialog] var alert = historyDialog();
    [msg,alert] var view = msg(alert,"accessoryView");
    [msg1,view] var countField = msg1(view,"viewWithTag:",1);
    [msg1,view] var budgetField = msg1(view,"viewWithTag:",2);
    [view,oraIs,msg,alert,tr,countField,budgetField,transformNumber] if (!view ||
        !oraIs(msg(alert,"messageText"),tr("繪圖復原紀錄","Paint Undo History")) ||
        transformNumber(countField,1,100)!=50 || transformNumber(budgetField,1,4096)!=480 ||
        !oraIs(msg(countField,"accessibilityLabel"),tr("步數上限（1–100）","Step limit (1–100)")) ||
        !oraIs(msg(budgetField,"accessibilityLabel"),tr("記憶體（MiB，1–4096）","Memory in MiB (1–4096)"))) { [] return 4113; }
    [ns,tr] var counts = ns(tr("可復原 2  ·  可重做 1  ·  上限 50","Undo 2  ·  Redo 1  ·  Limit 50"));
    [msg,alert] var intro = msg(alert,"informativeText");
    [ns,memoryReport] var report = ns(memoryReport());
    [msg1,intro,counts,ns,tr,report] if (!msg1(intro,"containsString:",counts) ||
        !msg1(intro,"containsString:",ns(tr("另保留 12 步與 24 步","12 and 24 steps"))) ||
        !msg1(report,"containsString:",counts) || !msg1(report,"containsString:",ns(" / 480 MiB"))) { [] return 4114; }
    [msg1,countField,ns] msg1(countField,"setStringValue:",ns("9px"));
    [msg1,budgetField,ns] msg1(budgetField,"setStringValue:",ns("4097"));
    [historyPreview,transformNumber,countField,budgetField] if (
        historyPreview(transformNumber(countField,1,100),480)!= -1 ||
        historyPreview(50,transformNumber(budgetField,1,4096))!= -1) { [] return 4115; }
    [historyTrimDialog] var warning = historyTrimDialog(1001);
    [msg,warning] var trim = msg(warning,"informativeText");
    [msg1,trim,ns,tr] if (!msg1(trim,"containsString:",ns(tr("套用後   可復原 1  ·  可重做 1",
        "After applying   Undo 1  ·  Redo 1")))) { [] return 4116; }
    [msg,msg1,alert] var cancel = msg1(msg(alert,"buttons"),"objectAtIndex:",1);
    [msg,msg1,warning] var keep = msg1(msg(warning,"buttons"),"objectAtIndex:",0);
    [msg,msg1,warning] var remove = msg1(msg(warning,"buttons"),"objectAtIndex:",1);
    [msg,ns] var esc = msg(ns("%1B"),"stringByRemovingPercentEncoding");
    [msg,msg1,cancel,keep,remove,esc] return msg1(msg(cancel,"keyEquivalent"),"isEqualToString:",esc) &&
        msg1(msg(keep,"keyEquivalent"),"isEqualToString:",esc) && msg(remove,"hasDestructiveAction") &&
        !msg(msg(remove,"keyEquivalent"),"length") ? 0 : 4117;
}

unverified proc testHistoryPanel() uses [historySteps,historyMiB,uiLanguage,msg,classOf,createCanvas,historyPreferenceTest,
    layerSetOpacity,paintUndo,paintSaved,historyDialogTest,historyPreview,historyCursor,applyHistorySettings,revision,paintDirty,historyConfigure,installMenu] {
    [historySteps] var oldSteps = historySteps();
    [historyMiB] var oldBudget = historyMiB();
    [uiLanguage] var lang = uiLanguage[0];
    [msg,classOf] var defaults = msg(classOf("NSMutableDictionary"),"dictionary");
    [createCanvas] if (createCanvas(71,65,1)!=1) { [] return 4120; }
    [historyPreferenceTest,defaults] var error = historyPreferenceTest(defaults);
    [error] if (error) { [error] return error; }
    [layerSetOpacity,paintUndo,paintSaved] if (!layerSetOpacity(60) || !layerSetOpacity(75) ||
        !layerSetOpacity(80) || !paintUndo() || !paintSaved()) { [] return 4121; }
    [revision] var id = revision[0];
    [uiLanguage] uiLanguage[0] = 0;
    [historyDialogTest] error = historyDialogTest();
    [uiLanguage] uiLanguage[0] = 1;
    [error] if (!error) { [historyDialogTest] error = historyDialogTest(); }
    [uiLanguage,lang] uiLanguage[0] = lang;
    [installMenu] installMenu();
    [error] if (error) { [error] return error; }
    [historyPreview,historyCursor,applyHistorySettings,defaults,revision,id,paintDirty] if (
        historyPreview(2,480)!=1001 || historyCursor[1]!=2 || historyCursor[2]!=1 ||
        !applyHistorySettings(defaults,2,480) || historyCursor[1]!=1 || historyCursor[2]!=1 ||
        revision[0]!=id || paintDirty()) { [] return 4122; }
    [createCanvas,historyConfigure,oldSteps,oldBudget] return createCanvas(1,1,1)==1 &&
        historyConfigure(oldSteps,oldBudget) ? 0 : 4123;
}
