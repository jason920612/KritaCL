unverified proc allowVectorReplace() uses [vectorDirty,closePrompt,fileCommand] {
    [vectorDirty] if (!vectorDirty()) { [] return 1; }
    [closePrompt] var choice = closePrompt(1);
    [choice,fileCommand] return choice==1 || choice==2 && fileCommand(14);
}
unverified proc allowClose() uses [paintUp,paintDirty,closePrompt,fileCommand,vectorDirty] {
    [paintUp] paintUp();
    [paintDirty,vectorDirty] if (!paintDirty() && !vectorDirty()) { [] return 1; }
    [closePrompt] var choice = closePrompt(0);
    [choice,fileCommand] return choice==1 || choice==2 && fileCommand(7);
}

// Hand non-canvas events (traffic lights, resizing, window ordering) to AppKit.
unverified proc dispatchInput(event,w,h) uses [msg,host,dimension,pointerEvent,keyEvent,keyReleased,scrollZoom,msg1,state,abiPressure,cocoa,sel,setPenPressure,popupOpen,nudge,boardEvent,layerCommand,timeline,timelineCommand,pauseFrames,stripClick] {
    [msg,event] var kind = msg(event,"type");
    [msg,event,host] if (msg(event,"window")==host[1]) {
        [kind] if (kind==10) {
            [msg,event] var key = msg(event,"keyCode");
            [msg,event] var mods = msg(event,"modifierFlags");
            [mods,key,timeline] if (!(mods/1048576%2) && (key==17 || key==35 || key==43 || key==47 || (key==53 && timeline[0]))) {
                [key,msg,event] if ((key==17 || key==35) && msg(event,"isARepeat")) { [] return 0; }
                [timelineCommand,key] return timelineCommand(key==35 ? 1 : key==43 ? 2 : key==47 ? 3 : 0);
            }
            [pauseFrames] pauseFrames();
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
            [msg,event,key] if (msg(event,"isARepeat") && (key==48 || key==14 || key==9 || key==7 || key==40 || key==16 || key==46)) { [] return 0; }
            [keyEvent,key,mods,w,h] return keyEvent(key,mods,w,h);
        }
        [kind] if (kind==11) { [keyReleased,msg,event] return keyReleased(msg(event,"keyCode")); }
        [kind] if (kind>=1 && kind<=7 || kind==22) {
            [dimension,event] var x = dimension(event,"locationInWindow",0);
            [dimension,event,h] var y = h-1-dimension(event,"locationInWindow",1);
            [kind,popupOpen,stripClick,x,y,w,h] if (kind==1 && !popupOpen() && stripClick(x,y,w,h)) { [] return 1; }
            [kind] if (kind==1 || kind==3) { [pauseFrames] pauseFrames(); }
            [kind] if (kind==22) {
                [scrollZoom,dimension,event,x,y,w,h] return scrollZoom(dimension(event,"scrollingDeltaY",0),x,y,w,h);
            }
            [state,x,y,w,h,kind,popupOpen] if (popupOpen() || state[10] && kind!=5 ||
                (kind==1 || kind==3) && x>=2 && x<w-2 && y>=0 && y<h-2) {
                [kind] if (kind==1 || kind==6) {
                    [setPenPressure,msg,event,abiPressure,cocoa,sel] setPenPressure(msg(event,"subtype")==1 ?
                        abiPressure(cocoa[0],event,sel("pressure")) : 256);
                }
                [pointerEvent,kind,x,y,w,h] return pointerEvent(kind,x,y,w,h);
            }
        }
    }
    [msg1,host,event] msg1(host[0],"sendEvent:",event);
    [] return 0;
}
unverified proc runWindow(smoke) uses [host,dimension,paintInit,controlInit,present,msg,classOf,msg4,dispatchInput,fileCommand,allowClose,eventAction,msg1,paintDirty,controlResize,warn,keyReleased,loadBrushProfile,saveBrushProfile,timeline,advanceFrame,clockNow,nextWake,vectorDirty,vectorReset,leaveVectorMode,allowVectorReplace,refreshBrushMenu] {
    [host,dimension] var w = dimension(host[2],"bounds",2);
    [host,dimension] var h = dimension(host[2],"bounds",3);
    [host,dimension] var scale = dimension(host[1],"backingScaleFactor",0);
    [paintInit] var canvas = paintInit();
    [canvas] if (!canvas) { [] return 3; }
    [controlInit,canvas,w,h] controlInit(canvas,w,h);
    [smoke] if (!smoke) { [loadBrushProfile] loadBrushProfile(); }
    [refreshBrushMenu] refreshBrushMenu();
    [present,w,h,scale] if (!present(w,h,scale,1)) { [warn] warn("Metal presentation failed.\n"); [] return 4; }
    [msg,classOf] var future = msg(classOf("NSDate"),"distantFuture");
    [] var done = 0;
    [done] while (!done) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [msg4,host,future,smoke,nextWake] var event = msg4(host[0],"nextEventMatchingMask:untilDate:inMode:dequeue:",-1,smoke ? 0 : nextWake(future),host[7],1);
        [event,dispatchInput,w,h] var action = event ? dispatchInput(event,w,h) : 0;
        [msg,host] msg(host[0],"updateWindows");
        [eventAction,w,h] var menu = eventAction(w,h);
        [menu] if (menu) { [menu] action = menu; }
        [action] if (action==3 || action>=5) {
            [action] var replace = action==8 || action==9 || action==12;
            [action,replace,allowVectorReplace,allowClose] if (action==15 ? allowVectorReplace() : !replace || allowClose()) {
                [fileCommand,action,replace] if (fileCommand(action) && replace) {
                    [action] if (action!=8) {
                        [leaveVectorMode] leaveVectorMode();
                        [vectorReset] vectorReset();
                        [timeline] timeline[2] = 12;
                    }
                    [timeline] timeline[0] = 0;
                    [timeline] timeline[1] = 0;
                    [controlResize,w,h] controlResize(w,h);
                }
            }
            [] action = 1;
        }
        [msg,host,action] if (action==4 || !msg(host[1],"isVisible") && !msg(host[1],"isMiniaturized") && !msg(host[0],"isHidden")) {
            [allowClose] if (allowClose()) { [] done = 1; }
            else {
                [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
                [] action = 1;
            }
        }
        [msg,host] if (!msg(host[1],"isKeyWindow")) { [keyReleased] keyReleased(49); }
        [dimension,host] var ww = dimension(host[2],"bounds",2);
        [dimension,host] var hh = dimension(host[2],"bounds",3);
        [dimension,host] var ss = dimension(host[1],"backingScaleFactor",0);
        [ww,w,hh,h,ss,scale] if (ww!=w || hh!=h || ss!=scale) {
            [ww] w = ww;
            [hh] h = hh;
            [ss] scale = ss;
            [controlResize,w,h] action = controlResize(w,h);
        }
        [msg1,host,paintDirty,vectorDirty] msg1(host[1],"setDocumentEdited:",paintDirty() || vectorDirty());
        [timeline,advanceFrame,clockNow,action] if (timeline[1] && advanceFrame(clockNow()) && !action) { [] action = 2; }
        [action,done] if (action && !done) {
            [action] if (action==1) { [refreshBrushMenu] refreshBrushMenu(); }
            [present,w,h,scale,action] if (!present(w,h,scale,action==1)) {
                [warn] warn("Frame unavailable.\n");
            }
        }
        [msg,pool] msg(pool,"drain");
        [smoke,event] if (smoke && !event) { [] done = 1; }
    }
    [smoke] if (!smoke) { [saveBrushProfile] saveBrushProfile(); }
    [] return 0;
}
unverified proc main() uses [cocoaInit,msg,classOf,createWindow,graphicsInit,installMenu,runWindow,host,nargs,arg,warn] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [classOf,msg] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [createWindow,graphicsInit,installMenu] if (!createWindow(1180,730) || !graphicsInit() || !installMenu()) {
        [warn] warn("Unable to initialize the Mac window and Metal device.\n");
        [] return 2;
    }
    [runWindow,nargs,arg] var status = runWindow(nargs()>1 && arg(1)=="--smoke");
    [host,msg] msg(host[1],"close");
    [msg,pool] msg(pool,"drain");
    [status] return status;
}
