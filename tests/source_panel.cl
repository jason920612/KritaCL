// Hidden NSPanel tests use the same control targets and pointer path
// as the modal editor, without ordering any windows on screen.
unverified proc sourceTestClick(root,tag) uses [msg,fillWidget,sourcePending] {
    [msg,fillWidget,root,tag] var invocation = msg(fillWidget(root,tag),"target");
    [invocation,msg,fillWidget,root] if (!invocation || msg(invocation,"target")!=fillWidget(root,99)) { [] return -1; }
    [msg,invocation] msg(invocation,"invoke");
    [sourcePending,root] return sourcePending(root);
}
unverified proc sourceTestClose(window) uses [sourcePanelEnd,msg] {
    [sourcePanelEnd] sourcePanelEnd();
    [msg,window] msg(window,"close");
    [] return 1;
}
unverified proc sourceTestNew() uses [createCanvas,setBrushStyle,paintDown,paintUp,matteAction,layerSlot,ns,revision,sourceWindow,msg,fillWidget,msg1,tr,sourceSample,sourceTestClick,sourceUI,sourcePointer,sourceTestClose,cloneLayerUID,cloneLayerCount,layerCount,layerActive,cloneLayerSource,cloneLayerOffset,cloneLayerPack,cloneLayerPixel,paintUndo,paintRedo] {
    [createCanvas,setBrushStyle,paintDown,paintUp,matteAction,layerSlot,ns] if (!createCanvas(120,80,1) || !setBrushStyle(0) || !paintDown(10,20,1,16711680,100,0) || !paintUp() ||
        !matteAction(layerSlot(0),-1,1,ns("Hide source"))) { [] return 6101; }
    [revision] var ver = revision[0];
    [layerSlot] var p = layerSlot(0);
    [sourceWindow] if (sourceWindow(-2) || sourceWindow(0) || sourceWindow(1)) { [] return 6102; }
    [sourceWindow] var window = sourceWindow(-1);
    [msg,window] var root = msg(window,"contentView");
    [root,msg,window,sourceWindow,fillWidget,msg1,ns,tr,sourceSample] if (!root || msg(window,"isVisible") || sourceWindow(-1) || !msg(fillWidget(root,30),"image") ||
        msg(fillWidget(root,1),"indexOfSelectedItem")!=1 || !msg(fillWidget(root,7),"isEnabled") ||
        !msg1(msg(fillWidget(root,7),"title"),"isEqualToString:",ns(tr("建立連動","Create clone"))) ||
        sourceSample(10,20)!=4294901760 || sourceSample(-1,0) || sourceSample(120,80)) { [] return 6103; }
    [msg1,fillWidget,root] msg1(fillWidget(root,2),"setState:",1);
    [sourceTestClick,root,sourceUI,sourceSample] if (sourceTestClick(root,2)!=1 || !sourceUI[7] || sourceSample(10,20)) { [] return 6104; }
    [msg1,fillWidget,root] msg1(fillWidget(root,2),"setState:",0);
    [msg1,fillWidget,root] msg1(fillWidget(root,3),"setState:",0);
    [sourceTestClick,root,sourceUI,sourceSample] if (sourceTestClick(root,3)!=1 || sourceUI[8] || sourceSample(10,20)!=4294901760) { [] return 6105; }
    [msg1,fillWidget,root,ns] msg1(fillWidget(root,-20),"setStringValue:",ns("1.5"));
    [sourceTestClick,root,revision,ver] if (sourceTestClick(root,7)!=1 || revision[0]!=ver) { [] return 6106; }
    [msg1,fillWidget,root,ns] msg1(fillWidget(root,-20),"setStringValue:",ns("-15361"));
    [sourceTestClick,root,revision,ver] if (sourceTestClick(root,7)!=1 || revision[0]!=ver || sourceTestClick(root,4)!=1) { [] return 6107; }
    [sourcePointer,root,sourceUI,msg,fillWidget,sourceTestClick] if (!sourcePointer(root,1,40,80,0) || !sourcePointer(root,6,80,60,1) || sourceUI[5]!=10 || sourceUI[6] ||
        !sourcePointer(root,2,80,60,0) || sourceUI[5]!=10 || sourceUI[6]!= -5 || sourceUI[15] ||
        msg(fillWidget(root,-21),"integerValue")!= -5 || sourceTestClick(root,8)!=1 || sourceUI[5]!=9 ||
        sourceTestClick(root,11)!=1 || sourceUI[6]!= -4) { [] return 6108; }
    [sourceTestClick,root,sourceTestClose,window,revision,ver,cloneLayerUID,p,cloneLayerCount,layerCount,layerActive] if (sourceTestClick(root,6) || !sourceTestClose(window) || revision[0]!=ver || cloneLayerUID(p) ||
        cloneLayerCount() || layerCount()!=1 || layerActive()!=0) { [] return 6109; }
    [sourceWindow] window = sourceWindow(-1);
    [msg,window] root = msg(window,"contentView");
    [root] if (!root) { [] return 6110; }
    [msg1,fillWidget,root] msg1(fillWidget(root,-20),"setIntegerValue:",10);
    [msg1,fillWidget,root] msg1(fillWidget(root,-21),"setIntegerValue:",-5);
    [sourceTestClick,root,sourceTestClose,window,cloneLayerSource,cloneLayerOffset,layerSlot,cloneLayerPack,cloneLayerPixel,paintUndo,layerCount,paintRedo] if (sourceTestClick(root,7)!=2 || !sourceTestClose(window) || cloneLayerSource(1)!=0 ||
        cloneLayerOffset(layerSlot(1))!=cloneLayerPack(10,-5,0) || cloneLayerPixel(layerSlot(1),4*(120*15+20))!=4294901760 ||
        !paintUndo() || layerCount()!=1 || !paintRedo() || layerCount()!=2) { [] return 6111; }
    [] return 0;
}
unverified proc sourceTestEdit() uses [revision,sourceWindow,msg,sourceUI,msg1,fillWidget,ns,sourceTestClick,sourceTestClose,cloneLayerOffset,layerSlot,cloneLayerPack,cloneLayerPixel,paintUndo,sourceSample,cloneLayerSource] {
    [revision] var ver = revision[0];
    [sourceWindow] var window = sourceWindow(1);
    [msg,window] var root = msg(window,"contentView");
    [root,sourceUI,msg1,msg,fillWidget,ns,sourceTestClick,revision,ver] if (!root || sourceUI[4]!=0 || sourceUI[5]!=10 || sourceUI[6]!= -5 ||
        !msg1(msg(fillWidget(root,6),"title"),"isEqualToString:",ns("Cancel")) ||
        sourceTestClick(root,7)!=1 || revision[0]!=ver) { [] return 6121; }
    [msg1,fillWidget,root] msg1(fillWidget(root,2),"setState:",1);
    [msg1,fillWidget,root] msg1(fillWidget(root,-20),"setIntegerValue:",-2);
    [sourceTestClick,root,sourceTestClose,window,cloneLayerOffset,layerSlot,cloneLayerPack,cloneLayerPixel,paintUndo] if (sourceTestClick(root,7)!=2 || !sourceTestClose(window) ||
        cloneLayerOffset(layerSlot(1))!=cloneLayerPack(-2,-5,1) || cloneLayerPixel(layerSlot(1),4*(120*15+8)) ||
        !paintUndo() || cloneLayerOffset(layerSlot(1))!=cloneLayerPack(10,-5,0)) { [] return 6122; }
    [sourceWindow] window = sourceWindow(-1);
    [msg,window] root = msg(window,"contentView");
    [root,sourceUI,msg,fillWidget,sourceSample] if (!root || sourceUI[4]!=1 || msg(fillWidget(root,2),"isEnabled") || sourceSample(20,15)!=4294901760 ||
        sourceSample(10,20)) { [] return 6123; }
    [msg1,fillWidget,root] msg1(fillWidget(root,2),"setState:",1);
    [msg1,fillWidget,root] msg1(fillWidget(root,-20),"setIntegerValue:",-10);
    [sourceTestClick,root,sourceTestClose,window,cloneLayerOffset,layerSlot,cloneLayerPack] if (sourceTestClick(root,7)!=2 || !sourceTestClose(window) ||
        cloneLayerOffset(layerSlot(2))!=cloneLayerPack(-10,0,0)) { [] return 6124; }
    [sourceWindow] window = sourceWindow(1);
    [msg,window] root = msg(window,"contentView");
    [fillWidget,root] var popup = fillWidget(root,1);
    [revision] ver = revision[0];
    [root,msg,msg1,popup] if (!root || msg(msg1(popup,"itemAtIndex:",1),"isEnabled") || msg(msg1(popup,"itemAtIndex:",2),"isEnabled")) { [] return 6125; }
    // A forged accessibility action must also fail on a disabled cycle.
    [msg1,popup] msg1(msg1(popup,"itemAtIndex:",1),"setEnabled:",1);
    [msg1,popup] msg1(popup,"selectItemAtIndex:",1);
    [sourceTestClick,root,sourceUI,revision,ver,cloneLayerSource,msg,fillWidget,sourceTestClose,window] if (sourceTestClick(root,7)!=1 || sourceUI[20] || revision[0]!=ver || cloneLayerSource(1)!=0 ||
        msg(fillWidget(root,7),"isEnabled") || !sourceTestClose(window)) { [] return 6126; }
    [] return 0;
}
unverified proc sourceTestRepair() uses [layerSelect,layerDelete,layerAdd,cloneLayerSource,sourceWindow,msg,revision,sourceUI,fillWidget,sourceTestClick,msg1,sourceTestClose,paintUndo,paintRedo,sourcePanelLive,sourceRespond] {
    [layerSelect,layerDelete,layerAdd,cloneLayerSource] if (!layerSelect(0) || !layerDelete() || !layerSelect(1) || !layerAdd() || cloneLayerSource(0)!= -1 || cloneLayerSource(1)!=0) { [] return 6131; }
    [sourceWindow] var window = sourceWindow(0);
    [msg,window] var root = msg(window,"contentView");
    [revision] var ver = revision[0];
    [root,sourceUI,msg,fillWidget,sourceTestClick,revision,ver] if (!root || sourceUI[4]!= -1 || sourceUI[20] || msg(fillWidget(root,7),"isEnabled") ||
        msg(fillWidget(root,1),"indexOfSelectedItem") || sourceTestClick(root,7)!=1 || revision[0]!=ver) { [] return 6132; }
    [msg1,fillWidget,root] msg1(fillWidget(root,1),"selectItemAtIndex:",1);
    [sourceTestClick,root,sourceUI,msg,fillWidget,sourceTestClose,window,cloneLayerSource,paintUndo,paintRedo] if (sourceTestClick(root,1)!=1 || !sourceUI[20] || sourceUI[4]!=2 || !msg(fillWidget(root,7),"isEnabled") ||
        sourceTestClick(root,7)!=2 || !sourceTestClose(window) || cloneLayerSource(0)!=2 || cloneLayerSource(1)!=0 ||
        !paintUndo() || cloneLayerSource(0)!= -1 || !paintRedo() || cloneLayerSource(0)!=2) { [] return 6133; }
    [sourceWindow] window = sourceWindow(0);
    [msg,window] root = msg(window,"contentView");
    [root,layerAdd,sourcePanelLive,sourceRespond,sourceTestClose,window] if (!root || !layerAdd() || sourcePanelLive() || sourceRespond(root,7) || !sourceTestClose(window)) { [] return 6134; }
    [] return 0;
}
// A pre-clipped chain cannot refill missing edges when offsets cancel.
// Fill layers and long, repeated titles still resolve by stack position.
unverified proc sourceTestChain() uses [createCanvas,fillNew,sourceFill,memFree,ns,installLayerName,cloneLayerAdd,sourceWindow,msg,sourceUI,sourceSample,cloneLayerPixel,layerSlot,msg1,fillWidget,sourceTestClick,sourceTestClose,layerSelect,layerDelete,matteParseNumber,layerActive] {
    [createCanvas] if (!createCanvas(100,60,1)) { [] return 6141; }
    [fillNew] var spec = fillNew(1,65535,0);
    [spec,sourceFill] if (!spec || !sourceFill(-1,spec)) { [] return 6142; }
    [memFree,spec] memFree(spec);
    [ns] var title = ns("Lake • 湖畔山色的光影變化與長名稱測試 01");
    [installLayerName,title,cloneLayerAdd] if (!installLayerName(0,title) || !installLayerName(1,title) || !cloneLayerAdd(1,20,0,0) || !cloneLayerAdd(2,-20,0,0)) { [] return 6143; }
    [sourceWindow] var window = sourceWindow(-1);
    [msg,window] var root = msg(window,"contentView");
    [root,sourceUI,sourceSample,cloneLayerPixel,layerSlot] if (!root || sourceUI[4]!=3 || sourceSample(78,15)!=4278255615 || sourceSample(81,15) ||
        sourceSample(81,15)!=cloneLayerPixel(layerSlot(3),4*(1500+81))) { [] return 6144; }
    [msg1,fillWidget,root] msg1(fillWidget(root,1),"selectItemAtIndex:",3);
    [sourceTestClick,root,sourceUI,sourceSample,msg,fillWidget] if (sourceTestClick(root,1)!=1 || sourceUI[4]!=1 || sourceSample(81,15)!=4278255615 ||
        !msg(fillWidget(root,2),"isEnabled")) { [] return 6145; }
    [msg1,fillWidget,root,ns] msg1(fillWidget(root,-20),"setStringValue:",ns("15360"));
    [msg1,fillWidget,root,ns] msg1(fillWidget(root,-21),"setStringValue:",ns("-15360"));
    [sourceTestClick,root,sourceUI,sourceTestClose,window,matteParseNumber,fillWidget] if (sourceTestClick(root,9)!=1 || sourceTestClick(root,10)!=1 || sourceUI[5]!=15360 || sourceUI[6]!= -15360 ||
        matteParseNumber(fillWidget(root,-20))!=15360 || matteParseNumber(fillWidget(root,-21))!= -15360 ||
        sourceTestClick(root,7)!=2 || !sourceTestClose(window)) { [] return 6146; }
    [sourceWindow,layerActive] window = sourceWindow(layerActive());
    [msg,window] root = msg(window,"contentView");
    [root,matteParseNumber,fillWidget,sourceTestClick,sourceUI,sourceTestClose,window] if (!root || matteParseNumber(fillWidget(root,-20))!=15360 || matteParseNumber(fillWidget(root,-21))!= -15360 ||
        sourceTestClick(root,8)!=1 || sourceTestClick(root,11)!=1 || sourceUI[5]!=15359 || sourceUI[6]!= -15359 ||
        sourceTestClick(root,7)!=2 || !sourceTestClose(window)) { [] return 6149; }
    [createCanvas,cloneLayerAdd,layerSelect,layerDelete] if (!createCanvas(48,48,1) || !cloneLayerAdd(0,7,7,0) || !layerSelect(0) || !layerDelete()) { [] return 6147; }
    [sourceWindow] window = sourceWindow(0);
    [msg,window] root = msg(window,"contentView");
    [root,msg,fillWidget,sourceTestClick,sourceTestClose,window] if (!root || msg(fillWidget(root,1),"isEnabled") || msg(fillWidget(root,-20),"isEnabled") ||
        msg(fillWidget(root,7),"isEnabled") || sourceTestClick(root,6) || !sourceTestClose(window)) { [] return 6148; }
    [] return 0;
}
unverified proc checkSourcePanel() uses [uiLanguage,sourceTestNew,sourceTestEdit,sourceTestRepair,sourceUI,sourcePanelEnd,sourceTestChain] {
    [uiLanguage] var old = uiLanguage[0];
    [uiLanguage] uiLanguage[0] = 0;
    [sourceTestNew] var code = sourceTestNew();
    [uiLanguage] uiLanguage[0] = 1;
    [code] if (!code) { [sourceTestEdit] code = sourceTestEdit(); }
    [code] if (!code) { [sourceTestRepair] code = sourceTestRepair(); }
    [code] if (!code) { [sourceTestChain] code = sourceTestChain(); }
    [sourceUI] if (sourceUI[0]) { [sourcePanelEnd] sourcePanelEnd(); }
    [uiLanguage,old] uiLanguage[0] = old;
    [code] return code;
}
unverified proc testSourcePanel() uses [cocoaInit,msg,classOf,host,graphicsInit,paintInit,controlInit,checkSourcePanel,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1340,816);
    [checkSourcePanel] var code = checkSourcePanel();
    [put] put("clone panel "); [num,code] num(code); [put] put("\n");
    [msg,pool] msg(pool,"drain");
    [code] return code;
}
