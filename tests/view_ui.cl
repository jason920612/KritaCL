// The right-hand cluster has the same hit geometry at every window size.
// Test both ends of the angle button and the adjacent inactive gap.
unverified proc viewUIHits(w,h) uses [uiHit] {
    [h] var y = h-13;
    [uiHit,w,h,y] if (uiHit(w-243,h-26,w,h)!=15 || uiHit(w-174,h-1,w,h)!=15 ||
        uiHit(w-208,y,w,h)!=15 || uiHit(w-244,y,w,h)!=1 || uiHit(w-173,y,w,h)!=7) { [] return 471; }
    [uiHit,w,h,y] if (uiHit(w-470,y,w,h)!=10 || uiHit(w-400,y,w,h)!=11 ||
        uiHit(w-318,y,w,h)!=5 || uiHit(w-139,y,w,h)!=7 || uiHit(w-86,y,w,h)!=6 ||
        uiHit(w-52,y,w,h)!=1 || uiHit(w-19,y,w,h)!=8) { [] return 472; }
    [] return 0;
}

// Read backing pixels before finishUI releases the bitmap. The icon has
// a clear center and a light left edge at either backing scale. Also check
// that the gaps before the paper and angle controls remain unobstructed.
unverified proc viewUIInk(ptr,w,h,scale,turned) uses [load32] {
    [ptr] if (!ptr) { [] return 474; }
    [w,h,scale] var offset = ((h-13)*scale*w+w-243)*scale*4;
    [scale] var step = 4*scale;
    [load32,ptr,offset,step] var fill = load32(ptr,offset+3*step);
    [load32,ptr,offset,step] var gap = load32(ptr,offset-3*step);
    [load32,ptr,offset,step,gap,fill] if (fill==gap || fill!=load32(ptr,offset+14*step) ||
        fill==load32(ptr,offset+9*step) || gap!=load32(ptr,offset-64*step)) { [] return 475; }
    [load32,ptr,offset,step,fill,turned] if ((load32(ptr,offset-268*step)==fill)==turned) { [] return 476; }
    [] return 0;
}

unverified proc viewUIFrame(w,h,scale,degrees,zoom) uses [state,viewUIHits,beginUI,drawUI,cursorStatus,drawTimeline,abiCall,symbol,surface,viewUIInk,finishUI] {
    [viewUIHits,w,h] var result = viewUIHits(w,h);
    [result] if (result) { [result] return result; }
    [state,degrees] state[21] = degrees;
    [state,zoom] state[4] = zoom;
    [beginUI,w,h,scale] if (!beginUI(w,h,scale)) { [] return 473; }
    [drawUI,w,h] drawUI(w,h);
    [cursorStatus,h] cursorStatus(4095,4095,100,h);
    [drawTimeline,w,h] drawTimeline(w,h);
    [abiCall,symbol,surface] var ptr = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
    [viewUIInk,ptr,w,h,scale,degrees] result = viewUIInk(ptr,w,h,scale,degrees!=0);
    [finishUI] if (!finishUI()) { [] return 477; }
    [result] return result;
}

// Run inside a headless native test with an initialized paint document.
unverified proc checkViewUI() uses [msg1,ns,uiAngleText,vectorReset,state,controlInit,vectorAdd,vectorSet,enterVectorEdit,uiDiameter,viewUIFrame] {
    [msg1,ns,uiAngleText] if (!msg1(ns(uiAngleText(0)),"isEqualToString:",ns("0°")) ||
        !msg1(ns(uiAngleText(-179)),"isEqualToString:",ns("−179°")) ||
        !msg1(ns(uiAngleText(180)),"isEqualToString:",ns("+180°"))) { [] return 470; }
    [vectorReset] vectorReset();
    [controlInit,state] controlInit(state[9],900,580);
    [viewUIFrame] var status = viewUIFrame(900,580,1,-179,800);
    [state] state[3] = 3;
    [status] if (!status) { [viewUIFrame] status = viewUIFrame(1180,730,1,0,48); }
    [status] if (!status) {
        [vectorAdd,vectorSet,enterVectorEdit,uiDiameter] if (!vectorAdd(7,0,0,0,0,1,0,100) ||
            !vectorSet(7,0,0,1,1,4096,0,100) || !enterVectorEdit() || uiDiameter()!=8192) { [] status = 478; }
    }
    [status] if (!status) { [viewUIFrame] status = viewUIFrame(900,580,1,15,75); }
    [status] if (!status) { [viewUIFrame] status = viewUIFrame(1000,650,2,180,5); }
    [status] if (!status) { [viewUIFrame] status = viewUIFrame(1440,900,1,-1,100); }
    [vectorReset] vectorReset();
    [controlInit,state] controlInit(state[9],1180,730);
    [status] return status;
}
