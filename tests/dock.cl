unverified proc clickWorkspace(tag) uses [msg,msg1,dockItems,eventAction,refreshBrushMenu] {
    [msg,dockItems,tag] var group = msg(dockItems[tag==19 ? 3 : 0],"menu");
    [msg1,group,tag] var index = msg1(group,"indexOfItemWithTag:",tag);
    [group,index] if (!group || index<0) { [] return 0; }
    [msg1,group,index] msg1(group,"performActionForItemAtIndex:",index);
    [eventAction] if (eventAction(960,620)!=1) { [] return 0; }
    [refreshBrushMenu] return refreshBrushMenu();
}
unverified proc checkDockPreferences(defaults) uses [msg,msg1,msg2,ns,controlInit,paintInit,state,blendPopup,dockItems,clickWorkspace,dockLeft,dockRight,dockSide,dockShown,dockFold,dockFolded,dockProfile,storeBrushSettings,readBrushSettings,paintDirty,projectDirty] {
    [controlInit,paintInit] controlInit(paintInit(),960,620);
    [state] state[10] = 9;
    [blendPopup] blendPopup[0] = 1;
    [clickWorkspace,state,blendPopup,msg,dockItems,dockShown] if (!clickWorkspace(331) || state[10] || blendPopup[0] ||
        msg(dockItems[0],"state") || dockShown(0) || msg(dockItems[1],"state")!=1) { [] return 10; }
    [clickWorkspace,dockLeft,dockRight] if (!clickWorkspace(332) || !clickWorkspace(333) ||
        dockLeft()!=52 || dockRight()) { [] return 11; }
    [clickWorkspace,dockLeft,dockRight,dockSide] if (!clickWorkspace(334) || dockLeft()!=300 || dockRight() ||
        !dockSide(0) || !dockSide(1) || !dockSide(2)) { [] return 12; }
    [clickWorkspace,state,msg,dockItems] if (!clickWorkspace(19) || state[14]!=1 || msg(dockItems[3],"state")!=1) { [] return 13; }
    [state] var x = state[5]; [state] var z = state[4];
    [clickWorkspace,dockLeft,dockRight,dockSide,state,x,z] if (!clickWorkspace(335) || dockLeft()!=300 || dockRight()!=248 ||
        !dockSide(0) || !dockSide(1) || dockSide(2) || state[5]!=x || state[4]!=z || !state[14]) { [] return 14; }
    [clickWorkspace,state,msg,dockItems] if (!clickWorkspace(19) || state[14] || msg(dockItems[3],"state")!=0) { [] return 15; }
    [clickWorkspace,dockFold,storeBrushSettings,defaults] if (!clickWorkspace(332) || !dockFold(0) || !storeBrushSettings(defaults)) { [] return 16; }
    [dockProfile] var packed = dockProfile();
    [clickWorkspace,dockShown,dockFolded,dockRight,dockLeft] if (!clickWorkspace(336) || !dockShown(1) ||
        dockFolded(0) || dockLeft()!=52 || dockRight()!=248) { [] return 17; }
    [readBrushSettings,defaults,dockProfile,packed] if (!readBrushSettings(defaults) || dockProfile()!=packed) { [] return 18; }
    [msg1,defaults,ns] msg1(defaults,"removeObjectForKey:",ns("KritaCL.Brush.v1"));
    [clickWorkspace,readBrushSettings,defaults,dockProfile,packed] if (!clickWorkspace(336) ||
        readBrushSettings(defaults) || dockProfile()!=packed) { [] return 19; }
    [msg2,defaults,ns] msg2(defaults,"setInteger:forKey:",-900,ns("KritaCL.Dock.v1"));
    [readBrushSettings,defaults,dockProfile,packed] if (readBrushSettings(defaults) || dockProfile()!=packed) { [] return 20; }
    [paintDirty,projectDirty] if (paintDirty() || projectDirty()) { [] return 21; }
    [] return 0;
}

// Replay through the application's pointer dispatcher, including presses
// which are consumed by a popup or captured by a different panel.
unverified proc dockPoint(kind,x,y) uses [workspacePointer] {
    [workspacePointer,kind,x,y] return workspacePointer(kind,0,x,y,900,580,256);
}
unverified proc checkDockCapture() uses [dockReset,controlInit,paintInit,state,dockPoint,dockProfile,dockSide,dockY,dockShown,dockFolded,paintDirty,projectDirty,cancelDock,controlZoom,dockCommand,keyEvent] {
    [dockReset] dockReset();
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [dockProfile] var baseline = dockProfile();
    [dockPoint,state,dockProfile,baseline] if (!dockPoint(1,662,77) || state[10]!=9 ||
        !dockPoint(6,450,160) || !dockPoint(2,450,160) || state[10] ||
        dockProfile()!=baseline || state[4]!=48) { [] return 921; }
    [dockPoint,cancelDock,dockProfile,baseline] if (!dockPoint(1,662,77) || !dockPoint(6,95,100) ||
        !cancelDock() || dockPoint(2,95,100) || dockProfile()!=baseline) { [] return 922; }
    // Move color to the empty left column, test fit, hue and dead space.
    [dockPoint,dockSide,dockY,state] if (!dockPoint(1,685,77) || !dockPoint(6,450,250) ||
        !dockPoint(2,92,133) || !dockSide(0) || dockY(1,580)!=56 || state[10] ||
        state[4]!=27 || state[5]!=314) { [] return 923; }
    [dockPoint,state] if (!dockPoint(1,75,300) || state[1]!=16777215 || !dockPoint(1,262,190) || !dockPoint(2,262,190) ||
        state[1]!=16711680 || !dockPoint(1,185,389) || state[10]) { [] return 924; }
    // Put brushes above color. The earlier spot is no longer the wheel center.
    [dockPoint,dockSide,dockY,state] if (!dockPoint(1,662,65) || !dockPoint(2,102,84) ||
        !dockSide(1) || dockY(1,580)!=56 || dockY(0,580)!=134 ||
        !dockPoint(1,160,65) || state[26]!=2 || !dockPoint(1,100,104) || state[26]!=2) { [] return 925; }
    [dockPoint,state] if (!dockPoint(1,75,378) || state[1]!=16777215 || !dockPoint(1,262,268) || !dockPoint(2,262,268) || state[1]!=16711680) { [] return 926; }
    // A short click folds. Releasing over the canvas cannot close a panel.
    [dockPoint,dockFolded,dockY,dockShown] if (!dockPoint(1,62,65) || !dockPoint(2,63,67) ||
        !dockFolded(1) || dockY(0,580)!=86 || !dockPoint(1,278,70) ||
        !dockPoint(2,455,270) || !dockShown(1) || !dockPoint(1,278,70) ||
        !dockPoint(2,278,70) || dockShown(1) || dockY(0,580)!=56) { [] return 927; }
    [dockCommand,dockFolded,dockPoint] if (!dockCommand(332,900,580) || !dockFolded(1) ||
        !dockPoint(1,93,72) || !dockPoint(2,93,72) || dockFolded(1)) { [] return 928; }
    // Manual zoom must preserve the same pixel at the pane center.
    [controlZoom,state] if (!controlZoom(900,580,100) || state[5]!= -124) { [] return 929; }
    [dockCommand,state,keyEvent] if (!dockCommand(334,900,580) || state[4]!=100 || state[5] ||
        !keyEvent(48,0,900,580) || !state[14] || state[5]!= -150 ||
        !keyEvent(48,0,900,580) || state[5] || !dockCommand(336,900,580) || state[5]!= -248) { [] return 930; }
    [paintDirty,projectDirty] if (paintDirty() || projectDirty()) { [] return 931; }
    [] return 0;
}

unverified proc checkDockLayers() uses [controlInit,paintInit,dockPoint,dockY,dockSide,blendPopup,layerMode,layerOpacity,layerCount,layerAdd,layerActive,scrollZoom,state,uiLayerOffset,uiLayerRows,stripTop,stripClick,timeline,dockCommand,stripWidth,stripX] {
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    // Reorder in the right stack, then move the layer panel to the left.
    [dockPoint,dockY] if (!dockPoint(1,662,410) || !dockPoint(2,704,70) ||
        dockY(2,580)!=56 || dockY(0,580)!=215 || dockY(1,580)!=476) { [] return 932; }
    [dockPoint,dockSide,dockY] if (!dockPoint(1,662,71) || !dockPoint(2,66,173) ||
        !dockSide(2) || dockY(2,580)!=56 || dockY(0,580)!=56) { [] return 933; }
    [dockPoint,blendPopup,layerMode] if (!dockPoint(1,200,137) || !blendPopup[0] ||
        !dockPoint(1,207,105) || blendPopup[0] || layerMode(0)!=1) { [] return 934; }
    [dockPoint,layerOpacity] if (!dockPoint(1,215,100) || !dockPoint(6,140,100) ||
        !dockPoint(2,167,100) || layerOpacity(0)!=33) { [] return 935; }
    [layerCount] while (layerCount()<12) { [layerAdd] if (!layerAdd()) { [] return 936; } }
    [uiLayerRows,uiLayerOffset,scrollZoom,layerActive,state] if (uiLayerRows(580)!=10 || uiLayerOffset(580) ||
        !scrollZoom(-1,154,420,900,580) || uiLayerOffset(580)!=1 || layerActive()!=11 || state[4]!=27) { [] return 937; }
    [timeline] timeline[0] = 1;
    [stripTop,stripWidth,stripX] if (stripTop(900,580)!=463 || stripWidth(900)!=352 || stripX(900)!=300) { [] return 938; }
    [stripClick,layerActive] if (!stripClick(355,482,900,580) || layerActive() ||
        !stripClick(630,482,900,580) || layerActive()!=11 || stripClick(295,482,900,580)) { [] return 939; }
    [stripClick,timeline] if (!stripClick(632,529,900,580) || timeline[0]) { [] return 940; }
    [dockCommand] dockCommand(336,900,580);
    [] return 0;
}

// Exercise fractional fit, rotated pan retention and both sides of
// the compact timeline breakpoint at Retina backing resolution.
unverified proc checkDockProjection() uses [paintInit,createCanvas,controlInit,state,controlZoom,positionCanvas,dockMove,dockToggle,dockReframe,dockReset,togglePanels,stripTop,stripY,stripWidth,stripX,layerAdd,layerActive,stripClick,timeline,layerCount,drawTimeline,beginUI,finishUI,changeCelHold,scrollZoom,viewSample,setViewAngle,controlResize,fitPercent,projectDirty,cursorInside] {
    [dockReset] dockReset();
    [createCanvas] if (createCanvas(1200,800,1)!=1) { [] return 953; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [state] if (state[4]!=48 || state[5]!=64 || state[6]!=113) { [] return 954; }
    [dockMove,dockReframe,state,stripTop,stripY,stripWidth,stripX] if (!dockMove(0,1,-1) || !dockReframe(900,580,52,248) ||
        state[4]!=27 || state[5]!=314 || state[6]!=197 || stripTop(900,580)!=463 || stripY(580)!=503 ||
        stripWidth(900)!=352 || stripX(900)!=300) { [] return 955; }
    [togglePanels,state] if (!togglePanels(900,580) || !state[14] || state[4]!=69 || state[5]!=36 ||
        !togglePanels(900,580) || state[14] || state[4]!=27 || state[5]!=314) { [] return 956; }
    [controlZoom,positionCanvas,setViewAngle] if (!controlZoom(900,580,175) ||
        !positionCanvas(900,580,-500,-400) || !setViewAngle(33,900,580)) { [] return 957; }
    [viewSample] var x = viewSample(476,305,0);
    [viewSample] var y = viewSample(476,305,1);
    [dockMove,dockReframe,state,x,y,viewSample] if (!dockMove(1,1,-1) || !dockMove(2,1,-1) || !dockReframe(900,580,300,248) ||
        state[4]!=175 || viewSample(600,305,0)!=x || viewSample(600,305,1)!=y) { [] return 958; }
    [scrollZoom,state] if (scrollZoom(3,251,450,900,580) || state[4]!=175) { [] return 959; }
    [togglePanels,viewSample,x,y,state] if (!togglePanels(900,580) || viewSample(450,290,0)!=x ||
        viewSample(450,290,1)!=y || !togglePanels(900,580) || viewSample(600,305,0)!=x || viewSample(600,305,1)!=y ||
        state[4]!=175) { [] return 960; }
    [controlResize,state,fitPercent,dockToggle,dockReframe] if (!controlResize(900,580) || !dockToggle(0) ||
        !dockToggle(1) || !dockToggle(2) || !dockReframe(900,580,300,0) || state[4]!=fitPercent(900,580,1) ||
        state[5]!=(952-state[7])/2) { [] return 961; }
    [projectDirty] if (projectDirty()) { [] return 962; }
    [dockReset,dockMove,dockReframe] if (!dockReset() || !dockMove(2,1,-1) || !dockReframe(900,580,52,0)) { [] return 963; }
    [layerCount] while (layerCount()<12) { [layerAdd] if (!layerAdd()) { [] return 964; } }
    [changeCelHold] changeCelHold(240);
    [timeline] timeline[0] = 1;
    [cursorInside] if (cursorInside(476,470,900,580)) { [] return 965; }
    [] var width = 900;
    [width] while (width<=1200) {
        [beginUI,width] if (!beginUI(width,580,2)) { [] return 966; }
        [drawTimeline,width] drawTimeline(width,580);
        [finishUI] if (!finishUI()) { [] return 967; }
        [stripWidth,width] var span = stripWidth(width);
        [stripX,width,span] var pos = stripX(width)+(span<579 ? 44 : 151);
        [span] var pitch = (span-(span<579 ? 52 : 339))/12;
        [] var i = 0;
        [i] while (i<12) {
            [stripClick,pos,i,pitch,stripTop,width,layerActive] if (!stripClick(pos+i*pitch+pitch/2,stripTop(width,580)+19,width,580) ||
                layerActive()!=i) { [] return 968; }
            [i] i = i+1;
        }
        [width] width = width==900 ? 1126 : width==1126 ? 1127 : width+73;
    }
    [] return 0;
}

unverified proc testDock() uses [checkLongTimeline,cocoaInit,classOf,msg,msg1,host,installMenu,graphicsInit,paintInit,checkDockGeometry,checkDockPreferences,checkDockCapture,checkDockLayers,checkDockProjection,put,num,createCanvasPreset,docWidth,docHeight,docXRes,docYRes,transparentPaper,docTiles,dockReset,controlInit,state] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [classOf,msg] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,classOf,msg] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [installMenu,graphicsInit,paintInit] if (!installMenu() || !graphicsInit() || !paintInit()) { [] return 2; }
    [msg,classOf] var name = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [name] if (!name) { [] return 3; }
    [msg,msg1,classOf,name] var defaults = msg1(msg(classOf("NSUserDefaults"),"alloc"),"initWithSuiteName:",name);
    [checkDockGeometry] var status = checkDockGeometry();
    [status] if (!status) { [checkDockPreferences,defaults] status = checkDockPreferences(defaults); }
    [msg1,defaults,name] msg1(defaults,"removePersistentDomainForName:",name);
    [msg,defaults] msg(defaults,"release");
    [status] if (!status) { [checkDockCapture] status = checkDockCapture(); }
    [status] if (!status) { [checkDockLayers] status = checkDockLayers(); }
    [status] if (!status) { [checkDockProjection] status = checkDockProjection(); }
    [status] if (!status) { [checkLongTimeline] status = checkLongTimeline(); }
    [status] if (!status) {
        [dockReset] dockReset();
        [createCanvasPreset,docWidth,docHeight,docXRes,docYRes,transparentPaper,docTiles] if (
            createCanvasPreset(4,0)!=1 || docWidth()!=4961 || docHeight()!=3508 ||
            docTiles()!=4290 || docXRes()!=300000 || docYRes()!=300000 || transparentPaper() ||
            createCanvasPreset(6,0)!= -1 || createCanvasPreset(3,2)!= -1 || docWidth()!=4961) {
            [] status = 981;
        }
        [controlInit,paintInit] controlInit(paintInit(),900,580);
        [state] if (state[4]!=11 || state[7]!=546 || state[8]!=386) { [] status = 982; }
    }
    [msg,pool] msg(pool,"drain");
    [status] if (status) { [put] put("Dock failure "); [num,status] num(status); [put] put("\n"); }
    else { [put] put("Dock layout, menus, capture, layer controls, narrow timeline and preferences OK\n"); }
    [status] return status;
}

// A filter above cel 12 gives the thirteenth card a different layer
// index. Selecting that card must never trigger the loop command.
unverified proc checkLongTimeline() uses [dockReset,dockMove,createCanvas,controlInit,paintInit,layerCount,layerAdd,layerSelect,changeCelHold,adjustAdd,celCount,timeline,timelineCommand,layerActive,menuCommand,checkStripPages] {
    [dockReset] dockReset();
    [dockMove,createCanvas] if (!dockMove(2,1,-1) || createCanvas(23,19,1)!=1) { [] return 969; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [layerCount] while (layerCount()<100) {
        [layerAdd] if (!layerAdd()) { [] return 970; }
    }
    [changeCelHold,layerSelect,adjustAdd,celCount,layerCount] if (!changeCelHold(240) ||
        !layerSelect(11) || !adjustAdd(2,0,0,0) || celCount()!=100 || layerCount()!=101) { [] return 971; }
    [timeline] timeline[8] = 0;
    [timelineCommand,layerActive,timeline,menuCommand] if (!timelineCommand(22) || layerActive()!=13 || timeline[8] ||
        !menuCommand(187,900,580) || !timeline[8] || layerActive()!=13 || !menuCommand(187,900,580) || timeline[8]) { [] return 972; }
    [] var w = 900;
    [w] while (w<=1200) {
        [checkStripPages,w] var error = checkStripPages(w);
        [error] if (error) { [error] return error; }
        [w] w = w==900 ? 1126 : w==1126 ? 1127 : w+73;
    }
    [] return 0;
}

unverified proc checkStripPages(w) uses [layerSelect,stripWidth,stripX,stripTop,stripColumns,stripPitch,stripClick,stripPage,layerActive,timeline,beginUI,drawTimeline,finishUI] {
    [layerSelect] layerSelect(0);
    [stripWidth,w] var width = stripWidth(w);
    [stripX,w,width] var x = stripX(w)+(width<579 ? 44 : 151);
    [stripTop,w] var y = stripTop(w,580)+20;
    [x,width] var next = x+width-(width<579 ? 52 : 339)-11;
    [stripColumns,width] var columns = stripColumns(width);
    [stripPitch,width] var pitch = stripPitch(width);
    [columns,pitch] if (columns<1 || columns>=13 || pitch<34) { [] return 973; }
    [] var i = 0;
    [i] while (i<100) {
        [i,columns] if (i && i%columns==0) {
            [stripClick,next,y,w,stripPage,columns,i] if (!stripClick(next,y,w,580) || stripPage(columns)!=i) { [] return 974; }
        }
        [x,i,columns,pitch] var point = x+22+(i%columns)*pitch+pitch/2;
        [stripClick,point,y,w,layerActive,i,timeline] if (!stripClick(point,y,w,580) ||
            layerActive()!=i+(i>=12) || timeline[8] || !timeline[0]) { [] return 975; }
        [i] i = i+1;
    }
    [stripClick,next,y,w,layerActive] if (!stripClick(next,y,w,580) || layerActive()!=100) { [] return 976; }
    [beginUI,w] if (!beginUI(w,580,2)) { [] return 977; }
    [drawTimeline,w] drawTimeline(w,580);
    [finishUI] if (!finishUI()) { [] return 978; }
    [stripPage,columns] var start = stripPage(columns);
    [start] while (start>0) {
        [stripClick,x,y,w,stripPage,columns,start] if (!stripClick(x+11,y,w,580) || stripPage(columns)!=start-columns) { [] return 979; }
        [start,columns] start = start-columns;
    }
    [stripClick,x,y,w,stripPage,columns,timeline] if (!stripClick(x+11,y,w,580) || stripPage(columns) || timeline[8]) { [] return 980; }
    [] return 0;
}
