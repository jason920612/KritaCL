// RAM, disk and directory travel together. A failed migration never
// publishes a partial preference and Cancel never calls swapConfigure.
unverified proc swapSetting(value,low,high) uses [msg,msg1,classOf] {
    [msg1,value,classOf] if (!msg1(value,"isKindOfClass:",classOf("NSNumber"))) { [] return -1; }
    [msg,value] var n = msg(value,"integerValue");
    [n,low,high,msg1,value,classOf] return n>=low && n<=high &&
        msg1(value,"isEqualToNumber:",msg1(classOf("NSNumber"),"numberWithInteger:",n)) ? n : -1;
}

unverified proc swapApplyValues(ram,scratch,path) uses [msg,msg1,msg2,classOf,memAlloc,memFree,swapConfigure] {
    [ram,scratch,msg1,path,classOf] if (ram<1 || ram>4096 || scratch<0 || scratch>16384 ||
        !msg1(path,"isKindOfClass:",classOf("NSString"))) { [] return 0; }
    [msg,path] var n = msg(path,"length");
    [n] if (!n) { [swapConfigure,ram,scratch] return swapConfigure(ram,scratch,0); }
    [n,msg1,path] if (n>=1024 || msg1(path,"characterAtIndex:",0)!=47) { [] return 0; }
    [] var i = 0;
    [i,n] while (i<n) {
        [msg1,path,i] if (!msg1(path,"characterAtIndex:",i)) { [] return 0; }
        [i] i = i+1;
    }
    // Bound the native representation even for a corrupted preference.
    // A path can grow when macOS decomposes its Unicode characters.
    [memAlloc] var folder = memAlloc(1024);
    [folder] if (!folder) { [] return 0; }
    [msg2,path,folder,swapConfigure,ram,scratch] var ok = msg2(path,"getFileSystemRepresentation:maxLength:",folder,1024) &&
        swapConfigure(ram,scratch,folder);
    [memFree,folder] memFree(folder);
    [ok] return ok;
}

unverified proc readSwapSettings(defaults) uses [msg1,ns,classOf,swapSetting,swapApplyValues] {
    [msg1,defaults,ns] var pref = msg1(defaults,"objectForKey:",ns("KritaCL.Scratch.v1"));
    [msg1,pref,classOf] if (!msg1(pref,"isKindOfClass:",classOf("NSDictionary"))) { [] return 0; }
    [swapSetting,msg1,pref,ns] var ram = swapSetting(msg1(pref,"objectForKey:",ns("RAM")),1,4096);
    [swapSetting,msg1,pref,ns] var scratch = swapSetting(msg1(pref,"objectForKey:",ns("Disk")),0,16384);
    [swapApplyValues,ram,scratch,msg1,pref,ns] return swapApplyValues(ram,scratch,msg1(pref,"objectForKey:",ns("Folder")));
}

unverified proc applySwapSettings(defaults,ram,scratch,path) uses [msg,msg1,msg2,classOf,ns,swapApplyValues] {
    [defaults,path] if (!defaults || !path) { [] return 0; }
    [msg,classOf] var pref = msg(classOf("NSMutableDictionary"),"dictionary");
    [msg1,classOf,ram] var memory = msg1(classOf("NSNumber"),"numberWithInteger:",ram);
    [msg1,classOf,scratch] var limit = msg1(classOf("NSNumber"),"numberWithInteger:",scratch);
    [pref,memory,limit] if (!pref || !memory || !limit) { [] return 0; }
    [msg2,pref,memory,ns] msg2(pref,"setObject:forKey:",memory,ns("RAM"));
    [msg2,pref,limit,ns] msg2(pref,"setObject:forKey:",limit,ns("Disk"));
    [msg2,pref,path,ns] msg2(pref,"setObject:forKey:",path,ns("Folder"));
    [swapApplyValues,ram,scratch,path] if (!swapApplyValues(ram,scratch,path)) { [] return 0; }
    [msg2,defaults,pref,ns] msg2(defaults,"setObject:forKey:",pref,ns("KritaCL.Scratch.v1"));
    [] return 1;
}

// The transform panel's 10000 error sentinel is a valid disk budget.
// Check every digit so invalid text can never turn swapping on or off.
unverified proc swapLimit(field,low,high) uses [msg,msg1] {
    [msg,field] var s = msg(field,"stringValue");
    [msg,s] var n = msg(s,"length");
    [n] if (!n || n>5) { [] return -1; }
    [] var value = 0;
    [] var i = 0;
    [i,n] while (i<n) {
        [msg1,s,i] var c = msg1(s,"characterAtIndex:",i);
        [c] if (c<48 || c>57) { [] return -1; }
        [value,c] value = value*10+c-48;
        [i] i = i+1;
    }
    [value,low,high] return value<low || value>high ? -1 : value;
}

unverified proc putSwapAmount(tiles) uses [num,put] {
    [tiles] if (tiles<64) {
        [num,tiles] num(tiles*16);
        [put] put(" KiB");
    } else {
        [tiles] var cents = (tiles*100+32)/64;
        [num,cents] num(cents/100);
        [cents] if (cents%100) {
            [put] put(".");
            [cents] if (cents%100<10) { [put] put("0"); }
            [num,cents] num(cents%100);
        }
        [put] put(" MiB");
    }
    [] return 1;
}

unverified proc putSwapStatus() uses [put,tr,num,swapRamTiles,swapRamMiB,swapDiskTiles,swapDiskMiB,swapWritten,swapRead,putSwapAmount] {
    [put,tr] put(tr("記憶體圖塊   ","Tiles in RAM   "));
    [putSwapAmount,swapRamTiles] putSwapAmount(swapRamTiles());
    [put,tr] put(tr("  ·  目標 ","  ·  Target "));
    [num,swapRamMiB] num(swapRamMiB());
    [put,tr] put(tr(" MiB\n磁碟暫存   "," MiB\nScratch disk   "));
    [swapDiskMiB] var limit = swapDiskMiB();
    [limit] if (limit) {
        [putSwapAmount,swapDiskTiles] putSwapAmount(swapDiskTiles());
        [put] put(" / ");
        [num,limit] num(limit);
        [put] put(" MiB");
    } else { [put,tr] put(tr("已停用","Off")); }
    [put,tr] put(tr("\n已寫入 ","\nWritten "));
    [putSwapAmount,swapWritten] putSwapAmount(swapWritten());
    [put,tr] put(tr("  ·  已讀回 ","  ·  Read "));
    [putSwapAmount,swapRead] putSwapAmount(swapRead());
    [put] put("\n");
    [] return 1;
}

unverified proc swapIntro() uses [capture,putSwapStatus,put,tr,finish] {
    [capture] capture();
    [putSwapStatus] putSwapStatus();
    [put,tr] put(tr("\n超過目標時可將較少使用的圖塊與復原資料移至磁碟。作用中的圖層與暫存區可能讓記憶體用量高於目標。磁碟上限設為 0 即停用交換。",
        "\nAbove the RAM target, older tiles and undo data can move to disk. Active layers and temporary buffers may exceed the target. A disk limit of 0 turns swapping off."));
    [finish] return finish();
}

unverified proc swapFolderPath() uses [swapFolder,msg1,classOf,ns] {
    [swapFolder] var raw = swapFolder();
    [raw,msg1,classOf,ns] return raw ? msg1(classOf("NSString"),"stringWithUTF8String:",raw) : ns("");
}

unverified proc swapShowPath(view,path) uses [msg,msg1,ns,tr] {
    [msg1,view] var caption = msg1(view,"viewWithTag:",3);
    [msg,path,ns,tr] var text = msg(path,"length") ? path : ns(tr("系統暫存區","System Temp"));
    [msg1,caption,text] msg1(caption,"setStringValue:",text);
    [msg1,caption,text] msg1(caption,"setToolTip:",text);
    [] return 1;
}

unverified proc swapChooseFolder(path) uses [msg,msg1,classOf,ns,tr] {
    [msg,classOf] var panel = msg(classOf("NSOpenPanel"),"openPanel");
    [msg1,panel] msg1(panel,"setCanChooseDirectories:",1);
    [msg1,panel] msg1(panel,"setCanChooseFiles:",0);
    [msg1,panel] msg1(panel,"setAllowsMultipleSelection:",0);
    [msg1,panel] msg1(panel,"setCanCreateDirectories:",1);
    [msg1,panel,ns,tr] msg1(panel,"setPrompt:",ns(tr("選取","Choose")));
    [msg1,panel,ns,tr] msg1(panel,"setMessage:",ns(tr("選擇用來暫存繪圖與復原圖塊的資料夾。","Choose a folder for temporary paint and undo tiles.")));
    [msg,path] if (msg(path,"length")) {
        [msg1,panel,classOf,path] msg1(panel,"setDirectoryURL:",msg1(classOf("NSURL"),"fileURLWithPath:",path));
    }
    [msg,panel] if (msg(panel,"runModal")!=1) { [path] return path; }
    [msg,panel] var url = msg(panel,"URL");
    [msg,url,path] return msg(url,"isFileURL") ? msg(url,"path") : path;
}

unverified proc swapDialog() uses [msg,msg1,msgV,classOf,ns,tr,swapIntro,vec,transformField,uiValue,swapRamMiB,swapDiskMiB,swapShowPath,swapFolderPath] {
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("記憶體與暫存","Memory & Scratch Disk")));
    [msg1,alert,ns,swapIntro] msg1(alert,"setInformativeText:",ns(swapIntro()));
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,110)),"autorelease");
    [tr] var ramTitle = tr("圖塊記憶體 MiB（1–4096）","Tile RAM in MiB (1–4096)");
    [tr] var diskTitle = tr("磁碟上限 MiB（0–16384）","Disk limit in MiB (0–16384)");
    [transformField,view,ramTitle,uiValue,swapRamMiB] var memory = transformField(view,78,ramTitle,uiValue(swapRamMiB(),""));
    [transformField,view,diskTitle,uiValue,swapDiskMiB] var scratch = transformField(view,45,diskTitle,uiValue(swapDiskMiB(),""));
    [msg1,classOf,ns,tr] var title = msg1(classOf("NSTextField"),"labelWithString:",ns(tr("暫存位置","Folder")));
    [msg1,classOf,ns] var path = msg1(classOf("NSTextField"),"labelWithString:",ns(""));
    [alert,view,memory,scratch,title,path] if (!alert || !view || !memory || !scratch || !title || !path) { [] return 0; }
    [msg1,memory] msg1(memory,"setTag:",1);
    [msg1,scratch] msg1(scratch,"setTag:",2);
    [msg1,path] msg1(path,"setTag:",3);
    [msg1,memory,ns,ramTitle] msg1(memory,"setAccessibilityLabel:",ns(ramTitle));
    [msg1,scratch,ns,diskTitle] msg1(scratch,"setAccessibilityLabel:",ns(diskTitle));
    [msg1,path,msg,title] msg1(path,"setAccessibilityLabel:",msg(title,"stringValue"));
    [msgV,title,vec] msgV(title,"setFrame:",0,0,0,0,vec(0,8,76,24));
    [msgV,path,vec] msgV(path,"setFrame:",0,0,0,0,vec(76,8,238,24));
    [msg1,path] msg1(path,"setLineBreakMode:",5);
    [msg1,view,title] msg1(view,"addSubview:",title);
    [msg1,view,path] msg1(view,"addSubview:",path);
    [swapShowPath,view,swapFolderPath] swapShowPath(view,swapFolderPath());
    [msg1,memory,scratch] msg1(memory,"setNextKeyView:",scratch);
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [msg1,alert,ns,tr] var cancel = msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,cancel,msg,ns] msg1(cancel,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("選擇資料夾…","Choose Folder…")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("系統暫存區","System Temp")));
    [msg1,msg,alert,memory] msg1(msg(alert,"window"),"setInitialFirstResponder:",memory);
    [alert] return alert;
}

unverified proc swapFailureText(code) uses [tr] {
    [code] if (code==1) { [tr] return tr("可用記憶體不足，已保留原設定。請釋出記憶體後重試。",
        "There is not enough memory. Your settings are unchanged. Free some memory and try again."); }
    [code] if (code==2) { [tr] return tr("無法建立暫存檔，已保留原設定。請選擇可寫入的資料夾。",
        "Cannot create the scratch file. Your settings are unchanged. Choose a writable folder."); }
    [code] if (code==3) { [tr] return tr("暫存空間不足或寫入失敗，已保留原設定。請增加上限或更換資料夾。",
        "Scratch space ran out or a write failed. Your settings are unchanged. Raise a limit or choose another folder."); }
    [code] if (code==4) { [tr] return tr("無法讀回或驗證圖塊，已保留原設定。請檢查原暫存磁碟。",
        "Cannot read or verify scratch data. Your settings are unchanged. Check the original scratch disk."); }
    [tr] return tr("請確認資料夾有效，並輸入整數。記憶體為 1 至 4096 MiB，磁碟上限為 0 至 16384 MiB。",
        "Check the folder and enter whole numbers. Use 1 to 4096 MiB for RAM and 0 to 16384 MiB for disk.");
}

unverified proc swapPanelWith(defaults) uses [paintUp,dismissPickers,state,cursorHide,swapDialog,msg,msg1,swapFolderPath,swapChooseFolder,swapShowPath,swapLimit,applySwapSettings,swapTakeError,swapFailureText,ns] {
    [paintUp] paintUp();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [cursorHide] cursorHide();
    [swapDialog] var alert = swapDialog();
    [alert] if (!alert) { [] return 1; }
    [msg,alert] var view = msg(alert,"accessoryView");
    [msg1,view] var memory = msg1(view,"viewWithTag:",1);
    [msg1,view] var scratch = msg1(view,"viewWithTag:",2);
    [swapFolderPath] var path = swapFolderPath();
    [msg,alert] var choice = msg(alert,"runModal");
    [choice] while (choice==1000 || choice==1002 || choice==1003) {
        [choice] if (choice==1000) {
            [swapLimit,memory] var ram = swapLimit(memory,1,4096);
            [swapLimit,scratch] var limit = swapLimit(scratch,0,16384);
            [applySwapSettings,defaults,ram,limit,path] if (applySwapSettings(defaults,ram,limit,path)) { [] return 1; }
            [msg1,alert,ns,swapFailureText,swapTakeError] msg1(alert,"setInformativeText:",ns(swapFailureText(swapTakeError())));
            [msg1,msg,alert,ram,memory,scratch] msg1(msg(alert,"window"),"setInitialFirstResponder:",ram<1 ? memory : scratch);
        } else {
            [choice,swapChooseFolder,path,ns] path = choice==1002 ? swapChooseFolder(path) : ns("");
            [swapShowPath,view,path] swapShowPath(view,path);
        }
        [msg,alert] choice = msg(alert,"runModal");
    }
    [] return 1;
}

unverified proc swapPanel() uses [swapPanelWith,msg,classOf] {
    [swapPanelWith,msg,classOf] return swapPanelWith(msg(classOf("NSUserDefaults"),"standardUserDefaults"));
}

unverified proc swapErrorTitle(code) uses [statusTitle] {
    [code] if (code==1) { [statusTitle] return statusTitle("KritaCL   ·   可用記憶體不足，操作已取消",
        "KritaCL   ·   Not enough memory. Operation cancelled."); }
    [code] if (code==2) { [statusTitle] return statusTitle("KritaCL   ·   無法建立暫存檔，請在「影像」選單更換暫存資料夾",
        "KritaCL   ·   Cannot create scratch file. Choose another folder in the Image menu."); }
    [code] if (code==3) { [statusTitle] return statusTitle("KritaCL   ·   暫存空間不足或寫入失敗，操作已取消",
        "KritaCL   ·   Scratch space exhausted or write failed. Operation cancelled."); }
    [code] if (code==4) { [statusTitle] return statusTitle("KritaCL   ·   暫存資料讀取或驗證失敗，操作已取消",
        "KritaCL   ·   Cannot read or verify scratch data. Operation cancelled."); }
    [statusTitle] return statusTitle("KritaCL   ·   請檢查「影像」選單的記憶體與暫存設定",
        "KritaCL   ·   Check Memory & Scratch Disk in the Image menu.");
}

// An incoming Finder document can replace the engine's last error. Keep
// a failed preference load visible even if the document opened normally.
unverified proc reportSwapError(startup) uses [swapTakeError,msg1,host,swapErrorTitle,statusTitle] {
    [swapTakeError] var code = swapTakeError();
    [code,startup] if (!code && !startup) { [] return 0; }
    [msg1,host,swapErrorTitle,code,statusTitle] msg1(host[1],"setTitle:",code ? swapErrorTitle(code) :
        statusTitle("KritaCL   ·   無法載入暫存設定，已停用交換。請檢查「影像 → 記憶體與暫存」",
            "KritaCL   ·   Scratch settings unavailable. Swapping is off. Check Image → Memory & Scratch Disk."));
    [] return 1;
}
