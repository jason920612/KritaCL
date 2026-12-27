// Preferences belong to this in-memory dictionary only. The real store
// is exercised, including an attempted migration into a non-directory.
unverified proc swapPreferenceTest() uses [msg,msg1,msg2,msg3,ns,classOf,readSwapSettings,applySwapSettings,swapRamMiB,swapDiskMiB,swapFolder,swapFolderPath,swapConfigure,swapTakeError,oraIs] {
    [msg,classOf] var prefs = msg(classOf("NSMutableDictionary"),"dictionary");
    [ns] var key = ns("KritaCL.Scratch.v1");
    [readSwapSettings,prefs,applySwapSettings,ns,swapConfigure,swapRamMiB,swapDiskMiB,oraIs,swapFolderPath] if (
        readSwapSettings(prefs) || !applySwapSettings(prefs,4096,10000,ns("/tmp")) ||
        !swapConfigure(256,0,0) || !readSwapSettings(prefs) ||
        swapRamMiB()!=4096 || swapDiskMiB()!=10000 || !oraIs(swapFolderPath(),"/tmp")) { [] return 0; }
    [msg1,prefs,key] var pref = msg1(prefs,"objectForKey:",key);
    [msg3,ns] var longPath = msg3(ns("/"),"stringByPaddingToLength:withString:startingAtIndex:",400,ns("圖"),0);
    [applySwapSettings,prefs,longPath,swapTakeError] if (applySwapSettings(prefs,1,1,longPath) || swapTakeError()) { [] return 0; }
    [applySwapSettings,prefs,ns] if (applySwapSettings(prefs,0,100,ns("")) ||
        applySwapSettings(prefs,4097,0,ns("")) || applySwapSettings(prefs,256,-1,ns("")) ||
        applySwapSettings(prefs,1,16385,ns("")) || applySwapSettings(prefs,1,1,ns("relative")) ||
        applySwapSettings(prefs,1,1,0) || applySwapSettings(0,1,1,ns(""))) { [] return 0; }
    [applySwapSettings,prefs,ns,swapTakeError,msg1,key,pref,swapRamMiB,swapDiskMiB,oraIs,swapFolderPath] if (
        applySwapSettings(prefs,4096,16384,ns("/dev/null")) || swapTakeError()!=2 ||
        msg1(prefs,"objectForKey:",key)!=pref || swapRamMiB()!=4096 ||
        swapDiskMiB()!=10000 || !oraIs(swapFolderPath(),"/tmp")) { [] return 0; }
    [msg2,prefs,ns,key] msg2(prefs,"setObject:forKey:",ns("invalid"),key);
    [readSwapSettings,prefs] if (readSwapSettings(prefs)) { [] return 0; }
    [msg2,prefs,pref,key] msg2(prefs,"setObject:forKey:",pref,key);
    [msg2,pref,ns] msg2(pref,"setObject:forKey:",ns("0"),ns("Disk"));
    [readSwapSettings,prefs,swapDiskMiB] if (readSwapSettings(prefs) || swapDiskMiB()!=10000) { [] return 0; }
    [msg1,pref,ns] msg1(pref,"removeObjectForKey:",ns("Folder"));
    [msg2,pref,msg1,classOf,ns] msg2(pref,"setObject:forKey:",msg1(classOf("NSNumber"),"numberWithInteger:",0),ns("Disk"));
    [readSwapSettings,prefs,swapDiskMiB] if (readSwapSettings(prefs) || swapDiskMiB()!=10000) { [] return 0; }
    [applySwapSettings,prefs,ns,swapRamMiB,swapDiskMiB,swapFolder] return
        applySwapSettings(prefs,1,0,ns("")) && swapRamMiB()==1 && !swapDiskMiB() && !swapFolder();
}

// Exercise the real menu callback, then inspect the controls offscreen.
unverified proc swapDialogTest() uses [installMenu,msg,msg1,host,ns,tr,oraIs,takeAction,swapDialog,swapLimit,swapShowPath,memoryReport,swapFailureText] {
    [installMenu] if (!installMenu()) { [] return 0; }
    [msg,msg1,host,ns,tr] var group = msg(msg1(msg(host[0],"mainMenu"),"itemWithTitle:",ns(tr("影像","Image"))),"submenu");
    [msg1,group] var index = msg1(group,"indexOfItemWithTag:",473);
    [group,index,msg1,oraIs,msg,tr] if (!group || index!=msg1(group,"indexOfItemWithTag:",309)+1 ||
        !oraIs(msg(msg1(group,"itemAtIndex:",index),"title"),tr("記憶體與暫存…","Memory & Scratch Disk…"))) { [] return 0; }
    [msg1,group,index] msg1(group,"performActionForItemAtIndex:",index);
    [takeAction] if (takeAction()!=473) { [] return 0; }
    [swapDialog] var alert = swapDialog();
    [msg,alert] var view = msg(alert,"accessoryView");
    [msg1,view] var memory = msg1(view,"viewWithTag:",1);
    [msg1,view] var limit = msg1(view,"viewWithTag:",2);
    [msg1,view] var path = msg1(view,"viewWithTag:",3);
    [view,oraIs,msg,alert,tr,swapLimit,memory,limit,path] if (!view ||
        !oraIs(msg(alert,"messageText"),tr("記憶體與暫存","Memory & Scratch Disk")) ||
        swapLimit(memory,1,4096)!=1 || swapLimit(limit,0,16384)!=0 ||
        !oraIs(msg(path,"stringValue"),tr("系統暫存區","System Temp")) ||
        !oraIs(msg(memory,"accessibilityLabel"),tr("圖塊記憶體 MiB（1–4096）","Tile RAM in MiB (1–4096)")) ||
        !oraIs(msg(limit,"accessibilityLabel"),tr("磁碟上限 MiB（0–16384）","Disk limit in MiB (0–16384)"))) { [] return 0; }
    [ns,memoryReport] var info = ns(memoryReport());
    [msg,alert] var intro = msg(alert,"informativeText");
    [ns,tr] var off = ns(tr("磁碟暫存   已停用","Scratch disk   Off"));
    [msg1,intro,off,info,ns,tr] if (!msg1(intro,"containsString:",off) || !msg1(info,"containsString:",off) ||
        !msg1(info,"containsString:",ns(tr("已讀回","Read "))) ||
        !msg1(info,"containsString:",ns(tr("目標 1 MiB","Target 1 MiB")))) { [] return 0; }
    [msg,alert] var buttons = msg(alert,"buttons");
    [msg,msg1,buttons,ns,oraIs,tr] if (msg(buttons,"count")!=4 ||
        !msg1(msg(msg1(buttons,"objectAtIndex:",1),"keyEquivalent"),"isEqualToString:",msg(ns("%1B"),"stringByRemovingPercentEncoding")) ||
        !oraIs(msg(msg1(buttons,"objectAtIndex:",2),"title"),tr("選擇資料夾…","Choose Folder…"))) { [] return 0; }
    [swapShowPath,view,ns] swapShowPath(view,ns("/tmp/暫存 測試"));
    [oraIs,msg,path] if (!oraIs(msg(path,"toolTip"),"/tmp/暫存 測試") ||
        !oraIs(msg(path,"stringValue"),"/tmp/暫存 測試")) { [] return 0; }
    [msg1,memory,ns] msg1(memory,"setStringValue:",ns("4097"));
    [msg1,limit,ns] msg1(limit,"setStringValue:",ns("junk"));
    [swapLimit,memory,limit] if (swapLimit(memory,1,4096)!= -1 || swapLimit(limit,0,16384)!= -1) { [] return 0; }
    [msg1,limit,ns] msg1(limit,"setStringValue:",ns("10000"));
    [swapLimit,limit] if (swapLimit(limit,0,16384)!=10000) { [] return 0; }
    [msg1,limit,ns] msg1(limit,"setStringValue:",ns("16384"));
    [swapLimit,limit] if (swapLimit(limit,0,16384)!=16384) { [] return 0; }
    [msg1,limit,ns] msg1(limit,"setStringValue:",ns("16385"));
    [swapLimit,limit,msg1,ns,swapFailureText,tr] return swapLimit(limit,0,16384)== -1 &&
        msg1(ns(swapFailureText(3)),"containsString:",ns(tr("已保留原設定","settings are unchanged")));
}

unverified proc testSwapPanel() uses [swapRamMiB,swapDiskMiB,swapFolderPath,uiLanguage,swapPreferenceTest,swapDialogTest,installMenu,swapApplyValues] {
    [swapRamMiB] var ram = swapRamMiB();
    [swapDiskMiB] var limit = swapDiskMiB();
    [swapFolderPath] var folder = swapFolderPath();
    [uiLanguage] var language = uiLanguage[0];
    [swapPreferenceTest] var ok = swapPreferenceTest();
    [uiLanguage] uiLanguage[0] = 0;
    [ok,swapDialogTest] ok = ok && swapDialogTest();
    [uiLanguage] uiLanguage[0] = 1;
    [ok,swapDialogTest] ok = ok && swapDialogTest();
    [uiLanguage,language] uiLanguage[0] = language;
    [installMenu] installMenu();
    [swapApplyValues,ram,limit,folder,ok] return swapApplyValues(ram,limit,folder) && ok;
}
