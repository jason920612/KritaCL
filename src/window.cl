// Single-window macOS host. 0 NSApp, 1 window, 2 view, 3 CAMetalLayer,
// 4 device, 5 command queue, 6 Core Image context, 7 run-loop mode.
buffer host[8];

unverified proc createWindow(w,h) uses [msg,msg1,msg2,msgV,vec,host,ns,classOf,abiCall,symbol,load64,installMenu,statusTitle] {
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [msg1,host] msg1(host[0],"setActivationPolicy:",0);
    [msgV,msg,classOf,vec,w,h] var window = msgV(msg(classOf("NSWindow"),"alloc"),
        "initWithContentRect:styleMask:backing:defer:",15,2,0,0,vec(0,0,w,h));
    [host,window] host[1] = window;
    [window,installMenu] if (!window || !installMenu()) { [] return 0; }
    [msg,host] msg(host[0],"finishLaunching");
    [msg1,window] msg1(window,"setReleasedWhenClosed:",0);
    [msg1,window] msg1(window,"setAcceptsMouseMovedEvents:",1);
    [msg1,window,statusTitle] msg1(window,"setTitle:",statusTitle("KritaCL   ·   未命名","KritaCL   ·   Untitled"));
    [msgV,window,vec] msgV(window,"setContentMinSize:",0,0,0,0,vec(900,580,0,0));
    [msg,window] msg(window,"center");
    [msg1,window,classOf,ns] msg1(window,"setAppearance:",msg1(classOf("NSAppearance"),"appearanceNamed:",ns("NSAppearanceNameDarkAqua")));
    [host,msg,window] host[2] = msg(window,"contentView");
    [host,abiCall,symbol] host[4] = abiCall(symbol("MTLCreateSystemDefaultDevice"),0,0,0,0,0,0,0);
    [window,host] if (!window || !host[4]) { [] return 0; }
    [host,msg] host[5] = msg(host[4],"newCommandQueue");
    [host,msg2,classOf] host[6] = msg2(classOf("CIContext"),"contextWithMTLDevice:options:",host[4],0);
    [host,load64,symbol] host[7] = load64(symbol("NSDefaultRunLoopMode"));
    [msg,classOf] var layer = msg(classOf("CAMetalLayer"),"layer");
    [host,layer] host[3] = layer;
    [msg1,layer,host] msg1(layer,"setDevice:",host[4]);
    [msg1,layer] msg1(layer,"setPixelFormat:",80);
    [msg1,layer] msg1(layer,"setFramebufferOnly:",0);
    [msg1,host,layer] msg1(host[2],"setLayer:",layer);
    [msg1,host] msg1(host[2],"setWantsLayer:",1);
    [msg1,window] msg1(window,"makeKeyAndOrderFront:",0);
    [msg1,host] msg1(host[0],"activateIgnoringOtherApps:",1);
    [msg,host] msg(host[0],"updateWindows");
    [host,layer] return layer && host[5] && host[6] && host[7];
}
