// The application entry point and window smoke tests are not linked
// into headless tools or file-format test executables.

// Exercise the actual window and Metal path, including the last pixel in
// the partial bottom tile. Keep this out of --smoke-open and example runs.
unverified proc smokeUHD(w,h,scale) uses [createCanvasPreset,docWidth,docHeight,controlZoom,positionCanvas,dockLeft,dockRight,state,load32,rasterOffset,workspacePointer,present,controlAction,paintUndo] {
    [createCanvasPreset,docWidth,docHeight,controlAction,w,h] if (createCanvasPreset(5,1)!=1 ||
        docWidth()!=7680 || docHeight()!=4320 || !controlAction(7,w,h)) { [] return 0; }
    [w,dockRight] var x = w-dockRight()-13;
    [h] var y = h-39;
    [rasterOffset] var last = rasterOffset(7679,4319);
    [controlZoom,w,h,positionCanvas,x,y,state,load32,last] if (!controlZoom(w,h,100) ||
        !positionCanvas(w,h,x-7679,y-4319) || load32(state[9],last)) { [] return 0; }
    [workspacePointer,x,y,w,h,load32,state,last,present,scale] if (
        !workspacePointer(1,0,x,y,w,h,256) || !workspacePointer(2,0,x,y,w,h,256) ||
        load32(state[9],last)!=4278190080+state[1] || !present(w,h,scale,1)) { [] return 0; }
    // Fit must use the largest whole percentage within the dock margins.
    [w,dockLeft,dockRight] var zx = (w-dockLeft()-dockRight()-24)*100/7680;
    [h] var zy = (h-106)*100/4320;
    [paintUndo,load32,state,last,controlAction,w,h,zx,zy,dockLeft,dockRight,present,scale] return
        paintUndo() && !load32(state[9],last) && controlAction(7,w,h) &&
        state[4]==(zx<zy ? zx : zy) && state[5]>=dockLeft()+12 && state[6]>=68 &&
        state[5]+state[7]<=w-dockRight()-12 && state[6]+state[8]<=h-38 && present(w,h,scale,1);
}

// Drive a real brush gesture and the same save command as Command-S.
// Reject unsafe or unbound fixtures before any modal save path.
unverified proc smokeKraEdit(source,url,w,h,scale) uses [acceptFile,projectDirty,kraBound,projectFile,savedFileMatches,sameKraDestination,layerCount,layerActive,slotMap,layerSelect,docWidth,docHeight,present,state,viewSample,rasterOffset,load32,workspacePointer,kraEditRisks,fileCommand,kraCheckArchive,readProjectFile] {
    [projectDirty,acceptFile,url,w,h,kraBound,projectFile,savedFileMatches,sameKraDestination,source] if (
        projectDirty() || acceptFile(url,w,h)!=1 || projectDirty() || !kraBound() ||
        projectFile[0]!=url || projectFile[3] || !savedFileMatches() || sameKraDestination(source)) { [] return 0; }
    [layerCount,layerActive,slotMap,docWidth,docHeight,layerSelect,present,w,h,scale] if (
        layerCount()!=8 || layerActive()!=1 || !slotMap(1) || docWidth()!=1200 || docHeight()!=800 ||
        !layerSelect(7) || !present(w,h,scale,1)) { [] return 0; }
    [state] var x = state[5]+state[7]/2;
    [state] var y = state[6]+state[8]/2;
    [rasterOffset,viewSample,x,y] var pos = rasterOffset(viewSample(x,y,0),viewSample(x,y,1));
    [load32,state,pos] var before = load32(state[9],pos);
    [state,before] state[1] = before==4294902015 ? 65535 : 16711935;
    [state] var expected = 4278190080+state[1];
    [workspacePointer,x,y,w,h,projectDirty,load32,state,pos,expected,present,scale] if (
        !workspacePointer(1,0,x,y,w,h,256) || !workspacePointer(6,0,x+20,y,w,h,256) ||
        !workspacePointer(2,0,x+20,y,w,h,256) || !projectDirty() ||
        load32(state[9],pos)!=expected || !present(w,h,scale,1)) { [] return 0; }
    [kraBound,projectFile,url,kraEditRisks,savedFileMatches,fileCommand,projectDirty] if (
        !kraBound() || projectFile[0]!=url || projectFile[3] || kraEditRisks() || !savedFileMatches() ||
        fileCommand(7)!=1 || projectDirty() || !kraBound() || projectFile[0]!=url || !savedFileMatches()) { [] return 0; }
    // Check the on-disk MIME, XML and paint devices, then reload. Selection
    // of layer 7 after opening must come from the archive, not stale UI.
    [kraCheckArchive,readProjectFile,url,layerSelect,acceptFile,w,h,projectDirty] if (
        !kraCheckArchive(readProjectFile(url)) || !layerSelect(0) || projectDirty() ||
        acceptFile(url,w,h)!=1) { [] return 0; }
    [kraBound,projectFile,url,savedFileMatches,projectDirty,layerCount,layerActive,slotMap,load32,state,pos,expected,present,w,h,scale] return
        kraBound() && projectFile[0]==url && !projectFile[3] && savedFileMatches() && !projectDirty() &&
        layerCount()==8 && layerActive()==7 && slotMap(1) && load32(state[9],pos)==expected && present(w,h,scale,1);
}

unverified proc smokeKraSave(w,h,scale) uses [msg,msg1,msg2,msg3,msg4,classOf,ns,smokeKraEdit] {
    [msg,classOf] var files = msg(classOf("NSFileManager"),"defaultManager");
    [msg1,classOf,ns] var source = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/twilight.kra"));
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,files,token] var dir = msg1(msg(files,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg2,classOf,msg1,ns] var attrs = msg2(classOf("NSDictionary"),"dictionaryWithObject:forKey:",
        msg1(classOf("NSNumber"),"numberWithInteger:",448),ns("NSFilePosixPermissions"));
    [source,token,dir,attrs,msg4,files] if (!source || !token || !dir || !attrs ||
        !msg4(files,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",dir,0,attrs,0)) { [] return 0; }
    [msg1,dir,ns] var url = msg1(dir,"URLByAppendingPathComponent:",ns("test.kra"));
    [url,msg3,files,source,smokeKraEdit,w,h,scale] var ok = url &&
        msg3(files,"copyItemAtURL:toURL:error:",source,url,0) && smokeKraEdit(source,url,w,h,scale);
    [msg2,files,dir,ok] return msg2(files,"removeItemAtURL:error:",dir,0) && ok;
}

unverified proc runWindow(smoke) uses [smokeKraSave,smokeUHD,nargs,arg,readSwapSettings,swapTakeError,reportSwapError,readHistorySettings,historyWarning,tileState,statusTitle,rampEdit,rampKey,rampFinish,rampResolve,rampRelease,cancelRampDrag,curveNode,curveItem,pathCount,vectorCount,vectorHistoryCommand,curveStopDrag,fxApply,fxCancel,adjustKind,fxState,fxResolve,psdPanel,acceptFileMode,warpParameters,warpApply,paintUndo,paintRedo,warp,warpLatest,warpRelease,warpResolve,switchLanguage,english,oraIs,layerName,folderName,cancelDock,cancelSelectionGesture,sprayCapture,sprayActive,advanceSpray,cancelTurn,cancelSizeGesture,host,dimension,paintInit,controlInit,present,msg,classOf,msg4,dispatchInput,fileCommand,allowClose,eventAction,msg1,projectDirty,controlResize,warn,keyReleased,loadBrushProfile,saveBrushProfile,timeline,advanceFrame,clockNow,allowVectorReplace,refreshBrushMenu,queuedURL,pendingURLs,acceptFile,afterOpen,idleUntil,offerRecovery,draftTick,draftEnd,cursorHide,installCursorTracking,chooseDocument,opacityEditing,opacityUI,opacityPixels,layerActive,openExample,menuCommand,selectionWeight,canSelectUndo,layerCount,folderCount,folderParent,folderOf,kpSmoke,mybSmoke,docWidth,docHeight,projectFile,layerSlot,matteCount,matteEffectKind,matteDraftBegin,matteDraftIsCurrent,matteEffectValid,matteDraftSpec,matteDraftClose,matteAction,matteEnabled,put,matteTintOn,matteList,tintBeginEdit,tintRecolor,tintUpdate,revision,tintCommit,load32,paper,cloneLayerSource,sourceSpec,sourceAvailable,cloneLayerSet,generatedKind,linkedTrusted] {
    [host,dimension] var w = dimension(host[2],"bounds",2);
    [host,dimension] var h = dimension(host[2],"bounds",3);
    [host,dimension] var scale = dimension(host[1],"backingScaleFactor",0);
    [paintInit] var canvas = paintInit();
    [canvas] if (!canvas) { [] return 3; }
    [controlInit,canvas,w,h] controlInit(canvas,w,h);
    [installCursorTracking,host] installCursorTracking(host[2]);
    [smoke] if (smoke==16) {
        [menuCommand,w,h] var kites = menuCommand(509,w,h);
        [kites,openExample,w,h,docWidth,docHeight,layerCount,layerActive,projectFile,projectDirty,present,scale] if (kites!=53 || !openExample(kites,w,h) || docWidth()!=1152 || docHeight()!=768 ||
            layerCount()!=8 || layerActive()!=7 || projectFile[0] || projectDirty() || !present(w,h,scale,1)) { [] return 68; }
        [cloneLayerSource,sourceSpec,layerSlot,sourceAvailable,matteCount,linkedTrusted] if (cloneLayerSource(7)!=6 || !sourceSpec(layerSlot(0),3) || !sourceSpec(layerSlot(1),3) ||
            !sourceSpec(layerSlot(4),3) || !sourceSpec(layerSlot(2),2) || linkedTrusted(sourceSpec(layerSlot(2),2)) ||
            !sourceAvailable(5) || sourceAvailable(6) || matteCount(layerSlot(7))!=1) { [] return 69; }
        [cloneLayerSet,projectDirty,paintUndo,menuCommand,w,h,generatedKind,layerSlot,cloneLayerSource,projectFile] if (!cloneLayerSet(7,6,20,200,0) || !projectDirty() || !paintUndo() || projectDirty() ||
            !menuCommand(508,w,h) || generatedKind(layerSlot(7)) || !projectDirty() || !paintUndo() ||
            cloneLayerSource(7)!=6 || projectDirty() || projectFile[0]) { [] return 70; }
        [put] put("Carp in the Wind, preview, clone, bake and undo OK\n");
        [] return 0;
    }
    [smoke] if (smoke==15) {
        [menuCommand,w,h] var courier = menuCommand(495,w,h);
        [courier,openExample,w,h,docWidth,docHeight,layerCount,layerActive,projectFile,projectDirty,present,scale] if (courier!=52 || !openExample(courier,w,h) || docWidth()!=800 || docHeight()!=600 ||
            layerCount()!=1 || layerActive()!=0 || projectFile[0] || projectDirty() || !present(w,h,scale,1)) { [] return 64; }
        [layerSlot] var ink = layerSlot(0);
        [matteTintOn,matteList,ink] if (!matteTintOn(matteList(ink))) { [] return 65; }
        [tintBeginEdit,ink] var colors = tintBeginEdit(ink);
        [colors,tintRecolor,tintUpdate,revision,tintCommit,ink,projectDirty,load32,paper,paintUndo] if (!colors || tintRecolor(colors,368,91,4294932849,0)<=0 || !tintUpdate(colors,revision[0],0) ||
            !tintCommit(ink,colors) || !projectDirty() || load32(paper[0],4*(127*800+300))!=4294932849 ||
            !paintUndo() || projectDirty()) { [] return 66; }
        [menuCommand,w,h,layerCount,projectDirty,paintUndo,matteTintOn,matteList,layerSlot,projectFile] if (!menuCommand(494,w,h) || layerCount()!=2 || !projectDirty() || !paintUndo() ||
            layerCount()!=1 || !matteTintOn(matteList(layerSlot(0))) || projectDirty() || projectFile[0]) { [] return 67; }
        [put] put("Comet Courier, recolor, convert and undo OK\n");
        [] return 0;
    }
    [smoke] if (smoke==14) {
        [menuCommand,w,h] var postcard = menuCommand(491,w,h);
        [postcard,openExample,w,h,docWidth,docHeight,layerCount,layerActive,projectFile,projectDirty,present,scale] if (postcard!=51 || !openExample(postcard,w,h) || docWidth()!=1536 || docHeight()!=1080 ||
            layerCount()!=6 || layerActive()!=3 || projectFile[0] || projectDirty() || !present(w,h,scale,1)) { [] return 61; }
        [layerSlot] var cardSlot = layerSlot(3);
        [matteCount,cardSlot,matteEffectKind,matteDraftBegin,matteDraftIsCurrent,matteEffectValid,matteDraftSpec] if (matteCount(cardSlot)!=2 || matteEffectKind(cardSlot,0)!=1 || matteEffectKind(cardSlot,1)!=2 ||
            !matteDraftBegin(cardSlot,1,0) || !matteDraftIsCurrent() || !matteEffectValid(matteDraftSpec())) { [] return 62; }
        [matteDraftClose] matteDraftClose();
        [matteAction,cardSlot,projectDirty,present,w,h,scale,paintUndo,matteEnabled,projectFile] if (!matteAction(cardSlot,1,4,0) || !projectDirty() || !present(w,h,scale,1) ||
            !paintUndo() || !matteEnabled(cardSlot,1) || projectDirty() || projectFile[0]) { [] return 63; }
        [put] put("Postcard, editable filter and transform, display and undo OK\n");
        [] return 0;
    }
    [smoke] if (smoke==13) { [mybSmoke] return mybSmoke() ? 0 : 18; }
    [smoke] if (smoke==12) { [kpSmoke] return kpSmoke() ? 0 : 17; }
    [smoke] if (smoke==11) {
        [smokeKraSave,w,h,scale] if (!smokeKraSave(w,h,scale)) {
            [warn] warn("KRA save and reopen smoke test failed.\n");
            [] return 16;
        }
        [] return 0;
    }
    [] var startupScratch = 0;
    [smoke] if (!smoke) {
        [readHistorySettings,msg,classOf] readHistorySettings(msg(classOf("NSUserDefaults"),"standardUserDefaults"));
        [readSwapSettings,msg,classOf] readSwapSettings(msg(classOf("NSUserDefaults"),"standardUserDefaults"));
        [swapTakeError] startupScratch = swapTakeError();
        [loadBrushProfile] loadBrushProfile();
        [controlResize,w,h] controlResize(w,h);
    }
    [smoke,pendingURLs] if (!smoke && !pendingURLs()) {
        [offerRecovery] if (offerRecovery()) { [controlResize,w,h] controlResize(w,h); }
    }
    [pendingURLs] if (pendingURLs()) {
        [acceptFile,queuedURL,w,h] var loaded = acceptFile(queuedURL(),w,h);
        [smoke,loaded] if (smoke && loaded!=1) { [] return 5; }
    }
    [reportSwapError,startupScratch] reportSwapError(startupScratch);
    [smoke] if (smoke==6) {
        [english,openExample,w,h,layerName,folderName,folderOf,oraIs,projectDirty,opacityEditing,layerActive] if (!english() ||
            !openExample(19,w,h) || !oraIs(layerName(0),"Dusk") || !oraIs(folderName(folderOf(2)),"Peaks") || projectDirty() ||
            !openExample(42,w,h) || !oraIs(layerName(4),"Planet") || projectDirty() ||
            !openExample(43,w,h) || !oraIs(layerName(layerActive()),"Sky") || !opacityEditing() || projectDirty()) { [] return 10; }
    }
    [smoke] if (smoke==10) {
        [menuCommand,w,h] var lights = menuCommand(471,w,h);
        [lights,openExample,w,h,layerCount,layerActive,rampEdit,projectDirty,present,scale,rampKey,rampFinish,paintUndo,paintRedo,menuCommand] if (
            lights!=50 || !openExample(lights,w,h) || layerCount()!=10 || layerActive()!=0 || !rampEdit[0] ||
            projectDirty() || !present(w,h,scale,1) || rampEdit[13] || !rampKey(7,0,0) || !rampFinish(2) ||
            !projectDirty() || !paintUndo() || projectDirty() || !paintRedo() || !menuCommand(470,w,h) ||
            !rampFinish(0) || !paintUndo()) { [] return 14; }
    }
    [smoke] if (smoke==9) {
        [menuCommand,w,h] var crane = menuCommand(466,w,h);
        [crane,openExample,w,h,curveItem,vectorCount,pathCount,curveNode,present,scale,projectDirty,menuCommand,vectorHistoryCommand] if (
            crane!=49 || !openExample(crane,w,h) || vectorCount()!=94 || curveItem()!=93 || pathCount(93)!=4 ||
            curveNode()!=1 || projectDirty() || !present(w,h,scale,1) || !menuCommand(454,w,h) ||
            pathCount(93)!=5 || !projectDirty() || !present(w,h,scale,1) ||
            !vectorHistoryCommand(0) || pathCount(93)!=4 || projectDirty() || !vectorHistoryCommand(1) ||
            pathCount(93)!=5 || !vectorHistoryCommand(0) || !menuCommand(450,w,h) || !present(w,h,scale,1)) { [] return 13; }
    }
    [smoke] if (smoke==8) {
        [menuCommand,w,h] var sample = menuCommand(442,w,h);
        [sample,openExample,w,h,fxState,projectDirty,present,scale,fxApply,adjustKind,layerActive,paintUndo,paintRedo,menuCommand,fxCancel] if (
            sample!=48 || !openExample(sample,w,h) || fxState[0]!=1 || fxState[1]!=8 || projectDirty() ||
            !present(w,h,scale,1) || fxState[15] || !fxApply() || adjustKind(layerActive())!=8 ||
            !projectDirty() || !paintUndo() || projectDirty() || !paintRedo() || !menuCommand(441,w,h) ||
            fxState[0]!=2 || !present(w,h,scale,1) || !fxCancel() || !paintUndo()) { [] return 12; }
    }
    [smoke] if (smoke==7) {
        [menuCommand,w,h] var moons = menuCommand(421,w,h);
        [moons,openExample,w,h,warp,layerActive,canSelectUndo,projectDirty,warpParameters,present,scale,warpApply,paintUndo,paintRedo,selectionWeight] if (
            moons!=44 || !openExample(moons,w,h) || !warp[0] || layerActive()!=6 || canSelectUndo() ||
            projectDirty() || !warpParameters(346,346,-21,1890,979) || !present(w,h,scale,1) ||
            !warpApply() || !selectionWeight(945,490) || !projectDirty() || !paintUndo() || projectDirty() ||
            !selectionWeight(925,640) || selectionWeight(945,490) || !paintRedo()) { [] return 11; }
    }
    [smoke] if (smoke==2) {
        [openExample,w,h,layerCount,folderCount,folderParent,folderOf] if (!openExample(19,w,h) ||
            layerCount()!=9 || folderCount()!=3 || folderParent(folderOf(2))!=folderOf(5) || !folderOf(5)) { [] return 6; }
    }
    [smoke] if (smoke==3) {
        [openExample,w,h,layerCount,timeline,projectDirty] if (!openExample(39,w,h) ||
            layerCount()!=12 || !timeline[0] || timeline[2]!=12 || projectDirty()) { [] return 7; }
    }
    [smoke] if (smoke==4) {
        [menuCommand,w,h] var fixture = menuCommand(198,w,h);
        [fixture,openExample,w,h,layerCount,selectionWeight,canSelectUndo,projectDirty] if (fixture!=42 || !openExample(fixture,w,h) ||
            layerCount()!=8 || selectionWeight(600,400)!=0 || selectionWeight(600,175)<90 ||
            selectionWeight(600,175)>150 || canSelectUndo() || projectDirty()) { [] return 8; }
    }
    [smoke] if (smoke==5) {
        [menuCommand,w,h] var maskAction = menuCommand(199,w,h);
        [maskAction,openExample,w,h,layerCount,layerActive,opacityEditing,opacityUI,opacityPixels,present,scale,projectDirty] if (
            maskAction!=43 || !openExample(maskAction,w,h) || layerCount()!=8 || layerActive()!=1 ||
            !opacityEditing() || !opacityUI(12) || !opacityPixels() || !present(w,h,scale,1) ||
            !opacityUI(12) || opacityPixels() || projectDirty()) { [] return 9; }
    }
    [refreshBrushMenu] refreshBrushMenu();
    [present,w,h,scale] if (!present(w,h,scale,1)) { [warn] warn("Metal presentation failed.\n"); [] return 4; }
    [smoke,nargs,arg,smokeUHD,w,h,scale] if (smoke==1 && nargs()==2 && arg(1)=="--smoke" &&
        !smokeUHD(w,h,scale)) { [warn] warn("8K canvas smoke test failed.\n"); [] return 15; }
    [] var done = 0;
    [done] while (!done) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [msg4,host,smoke,idleUntil] var event = msg4(host[0],"nextEventMatchingMask:untilDate:inMode:dequeue:",-1,smoke ? 0 : idleUntil(),host[7],1);
        [warpLatest,event] event = warpLatest(event);
        [timeline] var wasPlaying = timeline[1];
        [event,dispatchInput,w,h] var action = event ? dispatchInput(event,w,h) : 0;
        [msg,host] msg(host[0],"updateWindows");
        [eventAction,w,h] var menu = eventAction(w,h);
        [menu] if (menu) { [menu] action = menu; }
        [action] if (action==54) { [menuCommand,w,h] action = menuCommand(505,w,h); }
        [action] if (action==410 || action==411) {
            [switchLanguage,action,smoke,msg,classOf] switchLanguage(action,smoke ? 0 : msg(classOf("NSUserDefaults"),"standardUserDefaults"));
            [] action = 1;
        }
        [action] if (action==19 || action==39 || action==42 || action==43 || action==44 || action==48 || action==49 || action==50 || action==51 || action==52 || action==53) {
            [openExample,action,w,h] openExample(action,w,h);
            [] action = 1;
        }
        [action] if (action==16 || action==45 || action==46) {
            [action,chooseDocument,psdPanel] var chosen = action==16 ? chooseDocument(0) : psdPanel(action);
            [chosen] if (chosen) { [acceptFileMode,chosen,w,h,action] acceptFileMode(chosen,w,h,action==46); }
            [] action = 1;
        }
        [action] if (action==3 || action>=5) {
            [action] var replace = action==8 || action==9 || action==12;
            [action,replace,allowVectorReplace,allowClose] if (action==15 ? allowVectorReplace() : !replace || allowClose()) {
                [fileCommand,action,replace] if (fileCommand(action) && replace) {
                    [afterOpen,action,w,h] afterOpen(action,w,h);
                }
            }
            [] action = 1;
        }
        [pendingURLs,action,warp,fxState,rampEdit] if (!action && !rampEdit[0] && !fxState[0] && !warp[0] && pendingURLs()) {
            [acceptFile,queuedURL,w,h] acceptFile(queuedURL(),w,h);
            [] action = 1;
        }
        [msg,host,action] if (action==4 || !msg(host[1],"isVisible") && !msg(host[1],"isMiniaturized") && !msg(host[0],"isHidden")) {
            [rampResolve,fxResolve,warpResolve,allowClose] if (rampResolve() && fxResolve() && warpResolve() && allowClose()) { [] done = 1; }
            else {
                [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
                [] action = 1;
            }
        }
        [msg,host] if (!msg(host[1],"isKeyWindow")) {
            [fxState] fxState[7] = 0;
            [rampRelease,cancelRampDrag,curveStopDrag,warpRelease,keyReleased,cancelTurn,cancelSizeGesture,cancelDock,cancelSelectionGesture] var lost = rampRelease()+cancelRampDrag()+curveStopDrag()+warpRelease()+keyReleased(49)+cancelTurn()+cancelSizeGesture()+cancelDock()+cancelSelectionGesture();
            [lost,action] if (lost && action<=2) { [] action = 1; }
            [cursorHide,action] if (cursorHide() && !action) { [] action = 2; }
        }
        [dimension,host] var ww = dimension(host[2],"bounds",2);
        [dimension,host] var hh = dimension(host[2],"bounds",3);
        [dimension,host] var ss = dimension(host[1],"backingScaleFactor",0);
        [ww,w,hh,h,ss,scale] if (ww!=w || hh!=h || ss!=scale) {
            [fxState] fxState[7] = 0;
            [warpRelease] warpRelease();
            [rampRelease] rampRelease();
            [cancelRampDrag] cancelRampDrag();
            [ww] w = ww;
            [hh] h = hh;
            [ss] scale = ss;
            [controlResize,w,h] action = controlResize(w,h);
        }
        [wasPlaying,timeline,action] if (wasPlaying && !timeline[1] && action<=2) { [] action = 1; }
        [sprayActive,done] if (!done && sprayActive()) {
            [sprayCapture,msg,host,event,classOf] var captured = sprayCapture(msg(host[1],"isKeyWindow"),
                event ? msg(event,"type") : 0,msg(classOf("NSEvent"),"pressedMouseButtons"));
            [advanceSpray,clockNow,captured] var pulse = advanceSpray(clockNow(),captured);
            [pulse,action] if (pulse==1 || (pulse && !action)) { [pulse] action = pulse; }
        }
        [smoke,done] if (!smoke && !done) { [draftTick,clockNow] draftTick(clockNow()); }
        [msg1,host,projectDirty] msg1(host[1],"setDocumentEdited:",projectDirty());
        [timeline] if (timeline[1]) {
            [advanceFrame,clockNow] var tick = advanceFrame(clockNow());
            [tick,action] if (tick==1 || (tick && !action)) { [tick] action = tick; }
        }
        [historyWarning] if (historyWarning[0]) {
            [historyWarning] var lostRedo = historyWarning[0]==2;
            [historyWarning] historyWarning[0] = 0;
            [msg1,host,statusTitle,lostRedo] msg1(host[1],"setTitle:",lostRedo ?
                statusTitle("KritaCL   ·   已復原，但重做所需的記憶體超出預算，無法重做",
                    "KritaCL   ·   Undone. This operation exceeds the history budget and cannot be redone.") :
                statusTitle("KritaCL   ·   本次變更超出復原預算，無法復原",
                    "KritaCL   ·   This change exceeded the undo budget and cannot be undone."));
            [] action = 1;
        }
        [tileState] if (tileState[9]) {
            [tileState] tileState[9] = 0;
            [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   圖塊記憶體不足，已還原本次變更",
                "KritaCL   ·   Insufficient tile memory. This change was rolled back."));
            [] action = 1;
        }
        [reportSwapError] if (reportSwapError(0)) { [] action = 1; }
        [action,done] if (action && !done) {
            [action] if (action==1) { [refreshBrushMenu] refreshBrushMenu(); }
            [present,w,h,scale,action] if (!present(w,h,scale,action==1)) {
                [warn] warn("Frame unavailable.\n");
            }
        }
        [msg,pool] msg(pool,"drain");
        [smoke,event] if (smoke && !event) { [] done = 1; }
    }
    [smoke] if (!smoke) { [saveBrushProfile] saveBrushProfile(); [draftEnd] draftEnd(); }
    [] return 0;
}
unverified proc main() uses [swapShutdown,readLanguage,cocoaInit,msg,classOf,createWindow,graphicsInit,runWindow,host,nargs,arg,warn,msg1,msg2,ns,pendingURLs] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [classOf,msg] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [nargs,arg] var smoke = nargs()>1 && (arg(1)=="--smoke" || arg(1)=="--smoke-open");
    [nargs,arg] if (nargs()>1 && arg(1)=="--smoke-example") { [] smoke = 2; }
    [nargs,arg] if (nargs()>1 && arg(1)=="--smoke-motion") { [] smoke = 3; }
    [nargs,arg] if (nargs()>1 && arg(1)=="--smoke-halo") { [] smoke = 4; }
    [nargs,arg] if (nargs()>1 && arg(1)=="--smoke-mask") { [] smoke = 5; }
    [nargs,arg] if (nargs()>1 && arg(1)=="--smoke-english") { [] smoke = 6; }
    [nargs,arg] if (nargs()==2 && arg(1)=="--smoke-kra-save") { [] smoke = 11; }
    [nargs,arg] if (nargs()==2 && arg(1)=="--smoke-kpp") { [] smoke = 12; }
    [nargs,arg] if (nargs()==2 && arg(1)=="--smoke-kites") { [] smoke = 16; }
    [nargs,arg] if (nargs()==2 && arg(1)=="--smoke-courier") { [] smoke = 15; }
    [nargs,arg] if (nargs()==2 && arg(1)=="--smoke-postcard") { [] smoke = 14; }
    [nargs,arg] if (nargs()==2 && arg(1)=="--smoke-myb") { [] smoke = 13; }
    [nargs,arg] if (nargs()==2 && arg(1)=="--smoke-gradient") { [] smoke = 10; }
    [nargs,arg] if (nargs()==2 && arg(1)=="--smoke-curves") { [] smoke = 9; }
    [nargs,arg] if (nargs()==2 && arg(1)=="--smoke-filters") { [] smoke = 8; }
    [nargs,arg] if (nargs()==2 && arg(1)=="--smoke-transform") { [] smoke = 7; }
    [smoke] if (!smoke || smoke==6) { [readLanguage,msg,classOf] readLanguage(msg(classOf("NSUserDefaults"),"standardUserDefaults")); }
    [createWindow,graphicsInit] if (!createWindow(1180,730) || !graphicsInit()) {
        [warn] warn("Unable to initialize the Mac window and Metal device.\n");
        [] return 2;
    }
    [smoke,arg] if (smoke && arg(1)=="--smoke-open") {
        [nargs] if (nargs()!=3) { [] return 5; }
        [msg1,classOf,ns,arg] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns(arg(2)));
        [msg1,classOf,url] var batch = msg1(classOf("NSArray"),"arrayWithObject:",url);
        [msg2,msg,host,batch] msg2(msg(host[0],"delegate"),"application:openURLs:",host[0],batch);
        [pendingURLs] if (pendingURLs()!=1) { [] return 5; }
    }
    [runWindow,smoke] var status = runWindow(smoke);
    [swapShutdown] swapShutdown();
    [host,msg] msg(host[1],"close");
    [msg,pool] msg(pool,"drain");
    [status] return status;
}
