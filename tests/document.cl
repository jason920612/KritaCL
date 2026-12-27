// Full application, real paint engine, real on-disk archive, no UI mocks.
// Compare every byte of the reloaded planes and their flattened result.
unverified proc samePlane(a,b) uses [abiCall,symbol] {
    [a,b,abiCall,symbol] return a && b && !abiCall(symbol("memcmp"),a,b,3840000,0,0,0,0);
}

unverified proc testStackIO(url,saved) uses [paintDown,paintMove,paintUp,layerAdd,shapeDraw,layerSetOpacity,layerSetMode,layerToggleLock,layerToggle,layerSelect,layerShift,layerActive,layerCount,selectBox,filterLayer,copyMem,state,layerPointer,saveORA,paintSaved,paintDirty,paintUndo,paintRedo,fileOperation,loadORA,selection,layerOpacity,layerMode,layerLock,layerVisible,samePlane,nudge] {
    [paintDown,paintMove,paintUp] if (!paintDown(32,61,14,16711680,50,0) || !paintMove(91,98) || !paintUp()) { [] return 2; }
    [layerAdd,shapeDraw] if (!layerAdd() || !shapeDraw(8,32,72,70,115,0,255,100)) { [] return 3; }
    [layerSetOpacity,layerSetMode,layerToggleLock] if (!layerSetOpacity(43) || !layerSetMode(1) || !layerToggleLock(1)) { [] return 4; }
    [layerAdd,shapeDraw,layerToggle] if (!layerAdd() || !shapeDraw(9,60,68,91,119,3,65280,100) || !layerToggle(2)) { [] return 5; }
    [layerAdd,layerShift,layerActive] if (!layerAdd() || !layerShift(-1) || layerActive()!=2) { [] return 6; }
    [selectBox,shapeDraw,nudge] if (!selectBox(70,60,200,200) || !shapeDraw(7,65,55,100,99,6,255,100) ||
        !nudge(1,10)) { [] return 7; }
    [filterLayer,layerSelect,paintDirty] if (!filterLayer(0) || !layerSelect(1) || !paintDirty()) { [] return 8; }
    [] var i = 0;
    [i] while (i<4) {
        [copyMem,saved,i,layerPointer] copyMem(saved+3840000*i,layerPointer(i),3840000);
        [i] i = i+1;
    }
    [copyMem,saved,state] copyMem(saved+15360000,state[9],3840000);
    [saveORA,url,paintSaved,paintDirty] if (!saveORA(url) || !paintSaved() || paintDirty()) { [] return 9; }
    [paintUndo,paintDirty,paintRedo] if (!paintUndo() || !paintDirty() || !paintRedo() || paintDirty()) { [] return 10; }
    [fileOperation,layerCount,paintUndo,selection] if (fileOperation(9)!=1 || layerCount()!=1 || paintUndo() || selection[0]) { [] return 11; }
    [paintDown,paintUp] if (!paintDown(900,390,80,16711680,100,0) || !paintUp()) { [] return 12; }
    [loadORA,url,paintDirty,paintUndo,layerCount,layerActive] if (!loadORA(url) || paintDirty() || paintUndo() ||
        layerCount()!=4 || layerActive()!=1) { [] return 13; }
    [layerOpacity,layerMode,layerLock,layerVisible] if (layerOpacity(1)!=43 || layerMode(1)!=1 || !layerLock(1) ||
        layerVisible(3) || !layerVisible(2)) { [] return 14; }
    [] i = 0;
    [i] while (i<4) {
        [samePlane,saved,i,layerPointer] if (!samePlane(saved+3840000*i,layerPointer(i))) { [i] return 15+i; }
        [i] i = i+1;
    }
    [samePlane,saved,state] if (!samePlane(saved+15360000,state[9])) { [] return 19; }
    [] return 0;
}

unverified proc testDocument() uses [cocoaInit,msg,msg1,msg2,classOf,graphicsInit,paintInit,controlInit,memAlloc,memFree,ns,testStackIO,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 1; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [memAlloc] var ptr = memAlloc(19200000);
    [ptr] if (!ptr) { [] return 1; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("ora"));
    [testStackIO,url,ptr] var status = testStackIO(url,ptr);
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [memFree,ptr] memFree(ptr);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("Document round trip, history and pixel identity OK\n"); }
    else { [put] put("Document test failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}
