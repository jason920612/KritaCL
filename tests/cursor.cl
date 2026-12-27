// Native offscreen render checks. No document memory, timers, or live
// window are involved. The rendered marks exist only in the temporary UI.
buffer state[64];
buffer pen[17];
buffer timeline[9];
unverified proc paintUp() uses [] { [] return 0; }
buffer blendPopup[1];
buffer cursorPopup[1];
// The standalone graphics target has no controller. The controller suite
// separately exercises the live forward and inverse projection helpers.
unverified proc mirroredView() uses [state] { [state] return state[20]; }
unverified proc viewColumn(col) uses [mirroredView,docWidth] {
    [mirroredView,docWidth,col] return mirroredView() ? docWidth()-1-col : col;
}
unverified proc canvasColumn(x) uses [state,viewColumn] {
    [state,viewColumn,x] return viewColumn((x-state[5])*100/state[4]);
}
unverified proc drawUI(w,h) uses [] { [] return 0; }
unverified proc uiDocumentSize() uses [] { [] return "1200 × 800 px"; }
unverified proc stripX(w) uses [] { [] return 52; }
unverified proc stripY(h) uses [] { [h] return h-77; }
unverified proc stripWidth(w) uses [] { [w] return w-300; }
unverified proc popupOpen() uses [cursorPopup] { [cursorPopup] return cursorPopup[0]; }
unverified proc uiClamp(v,lo,hi) uses [] { [v,lo,hi] return v<lo ? lo : v>hi ? hi : v; }
unverified proc uiValue(n,unitText) uses [capture,put,num,finish] {
    [capture] capture();
    [num,n] num(n);
    [put,unitText] put(unitText);
    [finish] return finish();
}

unverified proc motionChecks() uses [state,cursorMove,cursorHide,cursorOpen,hoverPoint,blendPopup,timeline,cursorPopup] {
    [state] state[0] = 20;
    [state] state[4] = 48;
    [state] state[5] = 64;
    [state] state[6] = 113;
    [state] state[7] = 576;
    [state] state[8] = 384;
    [cursorMove,cursorOpen,hoverPoint] if (cursorMove(63,113,900,580) || cursorMove(640,305,900,580) ||
        cursorMove(352,305,900,580)!=2 || cursorMove(352,305,900,580) || !cursorOpen(900,580) ||
        hoverPoint[3]!=600 || hoverPoint[4]!=400) { [] return 11; }
    [cursorMove,cursorOpen,cursorHide] if (cursorMove(354,305,900,580)!=2 || cursorMove(354,90,900,580)!=2 ||
        cursorOpen(900,580) || cursorHide()) { [] return 12; }
    [state] state[4] = 200;
    [state] state[5] = 0;
    [state] state[6] = 0;
    [state] state[7] = 2400;
    [state] state[8] = 1600;
    [cursorMove,cursorOpen] if (cursorMove(40,70,900,580) || cursorMove(540,40,900,580) ||
        cursorMove(640,170,900,580)!=2 || cursorMove(641,171,900,580) || !cursorOpen(900,580)) { [] return 13; }
    [blendPopup] blendPopup[0] = 1;
    [cursorOpen] if (cursorOpen(900,580)) { [] return 14; }
    [blendPopup] blendPopup[0] = 0;
    [cursorPopup] cursorPopup[0] = 1;
    [cursorOpen] if (cursorOpen(900,580)) { [] return 15; }
    [cursorPopup] cursorPopup[0] = 0;
    [timeline] timeline[0] = 1;
    [cursorMove,cursorOpen] if (cursorMove(300,525,900,580)!=2 || cursorOpen(900,580)) { [] return 16; }
    [timeline] timeline[1] = 1;
    [cursorMove] if (cursorMove(300,225,900,580)) { [] return 17; }
    [timeline] timeline[1] = 0;
    [timeline] timeline[0] = 0;
    [] return 0;
}

unverified proc cursorAlpha(ptr,x,y) uses [load32] {
    [load32,ptr,x,y] return load32(ptr,(y*900+x)*4)/16777216;
}

unverified proc footprintChecks() uses [state,setBrushStyle,setBrushSymmetry,beginUI,cursorMove,drawCursor,abiCall,symbol,surface,cursorAlpha,finishUI,hoverPoint] {
    [state] state[14] = 1;
    [state] state[4] = 50;
    [state] state[5] = 100;
    [state] state[6] = 100;
    [state] state[7] = 600;
    [state] state[8] = 400;
    [state] state[0] = 40;
    [setBrushStyle] setBrushStyle(1);
    [setBrushSymmetry] setBrushSymmetry(3);
    [beginUI,cursorMove,drawCursor] if (!beginUI(900,580,1) || !cursorMove(200,200,900,580) ||
        !drawCursor(900,580)) { [] return 21; }
    [abiCall,symbol,surface] var ptr = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
    // Four reflected centres, then one point on the original long axis
    // and its reflected counterpart. The other diagonal must stay clear.
    [ptr,cursorAlpha] if (!ptr || !cursorAlpha(ptr,200,200) || !cursorAlpha(ptr,599,200) ||
        !cursorAlpha(ptr,200,399) || !cursorAlpha(ptr,599,399) ||
        !cursorAlpha(ptr,214,186) || !cursorAlpha(ptr,585,186) ||
        cursorAlpha(ptr,214,214) || cursorAlpha(ptr,585,214)) { [] return 22; }
    [finishUI] finishUI();
    // The same pointer now addresses the reflected document column. Both
    // slanted nib outlines reverse, independent of brush symmetry.
    [state] state[20] = 1;
    [beginUI,cursorMove,drawCursor,hoverPoint] if (!beginUI(900,580,1) || cursorMove(200,200,900,580)!=2 ||
        hoverPoint[3]!=999 || !drawCursor(900,580)) { [] return 25; }
    [abiCall,symbol,surface] ptr = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
    [ptr,cursorAlpha] if (!ptr || !cursorAlpha(ptr,200,200) || !cursorAlpha(ptr,599,200) ||
        cursorAlpha(ptr,214,186) || cursorAlpha(ptr,585,186) ||
        !cursorAlpha(ptr,214,214) || !cursorAlpha(ptr,585,214)) { [] return 26; }
    [finishUI] finishUI();
    [state] state[20] = 0;
    [state] state[14] = 0;
    [state] state[3] = 1;
    [beginUI,cursorMove,drawCursor] if (!beginUI(900,580,1) || !cursorMove(110,110,900,580) ||
        !drawCursor(900,580)) { [] return 23; }
    [abiCall,symbol,surface] ptr = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
    // Erasers remain round even with an ink nib selected. The ring clips
    // to the document; the coordinate readout occupies the original footer.
    [cursorAlpha,ptr] if (!cursorAlpha(ptr,130,110) || cursorAlpha(ptr,90,110) ||
        !cursorAlpha(ptr,20,560) || cursorAlpha(ptr,260,560)) { [] return 24; }
    [finishUI] finishUI();
    [] return 0;
}

unverified proc cursorSizeChecks() uses [setExtent,restoreExtent,state,setBrushSymmetry,cursorMove,beginUI,drawCursor,abiCall,symbol,surface,cursorAlpha,finishUI,hoverPoint] {
    [setExtent] var previous = setExtent(191,319);
    [state] state[4] = 100;
    [state] state[5] = 100;
    [state] state[6] = 100;
    [state] state[7] = 191;
    [state] state[8] = 319;
    [setBrushSymmetry] setBrushSymmetry(3);
    [beginUI,cursorMove,drawCursor] if (!beginUI(900,580,1) || !cursorMove(120,120,900,580) ||
        !drawCursor(900,580)) { [] return 31; }
    [abiCall,symbol,surface] var ptr = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
    [cursorAlpha,ptr] if (!cursorAlpha(ptr,120,120) || !cursorAlpha(ptr,270,120) ||
        !cursorAlpha(ptr,120,398) || !cursorAlpha(ptr,270,398)) { [] return 32; }
    [finishUI] finishUI();
    [setExtent] setExtent(1,1);
    [state] state[4] = 5;
    [state] state[7] = 1;
    [state] state[8] = 1;
    [cursorMove,hoverPoint] if (cursorMove(100,100,900,580)!=2 || hoverPoint[3] || hoverPoint[4] ||
        cursorMove(101,100,900,580)!=2 || cursorMove(100,101,900,580)) { [] return 33; }
    [restoreExtent,previous] restoreExtent(previous);
    [] return 0;
}

unverified proc main() uses [cocoaInit,msg,classOf,graphicsInit,installCursorTracking,msgV,vec,motionChecks,footprintChecks,put,num,cursorSizeChecks] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,classOf] msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit] if (!graphicsInit()) { [] return 2; }
    [msgV,msg,classOf,vec] var view = msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,900,580));
    [installCursorTracking,view,msg] if (!installCursorTracking(view) || !msg(msg(view,"trackingAreas"),"count")) { [] return 3; }
    [msg,view] msg(view,"release");
    [motionChecks] var failed = motionChecks();
    [failed] if (!failed) { [footprintChecks] failed = footprintChecks(); }
    [failed] if (!failed) { [cursorSizeChecks] failed = cursorSizeChecks(); }
    [msg,pool] msg(pool,"drain");
    [failed] if (failed) {
        [put] put("cursor test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("cursor tests passed\n");
    [] return 0;
}
