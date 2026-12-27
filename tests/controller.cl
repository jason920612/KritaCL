// System panel and hover gating are covered by the native view suite.
unverified proc viewAnglePanel(w,h) uses [] { [] return 1; }
unverified proc cursorInside(x,y,w,h) uses [viewContains] { [viewContains,x,y] return viewContains(x,y); }
// Headless input replay. A separate preview can stand in for the timeline.
buffer frameOverride[1];
unverified proc framePixels() uses [frameOverride,state] {
    [frameOverride,state] return frameOverride[0] ? frameOverride[0] : state[9];
}

// Check color wheel pixels at the red ring, white vertex and black vertex.
unverified proc fxOpen(edit) uses [] { [] return 1; }
unverified proc folderPanel(id) uses [] { [] return 1; }
unverified proc drawFolderName(id,x,y,width,rgb) uses [] { [] return 0; }
unverified proc drawLayerName(i,x,y,width,rgb) uses [] { [] return 0; }
unverified proc clipEllipse(x,y,w,h) uses [] { [] return 0; }
unverified proc marqueeOutline(x,y,w,h) uses [] { [] return 0; }
buffer wheelOK[1];
buffer colorRequest[4];
unverified proc colorDialog() uses [colorRequest,state,vectorWriteStyle] {
    [colorRequest] colorRequest[0] = colorRequest[0]+1;
    [colorRequest] if (!colorRequest[1]) { [] return 0; }
    [state] state[1] = 16711680;
    [vectorWriteStyle] vectorWriteStyle();
    [] return 1;
}
unverified proc rememberColor(rgb) uses [colorRequest] {
    [colorRequest] colorRequest[2] = colorRequest[2]+1;
    [colorRequest,rgb] colorRequest[3] = rgb;
    [] return 1;
}
buffer textRequest[6];
unverified proc textPanel(x,y,rgb,opacity) uses [textRequest] {
    [textRequest] textRequest[0] = textRequest[0]+1;
    [textRequest,x] textRequest[1] = x;
    [textRequest,y] textRequest[2] = y;
    [textRequest,rgb] textRequest[3] = rgb;
    [textRequest,opacity] textRequest[4] = opacity;
    [textRequest] return textRequest[5];
}
buffer preview[8];
buffer markProbe[4]; // marquee left, gradient start/end, vector anchor
unverified proc beginOverlayClip(ax,ay,aw,ah) uses [preview] {
    [preview] preview[0] = preview[0]+1;
    [preview,ax] preview[4] = ax;
    [preview,aw] preview[5] = aw;
    [] return 0;
}
unverified proc endOverlayClip() uses [preview] {
    [preview] preview[0] = preview[0]-1;
    [] return 0;
}
unverified proc shapePreview(kind,x1,y1,x2,y2,radius,rgb,opacity) uses [preview] {
    [preview,kind] preview[1] = kind;
    [preview,radius] preview[2] = radius;
    [preview,x1,y1,x2,y2] preview[3] = x1<x2 && y1<y2 && preview[0]==1;
    [preview,x1] preview[6] = x1;
    [preview,x2] preview[7] = x2;
    [] return 0;
}
unverified proc rect(ax,ay,aw,ah,color) uses [markProbe] {
    [aw,ah,color] if (aw>1 && ah==1 && color==1052949) { [markProbe,ax] markProbe[0] = ax; }
    [aw,color,markProbe] if (aw==6 && color==2915255 && !markProbe[3]) { [markProbe,ax] markProbe[3] = ax+3; }
    [] return 0;
}
unverified proc line(ax,ay,bx,by,size,color) uses [markProbe] {
    [size,color] if (size==1 && color==16777215) {
        [markProbe,ax] markProbe[1] = ax;
        [markProbe,bx] markProbe[2] = bx;
    }
    [] return 0;
}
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
        keyEvent(31,1048576,900,580)!=16 || keyEvent(31,1572864,900,580)!=17) { [] return 19; }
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

unverified proc testCanvas(canvas) uses [state,pointerEvent,scrollZoom,load32,rasterOffset,keyEvent,frameOverride,memAlloc,docBytes,store32,memFree] {
    // At 48%, the canvas centre maps exactly to pixel (600,400).
    [pointerEvent] if (pointerEvent(1,352,305,900,580)!=2) { [] return 31; }
    [scrollZoom] if (scrollZoom(5,352,305,900,580)!=0) { [] return 32; }
    [pointerEvent] if (pointerEvent(6,400,305,900,580)!=2 || pointerEvent(2,448,305,900,580)!=2) { [] return 33; }
    [load32,canvas,rasterOffset] if (load32(canvas,rasterOffset(800,400))!=4294901760) { [] return 34; }
    [keyEvent,load32,canvas,rasterOffset] if (keyEvent(6,1048576,900,580)!=1 ||
        load32(canvas,rasterOffset(600,400))!=4294967295 || keyEvent(6,1179648,900,580)!=1) { [] return 35; }
    // A transparent sample leaves the eyedropper active. The next point is
    // half-alpha blue in the current frame but red on the full stack.
    [frameOverride,memAlloc,docBytes] frameOverride[0] = memAlloc(docBytes());
    [frameOverride] if (!frameOverride[0]) { [] return 191; }
    [store32,frameOverride,rasterOffset] store32(frameOverride[0],rasterOffset(600,400),2147483776);
    [pointerEvent,state] var sampled = pointerEvent(1,26,147,900,580) && state[3]==2 &&
        !pointerEvent(1,351,305,900,580) && state[3]==2 && state[1]==16711680 &&
        pointerEvent(1,352,305,900,580) && state[3]==0 && state[1]==255;
    [memFree,frameOverride] memFree(frameOverride[0]);
    [frameOverride] frameOverride[0] = 0;
    [sampled] if (!sampled) { [] return 192; }
    [pointerEvent,state] if (!pointerEvent(1,26,147,900,580) || state[3]!=2 ||
        !pointerEvent(1,352,305,900,580) || state[3]!=0 || state[1]!=16711680) { [] return 36; }
    [pointerEvent,state] if (!pointerEvent(1,26,181,900,580) || state[3]!=3 ||
        pointerEvent(1,352,305,900,580) || !pointerEvent(2,382,315,900,580) ||
        state[5]!=94 || state[6]!=123) { [] return 37; }
    [pointerEvent,state] if (!pointerEvent(1,26,468,900,580) || state[5]!=64 || state[6]!=113) { [] return 38; }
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
    [pointerEvent,layerCount] if (!pointerEvent(1,722,410,900,580) ||
        !pointerEvent(1,722,410,900,580) || layerCount()!=4) { [] return 48; }
    [drawUI] drawUI(900,580);
    [pointerEvent,layerActive] if (!pointerEvent(1,751,536,900,580) || layerActive()!=0) { [] return 49; }
    [] return 0;
}

unverified proc testPanels() uses [keyEvent,state,pointerEvent,scrollZoom,smoothing] {
    [smoothing] var before = smoothing();
    [keyEvent,pointerEvent,smoothing,before] if (!keyEvent(9,0,900,580) || smoothing()==before ||
        !pointerEvent(1,26,523,900,580) || smoothing()!=before) { [] return 50; }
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

unverified proc testPalette() uses [pointerEvent,popupOpen,state,drawPopup,keyEvent] {
    [pointerEvent,popupOpen] if (!pointerEvent(3,350,260,900,580) || !popupOpen() ||
        !pointerEvent(4,350,260,900,580) || !popupOpen()) { [] return 61; }
    [drawPopup] drawPopup(900,580);
    [pointerEvent,state,popupOpen] if (!pointerEvent(1,404,260,900,580) ||
        state[1]!=16777215 || state[3] || popupOpen()) { [] return 62; }
    [pointerEvent,state,popupOpen] if (!pointerEvent(3,350,260,900,580) ||
        !pointerEvent(7,350,155,900,580) || !pointerEvent(4,350,155,900,580) ||
        state[0]!=16 || state[2]!=100 || popupOpen() || state[10]) { [] return 63; }
    [pointerEvent,popupOpen,keyEvent,state] if (!pointerEvent(3,10,10,900,580) || !pointerEvent(4,10,10,900,580) ||
        !popupOpen() || !keyEvent(53,0,900,580) || popupOpen() || state[10]) { [] return 64; }
    [] return 0;
}

unverified proc testTools(canvas) uses [state,pointerEvent,keyEvent,selection,toolOverlayOpen,drawToolOverlay,load32,rasterOffset] {
    [pointerEvent,state] if (!pointerEvent(1,26,283,900,580) || state[3]!=6) { [] return 71; }
    [pointerEvent,toolOverlayOpen] if (!pointerEvent(1,400,329,900,580) ||
        !pointerEvent(6,352,305,900,580) || !toolOverlayOpen()) { [] return 72; }
    [drawToolOverlay] drawToolOverlay(900,580);
    [pointerEvent,selection] if (!pointerEvent(2,352,305,900,580) || !selection[0] ||
        selection[1]!=600 || selection[2]!=400 || selection[3]!=700 || selection[4]!=450) { [] return 73; }
    [keyEvent,state,pointerEvent,load32,canvas,rasterOffset] if (!keyEvent(3,0,900,580) || state[3]!=4 ||
        pointerEvent(1,355,310,900,580)!=2 || load32(canvas,rasterOffset(700,450))!=4294901760 ||
        load32(canvas,rasterOffset(701,450))!=4294967295) { [] return 74; }
    [keyEvent,pointerEvent,state] if (!keyEvent(5,0,900,580) || state[3]!=5 ||
        !pointerEvent(1,352,305,900,580) || !pointerEvent(6,400,329,900,580)) { [] return 75; }
    [drawToolOverlay] drawToolOverlay(900,580);
    [pointerEvent,load32,canvas,rasterOffset] if (!pointerEvent(2,400,329,900,580) ||
        load32(canvas,rasterOffset(600,400))!=4294901760 ||
        load32(canvas,rasterOffset(700,450))!=4294967295) { [] return 76; }
    [keyEvent,load32,canvas,rasterOffset,selection] if (!keyEvent(51,0,900,580) ||
        load32(canvas,rasterOffset(600,400))!=4294967295 || !selection[0] ||
        !keyEvent(2,1048576,900,580) || selection[0]) { [] return 77; }
    [keyEvent,selection,toolOverlayOpen] if (!keyEvent(0,1048576,900,580) || selection[3]!=1199 ||
        selection[4]!=799 || !keyEvent(53,0,900,580) || toolOverlayOpen()) { [] return 78; }
    [keyEvent,pointerEvent,toolOverlayOpen] if (!keyEvent(15,0,900,580) ||
        !pointerEvent(1,352,305,900,580) || !keyEvent(53,0,900,580) ||
        pointerEvent(2,408,300,900,580) || toolOverlayOpen() || !keyEvent(11,0,900,580)) { [] return 79; }
    [] return 0;
}

unverified proc testBlending() uses [pointerEvent,layerLock,layerMode,drawUI,keyEvent,blendPopup,state] {
    [pointerEvent,layerLock] if (!pointerEvent(1,710,536,900,580) || !layerLock(0) ||
        !pointerEvent(1,710,536,900,580) || layerLock(0)) { [] return 81; }
    [pointerEvent,blendPopup] if (!pointerEvent(1,804,536,900,580) || !blendPopup[0]) { [] return 82; }
    [drawUI] drawUI(900,580);
    [pointerEvent,blendPopup,layerMode] if (!pointerEvent(1,810,198,900,580) ||
        blendPopup[0] || layerMode(0)!=1) { [] return 83; }
    [pointerEvent,blendPopup,keyEvent,layerMode] if (!pointerEvent(1,804,536,900,580) ||
        !keyEvent(53,0,900,580) || blendPopup[0] || !keyEvent(6,1048576,900,580) ||
        layerMode(0)) { [] return 84; }
    [state] var radius = state[0];
    [keyEvent,layerMode,state,radius] if (!keyEvent(33,131072,900,580) || layerMode(0)!=11 ||
        !keyEvent(30,131072,900,580) || layerMode(0) || state[0]!=radius) { [] return 85; }
    [] var i = 6;
    [i] while (i<12) {
        [pointerEvent,i,layerMode,blendPopup] if (!pointerEvent(1,804,536,900,580) || !blendPopup[0] ||
            !pointerEvent(1,719+i%2*108,198+i/2*34,900,580) || blendPopup[0] || layerMode(0)!=i) { [] return 86; }
        [i] i = i+1;
    }
    [keyEvent,layerMode] if (!keyEvent(30,131072,900,580) || layerMode(0)) { [] return 87; }
    [] return 0;
}

unverified proc testShapes(canvas) uses [state,pointerEvent,keyEvent,load32,rasterOffset,toolOverlayOpen,drawToolOverlay,preview,shapeDraw,selectBox,deselect,drawUI] {
    [rasterOffset] var center = rasterOffset(650,425);
    [rasterOffset] var corner = rasterOffset(600,400);
    [rasterOffset] var edge = rasterOffset(650,400);
    [keyEvent,state,pointerEvent,toolOverlayOpen] if (!keyEvent(37,0,900,580) || state[3]!=7 ||
        !pointerEvent(1,352,305,900,580) || !pointerEvent(6,400,329,900,580) || !toolOverlayOpen()) { [] return 91; }
    [drawToolOverlay] drawToolOverlay(900,580);
    [preview,load32,canvas,center,pointerEvent,toolOverlayOpen] if (preview[0] || preview[1]!=7 || !preview[3] ||
        load32(canvas,center)!=4294967295 || !pointerEvent(2,400,329,900,580) || toolOverlayOpen() ||
        load32(canvas,center)!=4294901760) { [] return 92; }
    [keyEvent,load32,canvas,center,state,pointerEvent] if (!keyEvent(6,1048576,900,580) ||
        load32(canvas,center)!=4294967295 || !keyEvent(32,0,900,580) || state[3]!=8 ||
        !pointerEvent(1,400,329,900,580) || !pointerEvent(6,352,305,900,580)) { [] return 93; }
    [drawUI] drawUI(900,580);
    [drawToolOverlay] drawToolOverlay(900,580);
    [preview,pointerEvent,load32,canvas,center,edge,corner] if (preview[1]!=8 || !preview[2] || !preview[3] ||
        !pointerEvent(2,352,305,900,580) || load32(canvas,center)!=4294967295 ||
        load32(canvas,edge)!=4294901760 || load32(canvas,corner)!=4294901760) { [] return 94; }
    [keyEvent,pointerEvent,state] if (!keyEvent(6,1048576,900,580) || !pointerEvent(1,204,28,900,580) ||
        !state[15] || !keyEvent(31,0,900,580) || state[3]!=9 ||
        !pointerEvent(1,352,305,900,580) || !pointerEvent(6,400,329,900,580)) { [] return 95; }
    [drawUI] drawUI(900,580);
    [drawToolOverlay] drawToolOverlay(900,580);
    [preview,pointerEvent,load32,canvas,center,corner] if (preview[1]!=9 || preview[2] || !preview[3] ||
        !pointerEvent(2,400,329,900,580) || load32(canvas,center)!=4294901760 ||
        load32(canvas,corner)!=4294967295) { [] return 96; }
    [keyEvent,state,pointerEvent,load32,canvas,edge,center] if (!keyEvent(6,1048576,900,580) ||
        !keyEvent(16,0,900,580) || state[15] || !pointerEvent(1,352,305,900,580) ||
        !pointerEvent(2,400,329,900,580) || load32(canvas,center)!=4294967295 ||
        load32(canvas,edge)!=4294901760) { [] return 97; }
    [keyEvent,selectBox,shapeDraw,load32,canvas,center,corner] if (!keyEvent(6,1048576,900,580) ||
        !selectBox(650,425,650,425) || !shapeDraw(8,600,400,700,450,0,16711680,50) ||
        load32(canvas,center)!=4294934399 || load32(canvas,corner)!=4294967295) { [] return 98; }
    [deselect] deselect();
    [keyEvent,pointerEvent,state] if (!keyEvent(6,1048576,900,580) ||
        !pointerEvent(1,26,317,900,580) || state[3]!=7 || !pointerEvent(1,26,351,900,580) ||
        state[3]!=8 || !pointerEvent(1,26,385,900,580) || state[3]!=9 || !keyEvent(11,0,900,580)) { [] return 99; }
    [] return 0;
}

unverified proc testLayerScroll() uses [layerCount,layerActive,layerSelect,drawUI,pointerEvent,scrollZoom,state,uiLayerOffset] {
    [] var i = 0;
    [i] while (i<9) {
        [pointerEvent] pointerEvent(1,722,410,900,580);
        [i] i = i+1;
    }
    [drawUI] drawUI(900,580);
    [layerCount,layerActive,uiLayerOffset] if (layerCount()!=13 || layerActive()!=9 || uiLayerOffset(580)) { [] return 101; }
    [state,scrollZoom,uiLayerOffset,layerActive] if (!scrollZoom(-1,810,485,900,580) ||
        uiLayerOffset(580)!=1 || state[4]!=48 || layerActive()!=9) { [] return 102; }
    [pointerEvent,uiLayerOffset,layerActive] if (!pointerEvent(1,889,466,900,580) ||
        !pointerEvent(6,889,534,900,580) || !pointerEvent(2,889,581,900,580) ||
        uiLayerOffset(580)!=9 || !pointerEvent(1,750,536,900,580) || layerActive()!=0) { [] return 103; }
    [drawUI] drawUI(900,580);
    [layerSelect,uiLayerOffset] if (!layerSelect(12) || uiLayerOffset(580)!=0 ||
        !layerSelect(0) || uiLayerOffset(580)!=9) { [] return 104; }
    [drawUI] drawUI(1200,1160);
    [uiLayerOffset] if (uiLayerOffset(1160)!=1) { [] return 105; }
    [drawUI] drawUI(1200,1200);
    [uiLayerOffset] if (uiLayerOffset(1200)) { [] return 106; }
    [] return 0;
}

unverified proc testBrushProfile() uses [state,choosePreset,uiPresetActive,brushStyle,encodeBrushProfile,decodeBrushProfile,toggleSmooth,smoothing,pointerEvent] {
    [] var slot = 0;
    [slot] while (slot<8) {
        [pointerEvent,slot,uiPresetActive] if (!pointerEvent(1,691+56*(slot%4),339+36*(slot/4),900,580) ||
            !uiPresetActive(slot)) { [] return 111; }
        [slot] slot = slot+1;
    }
    [brushStyle,choosePreset] if (brushStyle()!=3 || choosePreset(-1) || choosePreset(8)) { [] return 112; }
    [toggleSmooth] toggleSmooth();
    [encodeBrushProfile] var saved = encodeBrushProfile();
    [choosePreset] choosePreset(1);
    [toggleSmooth] toggleSmooth();
    [state] state[1] = 0;
    [decodeBrushProfile,saved,uiPresetActive] if (decodeBrushProfile(0) || decodeBrushProfile(-1) ||
        decodeBrushProfile(saved*4) || !uiPresetActive(1)) { [] return 113; }
    [decodeBrushProfile,saved,uiPresetActive,state,smoothing] if (!decodeBrushProfile(saved) ||
        !uiPresetActive(7) || !smoothing() || state[1]!=16711680) { [] return 114; }
    [toggleSmooth] toggleSmooth();
    [choosePreset] choosePreset(1);
    [] return 0;
}

unverified proc testBrushPixels(canvas) uses [setBrushStyle,brushStyle,paintDown,paintMove,paintUp,paintUndo,load32,rasterOffset,shapeDraw] {
    // The long axis of the diagonal nib reaches one corner but not the
    // opposite diagonal, and horizontal swipes retain a continuous centre.
    [setBrushStyle,paintDown,load32,canvas,rasterOffset] if (!setBrushStyle(1) ||
        !paintDown(600,400,12,0,100,0) || load32(canvas,rasterOffset(606,394))!=4278190080 ||
        load32(canvas,rasterOffset(606,406))!=4294967295) { [] return 121; }
    [paintMove,paintUp,load32,canvas,rasterOffset,paintUndo] if (!paintMove(720,400) || !paintUp() ||
        load32(canvas,rasterOffset(660,400))!=4278190080 || !paintUndo()) { [] return 122; }
    [setBrushStyle,paintDown,paintUp] if (!setBrushStyle(2) || !paintDown(600,400,12,0,100,0) || !paintUp()) { [] return 123; }
    [load32,canvas,rasterOffset] var half = load32(canvas,rasterOffset(606,400));
    [load32,canvas,rasterOffset] var rim = load32(canvas,rasterOffset(610,400));
    [load32,canvas,rasterOffset,half,rim,paintUndo] if (load32(canvas,rasterOffset(600,400))!=4278190080 ||
        half<=4278190080 || half>=rim || rim>=4294967295 || !paintUndo()) { [] return 124; }
    [setBrushStyle,paintDown,paintMove] if (!setBrushStyle(3) || !paintDown(600,400,12,0,100,0) || !paintMove(720,400)) { [] return 125; }
    [] var gaps = 0;
    [] var x = 600;
    [x] while (x<720) {
        [load32,canvas,rasterOffset,x] if (load32(canvas,rasterOffset(x,400))==4294967295) { [gaps] gaps = gaps+1; }
        [x] x = x+1;
    }
    // Retracing this path in the same stroke cannot add more grain.
    [gaps,paintMove,paintUp,paintUndo] if (!gaps || gaps>=50 || paintMove(600,400) || !paintUp() || !paintUndo()) { [] return 126; }
    // A line is geometric even when the current freehand nib is textured.
    [shapeDraw,load32,canvas,rasterOffset,brushStyle,paintUndo] if (!shapeDraw(7,600,400,720,400,12,0,100) ||
        load32(canvas,rasterOffset(660,400))!=4278190080 || brushStyle()!=3 || !paintUndo()) { [] return 127; }
    [setBrushStyle] setBrushStyle(0);
    [] return 0;
}

unverified proc testTextTool(canvas) uses [keyEvent,pointerEvent,drawUI,state,textRequest,load32,rasterOffset] {
    [pointerEvent,state] if (!pointerEvent(1,26,419,900,580) || state[3]!=11) { [] return 151; }
    [drawUI] drawUI(900,580);
    [pointerEvent,textRequest,state] if (pointerEvent(1,352,305,900,580) || state[10] ||
        pointerEvent(6,400,329,900,580) || pointerEvent(2,400,329,900,580) ||
        pointerEvent(1,352,87,900,580) || textRequest[0]!=1) { [] return 152; }
    [keyEvent,state] if (!keyEvent(40,0,900,580) || !state[19] ||
        !keyEvent(6,0,900,580) || state[19] || state[3]!=11) { [] return 153; }
    [textRequest] textRequest[5] = 1;
    [pointerEvent,textRequest,state] if (!pointerEvent(1,659,28,900,580) ||
        !pointerEvent(2,659,28,900,580) || state[2]!=50 ||
        pointerEvent(1,400,329,900,580)!=1 || textRequest[0]!=2 ||
        textRequest[1]!=700 || textRequest[2]!=450 || textRequest[3]!=state[1] ||
        textRequest[4]!=50 || state[10]) { [] return 154; }
    [textRequest] textRequest[5] = -1;
    [pointerEvent,keyEvent,state] if (pointerEvent(1,352,305,900,580) ||
        !pointerEvent(1,710,28,900,580) || !pointerEvent(2,710,28,900,580) ||
        !keyEvent(11,0,900,580) || state[2]!=100) { [] return 155; }
    [pointerEvent,keyEvent,load32,canvas,rasterOffset,state] if (!pointerEvent(1,352,305,900,580) ||
        !pointerEvent(2,352,305,900,580) || !keyEvent(6,1048576,900,580) ||
        state[3] || load32(canvas,rasterOffset(600,400))!=4294967295) { [] return 156; }
    [] return 0;
}

unverified proc testColorTool() uses [colorRequest,keyEvent,pointerEvent,state] {
    [state] var before = state[1];
    [keyEvent,colorRequest,state,before] if (keyEvent(8,1048576,900,580) || colorRequest[0] ||
        keyEvent(8,0,900,580) || colorRequest[0]!=1 || state[1]!=before) { [] return 161; }
    [colorRequest] colorRequest[1] = 1;
    [pointerEvent,colorRequest,state] if (!pointerEvent(1,802,77,900,580) ||
        colorRequest[0]!=2 || state[1]!=16711680) { [] return 162; }
    [colorRequest] colorRequest[2] = 0;
    [pointerEvent,colorRequest,state] if (!pointerEvent(1,716,225,900,580) ||
        !pointerEvent(6,836,225,900,580) || !pointerEvent(6,776,121,900,580) ||
        !pointerEvent(6,716,225,900,580) || !pointerEvent(2,836,225,900,580) ||
        colorRequest[2]!=2 || colorRequest[3]!=state[1]) { [] return 163; }
    [keyEvent,state,colorRequest] if (!keyEvent(8,0,900,580) || colorRequest[0]!=3 ||
        state[1]!=16711680) { [] return 164; }
    [] return 0;
}

// Geometry tests run before allocating any paint planes. Restore the default
// extent before replaying the fixed, pixel-exact 1200 × 800 regression suite.
unverified proc testExtentGeometry() uses [setExtent,restoreExtent,controlInit,controlZoom,positionCanvas,keyEvent,pointerEvent,state,selection,deselect,testVectorExtent,toggleMirrorView,canvasColumn,dockMove,dockReset,controlAction,scrollZoom] {
    [setExtent] var extentToken = setExtent(1,1);
    [controlInit] controlInit(0,900,580);
    [extentToken,state] if (!extentToken || state[4]!=800 || state[7]!=8 || state[8]!=8 ||
        state[5]!=348 || state[6]!=301) { [] return 171; }
    [controlZoom,state] if (!controlZoom(900,580,5) || state[7]!=1 || state[8]!=1 ||
        !controlZoom(900,580,800) || state[5]!=348 || state[6]!=301) { [] return 172; }
    [positionCanvas,state] if (!positionCanvas(900,580,-900,-900) || state[5]!=52 || state[6]!=56 ||
        !positionCanvas(900,580,2000,2000) || state[5]!=644 || state[6]!=546) { [] return 173; }
    [keyEvent,pointerEvent,selection] if (!keyEvent(15,0,900,580) || !pointerEvent(1,651,553,900,580) ||
        !pointerEvent(2,710,612,900,580) || !selection[0] || selection[1] || selection[2] ||
        selection[3] || selection[4]) { [] return 174; }
    [deselect] deselect();
    [setExtent] setExtent(1024,4096);
    [controlInit] controlInit(0,900,580);
    [state,keyEvent,selection] if (state[4]!=11 || state[7]!=113 || state[8]!=451 ||
        !keyEvent(0,1048576,900,580) || selection[3]!=1023 || selection[4]!=4095) { [] return 175; }
    [deselect] deselect();
    [setExtent] setExtent(4096,1024);
    [controlInit] controlInit(0,900,580);
    [state] if (state[4]!=14 || state[7]!=574 || state[8]!=144) { [] return 176; }
    // At the narrowest two-dock width, Fit is below the former 5% floor.
    [dockMove,setExtent] if (!dockMove(2,1,-1) || !setExtent(7680,4320)) { [] return 179; }
    [controlInit] controlInit(0,900,580);
    [state,controlAction,scrollZoom] if (state[4]!=4 || state[7]!=308 || state[8]!=173 ||
        !controlAction(6,900,580) || state[4]!=3 || !scrollZoom(-1,476,305,900,580) ||
        state[4]!=2 || !controlAction(6,900,580) || state[4]!=1 ||
        controlAction(6,900,580) || state[4]!=1 || !controlAction(7,900,580) ||
        state[4]!=4) { [] return 180; }
    [dockReset] dockReset();
    [setExtent] setExtent(67,93);
    [controlInit] controlInit(0,900,580);
    [toggleMirrorView,canvasColumn,state] if (!toggleMirrorView() || canvasColumn(state[5])!=66 ||
        canvasColumn(state[5]+state[7]-1)!=0 || !toggleMirrorView()) { [] return 178; }
    [testVectorExtent] if (!testVectorExtent()) { [] return 177; }
    [restoreExtent,extentToken] restoreExtent(extentToken);
    [] return 0;
}

unverified proc testMirrorView(canvas) uses [state,revision,mirroredView,toggleMirrorView,cycleBlend,canvasColumn,pointerEvent,keyEvent,load32,rasterOffset,paintUndo,drawToolOverlay,gesture,selection,markProbe,preview,deselect,vectorGet,vectorReset,zoomAround,controlInit] {
    [revision] var before = revision[0];
    [mirroredView,pointerEvent,canvasColumn] if (mirroredView() || pointerEvent(1,783,28,900,580)!=1 ||
        !mirroredView() || canvasColumn(64)!=1199 || canvasColumn(352)!=599) { [] return 191; }
    [keyEvent,canvasColumn] if (!keyEvent(18,0,900,580) || canvasColumn(152)!=799) { [] return 192; }
    [state] state[1] = 16711680;
    [pointerEvent,toggleMirrorView,cycleBlend] if (!pointerEvent(1,152,205,900,580) || toggleMirrorView() || cycleBlend(1) ||
        !pointerEvent(6,252,205,900,580) || !pointerEvent(2,252,205,900,580)) { [] return 193; }
    [load32,canvas,rasterOffset] if (load32(canvas,rasterOffset(799,300))!=4294901760 ||
        load32(canvas,rasterOffset(699,300))!=4294901760 ||
        load32(canvas,rasterOffset(400,300))!=4294967295) { [] return 194; }
    [state] state[1] = 0;
    [keyEvent,pointerEvent,state,paintUndo] if (!keyEvent(34,0,900,580) || !pointerEvent(1,152,205,900,580) ||
        state[1]!=16711680 || !paintUndo()) { [] return 195; }
    [keyEvent,pointerEvent,gesture] if (!keyEvent(5,0,900,580) || !pointerEvent(1,152,205,900,580) ||
        !pointerEvent(6,252,225,900,580) || gesture[0]!=799 || gesture[2]!=699) { [] return 196; }
    [drawToolOverlay] drawToolOverlay(900,580);
    [markProbe,keyEvent] if (markProbe[1]!=152 || markProbe[2]!=252 || !keyEvent(53,0,900,580)) { [] return 197; }
    [keyEvent,pointerEvent,selection] if (!keyEvent(15,0,900,580) || !pointerEvent(1,152,205,900,580) ||
        !pointerEvent(2,252,225,900,580) || selection[1]!=699 || selection[3]!=799) { [] return 198; }
    [keyEvent,pointerEvent] if (!keyEvent(32,0,900,580) || !pointerEvent(1,125,180,900,580) ||
        !pointerEvent(6,270,255,900,580)) { [] return 199; }
    [drawToolOverlay] drawToolOverlay(900,580);
    [preview,markProbe,keyEvent,deselect] if (preview[4]!=152 || preview[5]!=101 || preview[6]!=125*256 ||
        preview[7]!=271*256 || markProbe[0]!=152 || !keyEvent(53,0,900,580) || !deselect()) { [] return 200; }
    [keyEvent,pointerEvent,vectorGet] if (!keyEvent(40,0,900,580) || !pointerEvent(1,152,205,900,580) ||
        !pointerEvent(2,252,225,900,580) || vectorGet(0,1)!=799 || !keyEvent(46,0,900,580)) { [] return 201; }
    [markProbe] markProbe[3] = 0;
    [drawToolOverlay] drawToolOverlay(900,580);
    [markProbe,pointerEvent,vectorGet] if (markProbe[3]!=152 || !pointerEvent(1,152,205,900,580) ||
        !pointerEvent(2,172,205,900,580) || vectorGet(0,1)!=779 || vectorGet(0,3)!=699) { [] return 202; }
    [vectorReset] vectorReset();
    [keyEvent,zoomAround,canvasColumn] if (!keyEvent(40,0,900,580) || !zoomAround(900,580,200,152,205) ||
        canvasColumn(152)!=799 || !keyEvent(4,0,900,580)) { [] return 203; }
    [pointerEvent] pointerEvent(1,152,205,900,580);
    [pointerEvent,canvasColumn,keyEvent,mirroredView] if (!pointerEvent(2,192,225,900,580) || canvasColumn(192)!=799 ||
        !keyEvent(48,0,900,580) || !mirroredView() || !keyEvent(48,0,900,580)) { [] return 204; }
    [toggleMirrorView,mirroredView,revision,before,load32,canvas,rasterOffset] if (!toggleMirrorView() || mirroredView() ||
        revision[0]!=before || load32(canvas,rasterOffset(799,300))!=4294967295) { [] return 205; }
    [controlInit,canvas] controlInit(canvas,900,580);
    [] return 0;
}

unverified proc main() uses [nativeInit,paintInit,controlInit,drawUI,put,num,testKeys,testDock,testCanvas,testLayerControls,testPanels,testPalette,testTools,testBlending,testShapes,testLayerScroll,testBrushProfile,testBrushPixels,testVectorTools,testTextTool,testColorTool,testExtentGeometry,testEllipseGuide,testMirrorView] {
    [nativeInit] if (!nativeInit()) { [] return 1; }
    [testExtentGeometry] var failed = testExtentGeometry();
    [failed] if (failed) { [failed] return failed; }
    [paintInit] var canvas = paintInit();
    [canvas] if (!canvas) { [] return 2; }
    [controlInit,canvas] controlInit(canvas,900,580);
    [drawUI] drawUI(900,580);
    [testMirrorView,canvas] failed = testMirrorView(canvas);
    [failed] if (!failed) { [testEllipseGuide] failed = testEllipseGuide(); }
    [failed] if (!failed) { [testKeys] failed = testKeys(); }
    [failed] if (!failed) { [testDock] failed = testDock(); }
    [failed] if (!failed) { [testColorTool] failed = testColorTool(); }
    [failed] if (!failed) { [testCanvas,canvas] failed = testCanvas(canvas); }
    [failed] if (!failed) { [testTools,canvas] failed = testTools(canvas); }
    [failed] if (!failed) { [testShapes,canvas] failed = testShapes(canvas); }
    [failed] if (!failed) { [testBrushProfile] failed = testBrushProfile(); }
    [failed] if (!failed) { [testBrushPixels,canvas] failed = testBrushPixels(canvas); }
    [failed] if (!failed) { [testVectorTools,canvas] failed = testVectorTools(canvas); }
    [failed] if (!failed) { [testTextTool,canvas] failed = testTextTool(canvas); }
    [failed] if (!failed) { [testLayerControls] failed = testLayerControls(); }
    [failed] if (!failed) { [testBlending] failed = testBlending(); }
    [failed] if (!failed) { [testLayerScroll] failed = testLayerScroll(); }
    [failed] if (!failed) { [testPanels] failed = testPanels(); }
    [failed] if (!failed) { [testPalette] failed = testPalette(); }
    [failed] if (failed) {
        [put] put("controller test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("controller tests passed\n");
    [] return 0;
}

unverified proc testEllipseGuide() uses [keyEvent,ellipseTool,beginTool,moveTool,state,selection,selectionContains,shapeDraw,load32,layerPointer,rasterOffset,paintUndo,deselect] {
    [keyEvent,ellipseTool,beginTool,moveTool] if (!keyEvent(15,131072,900,580) || !ellipseTool() ||
        !beginTool(31,25) || !moveTool(11,5,1)) { [] return 181; }
    [state] state[10] = 0;
    [selection,selectionContains] if (!selection[0] || !selection[5] || selectionContains(11,5) ||
        !selectionContains(21,15)) { [] return 182; }
    [shapeDraw,load32,layerPointer,rasterOffset] if (!shapeDraw(8,0,0,35,33,0,255,100) ||
        load32(layerPointer(0),rasterOffset(11,5)) || load32(layerPointer(0),rasterOffset(21,15))!=4278190335) { [] return 183; }
    [paintUndo,deselect,keyEvent,ellipseTool] if (!paintUndo() || !deselect() || !keyEvent(15,0,900,580) ||
        ellipseTool() || !keyEvent(11,0,900,580)) { [] return 184; }
    [] return 0;
}

unverified proc enginePanel() uses [] { [] return 1; }

// The live modal editor requires AppKit and is covered by ramp-tests.
unverified proc rampOpen() uses [] { [] return 1; }

unverified proc kraBound() uses [] { [] return 0; }

unverified proc kraProtected() uses [] { [] return 0; }

// The controller-only build omits native modal panels.
unverified proc mattePanel() uses [] { [] return 1; }

unverified proc projectedSelectionWarning() uses [] {
    [] return 1;
}
