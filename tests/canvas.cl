// Three reordered planes, a hidden mask, opacity, group, lock, cel
// timing and name. Every pixel is independently identifiable after ORA.
unverified proc canvasFixture() uses [createCanvas,afterOpen,layerAdd,layerShift,bindMask,layerToggle,layerToggleLock,layerSetOpacity,installCelHold,renameLayer,ns,assignGroup,store32,layerPointer,canvasRetag,layerTile,docTiles,vectorAdd,enterVectorEdit] {
    [createCanvas] if (createCanvas(139,73,1)!=1) { [] return 0; }
    [afterOpen] afterOpen(9,950,650);
    [layerAdd,layerShift,bindMask,layerToggle,layerToggleLock,layerSetOpacity] if (!layerAdd() ||
        !bindMask(0) || !layerToggle(0) || !layerShift(-1) || !layerToggleLock(0) || !layerSetOpacity(65)) { [] return 0; }
    [renameLayer,ns,assignGroup,installCelHold] if (!renameLayer(ns("遮罩測試")) || !assignGroup(2) || !installCelHold(0,17)) { [] return 0; }
    [layerAdd] if (!layerAdd()) { [] return 0; }
    [] var i = 0;
    [i] while (i<3) {
        [layerPointer,i] var ptr = layerPointer(i);
        [] var p = 0;
        [p] while (p<139*73) {
            [store32,ptr,p,i] store32(ptr,p*4,4278190080+i*65536+p);
            [p] p = p+1;
        }
        [i] i = i+1;
    }
    [canvasRetag] canvasRetag();
    [] i = 0;
    [i,docTiles] while (i<docTiles()) {
        [layerTile,i] layerTile(i);
        [i] i = i+1;
    }
    [vectorAdd,enterVectorEdit] return vectorAdd(8,3,1,73,52,0,255,90) && enterVectorEdit();
}

unverified proc canvasMatches(stage) uses [layerPointer,layerCount,layerVisible,layerLock,layerMask,layerGroup,layerOpacity,layerActive,celHold,layerName,msg1,ns,transparentPaper,docWidth,docHeight,load32,state,vectorGet] {
    [stage] var w = stage==0 ? 139 : stage==1 ? 67 : 148;
    [stage] var h = stage==0 ? 73 : stage==1 ? 51 : 90;
    [stage] var dx = stage==2 ? 40 : 0;
    [stage] var dy = stage==2 ? 19 : 0;
    [docWidth,docHeight,w,h,layerCount,layerActive,transparentPaper] if (docWidth()!=w || docHeight()!=h ||
        layerCount()!=3 || layerActive()!=1 || !transparentPaper()) { [] return 0; }
    [layerVisible,layerLock,layerMask,layerGroup,layerOpacity,celHold,msg1,layerName,ns] if (layerVisible(2) ||
        !layerLock(0) || layerMask(0)!=3 || layerGroup(0)!=2 || layerOpacity(0)!=65 ||
        celHold(0)!=17 || !msg1(layerName(0),"isEqualToString:",ns("遮罩測試"))) { [] return 0; }
    [vectorGet,stage,dx,dy] if (vectorGet(0,1)!=(stage ? dx-6 : 3) || vectorGet(0,2)!=(stage ? dy-4 : 1)) { [] return 0; }
    [] var i = 0;
    [i] while (i<3) {
        [layerPointer,i] var ptr = layerPointer(i);
        [] var p = 0;
        [p,w,h] while (p<w*h) {
            [p,w,dx] var x = p%w-dx;
            [p,w,dy] var y = p/w-dy;
            [] var expected = 0;
            [x,y,stage] if (!stage || (x>=0 && y>=0 && x<67 && y<51)) {
                [i,x,y,stage] expected = 4278190080+i*65536+x+y*139+(stage ? 9+5*139 : 0);
            }
            [load32,ptr,p,expected,i,state] if (load32(ptr,p*4)!=expected || (i==1 && load32(state[9],p*4)!=expected)) { [] return 0; }
            [p] p = p+1;
        }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc checkCanvasStack(url) uses [canvasFixture,canvasMatches,paintSaved,vectorSaved,markProjectSaved,projectDirty,paintUndo,paintRedo,layerPointer,selectEllipse,selectionContains,selection,cropCanvas,canvasChange,canvasPlacement,layerAdd,paintDown,paintUp,saveORA,loadORA,canvasBook,canvasTransform,historyCursor,revision,stackInfo,layerSlot] {
    [canvasFixture,canvasMatches] if (!canvasFixture() || !canvasMatches(0)) { [] return 320; }
    [paintSaved] paintSaved();
    [vectorSaved] vectorSaved();
    [markProjectSaved] markProjectSaved();
    [layerPointer] var ptr = layerPointer(1);
    [revision] var before = revision[0];
    [historyCursor] var head = historyCursor[0];
    [cropCanvas,canvasChange,canvasTransform] if (cropCanvas() || canvasChange(0,1,1,0) || canvasChange(139,73,2,0) ||
        canvasChange(4096,2305,1,0) || canvasChange(2,3,0,0) || canvasChange(2,1,3,0) || canvasTransform(8)) { [] return 321; }
    // A stale mask reference must also abort after the staging allocation.
    [layerSlot] var maskCell = 3026+layerSlot(0);
    [stackInfo,maskCell] var saved = stackInfo[maskCell];
    [stackInfo,maskCell] stackInfo[maskCell] = 12;
    [canvasTransform] var invalid = canvasTransform(7);
    [stackInfo,maskCell,saved] stackInfo[maskCell] = saved;
    // Two logical layers may not take ownership of the same directory.
    [stackInfo] var second = stackInfo[3];
    [stackInfo] stackInfo[3] = stackInfo[2];
    [canvasTransform] var duplicate = canvasTransform(7);
    [stackInfo,second] stackInfo[3] = second;
    [duplicate] if (duplicate) { [] return 322; }
    [invalid,canvasBook,projectDirty,historyCursor,head,revision,before,canvasMatches] if (invalid || canvasBook[12] || canvasBook[13] ||
        projectDirty() || historyCursor[0]!=head || revision[0]!=before || !canvasMatches(0)) { [] return 322; }
    [selectEllipse,cropCanvas,selection,projectDirty,canvasMatches] if (!selectEllipse(75,55,9,5) || !cropCanvas() ||
        selection[0] || !projectDirty() || !canvasMatches(1)) { [] return 323; }
    [canvasChange,canvasPlacement,canvasMatches,ptr,layerPointer] if (!canvasChange(148,90,0,canvasPlacement(67,51,148,90,4)) ||
        !canvasMatches(2) || layerPointer(1)!=ptr) { [] return 324; }
    [layerAdd,paintDown,paintUp,paintUndo,canvasMatches] if (!layerAdd() || !paintDown(1,1,4,255,100,0) || !paintUp() ||
        !paintUndo() || !paintUndo() || !canvasMatches(2) || !paintUndo() || !canvasMatches(1)) { [] return 325; }
    [selectEllipse,paintUndo,selection,selectionContains,projectDirty,canvasMatches] if (!selectEllipse(0,0,5,6) ||
        !paintUndo() || !selection[0] || !selection[5] || selectionContains(9,5) || !selectionContains(42,5) ||
        !selectionContains(75,30) || projectDirty() || !canvasMatches(0)) { [] return 326; }
    [paintRedo,canvasMatches,paintUndo] if (!paintRedo() || !canvasMatches(1) || !paintRedo() ||
        !canvasMatches(2) || !paintRedo() || !paintRedo() || !paintUndo() || !paintUndo() ||
        !paintUndo() || !canvasMatches(1)) { [] return 327; }
    [saveORA,loadORA,url,canvasMatches,canvasBook,paintUndo,projectDirty] if (!saveORA(url) || !loadORA(url) ||
        !canvasMatches(1) || canvasBook[13] || paintUndo() || projectDirty()) { [] return 328; }
    [] return 0;
}

unverified proc checkCanvasUndo() uses [createCanvas,afterOpen,vectorAdd,vectorMove,vectorGet,vectorCount,enterVectorEdit,canvasTransform,docWidth,docHeight,controlAction,paintRedo,paintUndo,canvasBook,paintDown,paintUp,historyCursor,load32,layerPointer,layerAdd,layerCount] {
    [createCanvas] if (createCanvas(21,13,1)!=1) { [] return 330; }
    [afterOpen] afterOpen(9,960,620);
    [enterVectorEdit,vectorAdd,canvasTransform,vectorMove,vectorGet] if (!vectorAdd(7,4,2,14,7,1,255,100) ||
        !enterVectorEdit() || !canvasTransform(3) || !vectorMove(1,0) || vectorGet(0,1)!=11) { [] return 331; }
    [controlAction,vectorGet,docWidth,docHeight] if (!controlAction(2,960,620) || vectorGet(0,1)!=10 || docWidth()!=13 ||
        !controlAction(2,960,620) || vectorGet(0,1)!=4 || docHeight()!=13) { [] return 332; }
    [controlAction,vectorCount,vectorGet,docWidth] if (!controlAction(2,960,620) || vectorCount() ||
        !controlAction(3,960,620) || vectorGet(0,1)!=4 || !controlAction(3,960,620) || docWidth()!=13 ||
        !controlAction(3,960,620) || vectorGet(0,1)!=11) { [] return 333; }
    [controlAction,vectorMove,paintRedo,docWidth,vectorGet] if (!controlAction(2,960,620) || !controlAction(2,960,620) ||
        !vectorMove(2,0) || paintRedo() || docWidth()!=21 || vectorGet(0,1)!=6) { [] return 334; }
    [paintDown,paintUp,canvasBook,paintRedo] if (!paintDown(3,4,1,16711680,100,0) || !paintUp() || canvasBook[13] || paintRedo()) { [] return 335; }
    [createCanvas] if (createCanvas(65,3,1)!=1) { [] return 336; }
    [afterOpen] afterOpen(9,960,620);
    [layerCount] while (layerCount()<12) {
        [layerAdd] if (!layerAdd()) { [] return 337; }
    }
    [paintDown,paintUp] if (!paintDown(1,1,1,16711680,100,0) || !paintUp()) { [] return 338; }
    [] var i = 0;
    [i] while (i<17) {
        [canvasTransform] if (!canvasTransform(3)) { [] return 339; }
        [i] i = i+1;
    }
    // Twelve directories, space charged for two padded tiles per layer
    // in either orientation and one full selection coverage map.
    [canvasBook,historyCursor,docWidth] if (canvasBook[13]!=12*(442368+12*2*16384+65*3+4) || historyCursor[1]!=12 || docWidth()!=3) { [] return 340; }
    [] i = 0;
    [i] while (i<12) {
        [paintUndo] if (!paintUndo()) { [] return 341; }
        [i] i = i+1;
    }
    [paintUndo,layerPointer,load32,docWidth,docHeight] if (paintUndo() || docWidth()!=3 || docHeight()!=65 ||
        load32(layerPointer(11),16)!=4294901760) { [] return 342; }
    [paintRedo,paintDown,paintUp,canvasBook] if (!paintRedo() || !paintDown(4,1,1,255,100,0) ||
        !paintUp() || canvasBook[13]!=442368+12*2*16384+65*3+4 || paintRedo()) { [] return 343; }
    [createCanvas,canvasBook] if (createCanvas(4096,1024,1)!=1 || canvasBook[13]) { [] return 344; }
    [afterOpen] afterOpen(9,960,620);
    [paintDown,paintUp,canvasTransform,load32,layerPointer,paintUndo] if (!paintDown(4095,1023,1,255,100,0) ||
        !paintUp() || !canvasTransform(3) || load32(layerPointer(0),4095*1024*4)!=4278190335 ||
        !paintUndo() || load32(layerPointer(0),4194303*4)!=4278190335) { [] return 345; }
    [] return 0;
}

// The first transformed layer and part of the second are already owned
// by the private row when tile allocation fails. The mask, selection,
// redo branch and existing document must all survive that rejection.
unverified proc checkCanvasTileRollback() uses [createCanvas,bucket,layerAdd,opacityCommand,opacityExit,selectBox,selectFeather,paintSaved,layerSetOpacity,paintUndo,paintRedo,layerSlot,selectMap,stackInfo,opacityState,historyCursor,revision,tileFailAfter,canvasTransform,canvasBook,docWidth,docHeight,load32,paper,tileCount,paintDirty,layerOpacity] {
    [createCanvas,bucket,layerAdd,opacityCommand,opacityExit] if (createCanvas(65,67,1)!=1 ||
        !bucket(0,0,16711680,100) || !layerAdd() || !bucket(0,0,255,100) ||
        !opacityCommand(0) || !opacityExit()) { [] return 350; }
    [selectBox,selectFeather,paintSaved,layerSetOpacity,paintUndo,tileCount] if (!selectBox(4,3,57,52) ||
        !selectFeather(2) || !paintSaved() || !layerSetOpacity(70) || !paintUndo() || tileCount()!=8) { [] return 351; }
    [layerSlot] var p = layerSlot(1);
    [selectMap] var selected = selectMap[0];
    [stackInfo,p] var mask = stackInfo[2468+p];
    [opacityState] var retained = opacityState[4];
    [historyCursor] var cursor = historyCursor[0];
    [revision] var before = revision[0];
    [tileFailAfter] tileFailAfter(5);
    [canvasTransform] var applied = canvasTransform(3);
    [tileFailAfter] tileFailAfter(-1);
    [applied,canvasBook,docWidth,docHeight,historyCursor,cursor,revision,before,paintDirty] if (applied ||
        canvasBook[12] || canvasBook[13] || docWidth()!=65 || docHeight()!=67 ||
        historyCursor[0]!=cursor || historyCursor[2]!=1 || revision[0]!=before || paintDirty()) { [] return 352; }
    [tileCount,load32,paper,selected,selectMap,mask,stackInfo,p,opacityState,retained] if (tileCount()!=8 ||
        load32(paper[0],4*(65*67-1))!=4278190335 || !selected || selectMap[0]!=selected ||
        !mask || stackInfo[2468+p]!=mask || opacityState[4]!=retained) { [] return 353; }
    [paintRedo,layerOpacity,paintUndo,canvasTransform,docWidth,docHeight] if (!paintRedo() ||
        layerOpacity(1)!=70 || !paintUndo() || !canvasTransform(3) || docWidth()!=67 || docHeight()!=65) { [] return 354; }
    // A committed size change can exchange its directories even when
    // further tile allocation would fail.
    [tileFailAfter] tileFailAfter(0);
    [paintUndo,stackInfo,p,mask,selectMap,selected,docWidth,paintRedo] var exchanged = paintUndo() &&
        stackInfo[2468+p]==mask && selectMap[0]==selected && docWidth()==65 && paintRedo() && docWidth()==67;
    [tileFailAfter] tileFailAfter(-1);
    [exchanged] return exchanged ? 0 : 355;
}

unverified proc testCanvas() uses [checkCanvasBudget,checkCanvasTileRollback,cocoaInit,msg,classOf,graphicsInit,paintInit,controlInit,msg1,msg2,ns,checkCanvasPixels,checkCanvasPanel,checkCanvasVectors,checkCanvasDeep,checkCanvasStack,checkCanvasUndo,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 1; }
    [controlInit,paintInit] controlInit(paintInit(),960,620);
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("ora"));
    [checkCanvasPixels] var status = checkCanvasPixels();
    [status] if (!status) { [checkCanvasPanel] status = checkCanvasPanel(); }
    [status] if (!status) { [checkCanvasVectors,url] status = checkCanvasVectors(url); }
    [status] if (!status) { [checkCanvasDeep,url] status = checkCanvasDeep(url); }
    [status] if (!status) { [checkCanvasStack,url] status = checkCanvasStack(url); }
    [status] if (!status) { [checkCanvasUndo] status = checkCanvasUndo(); }
    [status] if (!status) { [checkCanvasBudget] status = checkCanvasBudget(); }
    [status] if (!status) { [checkCanvasTileRollback] status = checkCanvasTileRollback(); }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("Canvas transforms, raw 16-bit, vectors, history and project round trip OK\n"); }
    else { [put] put("Canvas test failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}

// Account for a large oldest row without allocating hundreds of MiB in
// the test process. A preceding paint edit must be retired with that row.
unverified proc checkCanvasBudget() uses [createCanvas,afterOpen,paintDown,paintUp,canvasTransform,canvasBook,store64,historyCursor,paintUndo,paintRedo,docWidth,docHeight,layerPointer,load32] {
    [createCanvas] if (createCanvas(31,9,1)!=1) { [] return 346; }
    [afterOpen] afterOpen(9,960,620);
    [paintDown,paintUp,canvasTransform,canvasBook] if (!paintDown(3,2,1,255,100,0) || !paintUp() ||
        !canvasTransform(3) || !canvasBook[1]) { [] return 347; }
    [canvasBook,store64] store64(canvasBook[1]+32,503316480);
    [canvasBook] canvasBook[13] = 503316480;
    [paintDown,paintUp,canvasTransform,historyCursor,canvasBook] if (!paintDown(2,20,1,16711680,100,0) ||
        !paintUp() || !canvasTransform(4) || historyCursor[1]!=2 || canvasBook[1] ||
        canvasBook[13]!=442368+16384+31*9+4) { [] return 348; }
    [paintUndo,paintRedo,docWidth,docHeight,load32,layerPointer] if (!paintUndo() || !paintUndo() || paintUndo() ||
        docWidth()!=9 || docHeight()!=31 || load32(layerPointer(0),(3*9+6)*4)!=4278190335 ||
        !paintRedo() || !paintRedo() || docWidth()!=31 || docHeight()!=9) { [] return 349; }
    [] return 0;
}

// GUI-only smoke test. Dispatch real NSMenu actions through the delegate
// and present both sizes to Metal using a private, unsaved fixture.
unverified proc clickCanvasMenu(title,tag) uses [msg,msg1,host,ns,eventAction] {
    [msg,msg1,host,ns,title] var group = msg(msg1(msg(host[0],"mainMenu"),"itemWithTitle:",ns(title)),"submenu");
    [msg1,group,tag] var index = msg1(group,"indexOfItemWithTag:",tag);
    [group,index] if (!group || index<0) { [] return 0; }
    [msg1,group,index] msg1(group,"performActionForItemAtIndex:",index);
    [eventAction] return eventAction(960,620)==1;
}

unverified proc smokeBrushes(scale) uses [createCanvas,controlInit,paintInit,controlZoom,clickCanvasMenu,refreshBrushMenu,msg,brushItems,brushStyle,state,workspacePointer,advanceSpray,idleUntil,present,paintDirty,historyCursor] {
    [createCanvas] if (createCanvas(400,300,1)!=1) { [] return 0; }
    [controlInit,paintInit] controlInit(paintInit(),960,620);
    [controlZoom] controlZoom(960,620,100);
    [] var style = 5;
    [style] while (style<=10) {
        [clickCanvasMenu,style,brushStyle,state] if (!clickCanvasMenu("筆刷",(style>=8 ? 316 : 315)+style) ||
            brushStyle()!=style || state[26]!=(style>=8 ? 2 : 1) || state[3]) { [] return 0; }
        [refreshBrushMenu] refreshBrushMenu();
        [msg,brushItems,style] if (msg(brushItems[style+9],"state")!=1) { [] return 0; }
        [state,style] state[1] = style==5 ? 16711680 : 255;
        [workspacePointer] workspacePointer(1,0,382,325,960,620,256);
        [style] if (style==5) {
            [advanceSpray] if (advanceSpray(1,1) || advanceSpray(33333334,1)!=2) { [] return 0; }
            [idleUntil] idleUntil();
        }
        [workspacePointer,style] if (!workspacePointer(6,0,445,330,960,620,256) && style!=10) { [] return 0; }
        [present,scale,workspacePointer,historyCursor,style] if (!present(960,620,scale,1) || !workspacePointer(2,0,445,330,960,620,256) ||
            historyCursor[1]!=style-4) { [] return 0; }
        [style] style = style+1;
    }
    [paintDirty] if (!paintDirty()) { [] return 0; }
    [style] while (style>5) {
        [clickCanvasMenu] if (!clickCanvasMenu("編輯",12)) { [] return 0; }
        [style] style = style-1;
    }
    [paintDirty] return !paintDirty();
}

unverified proc smokeDock(scale) uses [workspacePointer,present,state,dockSide,timeline,paintDirty,dockY,controlResize,dockCommand] {
    [controlResize] controlResize(960,620);
    [workspacePointer,state,present,scale,dockSide] if (!workspacePointer(1,0,722,77,960,620,256) ||
        state[10]!=9 || workspacePointer(6,0,86,106,960,620,256)!=2 || !present(960,620,scale,0) ||
        workspacePointer(2,0,86,106,960,620,256)!=1 || !dockSide(0) || state[10]) { [] return 0; }
    [timeline] timeline[0] = 1;
    [present,scale,workspacePointer,dockY] if (!present(960,620,scale,1) || !workspacePointer(1,0,722,69,960,620,256) ||
        !workspacePointer(2,0,722,69,960,620,256) || dockY(2,620)!=86 || !present(960,620,scale,1)) { [] return 0; }
    [timeline] timeline[0] = 0;
    [paintDirty,dockCommand,present,scale] return !paintDirty() && dockCommand(336,960,620) && present(960,620,scale,1);
}

unverified proc smokeSelection(scale) uses [selectFeather,selectionWeight,refreshSelectionMenu,clickCanvasMenu,workspacePointer,selection,selectionContains,viewSample,present,keyEvent,paintDirty] {
    // The previous test left an empty 400 x 300 canvas. Select its whole
    // connected component, subtract a triangle, then inspect its inverse.
    [clickCanvasMenu,workspacePointer,selection,present,scale] if (!clickCanvasMenu("選取",373) ||
        !workspacePointer(1,0,380,320,960,620,256) || selection[5]!=2 || selection[3]!=399 ||
        !present(960,620,scale,1)) { [] return 0; }
    [clickCanvasMenu,workspacePointer,present,scale] if (!clickCanvasMenu("選取",377) ||
        !clickCanvasMenu("選取",372) || !workspacePointer(1,0,330,270,960,620,256) ||
        !workspacePointer(6,0,450,270,960,620,256) || !workspacePointer(6,0,330,390,960,620,256) ||
        !present(960,620,scale,1) || !workspacePointer(2,0,330,390,960,620,256)) { [] return 0; }
    [viewSample] var x = viewSample(355,295,0);
    [viewSample] var y = viewSample(355,295,1);
    [selectionContains,x,y,clickCanvasMenu,present,scale,selectFeather] if (selectionContains(x,y) ||
        !present(960,620,scale,1) || !clickCanvasMenu("選取",380) || !selectionContains(x,y) ||
        !selectFeather(65) || !present(960,620,scale,1)) { [] return 0; }
    [selectionWeight,x,y] var soft = selectionWeight(x,y);
    [refreshSelectionMenu] refreshSelectionMenu();
    [soft,clickCanvasMenu,selectionWeight,x,y] if (soft<1 || soft>254 || !clickCanvasMenu("選取",386) ||
        selectionWeight(x,y)!=255) { [] return 0; }
    [refreshSelectionMenu] refreshSelectionMenu();
    [soft,x,y,selectionWeight,clickCanvasMenu,paintDirty,keyEvent,present,scale] return clickCanvasMenu("選取",387) &&
        selectionWeight(x,y)==soft && !paintDirty() && keyEvent(11,0,960,620) && present(960,620,scale,1);
}

unverified proc smokeCanvas() uses [smokeSelection,smokeDock,smokeBrushes,viewAngle,keyEvent,keyReleased,workspacePointer,cursorMove,state,cocoaInit,msg,classOf,createWindow,graphicsInit,paintInit,controlInit,canvasFixture,selectEllipse,clickCanvasMenu,canvasMatches,host,dimension,present,docWidth,docHeight,put] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [createWindow,graphicsInit,paintInit] if (!createWindow(960,620) || !graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),960,620);
    [dimension,host] var scale = dimension(host[1],"backingScaleFactor",0);
    [canvasFixture,selectEllipse,clickCanvasMenu,canvasMatches] if (!canvasFixture() || !selectEllipse(9,5,75,55) ||
        !clickCanvasMenu("影像",302) || !canvasMatches(1)) { [] return 3; }
    [present,scale,clickCanvasMenu,docWidth,docHeight] if (!present(960,620,scale,1) || !clickCanvasMenu("影像",303) ||
        docWidth()!=51 || docHeight()!=67 || !present(960,620,scale,1)) { [] return 4; }
    [clickCanvasMenu,canvasMatches,present,scale] if (!clickCanvasMenu("編輯",12) || !canvasMatches(1) ||
        !clickCanvasMenu("編輯",12) || !canvasMatches(0) || !clickCanvasMenu("編輯",13) ||
        !canvasMatches(1) || !present(960,620,scale,1)) { [] return 5; }
    [clickCanvasMenu,viewAngle,canvasMatches,scale,present] if (!clickCanvasMenu("檢視",311) || viewAngle()!=15 ||
        !canvasMatches(1) || !present(960,620,scale,1) || !clickCanvasMenu("檢視",312) || viewAngle()) { [] return 6; }
    [keyEvent,workspacePointer,viewAngle,present,scale,keyReleased] if (!keyEvent(49,131072,960,620) ||
        !workspacePointer(1,131072,482,325,960,620,256) || !workspacePointer(6,131072,462,385,960,620,256) ||
        viewAngle()!=37 || !present(960,620,scale,1) || !workspacePointer(2,0,462,385,960,620,256) ||
        !keyReleased(49)) { [] return 7; }
    [keyEvent] keyEvent(11,0,960,620);
    [cursorMove] cursorMove(382,325,960,620);
    [workspacePointer,state,present,scale,canvasMatches] if (!workspacePointer(1,131072,382,325,960,620,256) ||
        !workspacePointer(6,0,452,325,960,620,256) || state[10]!=7 || !present(960,620,scale,1) ||
        !workspacePointer(2,0,452,325,960,620,256) || !canvasMatches(1)) { [] return 8; }
    [smokeBrushes,scale] if (!smokeBrushes(scale)) { [] return 9; }
    [smokeDock,scale] if (!smokeDock(scale)) { [] return 10; }
    [smokeSelection,scale] if (!smokeSelection(scale)) { [] return 11; }
    [msg,host] msg(host[1],"close");
    [msg,pool] msg(pool,"drain");
    [put] put("AppKit menus, crop, rotation, undo, redo, view gestures, six brush engines, panel drag, wand, lasso, feather, selection history and Metal OK\n");
    [] return 0;
}
