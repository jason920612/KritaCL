unverified proc allowVectorReplace() uses [vectorDirty,closePrompt,fileCommand] {
    [vectorDirty] if (!vectorDirty()) { [] return 1; }
    [closePrompt] var choice = closePrompt(1);
    [choice,fileCommand] return choice==1 || choice==2 && fileCommand(14);
}
unverified proc allowClose() uses [finishStroke,projectDirty,closePrompt,fileCommand] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [projectDirty] if (!projectDirty()) { [] return 1; }
    [closePrompt] var choice = closePrompt(0);
    [choice,fileCommand] return choice==1 || choice==2 && fileCommand(7);
}

// Once a drag has begun it owns the pointer through release, even if the
// modifier keys change. Never pass a size/angle adjustment to the brush.
unverified proc workspacePointer(kind,flags,x,y,w,h,pressure) uses [rampEdit,rampPointer,bezier,fxState,fxPointer,warp,warpPointer,dockGesture,turnGesture,sizeGesture,pointerEvent,setPenPressure] {
    [rampEdit] if (rampEdit[0]) { [rampPointer,kind,flags,x,y,w,h] return rampPointer(kind,flags,x,y,w,h); }
    [fxState] if (fxState[0]) { [fxPointer,kind,x,y,w,h] return fxPointer(kind,x,y,w,h); }
    [warp] if (warp[0]) { [warpPointer,kind,flags,x,y,w,h] return warpPointer(kind,flags,x,y,w,h); }
    [dockGesture,kind,x,y,w,h] var dock = dockGesture(kind,x,y,w,h);
    [dock] if (dock) { [dock] return dock; }
    [turnGesture,kind,flags,x,y,w,h] if (turnGesture(kind,flags,x,y,w,h)) { [] return 1; }
    [sizeGesture,kind,flags,x,y,w,h] if (sizeGesture(kind,flags,x,y,w,h)) { [] return 1; }
    [kind] if (kind==1 || kind==6) { [setPenPressure,pressure] setPenPressure(pressure); }
    [bezier,flags] bezier[8] = flags;
    [pointerEvent,kind,x,y,w,h] return pointerEvent(kind,x,y,w,h);
}

// Hand non-canvas events (traffic lights, resizing, window ordering) to AppKit.
unverified proc dispatchInput(event,w,h) uses [rampEdit,rampPointer,rampResolve,rampKey,curveHover,hoverPoint,bezier,fxState,fxResolve,fxKey,fxPointer,warp,warpJob,warpKey,warpPointer,menuCommand,cancelDock,cancelSelectionGesture,workspacePointer,cancelTurn,cancelSizeGesture,msg,host,dimension,keyEvent,keyReleased,scrollZoom,msg1,state,abiPressure,cocoa,sel,popupOpen,nudge,boardEvent,layerCommand,timeline,timelineCommand,pauseFrames,stripClick,cursorHide,cursorMove,toggleMirrorView] {
    [msg,event] var kind = msg(event,"type");
    [msg,event,host] if (msg(event,"window")==host[1]) {
        [kind] if (kind==10) {
            [msg,event] var key = msg(event,"keyCode");
            [msg,event] var mods = msg(event,"modifierFlags");
            [rampEdit] if (rampEdit[0]) {
                [mods,key] if (mods/1048576%2 && (key==1 || key==31 || key==45 || key==12 || key==13)) {
                    [msg,event,rampResolve] if (msg(event,"isARepeat") || !rampResolve()) { [] return 1; }
                } else {
                    [rampKey,key,mods,msg,event] return rampKey(key,mods,msg(event,"isARepeat"));
                }
            }
            [fxState] if (fxState[0]) {
                [mods,key] if (mods/1048576%2 && (key==1 || key==31 || key==45 || key==12 || key==13)) {
                    [msg,event,fxResolve] if (msg(event,"isARepeat") || !fxResolve()) { [] return 1; }
                } else {
                    [fxKey,key,mods,msg,event] return fxKey(key,mods,msg(event,"isARepeat"));
                }
            }
            [key,mods] if (key==3 && mods/131072%16==12) { [menuCommand,w,h] return menuCommand(440,w,h); }
            [warp] if (warp[0]) { [warpKey,key,mods,msg,event,w,h] return warpKey(key,mods,msg(event,"isARepeat"),w,h); }
            [key,mods] if (key==5 && mods/131072%16==1) {
                [msg,event,menuCommand,w,h] return msg(event,"isARepeat") ? 0 : menuCommand(470,w,h);
            }
            [key,mods] if (key==17 && mods/131072%16==8) {
                [msg,event,menuCommand,w,h] return msg(event,"isARepeat") ? 0 : menuCommand(420,w,h);
            }
            [key,cancelDock,cancelTurn,cancelSizeGesture,cancelSelectionGesture] if (key==53 && (cancelDock() || cancelTurn() || cancelSizeGesture() || cancelSelectionGesture())) { [] return 1; }
            [state,mods] if ((state[10]==7 || state[10]==8 || state[10]==9) && !(mods/1048576%2)) { [] return 0; }
            [mods,key,timeline] if (!(mods/1048576%2) && (key==17 || key==35 || key==43 || key==47 || (key==53 && timeline[0]))) {
                [key,msg,event] if ((key==17 || key==35) && msg(event,"isARepeat")) { [] return 0; }
                [timelineCommand,key] return timelineCommand(key==35 ? 1 : key==43 ? 2 : key==47 ? 3 : 0);
            }
            [pauseFrames] pauseFrames();
            [mods,key,msg,event] if ((key==30 || key==33) && mods/131072%2 && msg(event,"isARepeat")) { [] return 0; }
            [mods,key] if (key==46 && mods/131072%2 && !(mods/1048576%2)) {
                [msg,event,toggleMirrorView] return msg(event,"isARepeat") ? 0 : toggleMirrorView();
            }
            [mods,key] if (key==1 && mods/1048576%2 && mods/524288%2 && mods/131072%2) {
                [msg,event] return msg(event,"isARepeat") ? 0 : 41;
            }
            // Option distinguishes selection history from paint history.
            [mods,key] if (key==6 && mods/131072%16>=12 && mods/131072%16<=13) {
                [msg,event] if (msg(event,"isARepeat")) { [] return 0; }
                [menuCommand,mods,w,h] return menuCommand(mods/131072%2 ? 387 : 386,w,h);
            }
            [mods,key] if (key==5 && mods/131072%16>=8 && mods/131072%16<=9) {
                [msg,event] if (msg(event,"isARepeat")) { [] return 0; }
                [menuCommand,mods,w,h] return menuCommand(mods/131072%2 ? 345 : 340,w,h);
            }
            [mods,key] if (mods/1048576%2 && (key==38 || key==14)) {
                [msg,event] if (msg(event,"isARepeat")) { [] return 0; }
                [layerCommand,key] return layerCommand(key==38 ? 1 : 2);
            }
            [mods,key] if (mods/1048576%2 && (key==7 || key==8 || key==9)) {
                [msg,event] if (msg(event,"isARepeat")) { [] return 0; }
                [boardEvent,key,mods] return boardEvent(key==8 ? 0 : key==7 ? 1 : 2+mods/131072%2);
            }
            [key,mods] if (key>=123 && key<=126 && !(mods/1048576%2)) {
                [nudge,key,mods] return nudge(key-123,mods/131072%2 ? 10 : 1);
            }
            [mods,key] if (mods/1048576%2 && key==45) { [] return 9; }
            [mods,key] if (mods/1048576%2 && mods/131072%2 && key==31) { [] return 8; }
            [msg,event,key] if (msg(event,"isARepeat") && (key==0 || key==13 || key==34 || key==48 || key==14 || key==9 || key==7 || key==40 || key==16 || key==46)) { [] return 0; }
            [keyEvent,key,mods,w,h] return keyEvent(key,mods,w,h);
        }
        [kind] if (kind==9) { [bezier] bezier[9] = 0; [cursorHide] return cursorHide(); }
        [kind,warp,msg,event] if (kind==11 && warp[0] && msg(event,"keyCode")==49) { [warpJob] warpJob[24] = 0; [] return 0; }
        [kind] if (kind==11) { [keyReleased,msg,event] return keyReleased(msg(event,"keyCode")); }
        [kind] if (kind>=1 && kind<=7 || kind==22) {
            [dimension,event] var x = dimension(event,"locationInWindow",0);
            [dimension,event,h] var y = h-1-dimension(event,"locationInWindow",1);
            [fxState,rampEdit] if (fxState[0] || rampEdit[0]) {
                [kind,x,w,y,h] if ((kind==1 || kind==3) && (x<2 || x>=w-2 || y<0 || y>=h-2)) {
                    [msg1,host,event] msg1(host[0],"sendEvent:",event);
                    [] return 0;
                }
                [rampEdit] if (rampEdit[0]) { [rampPointer,kind,msg,event,x,y,w,h] return rampPointer(kind,msg(event,"modifierFlags"),x,y,w,h); }
                [fxPointer,kind,x,y,w,h] return fxPointer(kind,x,y,w,h);
            }
            [warp] if (warp[0]) {
                [kind] if (kind==22) {
                    [warp,warpJob,scrollZoom,dimension,event,x,y,w,h] return warp[13] || warpJob[25] ? 0 :
                        scrollZoom(dimension(event,"scrollingDeltaY",0),x,y,w,h);
                }
                [kind,x,w,y,h] if ((kind==1 || kind==3) && (x<2 || x>=w-2 || y<0 || y>=h-2)) {
                    [msg1,host,event] msg1(host[0],"sendEvent:",event);
                    [] return 0;
                }
                [warpPointer,kind,msg,event,x,y,w,h] return warpPointer(kind,msg(event,"modifierFlags"),x,y,w,h);
            }
            [kind] if (kind==1 || kind==3) {
                [cancelSizeGesture] cancelSizeGesture();
                [cancelTurn] cancelTurn();
            }
            [cursorMove,x,y,w,h] var hover = cursorMove(x,y,w,h);
            [kind,popupOpen] if (kind==5 && !popupOpen()) {
                [curveHover,hoverPoint] var proof = curveHover(hoverPoint[0] ? hoverPoint[3] : -1,hoverPoint[4]);
                [proof,hover] return proof ? proof : hover;
            }
            [kind,popupOpen,stripClick,x,y,w,h] if (kind==1 && !popupOpen() && stripClick(x,y,w,h)) { [] return 1; }
            [kind] if (kind==1 || kind==3) { [pauseFrames] pauseFrames(); }
            [kind] if (kind==22) {
                [scrollZoom,dimension,event,x,y,w,h] var zoom = scrollZoom(dimension(event,"scrollingDeltaY",0),x,y,w,h);
                [zoom,hover] return zoom ? zoom : hover;
            }
            [state,x,y,w,h,kind,popupOpen] if (popupOpen() || state[10] && kind!=5 ||
                (kind==1 || kind==3) && x>=2 && x<w-2 && y>=0 && y<h-2) {
                [msg,event] var flags = msg(event,"modifierFlags");
                [] var pressure = 256;
                [kind,msg,event] if ((kind==1 || kind==6) && msg(event,"subtype")==1) {
                    [abiPressure,cocoa,event,sel] pressure = abiPressure(cocoa[0],event,sel("pressure"));
                }
                [workspacePointer,kind,flags,x,y,w,h,pressure] var result = workspacePointer(kind,flags,x,y,w,h,pressure);
                [result,hover] return result ? result : hover;
            }
        }
    }
    [msg1,host,event] msg1(host[0],"sendEvent:",event);
    [] return 0;
}
// Normal opens and Finder requests share the same post-commit cleanup.
// A failed decode must not discard the previous recovery file or view.
unverified proc afterOpen(kind,w,h) uses [turnOrigin,state,draftEnd,leaveVectorMode,vectorReset,timeline,controlResize,markProjectSaved] {
    [draftEnd] draftEnd();
    [state] state[21] = 0;
    [turnOrigin] turnOrigin[11] = 0;
    [kind] if (kind!=8 && kind!=15) {
        [leaveVectorMode] leaveVectorMode();
        [vectorReset] vectorReset();
        [kind] if (kind!=40) { [timeline] timeline[2] = 12; }
    }
    [kind] if (kind==15) { [timeline] timeline[2] = 12; }
    [markProjectSaved] markProjectSaved();
    [kind] if (kind!=8) { [timeline,kind] timeline[0] = kind==40; }
    [timeline] timeline[1] = 0;
    [timeline] timeline[3] = 0;
    [controlResize,w,h] return controlResize(w,h);
}
unverified proc acceptFile(url,w,h) uses [acceptFileMode] {
    [acceptFileMode,url,w,h] return acceptFileMode(url,w,h,0);
}
unverified proc acceptFileMode(url,w,h,mergedOnly) uses [loadPSD,fileTitle,statusTitle,msg,msg1,ns,host,allowClose,openVectorDocument,openImageFile,loadORA,loadKRA,afterOpen,enterVectorEdit,pauseFrames,rasterLimitIssue,reportRasterLimit] {
    [url] if (url<=0) {
        [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   請一次開啟一個本機檔案","KritaCL   ·   Open one local file at a time"));
        [] return -1;
    }
    [msg,url] var ext = msg(msg(url,"pathExtension"),"lowercaseString");
    [msg1,ext,ns,mergedOnly] var kind = msg1(ext,"isEqualToString:",ns("psd")) ? (mergedOnly ? 46 : 45) :
        mergedOnly ? 0 : msg1(ext,"isEqualToString:",ns("ora")) ? 8 :
        msg1(ext,"isEqualToString:",ns("kra")) ? 12 : msg1(ext,"isEqualToString:",ns("svg")) ? 15 :
        msg1(ext,"isEqualToString:",ns("gif")) || msg1(ext,"isEqualToString:",ns("apng")) ||
        msg1(ext,"isEqualToString:",ns("png")) || msg1(ext,"isEqualToString:",ns("jpg")) ||
        msg1(ext,"isEqualToString:",ns("jpeg")) ? 16 :
        msg1(ext,"isEqualToString:",ns("tif")) || msg1(ext,"isEqualToString:",ns("tiff")) ? 18 : 0;
    [pauseFrames] pauseFrames();
    [kind,allowClose] if (kind && !allowClose()) { [] return 0; }
    [rasterLimitIssue] rasterLimitIssue[0] = 0;
    [kind,openVectorDocument,loadORA,loadKRA,openImageFile,loadPSD,url] var ok =
        kind==45 || kind==46 ? loadPSD(url,kind==46) : kind==8 ? loadORA(url) :
        kind==12 ? loadKRA(url) : kind==15 ? openVectorDocument(url) : kind==16 || kind==18 ? openImageFile(url,kind==18) : 0;
    [ok,kind,reportRasterLimit] if (!ok && (kind==8 || kind==12 || kind==16 || kind==18 || kind==45 || kind==46) && reportRasterLimit()) {
        [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
        [] return -1;
    }
    [ok] if (ok) {
        [kind,ok] if (kind==16 && ok==2) { [] kind = 40; }
        [kind] if (kind==15) { [enterVectorEdit] enterVectorEdit(); }
        [afterOpen,kind,w,h] afterOpen(kind,w,h);
    }
    [msg1,host,ok,msg,url,fileTitle,statusTitle,kind] msg1(host[1],"setTitle:",ok ? fileTitle(msg(url,"lastPathComponent")) :
        kind==45 ? statusTitle("KritaCL   ·   無法分層開啟，原稿已保留。可試用「檔案 → 開啟 PSD 合成圖」",
            "KritaCL   ·   Could not open PSD layers. Your work is unchanged. Try File → Open PSD Composite.") :
        statusTitle("KritaCL   ·   無法載入這個檔案，已保留原稿","KritaCL   ·   Unable to open the file. Your work is unchanged."));
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [ok] return ok ? 1 : -1;
}
// Some pointing devices and accessibility tools deliver a valid AppKit
// down / drag / up stream without setting the global hardware mouse bit.
// Only use that bit as a missed-release fallback if it was set on press.
unverified proc sprayCapture(keyWindow,kind,buttons) uses [sprayState] {
    [kind] if (kind==1) { [sprayState,buttons] sprayState[2] = buttons%2; }
    [keyWindow] if (!keyWindow) { [] return 0; }
    [kind,buttons] if (kind==2 || (kind==5 && !(buttons%2))) { [] return 0; }
    [kind,sprayState,buttons] return kind || !sprayState[2] || buttons%2;
}

// A timeout can arrive after AppKit has consumed the release elsewhere.
// End the stroke once and stop the timer when pointer capture is gone.
unverified proc advanceSpray(now,captured) uses [sprayActive,state,paintUp,sprayTick] {
    [sprayActive] if (!sprayActive()) { [] return 0; }
    [captured,state] if (!captured || state[10]!=1) {
        [paintUp] paintUp();
        [state] if (state[10]==1) { [state] state[10] = 0; }
        [] return 1;
    }
    [sprayTick,now] return sprayTick(now)*2;
}
unverified proc idleUntil() uses [rampEdit,fxState,warp,sprayActive,sprayState,clockNow,msgV,classOf,qvec,nextWake,timeline,pendingURLs] {
    [pendingURLs,warp,fxState,rampEdit] if (!rampEdit[0] && !fxState[0] && !warp[0] && pendingURLs()) { [] return 0; }
    [sprayActive] if (sprayActive()) {
        [sprayState,clockNow] var delay = sprayState[1]-clockNow();
        [delay] if (delay<=0) { [] return 0; }
        [msgV,classOf,qvec,delay] return msgV(classOf("NSDate"),"dateWithTimeIntervalSinceNow:",0,0,0,0,
            qvec((delay*256+999999999)/1000000000,0,0,0));
    }
    [timeline] if (timeline[1]) { [nextWake] return nextWake(0); }
    // A Finder Apple Event can run the delegate without returning NSEvent.
    [msgV,classOf,qvec] return msgV(classOf("NSDate"),"dateWithTimeIntervalSinceNow:",0,0,0,0,qvec(64,0,0,0));
}
// Only name the bundled examples when loading them from the File menu.
// A user's document, including one saved from an example, keeps its names.
unverified proc nameBundledLayers(action) uses [auroraName,english,layerCount,installLayerName,ns,folderOf,folderSetTitle] {
    [english,action] if (!english() || action==39) { [] return 1; }
    [action,layerCount] if (action==50 && layerCount()==10) {
        [] var j = 0;
        [j] while (j<10) {
            [installLayerName,j,ns,auroraName] if (!installLayerName(j,ns(auroraName(j,1)))) { [] return 0; }
            [j] j = j+1;
        }
        [] return 1;
    }
    [action,layerCount] if (action==19 && layerCount()==9) {
        [folderOf] if (!folderOf(2) || !folderOf(5) || !folderOf(8)) { [] return 0; }
        [folderSetTitle,folderOf,ns] folderSetTitle(folderOf(2),ns("Peaks"));
        [folderSetTitle,folderOf,ns] folderSetTitle(folderOf(5),ns("Lake"));
        [folderSetTitle,folderOf,ns] folderSetTitle(folderOf(8),ns("Shore"));
    }
    [layerCount,action] if (layerCount()!=(action==19 ? 9 : 8)) { [] return 0; }
    [] var i = 0;
    [i,layerCount] while (i<layerCount()) {
        [action,i] var title = action==19 ?
            (i==0 ? "Dusk" : i==1 ? "Sunset" : i==2 ? "Hills" : i==3 ? "Mist" : i==4 ? "Ridge" :
                i==5 ? "Lake" : i==6 ? "Shore" : i==7 ? "Pines" : "Birds") :
            action==42 ? (i==0 ? "Space" : i==1 ? "Stars" : i==2 ? "Halo" : i==3 ? "Far ring" : i==4 ? "Planet" :
                i==5 ? "Near ring" : i==6 ? "Moon" : "Dawn · 39 px feather") :
            (i==0 ? "Dawn" : i==1 ? "Sky" : i==2 ? "Mist" : i==3 ? "Hills" : i==4 ? "Ridge" :
                i==5 ? "Lake" : i==6 ? "Shore" : "Pines");
        [installLayerName,i,ns,title] if (!installLayerName(i,ns(title))) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc openExample(action,w,h) uses [rampBegin,curveFocus,fxBegin,fxChoose,resetSelection,layerSelect,selectBox,clearSelectionSteps,warpBegin,nameBundledLayers,statusTitle,msg,msg1,msg2,classOf,ns,acceptFile,host,selectionCommand,opacityUI] {
    [msg,msg2,classOf,ns,action] var url = msg2(msg(classOf("NSBundle"),"mainBundle"),"URLForResource:withExtension:",
        ns(action==50 ? "aurora" : action==49 ? "crane" : action==39 ? "motion" : (action==42 || action==44) ? "halo" : action==43 || action==48 ? "twilight" : "sample"),ns(action==49 ? "svg" : action==39 ? "png" : "ora"));
    [acceptFile,url,w,h] if (acceptFile(url,w,h)!=1) { [] return 0; }
    [action] if (action==49) {
        [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   雲間鶴影（貝茲曲線範例）","KritaCL   ·   Crane at Dawn (Bézier Example)"));
        [curveFocus] return curveFocus(1);
    }
    [nameBundledLayers,action] nameBundledLayers(action==44 ? 42 : action);
    [action] if (action==50) {
        [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   極光之夜（漸層範例）","KritaCL   ·   Northern Lights (Gradient Example)"));
        [rampBegin] return rampBegin(1);
    }
    [msg1,host,statusTitle,action] msg1(host[1],"setTitle:",action==39 ?
        statusTitle("KritaCL   ·   錦鯉躍水（按 P 播放）","KritaCL   ·   Leaping Koi (Press P to Play)") :
        action==48 ? statusTitle("KritaCL   ·   暮色雙調（濾鏡圖層範例）","KritaCL   ·   Two-Tone Dusk (Filter Layer Example)") :
        action==44 ? statusTitle("KritaCL   ·   衛星移位（自由變形範例）","KritaCL   ·   Moving Moons (Free Transform Example)") :
        action==43 ? statusTitle("KritaCL   ·   星海破曉（遮罩範例）","KritaCL   ·   Starlit Dawn (Mask Example)") :
        action==42 ? statusTitle("KritaCL   ·   星環夜色（羽化範例）","KritaCL   ·   Night Halo (Feather Example)") :
        statusTitle("KritaCL   ·   山湖暮色（範例）","KritaCL   ·   Mountain Lake at Dusk (Example)"));
    [action] if (action==48) {
        [layerSelect] layerSelect(7);
        [resetSelection] resetSelection();
        [clearSelectionSteps] clearSelectionSteps();
        [fxBegin,fxChoose] return fxBegin(0) && fxChoose(8);
    }
    [action] if (action==44) {
        [layerSelect,selectBox,clearSelectionSteps,warpBegin] return layerSelect(6) && selectBox(833,548,1017,732) &&
            clearSelectionSteps() && warpBegin();
    }
    [action] if (action==43) { [opacityUI] opacityUI(3); }
    [action] if (action==42) {
        [selectionCommand,w,h] selectionCommand(371,w,h);
        [selectionCommand,w,h] selectionCommand(375,w,h);
    }
    [] return 1;
}

// Rebuild menus only after the target action returns to the event loop.
// Changing language keeps the open model, edit mode and histories intact.
unverified proc switchLanguage(tag,defaults) uses [uiLanguage,english,installMenu,windowStatus,msg1,host,storeLanguage] {
    [tag] if (tag!=410 && tag!=411) { [] return 0; }
    [english] var old = english();
    [tag,old] if (tag-410==old) { [] return 1; }
    [uiLanguage,tag] uiLanguage[0] = tag-410;
    [installMenu] if (!installMenu()) { [uiLanguage,old] uiLanguage[0] = old; [] return 0; }
    [windowStatus,english] var title = windowStatus[english()];
    [title] if (title) { [msg1,host,title] msg1(host[1],"setTitle:",title); }
    [defaults] if (defaults) { [storeLanguage,defaults] storeLanguage(defaults); }
    [] return 1;
}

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

unverified proc runWindow(smoke) uses [smokeUHD,nargs,arg,readSwapSettings,swapTakeError,reportSwapError,readHistorySettings,historyWarning,tileState,statusTitle,rampEdit,rampKey,rampFinish,rampResolve,rampRelease,cancelRampDrag,curveNode,curveItem,pathCount,vectorCount,vectorHistoryCommand,curveStopDrag,fxApply,fxCancel,adjustKind,fxState,fxResolve,psdPanel,acceptFileMode,warpParameters,warpApply,paintUndo,paintRedo,warp,warpLatest,warpRelease,warpResolve,switchLanguage,english,oraIs,layerName,folderName,cancelDock,cancelSelectionGesture,sprayCapture,sprayActive,advanceSpray,cancelTurn,cancelSizeGesture,host,dimension,paintInit,controlInit,present,msg,classOf,msg4,dispatchInput,fileCommand,allowClose,eventAction,msg1,projectDirty,controlResize,warn,keyReleased,loadBrushProfile,saveBrushProfile,timeline,advanceFrame,clockNow,allowVectorReplace,refreshBrushMenu,queuedURL,pendingURLs,acceptFile,afterOpen,idleUntil,offerRecovery,draftTick,draftEnd,cursorHide,installCursorTracking,chooseDocument,opacityEditing,opacityUI,opacityPixels,layerActive,openExample,menuCommand,selectionWeight,canSelectUndo,layerCount,folderCount,folderParent,folderOf] {
    [host,dimension] var w = dimension(host[2],"bounds",2);
    [host,dimension] var h = dimension(host[2],"bounds",3);
    [host,dimension] var scale = dimension(host[1],"backingScaleFactor",0);
    [paintInit] var canvas = paintInit();
    [canvas] if (!canvas) { [] return 3; }
    [controlInit,canvas,w,h] controlInit(canvas,w,h);
    [installCursorTracking,host] installCursorTracking(host[2]);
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
        [action] if (action==410 || action==411) {
            [switchLanguage,action,smoke,msg,classOf] switchLanguage(action,smoke ? 0 : msg(classOf("NSUserDefaults"),"standardUserDefaults"));
            [] action = 1;
        }
        [action] if (action==19 || action==39 || action==42 || action==43 || action==44 || action==48 || action==49 || action==50) {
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
