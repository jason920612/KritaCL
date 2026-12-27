unverified proc allowVectorReplace() uses [vectorDirty,closePrompt,fileCommand] {
    [vectorDirty] if (!vectorDirty()) { [] return 1; }
    [closePrompt] var choice = closePrompt(1);
    [choice,fileCommand] return choice==1 || choice==2 && fileCommand(14);
}
unverified proc allowClose() uses [finishStroke,projectDirty,closePrompt,fileCommand,kraBound] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [projectDirty] if (!projectDirty()) { [] return 1; }
    [closePrompt,kraBound] var choice = closePrompt(kraBound() ? 2 : 0);
    [choice,fileCommand] return choice==1 || choice==2 && fileCommand(7);
}

// Once a drag has begun it owns the pointer through release, even if the
// modifier keys change. Never pass a size/angle adjustment to the brush.
unverified proc workspacePointer(kind,flags,x,y,w,h,pressure) uses [rampEdit,rampPointer,bezier,fxState,fxPointer,warp,warpPointer,dockGesture,turnGesture,sizeGesture,pointerEvent,setPenPressure,special,state,cursorInside,cloneSample,layerActive,viewSample,cloneClear] {
    [rampEdit] if (rampEdit[0]) { [rampPointer,kind,flags,x,y,w,h] return rampPointer(kind,flags,x,y,w,h); }
    [fxState] if (fxState[0]) { [fxPointer,kind,x,y,w,h] return fxPointer(kind,x,y,w,h); }
    [warp] if (warp[0]) { [warpPointer,kind,flags,x,y,w,h] return warpPointer(kind,flags,x,y,w,h); }
    [dockGesture,kind,x,y,w,h] var dock = dockGesture(kind,x,y,w,h);
    [dock] if (dock) { [dock] return dock; }
    [turnGesture,kind,flags,x,y,w,h] if (turnGesture(kind,flags,x,y,w,h)) { [] return 1; }
    [sizeGesture,kind,flags,x,y,w,h] if (sizeGesture(kind,flags,x,y,w,h)) { [] return 1; }
    [special,state,kind,flags,cursorInside,x,y,w,h] if (special[0]==1 && state[3]==0 && !state[10] && !state[13] && !state[19] &&
        kind==1 && flags/131072%16==4 && cursorInside(x,y,w,h)) {
        [cloneSample,layerActive,viewSample,x,y] if (!cloneSample(layerActive(),viewSample(x,y,0),viewSample(x,y,1))) { [cloneClear] cloneClear(); }
        [] return 1;
    }
    [kind] if (kind==1 || kind==6) { [setPenPressure,pressure] setPenPressure(pressure); }
    [bezier,flags] bezier[8] = flags;
    [pointerEvent,kind,x,y,w,h] return pointerEvent(kind,x,y,w,h);
}

// Hand non-canvas events (traffic lights, resizing, window ordering) to AppKit.
unverified proc dispatchInput(event,w,h) uses [rampEdit,rampPointer,rampResolve,rampKey,curveHover,hoverPoint,bezier,fxState,fxResolve,fxKey,fxPointer,warp,warpJob,warpKey,warpPointer,menuCommand,cancelDock,cancelSelectionGesture,workspacePointer,cancelTurn,cancelSizeGesture,msg,host,dimension,keyEvent,keyReleased,scrollZoom,msg1,state,popupOpen,nudge,boardEvent,layerCommand,timeline,timelineCommand,pauseFrames,stripClick,cursorHide,cursorMove,toggleMirrorView,stylusProximity,stylusInput,dynPointer,viewAngle,mirroredView,dynSample,sel,abiScaled0,cocoa,abiScaled1] {
    [msg,event] var kind = msg(event,"type");
    // Tablet proximity can arrive before the pointer enters our window.
    // A standalone proximity event has no mouse subtype.
    [kind] if (kind==24) { [stylusProximity,event] stylusProximity(event); }
    [kind,msg,event] if (kind>=1 && kind<=7 && msg(event,"subtype")==2) {
        [stylusProximity,event] stylusProximity(event);
        [msg1,host,event] msg1(host[0],"sendEvent:",event);
        [] return 0;
    }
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
                [kind] if (kind==1 || kind==6 || kind==2) {
                    [stylusInput,event,kind] pressure = stylusInput(event,kind);
                    [dynPointer,x,y,viewAngle,mirroredView,kind] dynPointer(x,y,viewAngle(),mirroredView(),kind==2);
                    [sel] var location = sel("locationInWindow");
                    [abiScaled0,cocoa,event,location] var fineX = abiScaled0(cocoa[0],event,location,256);
                    [h,abiScaled1,cocoa,event,location] var fineY = (h-1)*256-abiScaled1(cocoa[0],event,location,256);
                    [fineX,fineY] if (fineX>= -2097152 && fineX<=2097152 && fineY>= -2097152 && fineY<=2097152) {
                        [dynSample,fineX] dynSample[6] = fineX;
                        [dynSample,fineY] dynSample[7] = fineY;
                    }
                }
                [workspacePointer,kind,flags,x,y,w,h,pressure] var result = workspacePointer(kind,flags,x,y,w,h,pressure);
                [dynSample] dynSample[11] = 0;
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

unverified proc openExample(action,w,h) uses [rampBegin,curveFocus,fxBegin,fxChoose,resetSelection,layerSelect,selectBox,clearSelectionSteps,warpBegin,nameBundledLayers,statusTitle,msg,msg1,msg2,classOf,ns,acceptFile,host,selectionCommand,opacityUI,forgetProjectFile] {
    [msg,msg2,classOf,ns,action] var url = msg2(msg(classOf("NSBundle"),"mainBundle"),"URLForResource:withExtension:",
        ns(action==53 ? "kites" : action==52 ? "courier" : action==51 ? "postcard" : action==50 ? "aurora" : action==49 ? "crane" : action==39 ? "motion" : (action==42 || action==44) ? "halo" : action==43 || action==48 ? "twilight" : "sample"),ns(action==49 ? "svg" : action==39 ? "png" : "ora"));
    [acceptFile,url,w,h] if (acceptFile(url,w,h)!=1) { [] return 0; }
    [action] if (action==53) {
        [forgetProjectFile] forgetProjectFile();
        [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   風中的鯉魚旗（連動圖層範例）","KritaCL   ·   Carp in the Wind (Clone Layer Example)"));
        [] return 1;
    }
    [action] if (action==52) {
        [forgetProjectFile] forgetProjectFile();
        [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   彗星信差（上色遮罩範例）","KritaCL   ·   Comet Courier (Colorize Mask Example)"));
        [] return 1;
    }
    [action] if (action==51) {
        [forgetProjectFile] forgetProjectFile();
        [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   旅行手札（效果遮罩範例）","KritaCL   ·   Postcard (Effect Mask Example)"));
        [] return 1;
    }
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
