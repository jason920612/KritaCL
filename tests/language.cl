// Invoke the actual AppKit command. The UI must defer rebuilding the
// menu until the callback returns and then keep the same delegate.
unverified proc languagePick(code,defaults) uses [msg,msg1,ns,host,eventAction,switchLanguage,english] {
    [msg,msg1,host] var root = msg(msg1(msg(host[0],"mainMenu"),"itemAtIndex:",0),"submenu");
    [msg,msg1,root,ns] var choices = msg(msg1(root,"itemWithTitle:",ns("語言  Language")),"submenu");
    [msg1,choices,code] var index = msg1(choices,"indexOfItemWithTag:",410+code);
    [choices,index] if (!choices || index<0) { [] return 0; }
    [msg1,choices,index] msg1(choices,"performActionForItemAtIndex:",index);
    [eventAction] var action = eventAction(900,580);
    [action,code,switchLanguage,defaults,english] if (action!=410+code ||
        !switchLanguage(action,defaults) || english()!=code) { [] return 0; }
    [msg,msg1,host] root = msg(msg1(msg(host[0],"mainMenu"),"itemAtIndex:",0),"submenu");
    [msg,msg1,root,ns] choices = msg(msg1(root,"itemWithTitle:",ns("語言  Language")),"submenu");
    [msg,msg1,choices,code] return msg(msg1(choices,"itemWithTag:",410+code),"state")==1 &&
        msg(msg1(choices,"itemWithTag:",411-code),"state")==0;
}

// Iterate all submenus. Compare commands by position, including
// duplicate tags used in different menus. Ignore AppKit-owned entries.
unverified proc languageActions(bar) uses [msg,msg1,classOf,menuTarget] {
    [msg1,classOf,bar] var menus = msg1(classOf("NSMutableArray"),"arrayWithObject:",bar);
    [msg,classOf] var actions = msg(classOf("NSMutableArray"),"array");
    [] var i = 0;
    [i,msg,menus] while (i<msg(menus,"count")) {
        [msg1,menus,i] var menu = msg1(menus,"objectAtIndex:",i);
        [] var j = 0;
        [j,msg,menu] while (j<msg(menu,"numberOfItems")) {
            [msg1,menu,j] var item = msg1(menu,"itemAtIndex:",j);
            [msg,item] var sub = msg(item,"submenu");
            [sub] if (sub) { [msg1,menus,sub] msg1(menus,"addObject:",sub); }
            [msg,item,menuTarget] if (msg(item,"target")==menuTarget[0]) {
                [msg1,actions,item] msg1(actions,"addObject:",item);
            }
            [j] j = j+1;
        }
        [i] i = i+1;
    }
    [actions] return actions;
}

unverified proc languageCompare(before,after) uses [msg,msg1] {
    [msg,before] var count = msg(before,"count");
    [count,msg,after] if (count<200 || count!=msg(after,"count")) { [] return 0; }
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,before,i] var a = msg1(before,"objectAtIndex:",i);
        [msg1,after,i] var b = msg1(after,"objectAtIndex:",i);
        [msg,msg1,a,b] if (msg(a,"tag")!=msg(b,"tag") ||
            msg(a,"keyEquivalentModifierMask")!=msg(b,"keyEquivalentModifierMask") ||
            !msg1(msg(a,"keyEquivalent"),"isEqualToString:",msg(b,"keyEquivalent"))) { [] return 0; }
        [msg,b] var title = msg(b,"title");
        [msg,title] if (!msg(title,"length")) { [] return 0; }
        [msg,b] if (msg(b,"tag")!=410) {
            [] var j = 0;
            [j,msg,title] while (j<msg(title,"length")) {
                [msg1,title,j] var c = msg1(title,"characterAtIndex:",j);
                [c] if (c>=19968 && c<=40959) { [] return 0; }
                [j] j = j+1;
            }
        }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc languagePreferences() uses [msg,msg1,msg2,classOf,readLanguage,storeLanguage,ns,uiLanguage,oraIs,statusTitle,fileTitle,windowStatus] {
    [msg,classOf] var defaults = msg(classOf("NSMutableDictionary"),"dictionary");
    [ns] var key = ns("KritaCL.InterfaceLanguage");
    [readLanguage,defaults] if (readLanguage(defaults)) { [] return 1901; }
    [msg2,defaults,msg1,classOf,key] msg2(defaults,"setObject:forKey:",msg1(classOf("NSNumber"),"numberWithInt:",1),key);
    [readLanguage,defaults] if (readLanguage(defaults)) { [] return 1902; }
    [msg2,defaults,ns,key] msg2(defaults,"setObject:forKey:",ns("unknown"),key);
    [readLanguage,defaults] if (readLanguage(defaults)) { [] return 1903; }
    [uiLanguage] uiLanguage[0] = 1;
    [storeLanguage,defaults] storeLanguage(defaults);
    [uiLanguage] uiLanguage[0] = 0;
    [readLanguage,defaults,oraIs,statusTitle] if (!readLanguage(defaults) ||
        !oraIs(statusTitle("未命名","Untitled"),"Untitled")) { [] return 1904; }
    [fileTitle,ns,oraIs,windowStatus] if (!oraIs(fileTitle(ns("未命名")),"未命名") ||
        windowStatus[0] || windowStatus[1]) { [] return 1905; }
    [uiLanguage] uiLanguage[0] = 0;
    [storeLanguage,defaults] storeLanguage(defaults);
    [readLanguage,defaults,msg1,key,oraIs] return !readLanguage(defaults) &&
        oraIs(msg1(defaults,"objectForKey:",key),"zh-Hant") ? 0 : 1906;
}

unverified proc languageDocument(defaults) uses [createCanvas,layerName,oraIs,installLayerName,ns,layerAdd,folderCreate,folderOf,folderSetTitle,opacityCommand,selectBox,selectionWeight,opacityEditing,historyCursor,layerSlot,stackInfo,oraStack,kraXML,languagePick,msg1,folderName,paintUndo,paintRedo,layerDuplicate,layerActive,opacityExit,layerSelect,defaultLayerName] {
    [createCanvas,layerName,oraIs,installLayerName,ns,layerAdd,folderCreate] if (
        createCanvas(32,16,1)!=1 || !oraIs(layerName(0),"圖層 1") ||
        !installLayerName(0,ns("圖層 1")) || !layerAdd() ||
        !installLayerName(1,ns("Sky 天空 🌙")) || !folderCreate()) { [] return 1920; }
    [folderOf] var id = folderOf(1);
    [id,folderSetTitle,ns,selectBox,opacityCommand,opacityEditing] if (!id ||
        !folderSetTitle(id,ns("群組 1")) || !selectBox(2,2,10,12) || !opacityCommand(2) || !opacityEditing()) { [] return 1921; }
    [historyCursor] var cursor = historyCursor[0];
    [stackInfo,layerSlot] var mask = stackInfo[2468+layerSlot(1)];
    [oraStack] var ora = oraStack(2);
    [kraXML] var kra = kraXML(2,0);
    [languagePick,defaults,oraIs,layerName,folderName,id,defaultLayerName] if (!languagePick(1,defaults) ||
        !oraIs(layerName(0),"圖層 1") || !oraIs(layerName(1),"Sky 天空 🌙") ||
        !oraIs(folderName(id),"群組 1") || !oraIs(defaultLayerName(2),"Layer 3")) { [] return 1922; }
    [ora,kra,msg1,oraStack,kraXML] if (!ora || !kra ||
        !msg1(ora,"isEqualToData:",oraStack(2)) || !msg1(kra,"isEqualToData:",kraXML(2,0))) { [] return 1923; }
    [cursor,historyCursor,opacityEditing,selectionWeight,mask,stackInfo,layerSlot] if (cursor!=historyCursor[0] ||
        !opacityEditing() || selectionWeight(3,4)!=255 || !mask || mask!=stackInfo[2468+layerSlot(1)]) { [] return 1924; }
    [opacityExit,paintUndo,stackInfo,layerSlot,paintRedo,mask] if (!opacityExit() || !paintUndo() ||
        stackInfo[2468+layerSlot(1)] || !paintRedo() || stackInfo[2468+layerSlot(1)]!=mask) { [] return 1925; }
    [layerSelect,layerDuplicate,oraIs,layerName,layerActive] if (!layerSelect(0) || !layerDuplicate() ||
        !oraIs(layerName(layerActive()),"圖層 1 Copy")) { [] return 1926; }
    [languagePick,defaults,oraIs,layerName,layerActive] if (!languagePick(0,defaults) ||
        !oraIs(layerName(layerActive()),"圖層 1 Copy")) { [] return 1927; }
    [] return 0;
}

unverified proc languageSwitches(defaults) uses [msg,msg1,msg2,classOf,ns,host,languageActions,languagePick,languageCompare,menuTarget,pendingURLs,queuedURL,oraIs,windowStatus,fileTitle,statusTitle,readLanguage,menuCommand,english,anchorName,uiBlendFull] {
    [msg,host] var delegate = msg(host[0],"delegate");
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("/tmp/Language Test.ora"));
    [msg1,classOf,url] var batch = msg1(classOf("NSArray"),"arrayWithObject:",url);
    [msg2,delegate,host,batch] msg2(delegate,"application:openURLs:",host[0],batch);
    [msg,host,languageActions] var before = languageActions(msg(host[0],"mainMenu"));
    [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   未命名","KritaCL   ·   Untitled"));
    [languagePick,defaults,readLanguage] if (!languagePick(1,defaults) || !readLanguage(defaults)) { [] return 1910; }
    [languageCompare,before,languageActions,msg,host] if (!languageCompare(before,
        languageActions(msg(host[0],"mainMenu")))) { [] return 1911; }
    [msg,msg1,host,ns,oraIs,anchorName,uiBlendFull] if (!msg1(msg(host[0],"mainMenu"),"itemWithTitle:",ns("File")) ||
        !oraIs(ns(anchorName(4)),"Center") || !oraIs(ns(uiBlendFull(1)),"Multiply")) { [] return 1912; }
    [host,oraIs,msg] if (host[1] && !oraIs(msg(host[1],"title"),"KritaCL   ·   Untitled")) { [] return 1913; }
    [msg1,host,fileTitle,ns] msg1(host[1],"setTitle:",fileTitle(ns("KritaCL   ·   Untitled")));
    [] var i = 0;
    [i] while (i<16) {
        [languagePick,i,defaults,msg,host,delegate,menuTarget,pendingURLs] if (!languagePick(i%2,defaults) ||
            msg(host[0],"delegate")!=delegate || delegate!=menuTarget[0] || pendingURLs()!=1) { [] return 1914; }
        [i] i = i+1;
    }
    [languagePick,defaults,readLanguage,english,menuCommand,windowStatus,queuedURL,url] if (
        !languagePick(0,defaults) || readLanguage(defaults) || english() || menuCommand(410,900,580)!=410 ||
        windowStatus[0] || windowStatus[1] || queuedURL()!=url) { [] return 1915; }
    [host,msg,oraIs] if (host[1] && !oraIs(msg(host[1],"title"),"KritaCL   ·   Untitled")) { [] return 1916; }
    [] return 0;
}

// Generated labels become document data when written to either format.
// Load while the label matches the local default, then change language.
// Load again in the other language. Neither pass may discard the name.
unverified proc languageArchive(defaults,url,code,kra) uses [languagePick,createCanvas,layerAdd,installLayerName,ns,saveKRA,saveORA,loadKRA,loadORA,layerName,oraIs,paintDirty] {
    [languagePick,defaults,code,createCanvas,layerAdd,installLayerName,ns] if (!languagePick(code,defaults) ||
        createCanvas(32,16,1)!=1 || !layerAdd() || !installLayerName(1,ns("天 & Sky 🌙"))) { [] return 1940; }
    [kra,saveKRA,saveORA,url] if (!(kra ? saveKRA(url) : saveORA(url))) { [] return 1941; }
    [] var pass = 0;
    [pass] while (pass<2) {
        [createCanvas,kra,loadKRA,loadORA,url] if (createCanvas(1,2,1)!=1 ||
            !(kra ? loadKRA(url) : loadORA(url))) { [] return 1942; }
        [pass,languagePick,defaults,code] if (!pass && !languagePick(1-code,defaults)) { [] return 1943; }
        [oraIs,layerName,code,paintDirty] if (!oraIs(layerName(0),code ? "Layer 1" : "圖層 1") ||
            !oraIs(layerName(1),"天 & Sky 🌙") || paintDirty()) { [] return 1944; }
        [pass] pass = pass+1;
    }
    [] return 0;
}

unverified proc languageArchives(defaults) uses [msg,classOf,msg1,ns,languageArchive,msg2,languagePick] {
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [] var i = 0;
    [i] while (i<4) {
        [msg1,base,ns,i] var url = msg1(base,"URLByAppendingPathExtension:",ns(i%2 ? "kra" : "ora"));
        [languageArchive,defaults,url,i] var status = languageArchive(defaults,url,i/2,i%2);
        [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
        [status] if (status) { [status,i] return status+i*10; }
        [i] i = i+1;
    }
    [languagePick,defaults] return languagePick(0,defaults) ? 0 : 1980;
}

unverified proc languageRun(visible) uses [cocoaInit,msg,host,classOf,createWindow,graphicsInit,paintInit,controlInit,installMenu,languagePreferences,languageSwitches,languageDocument,languageArchives,languagePick,present,dimension,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [visible] if (visible) {
        [createWindow] if (!createWindow(900,580)) { [] return 2; }
    } else {
        [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
        [installMenu] if (!installMenu()) { [] return 3; }
    }
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 4; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [msg,classOf] var defaults = msg(classOf("NSMutableDictionary"),"dictionary");
    [languagePreferences] var result = languagePreferences();
    [result] if (!result) { [languageSwitches,defaults] result = languageSwitches(defaults); }
    [result] if (!result) { [languageArchives,defaults] result = languageArchives(defaults); }
    [result] if (!result) { [languageDocument,defaults] result = languageDocument(defaults); }
    [visible] if (visible) {
        [dimension,host] var scale = dimension(host[1],"backingScaleFactor",0);
        [result,languagePick,defaults,present,scale] if (!result && (!languagePick(1,defaults) ||
            !present(900,580,scale,1) || !languagePick(0,defaults) || !present(900,580,scale,1))) { [] result = 1930; }
        [msg,host] msg(host[1],"close");
    }
    [msg,pool] msg(pool,"drain");
    [result] if (result) { [put] put("Language failure "); [num,result] num(result); [put] put("\n"); }
    else { [put] put("Live language switch, shortcuts, URL queue, preferences, ORA/KRA layer names and undo OK\n"); }
    [result] return result;
}
unverified proc testLanguage() uses [languageRun] { [languageRun] return languageRun(0); }
unverified proc smokeLanguage() uses [languageRun] { [languageRun] return languageRun(1); }
