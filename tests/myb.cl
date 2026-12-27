unverified proc mybImage() uses [msg2,classOf,layerPointer,docBytes] {
    [msg2,classOf,layerPointer,docBytes] return msg2(classOf("NSData"),"dataWithBytes:length:",layerPointer(0),docBytes());
}
unverified proc mybIntegration(shelf,defaults) uses [msg1,classOf,ns,newCanvas,mybShelfLoad,mybAdd,mybCount,mybUse,mybActive,state,mybImage,mybPass,myb,mybWindow,msg,mybIndex,mybRespond,mybList,mybRefresh,paintUndo,paintRedo,storeBrushSettings,setBrushStyle,mybShelfClear,readBrushSettings,mybBase,mybStripe,dynEvent,paintDown,paintMove,pen,setPenPressure,mybForget,mybRestoreChoice] {
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("examples/myb/Reeds.myb"));
    [msg1,classOf,ns] var wet = msg1(classOf("NSURL"),"fileURLWithPath:",ns("examples/myb/ReedsWet.myb"));
    [newCanvas,mybShelfLoad,shelf,mybAdd,url,wet,mybCount,mybUse,mybActive,state] if (!newCanvas(320,128) || !mybShelfLoad(shelf) || mybAdd(url,shelf)!=1 ||
        mybAdd(wet,shelf)!=2 || mybCount()!=2 || !mybUse(1,0) || mybActive()!=1 || state[0]!=16) { [] return 411; }
    [mybImage] var blank = mybImage();
    [mybPass,myb] if (!mybPass(0,256,20000) || myb[1] || myb[10]) { [] return 412; }
    [mybImage] var real = mybImage();
    [mybWindow] var window = mybWindow(2);
    [msg,window] var root = msg(window,"contentView");
    [root,mybIndex,mybRespond,msg,msg1,mybList,mybRefresh,mybActive] if (!root || mybIndex(root)!=2 || !mybRespond(root,1) ||
        !msg(msg1(root,"viewWithTag:",25),"image") || !mybList(root,1) ||
        mybIndex(root)!=1 || !mybRefresh(root,0) || mybRespond(root,6) || mybActive()!=1) { [] return 413; }
    [msg,window] msg(window,"close");
    [msg1,real,mybImage,paintUndo,blank,paintRedo,mybPass] if (!msg1(real,"isEqualToData:",mybImage()) || !paintUndo() || !msg1(blank,"isEqualToData:",mybImage()) ||
        !paintRedo() || !msg1(real,"isEqualToData:",mybImage()) || !paintUndo() ||
        !mybPass(0,256,20000) || !msg1(real,"isEqualToData:",mybImage()) || !paintUndo()) { [] return 414; }
    [mybUse,storeBrushSettings,defaults,setBrushStyle,mybActive,mybShelfClear,mybShelfLoad,shelf,readBrushSettings,mybBase,mybStripe,mybPass] if (!mybUse(2,0) || !storeBrushSettings(defaults) || !setBrushStyle(7) || mybActive() ||
        !mybShelfClear() || !mybShelfLoad(shelf) || !readBrushSettings(defaults) ||
        mybActive()!=2 || mybBase(7)<52000 || !mybStripe() || !mybPass(1,256,20000)) { [] return 415; }
    [mybImage] var mixed = mybImage();
    [paintUndo,paintRedo,msg1,mixed,mybImage] if (!paintUndo() || !paintRedo() || !msg1(mixed,"isEqualToData:",mybImage())) { [] return 416; }
    // Switching a tip commits exactly the current stroke, without
    // carrying the old foreground, sampled pigment or velocity.
    [dynEvent] dynEvent(256,0,0,0,1200000,1);
    [paintDown] paintDown(60,80,16,16711680,100,0);
    [dynEvent] dynEvent(256,0,0,0,1220000,1);
    [paintMove] paintMove(150,80);
    [myb,mybUse,pen,paintUndo,msg1,mixed,mybImage] if (!myb[10] || !myb[1] || !mybUse(1,0) || myb[1] || myb[10] || myb[20] || pen[0] ||
        !paintUndo() || !msg1(mixed,"isEqualToData:",mybImage())) { [] return 417; }
    [mybUse] if (!mybUse(2,0)) { [] return 418; }
    [setPenPressure] setPenPressure(256);
    [paintDown] paintDown(40,40,16,16711680,100,0);
    [paintMove] paintMove(186,40);
    [myb,newCanvas,mybPass] if (!myb[10] || !newCanvas(320,128) || myb[1] || myb[10] || myb[20] || !mybPass(1,256,20000)) { [] return 419; }
    [mybImage] var clean = mybImage();
    [paintUndo,msg1,blank,mybImage,mybUse,mybPass,clean] if (!paintUndo() || !msg1(blank,"isEqualToData:",mybImage()) || !mybUse(1,0) || !mybUse(2,0) ||
        !mybPass(1,256,20000) || !msg1(clean,"isEqualToData:",mybImage())) { [] return 420; }
    [mybForget,shelf,mybActive,mybRestoreChoice,defaults] if (!mybForget(1,shelf) || mybActive()!=1 || !mybRestoreChoice(defaults) ||
        mybActive()!=1 || !mybForget(1,shelf) || mybActive() || mybRestoreChoice(defaults)) { [] return 421; }
    [] return 0;
}
unverified proc mybEdges() uses [newCanvas,mybTestPreset,mybImage,setPenPressure,mybTable,paintDown,paintUp,mybAlpha,paintUndo,selectBox,setBrushSymmetry,paintMove,selectionContains,msg1,deselect,layerPointer,store32,layerToggleLock,load32,paintRedo,setBrushStyle,mybActive] {
    [newCanvas,mybTestPreset] if (!newCanvas(320,128) || !mybTestPreset(0)) { [] return 430; }
    [mybImage] var empty = mybImage();
    [setPenPressure] setPenPressure(256);
    [mybTable] mybTable[0] = 0;
    [mybTable] mybTable[1] = 0;
    [mybTable] mybTable[130] = 0;
    [mybTable] mybTable[12*388] = 655360;
    [mybTable] mybTable[13*388] = 0;
    [paintDown] paintDown(80,20,1,255,100,0);
    [paintUp,mybAlpha,paintUndo] if (!paintUp() || !mybAlpha(80,20) || !paintUndo()) { [] return 431; }
    [mybTestPreset,selectBox] if (!mybTestPreset(0) || !selectBox(65,11,257,116)) { [] return 432; }
    [setBrushSymmetry] setBrushSymmetry(3);
    [paintDown] paintDown(8,43,12,131589,100,0);
    [paintMove] paintMove(135,43);
    [paintUp,mybAlpha] if (!paintUp() || !mybAlpha(84,44) || !mybAlpha(235,83)) { [] return 433; }
    [] var i = 0;
    [i] while (i<40960) {
        [i] var x = i%320;
        [i] var y = i/320;
        [selectionContains,x,y,mybAlpha] if (!selectionContains(x,y) && mybAlpha(x,y)) { [] return 434; }
        [x,mybAlpha,y] if (x>=65 && x<=254 && mybAlpha(x,y)!=mybAlpha(319-x,127-y)) { [] return 435; }
        [i] i = i+1;
    }
    [paintUndo,msg1,empty,mybImage,deselect] if (!paintUndo() || !msg1(empty,"isEqualToData:",mybImage()) || !deselect()) { [] return 436; }
    [setBrushSymmetry] setBrushSymmetry(0);
    [] i = 0;
    [layerPointer] var data = layerPointer(0);
    [i] while (i<40960) {
        [i] if (i%320>=60 && i%320<=200) { [store32,data,i] store32(data,i*4,2147483648); }
        [i] i = i+1;
    }
    [layerToggleLock] if (!layerToggleLock(0)) { [] return 437; }
    [paintDown] paintDown(5,32,12,16777215,100,0);
    [paintMove] paintMove(231,32);
    [paintUp] if (!paintUp()) { [] return 438; }
    [] i = 0;
    [i] while (i<40960) {
        [load32,data,i] var c = load32(data,i*4);
        [c,i] if (c/16777216!=(i%320>=60 && i%320<=200 ? 128 : 0) || c%256>128) { [] return 439; }
        [i] i = i+1;
    }
    [paintUndo,paintRedo,setBrushStyle,mybActive] if (!paintUndo() || !paintRedo() || !setBrushStyle(0) || mybActive()) { [] return 440; }
    [] return 0;
}
unverified proc testMyb() uses [cocoaInit,msg,classOf,host,graphicsInit,paintInit,controlInit,checkMybParse,checkMybShelf,mybMeasurement,msg1,mybIntegration,mybEdges,mybShelfClear,msg2,put,num,mybTiming] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [checkMybParse] var code = checkMybParse();
    [code] if (!code) { [checkMybShelf] code = checkMybShelf(); }
    [code] if (!code) { [mybMeasurement] code = mybMeasurement(); }
    [msg,classOf] var fm = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var domain = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,classOf,domain] var defaults = msg1(msg(classOf("NSUserDefaults"),"alloc"),"initWithSuiteName:",domain);
    [msg1,msg,fm,domain] var shelf = msg1(msg(fm,"temporaryDirectory"),"URLByAppendingPathComponent:",domain);
    [code] if (!code) { [mybIntegration,shelf,defaults] code = mybIntegration(shelf,defaults); }
    [code] if (!code) { [mybEdges] code = mybEdges(); }
    [code] if (!code) { [mybTiming] code = mybTiming(); }
    [mybShelfClear] mybShelfClear();
    [msg2,fm,shelf] msg2(fm,"removeItemAtURL:error:",shelf,0);
    [msg1,defaults,domain] msg1(defaults,"removePersistentDomainForName:",domain);
    [msg,defaults] msg(defaults,"release");
    [msg,pool] msg(pool,"drain");
    [code] if (code) { [put] put("MyPaint failure "); [num,code] num(code); [put] put("\n"); [] return 1; }
    [put] put("MyPaint v3, library, previews, Krita replay, wet pigment, state reset and undo OK\n");
    [] return 0;
}

unverified proc mybTrace(stride) uses [dynEvent,paintDown,paintMove,myb,paintUp] {
    [dynEvent] dynEvent(256,0,0,0,1000000,1);
    [paintDown] paintDown(32,40,7,0,100,0);
    [stride] var i = stride;
    [i] while (i<=2048) {
        [dynEvent,i] dynEvent(256,0,0,0,1000000+100*i,1);
        [paintMove,i] paintMove(32+i,40);
        [i,stride] i = i+stride;
    }
    [myb] var count = myb[19];
    [paintUp,count] return paintUp() && count==292;
}
unverified proc mybDiagonal(stride) uses [dynEvent,paintDown,paintMove,paintUp] {
    [dynEvent] dynEvent(256,0,0,0,1000000,1);
    [paintDown] paintDown(32,40,7,0,100,0);
    [stride] var i = stride;
    [i] while (i<=960) {
        [dynEvent,i] dynEvent(256,0,0,0,1000000+200*i,1);
        [paintMove,i] paintMove(32+2*i,40+i);
        [i,stride] i = i+stride;
    }
    [paintUp] return paintUp();
}
unverified proc mybTiming() uses [mybJsonTest,newCanvas,mybCompile,setBrushStyle,myb,setSmoothLevel,setBrushSymmetry,setPressureCurve,mybTrace,mybImage,paintUndo,msg1,mybTable,dynEvent,paintDown,sprayActive,sprayTick,mybAlpha,paintUp,mybDiagonal] {
    [mybJsonTest] var settings = mybJsonTest("{'version':3,'settings':{'radius_logarithmic':{'base_value':0,'inputs':{}},'opaque':{'base_value':0.4,'inputs':{}},'dabs_per_actual_radius':{'base_value':1,'inputs':{}}}}");
    [newCanvas,mybCompile,settings,setBrushStyle] if (!newCanvas(2112,80) || !mybCompile(settings) || !setBrushStyle(0)) { [] return 451; }
    [myb] myb[0] = 1;
    [setSmoothLevel] setSmoothLevel(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [setPressureCurve] setPressureCurve(0);
    [mybTrace] if (!mybTrace(2048)) { [] return 452; }
    [mybImage] var stroke = mybImage();
    [paintUndo,mybTrace,msg1,stroke,mybImage] if (!paintUndo() || !mybTrace(1) || !msg1(stroke,"isEqualToData:",mybImage()) || !paintUndo()) { [] return 453; }
    [newCanvas,mybDiagonal] if (!newCanvas(2048,1040) || !mybDiagonal(960)) { [] return 456; }
    [mybImage] stroke = mybImage();
    [paintUndo,mybDiagonal,msg1,stroke,mybImage] if (!paintUndo() || !mybDiagonal(1) || !msg1(stroke,"isEqualToData:",mybImage()) || !paintUndo()) { [] return 457; }
    [mybTable] mybTable[19*388] = 1966080;
    [dynEvent] dynEvent(256,0,0,0,1000000,1);
    [paintDown] paintDown(50,40,8,0,100,0);
    [sprayActive,sprayTick] if (!sprayActive() || sprayTick(1000000000) || !sprayTick(1033333333)) { [] return 454; }
    [mybAlpha] var alpha = mybAlpha(50,40);
    [alpha,sprayTick,mybAlpha,paintUp,sprayActive,paintUndo] if (!alpha || !sprayTick(1066666666) || mybAlpha(50,40)<=alpha ||
        !paintUp() || sprayActive() || !paintUndo() || mybAlpha(50,40)) { [] return 455; }
    [] return 0;
}
