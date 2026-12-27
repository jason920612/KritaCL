// Inspect real controls without showing a window. The Apply invocation
// is checked but never dispatched, so no preference store is written.
unverified proc dynCheckRoutes(root) uses [msg,msg1,msg2,classOf,sel,qvec,load64] {
    [msg,classOf] var app = msg(classOf("NSApplication"),"sharedApplication");
    [] var i = 1;
    [i] while (i<=14) {
        [msg1,root,i] var control = msg1(root,"viewWithTag:",i);
        [msg,control] var call = msg(control,"target");
        [call,msg,app,control,sel] if (!call || msg(control,"action")!=sel("invoke") ||
            msg(call,"target")!=app || msg(call,"selector")!=sel("stopModalWithCode:")) { [] return 0; }
        [qvec] var scratch = qvec(0,0,0,0);
        [msg2,call,scratch] msg2(call,"getArgument:atIndex:",scratch,2);
        [load64,scratch,i] if (load64(scratch)!=i) { [] return 0; }
        [i] i = i==7 ? 10 : i+1;
    }
    [] return 1;
}

unverified proc dynCheckControls(root) uses [dynCheckRoutes,msg,msg1,dimension,dynRespond,dynEditGet,dynEditCurve,ns] {
    [msg1,root] var tabs = msg1(root,"viewWithTag:",1);
    [msg1,root] var inputs = msg1(root,"viewWithTag:",2);
    [msg1,root] var examples = msg1(root,"viewWithTag:",3);
    [msg1,root] var graph = msg1(root,"viewWithTag:",40);
    [msg,graph] var initial = msg(graph,"image");
    [dynCheckRoutes,root,msg,tabs,inputs,examples,initial,dimension] if (!dynCheckRoutes(root) ||
        msg(tabs,"segmentCount")!=4 || msg(inputs,"numberOfItems")!=7 ||
        msg(examples,"numberOfItems")!=5 || !initial || dimension(initial,"size",0)!=388 ||
        dimension(initial,"size",1)!=228) { [] return 3902; }
    [msg1,examples] msg1(examples,"selectItemAtIndex:",1);
    [dynRespond,root,msg,graph,initial,dynEditGet,dynEditCurve] if (!dynRespond(root,3) || msg(graph,"image")==initial ||
        dynEditGet(0,0)!=2 || dynEditGet(1,0)!=3 || dynEditGet(2,0)!=1 ||
        dynEditGet(3,0) || dynEditCurve(0,32)!=50) { [] return 3903; }
    [msg1,tabs] msg1(tabs,"setSelectedSegment:",1);
    [dynRespond,root,msg,inputs,msg1,ns] if (!dynRespond(root,1) || msg(inputs,"indexOfSelectedItem")!=3 ||
        !msg1(msg(msg1(root,"viewWithTag:",34),"stringValue"),"isEqualToString:",ns("360°"))) { [] return 3904; }
    [msg1,inputs] msg1(inputs,"selectItemAtIndex:",4);
    [dynRespond,root,dynEditGet] if (!dynRespond(root,2) || dynEditGet(1,0)!=4) { [] return 3905; }
    [] var i = 0;
    [i] while (i<5) {
        [msg1,root,i] var slider = msg1(root,"viewWithTag:",10+i);
        [msg1,slider,i] msg1(slider,"setIntegerValue:",256-i*64);
        [dynRespond,root,i,dynEditGet] if (!dynRespond(root,10+i) || dynEditGet(1,i+1)!=256-i*64) { [] return 3906; }
        [i] i = i+1;
    }
    // Output changes must not publish or wipe a different channel.
    [msg1,tabs] msg1(tabs,"setSelectedSegment:",0);
    [dynRespond,root,msg,inputs,msg1] if (!dynRespond(root,1) || msg(inputs,"indexOfSelectedItem")!=2 ||
        msg(msg1(root,"viewWithTag:",10),"integerValue")!=38) { [] return 3907; }
    [dynRespond,root,dynEditGet,dynEditCurve] if (!dynRespond(root,4) || dynEditGet(0,0) ||
        dynEditCurve(0,32)!=32 || dynEditGet(1,0)!=4 || dynEditCurve(1,32)!=224) { [] return 3908; }
    [msg1,examples] msg1(examples,"selectItemAtIndex:",2);
    [dynRespond,root,msg,tabs,dynEditGet] if (!dynRespond(root,3) ||
        msg(tabs,"selectedSegment")!=1 || dynEditGet(1,0)!=6) { [] return 3909; }
    [msg1,examples] msg1(examples,"selectItemAtIndex:",3);
    [dynRespond,root,dynEditGet,dynEditCurve] if (!dynRespond(root,3) ||
        dynEditGet(0,0)!=5 || dynEditCurve(0,0)<=dynEditCurve(0,256)) { [] return 3910; }
    [msg1,examples] msg1(examples,"selectItemAtIndex:",4);
    [dynRespond,root,dynEditGet,msg,tabs] if (!dynRespond(root,3) || dynEditGet(2,0)!=1 ||
        msg(tabs,"selectedSegment")!=2 || !dynRespond(root,5)) { [] return 3911; }
    [] i = 0;
    [i] while (i<4) {
        [i,dynEditGet,dynEditCurve] if (dynEditGet(i,0) || dynEditCurve(i,128)!=128) { [] return 3912; }
        [i] i = i+1;
    }
    [msg1,tabs] msg1(tabs,"setSelectedSegment:",3);
    [dynRespond,root] if (!dynRespond(root,1)) { [] return 3913; }
    [msg1,inputs] msg1(inputs,"selectItemAtIndex:",1);
    [dynRespond,root,dynEditGet] if (!dynRespond(root,2) || dynEditGet(3,0)!=1) { [] return 3914; }
    [] return 0;
}

unverified proc checkDynamicsPanel() uses [dynEditBegin,dynEditGet,dynEditCancel,dynEditing,dynGet,brushStyle,dynWindow,msg,classOf,dynCheckControls,dynRespond,memAlloc,memFree,store32,load32,surface] {
    [dynEditBegin] if (!dynEditBegin()) { [] return 3900; }
    [memAlloc] var before = memAlloc(96);
    [before] if (!before) { [dynEditCancel] dynEditCancel(); [] return 3900; }
    [] var i = 0;
    [i] while (i<24) {
        [store32,before,i,dynEditGet] store32(before,i*4,dynEditGet(i/6,i%6));
        [i] i = i+1;
    }
    [surface] var ctx = surface[0];
    [surface] var height = surface[1];
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [dynWindow] var window = dynWindow();
    [msg,window] var root = msg(window,"contentView");
    [root,msg,window,dynCheckControls] var status = !root || msg(window,"isVisible") ? 3901 : dynCheckControls(root);
    [dynRespond,root,dynEditing] if (dynRespond(root,6) || dynEditing()) { [] status = 3915; }
    [window] if (window) { [msg,window] msg(window,"close"); }
    [msg,pool] msg(pool,"drain");
    [] i = 0;
    [i] while (i<24) {
        [load32,before,i,dynGet,brushStyle] if (load32(before,i*4)!=dynGet(brushStyle(),i/6,i%6)) { [] status = 3916; }
        [i] i = i+1;
    }
    [memFree,before] memFree(before);
    [ctx,height,surface,status] return ctx==surface[0] && height==surface[1] ? status : 3917;
}
