unverified proc saveDocument() uses [paintUp,state,snapshot,savePanel,releaseImage,paintSaved,msg1,host,ns] {
    [paintUp] paintUp();
    [state] state[10] = 0;
    [snapshot,state] var image = snapshot(state[9],1200,800);
    [savePanel,image] var result = savePanel(image);
    [image] if (image) { [releaseImage,image] releaseImage(image); }
    [result] if (result==1) {
        [paintSaved] paintSaved();
        [msg1,host,ns] msg1(host[1],"setTitle:",ns("KritaCL   ·   PNG 已儲存"));
    }
    [result] if (result<0) {
        [msg1,host,ns] msg1(host[1],"setTitle:",ns("KritaCL   ·   儲存失敗，請選擇其他位置"));
    }
    [result] return result==1;
}
unverified proc allowClose() uses [paintUp,paintDirty,closePrompt,saveDocument] {
    [paintUp] paintUp();
    [paintDirty] if (!paintDirty()) { [] return 1; }
    [closePrompt] var choice = closePrompt();
    [choice,saveDocument] return choice==1 || choice==2 && saveDocument();
}

// Hand non-canvas events (traffic lights, resizing, window ordering) to AppKit.
unverified proc dispatchInput(event,w,h) uses [msg,host,dimension,pointerEvent,keyEvent,keyReleased,scrollZoom,msg1,state] {
    [msg,event] var kind = msg(event,"type");
    [msg,event,host] if (msg(event,"window")==host[1]) {
        [kind] if (kind==10) {
            [keyEvent,msg,event,w,h] return keyEvent(msg(event,"keyCode"),msg(event,"modifierFlags"),w,h);
        }
        [kind] if (kind==11) { [keyReleased,msg,event] return keyReleased(msg(event,"keyCode")); }
        [kind] if (kind==1 || kind==2 || kind==6 || kind==22) {
            [dimension,event] var x = dimension(event,"locationInWindow",0);
            [dimension,event,h] var y = h-1-dimension(event,"locationInWindow",1);
            [kind] if (kind==22) {
                [scrollZoom,dimension,event,x,y,w,h] return scrollZoom(dimension(event,"scrollingDeltaY",0),x,y,w,h);
            }
            [state,x,y,w,h,kind] if (state[10] || kind==1 && x>=2 && x<w-2 && y>=0 && y<h-2) {
                [pointerEvent,kind,x,y,w,h] return pointerEvent(kind,x,y,w,h);
            }
        }
    }
    [msg1,host,event] msg1(host[0],"sendEvent:",event);
    [] return 0;
}
unverified proc runWindow(smoke) uses [host,dimension,paintInit,controlInit,present,msg,classOf,msg4,dispatchInput,saveDocument,allowClose,msg1,paintDirty,controlResize,warn,keyReleased] {
    [host,dimension] var w = dimension(host[2],"bounds",2);
    [host,dimension] var h = dimension(host[2],"bounds",3);
    [host,dimension] var scale = dimension(host[1],"backingScaleFactor",0);
    [paintInit] var canvas = paintInit();
    [canvas] if (!canvas) { [] return 3; }
    [controlInit,canvas,w,h] controlInit(canvas,w,h);
    [present,w,h,scale] if (!present(w,h,scale,1)) { [warn] warn("Metal presentation failed.\n"); [] return 4; }
    [msg,classOf] var future = msg(classOf("NSDate"),"distantFuture");
    [] var done = 0;
    [done] while (!done) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [msg4,host,future,smoke] var event = msg4(host[0],"nextEventMatchingMask:untilDate:inMode:dequeue:",-1,smoke ? 0 : future,host[7],1);
        [event,dispatchInput,w,h] var action = event ? dispatchInput(event,w,h) : 0;
        [msg,host] msg(host[0],"updateWindows");
        [action] if (action==3) { [saveDocument] saveDocument(); [] action = 1; }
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
        [msg1,host,paintDirty] msg1(host[1],"setDocumentEdited:",paintDirty());
        [action,done] if (action && !done) {
            [present,w,h,scale,action] if (!present(w,h,scale,action==1)) {
                [warn] warn("Frame unavailable.\n");
            }
        }
        [msg,pool] msg(pool,"drain");
        [smoke,event] if (smoke && !event) { [] done = 1; }
    }
    [] return 0;
}
unverified proc main() uses [cocoaInit,msg,classOf,createWindow,graphicsInit,runWindow,host,nargs,arg,warn] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [classOf,msg] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [createWindow,graphicsInit] if (!createWindow(1180,730) || !graphicsInit()) {
        [warn] warn("Unable to initialize the Mac window and Metal device.\n");
        [] return 2;
    }
    [runWindow,nargs,arg] var status = runWindow(nargs()>1 && arg(1)=="--smoke");
    [host,msg] msg(host[1],"close");
    [msg,pool] msg(pool,"drain");
    [status] return status;
}
