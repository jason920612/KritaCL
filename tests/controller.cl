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

unverified proc testKeys() uses [keyEvent,keyReleased,state,scrollZoom,controlResize,pointerEvent] {
    [keyEvent,state] if (keyEvent(14,0,900,580)!=1 || state[3]!=1) { [] return 11; }
    [keyEvent,state] if (keyEvent(14,0,900,580)!=1 || state[3]!=0) { [] return 12; }
    [keyEvent,keyReleased,state] if (keyEvent(49,0,900,580)!=1 || state[3]!=3 ||
        keyEvent(49,0,900,580)!=0 || !keyReleased(49) || state[3]!=0) { [] return 13; }
    [keyEvent] if (keyEvent(1,1048576,900,580)!=7 || keyEvent(12,1048576,900,580)!=4) { [] return 14; }
    [keyEvent,state] if (!keyEvent(30,0,900,580) || state[0]!=7 || !keyEvent(33,0,900,580) || state[0]!=6) { [] return 15; }
    [keyEvent,state] if (!keyEvent(18,0,900,580) || state[4]!=100 ||
        !keyEvent(29,0,900,580) || state[4]!=48) { [] return 16; }
    [scrollZoom,state] if (scrollZoom(5,10,50,900,580) || !scrollZoom(5,352,305,900,580) ||
        state[4]<=48 || state[5]+state[7]/2!=352 || state[6]+state[8]/2!=305) { [] return 17; }
    [keyEvent,state,pointerEvent] if (!keyEvent(7,0,900,580) || state[1]!=16777215 ||
        !pointerEvent(1,240,28,900,580) || state[1]!=1777707 ||
        !keyEvent(2,0,900,580) || state[1]!=0) { [] return 18; }
    [keyEvent] if (keyEvent(1,1572864,900,580)!=3 || keyEvent(1,1179648,900,580)!=6 ||
        keyEvent(31,1048576,900,580)!=5) { [] return 19; }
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
    [pointerEvent,state] if (!pointerEvent(1,744,339,900,580) || state[0]!=6 || state[2]!=100) { [] return 23; }
    [pointerEvent,state] if (!pointerEvent(1,675,300,900,580) || state[1]!=16777215) { [] return 24; }
    [pointerEvent,state] if (!pointerEvent(1,862,190,900,580) || state[1]!=16711680 ||
        !pointerEvent(2,862,190,900,580)) { [] return 25; }
    [drawUI] drawUI(900,580);
    [wheelOK] if (!wheelOK[0]) { [] return 26; }
    [pointerEvent,state] if (!pointerEvent(1,716,225,900,580) || state[1]!=16777215 ||
        !pointerEvent(6,836,225,900,580) || state[1]!=0 ||
        !pointerEvent(2,776,121,900,580) || state[1]!=16711680) { [] return 27; }
    [pointerEvent] if (pointerEvent(1,826,28,900,580)!=7) { [] return 28; }
    [pointerEvent] if (pointerEvent(1,430,568,900,580)!=5 ||
        pointerEvent(1,500,568,900,580)!=6 || pointerEvent(1,582,568,900,580)!=3) { [] return 29; }
    [] return 0;
}

unverified proc testCanvas(canvas) uses [state,pointerEvent,scrollZoom,load32,rasterOffset,keyEvent] {
    // At 48%, the canvas centre maps exactly to pixel (600,400).
    [pointerEvent] if (pointerEvent(1,352,305,900,580)!=2) { [] return 31; }
    [scrollZoom] if (scrollZoom(5,352,305,900,580)!=0) { [] return 32; }
    [pointerEvent] if (pointerEvent(6,400,305,900,580)!=2 || pointerEvent(2,448,305,900,580)!=2) { [] return 33; }
    [load32,canvas,rasterOffset] if (load32(canvas,rasterOffset(800,400))!=4294901760) { [] return 34; }
    [keyEvent,load32,canvas,rasterOffset] if (keyEvent(6,1048576,900,580)!=1 ||
        load32(canvas,rasterOffset(600,400))!=4294967295 || keyEvent(6,1179648,900,580)!=1) { [] return 35; }
    [pointerEvent,state] if (!pointerEvent(1,26,182,900,580) || state[3]!=2 ||
        !pointerEvent(1,352,305,900,580) || state[3]!=0 || state[1]!=16711680) { [] return 36; }
    [pointerEvent,state] if (!pointerEvent(1,26,230,900,580) || state[3]!=3 ||
        pointerEvent(1,352,305,900,580) || !pointerEvent(2,382,315,900,580) ||
        state[5]!=94 || state[6]!=123) { [] return 37; }
    [pointerEvent,state] if (!pointerEvent(1,26,291,900,580) || state[5]!=64 || state[6]!=113) { [] return 38; }
    [pointerEvent] if (pointerEvent(1,826,410,900,580)!=2 || pointerEvent(1,26,28,900,580)!=1 ||
        pointerEvent(1,67,28,900,580)!=1) { [] return 39; }
    [] return 0;
}

unverified proc testLayerControls() uses [pointerEvent,layerCount,layerActive,layerId,layerVisible,layerOpacity,keyEvent,drawUI] {
    [pointerEvent,layerCount,layerActive] if (!pointerEvent(1,722,410,900,580) ||
        layerCount()!=2 || layerActive()!=1) { [] return 41; }
    [pointerEvent,layerActive,layerId] if (!pointerEvent(1,784,410,900,580) ||
        layerActive()!=0 || layerId(0)!=2 || !pointerEvent(1,754,410,900,580) ||
        layerActive()!=1 || layerId(1)!=2) { [] return 42; }
    [pointerEvent,layerActive,layerVisible] if (!pointerEvent(1,751,487,900,580) ||
        layerActive()!=0 || !pointerEvent(1,681,467,900,580) || layerVisible(1)) { [] return 43; }
    [pointerEvent,layerOpacity] if (!pointerEvent(1,734,439,900,580) ||
        !pointerEvent(6,776,439,900,580) || layerOpacity(0)!=100 ||
        !pointerEvent(2,795,439,900,580) || layerOpacity(0)!=61) { [] return 44; }
    [keyEvent,layerOpacity] if (keyEvent(6,1048576,900,580)!=1 || layerOpacity(0)!=100) { [] return 45; }
    [pointerEvent,layerCount] if (!pointerEvent(1,875,410,900,580) || layerCount()!=1) { [] return 46; }
    [keyEvent,layerCount,layerVisible] if (keyEvent(6,1048576,900,580)!=1 ||
        layerCount()!=2 || layerVisible(1)) { [] return 47; }
    [pointerEvent,layerCount] if (!pointerEvent(1,722,410,900,580) || !pointerEvent(1,722,410,900,580) ||
        !pointerEvent(1,722,410,900,580) || layerCount()!=4) { [] return 48; }
    [drawUI] drawUI(900,580);
    [pointerEvent,layerActive] if (!pointerEvent(1,751,536,900,580) || layerActive()!=0) { [] return 49; }
    [] return 0;
}

unverified proc testPanels() uses [keyEvent,state,pointerEvent,scrollZoom,smoothing] {
    [smoothing] var before = smoothing();
    [keyEvent,pointerEvent,smoothing,before] if (!keyEvent(9,0,900,580) || smoothing()==before ||
        !pointerEvent(1,26,348,900,580) || smoothing()!=before) { [] return 50; }
    [keyEvent,state] if (!keyEvent(48,0,900,580) || !state[14] ||
        state[4]!=69 || state[5]!=36 || state[6]!=14) { [] return 51; }
    // The old save button area belongs to the canvas now.
    [pointerEvent] if (pointerEvent(1,826,28,900,580)==7) { [] return 52; }
    [pointerEvent] pointerEvent(2,826,28,900,580);
    [keyEvent,state] if (!keyEvent(53,0,900,580) || state[14] || state[4]!=48 ||
        state[5]!=64 || state[6]!=113 || keyEvent(53,0,900,580)) { [] return 53; }
    [keyEvent,state] if (!keyEvent(18,0,900,580) || !keyEvent(48,0,900,580) ||
        state[4]!=100 || state[5]!= -150 || state[6]!= -110) { [] return 54; }
    [scrollZoom,keyEvent,state] if (!scrollZoom(10,827,28,900,580) ||
        !keyEvent(48,0,900,580) || state[14] || state[4]<=100) { [] return 55; }
    [] return 0;
}

unverified proc main() uses [nativeInit,paintInit,controlInit,drawUI,put,num,testKeys,testDock,testCanvas,testLayerControls,testPanels] {
    [nativeInit] if (!nativeInit()) { [] return 1; }
    [paintInit] var canvas = paintInit();
    [canvas] if (!canvas) { [] return 2; }
    [controlInit,canvas] controlInit(canvas,900,580);
    [drawUI] drawUI(900,580);
    [testKeys] var failed = testKeys();
    [failed] if (!failed) { [testDock] failed = testDock(); }
    [failed] if (!failed) { [testCanvas,canvas] failed = testCanvas(canvas); }
    [failed] if (!failed) { [testLayerControls] failed = testLayerControls(); }
    [failed] if (!failed) { [testPanels] failed = testPanels(); }
    [failed] if (failed) {
        [put] put("controller test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("controller tests passed\n");
    [] return 0;
}
