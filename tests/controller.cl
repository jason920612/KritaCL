// Headless input replay. Only the system drawing operations are replaced.
// Check color wheel pixels at the red ring, white vertex and black vertex.
buffer wheelOK[1];
unverified proc rect(ax,ay,aw,ah,color) uses [] { [] return 0; }
unverified proc line(ax,ay,bx,by,size,color) uses [] { [] return 0; }
unverified proc disk(ax,ay,rad,color) uses [] { [] return 0; }
unverified proc label(ax,ay,sz,color,txt) uses [] { [] return 0; }
unverified proc uiBlit(ptr,ax,ay) uses [wheelOK,load32] {
    [wheelOK,load32,ptr] wheelOK[0] = load32(ptr,4*(192*384+364))==4294901760 &&
        load32(ptr,4*(262*384+72))==4294967295 && load32(ptr,4*(262*384+312))==4278190080;
    [] return 0;
}

unverified proc testKeys() uses [keyEvent,keyReleased,state,scrollZoom,controlResize] {
    [keyEvent,state] if (keyEvent(14,0,900,580)!=1 || state[3]!=1) { [] return 11; }
    [keyEvent,state] if (keyEvent(14,0,900,580)!=1 || state[3]!=0) { [] return 12; }
    [keyEvent,keyReleased,state] if (keyEvent(49,0,900,580)!=1 || state[3]!=3 ||
        keyEvent(49,0,900,580)!=0 || !keyReleased(49) || state[3]!=0) { [] return 13; }
    [keyEvent] if (keyEvent(1,1048576,900,580)!=3 || keyEvent(12,1048576,900,580)!=4) { [] return 14; }
    [keyEvent,state] if (!keyEvent(30,0,900,580) || state[0]!=7 || !keyEvent(33,0,900,580) || state[0]!=6) { [] return 15; }
    [keyEvent,state] if (!keyEvent(18,0,900,580) || state[4]!=100 ||
        !keyEvent(29,0,900,580) || state[4]!=48) { [] return 16; }
    [scrollZoom,state] if (scrollZoom(5,10,50,900,580) || !scrollZoom(5,352,305,900,580) ||
        state[4]<=48 || state[5]+state[7]/2!=352 || state[6]+state[8]/2!=305) { [] return 17; }
    [controlResize] controlResize(900,580);
    [] return 0;
}

unverified proc testDock() uses [pointerEvent,state,drawUI,wheelOK] {
    // Toolbar slider capture survives leaving the window, then releases.
    [pointerEvent,state] if (!pointerEvent(1,348,28,900,580) || state[0]!=1 ||
        !pointerEvent(6,980,-50,900,580) || state[0]!=100 ||
        !pointerEvent(2,0,520,900,580) || state[0]!=1 ||
        pointerEvent(6,400,28,900,580)) { [] return 21; }
    [pointerEvent,state] if (!pointerEvent(1,608,28,900,580) || state[2]!=0 ||
        !pointerEvent(2,710,28,900,580) || state[2]!=100) { [] return 22; }
    [pointerEvent,state] if (!pointerEvent(1,744,401,900,580) || state[0]!=6 || state[2]!=100) { [] return 23; }
    [pointerEvent,state] if (!pointerEvent(1,675,325,900,580) || state[1]!=16777215) { [] return 24; }
    [pointerEvent,state] if (!pointerEvent(1,862,190,900,580) || state[1]!=16711680 ||
        !pointerEvent(2,862,190,900,580)) { [] return 25; }
    [drawUI] drawUI(900,580);
    [wheelOK] if (!wheelOK[0]) { [] return 26; }
    [pointerEvent,state] if (!pointerEvent(1,716,225,900,580) || state[1]!=16777215 ||
        !pointerEvent(6,836,225,900,580) || state[1]!=0 ||
        !pointerEvent(2,776,121,900,580) || state[1]!=16711680) { [] return 27; }
    [pointerEvent] if (pointerEvent(1,826,28,900,580)!=3) { [] return 28; }
    [] return 0;
}

unverified proc testCanvas(canvas) uses [state,pointerEvent,scrollZoom,load32,rasterOffset,keyEvent] {
    // At 48%, the canvas centre maps exactly to pixel (600,400).
    [pointerEvent] if (pointerEvent(1,352,305,900,580)!=2) { [] return 31; }
    [scrollZoom] if (scrollZoom(5,352,305,900,580)!=0) { [] return 32; }
    [pointerEvent] if (pointerEvent(6,400,305,900,580)!=2 || pointerEvent(2,448,305,900,580)!=2) { [] return 33; }
    [load32,canvas,rasterOffset] if (load32(canvas,rasterOffset(800,400))!=4294901760) { [] return 34; }
    [keyEvent,load32,canvas,rasterOffset] if (keyEvent(6,1048576,900,580)!=2 ||
        load32(canvas,rasterOffset(600,400))!=4294967295 || keyEvent(6,1179648,900,580)!=2) { [] return 35; }
    [pointerEvent,state] if (!pointerEvent(1,26,182,900,580) || state[3]!=2 ||
        !pointerEvent(1,352,305,900,580) || state[3]!=0 || state[1]!=16711680) { [] return 36; }
    [pointerEvent,state] if (!pointerEvent(1,26,230,900,580) || state[3]!=3 ||
        pointerEvent(1,352,305,900,580) || !pointerEvent(2,382,315,900,580) ||
        state[5]!=94 || state[6]!=123) { [] return 37; }
    [pointerEvent,state] if (!pointerEvent(1,26,291,900,580) || state[5]!=64 || state[6]!=113) { [] return 38; }
    [pointerEvent] if (pointerEvent(1,861,518,900,580)!=2 || pointerEvent(1,26,28,900,580)!=2 ||
        pointerEvent(1,67,28,900,580)!=2) { [] return 39; }
    [] return 0;
}

unverified proc main() uses [nativeInit,paintInit,controlInit,drawUI,put,num,testKeys,testDock,testCanvas] {
    [nativeInit] if (!nativeInit()) { [] return 1; }
    [paintInit] var canvas = paintInit();
    [canvas] if (!canvas) { [] return 2; }
    [controlInit,canvas] controlInit(canvas,900,580);
    [drawUI] drawUI(900,580);
    [testKeys] var failed = testKeys();
    [failed] if (!failed) { [testDock] failed = testDock(); }
    [failed] if (!failed) { [testCanvas,canvas] failed = testCanvas(canvas); }
    [failed] if (failed) {
        [put] put("controller test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("controller tests passed\n");
    [] return 0;
}
