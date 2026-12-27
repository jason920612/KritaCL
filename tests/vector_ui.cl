// Rendering is tested by vector-tests. Here the overlay is a spy so a
// handle drag can be checked without invoking AppKit or GPU presentation.
buffer vTest[5];
unverified proc selectionMaskUI(h,clip) uses [] { [] return 1; }
unverified proc vectorPixels(base) uses [] { [base] return base; }
unverified proc vectorPreview(base,x0,y0,x1,y1) uses [vTest] {
    [vTest] vTest[0] = 1;
    [vTest,x0] vTest[1] = x0;
    [vTest,y0] vTest[2] = y0;
    [vTest,x1] vTest[3] = x1;
    [vTest,y1] vTest[4] = y1;
    [base] return base;
}

unverified proc testVectorExtent() uses [state,keyEvent,pointerEvent,vectorGet,vectorReset,vectorNudge] {
    // A 67 × 93 portrait at 509% spans 342 × 474 logical points. The
    // rounded-out bottom right point maps to the last valid source pixel.
    [state] if (state[4]!=509 || state[7]!=342 || state[8]!=474) { [] return 0; }
    [state] var right = state[5]+state[7]-1;
    [state] var bottom = state[6]+state[8]-1;
    [keyEvent,pointerEvent,right,bottom,vectorGet] if (!keyEvent(40,0,900,580) ||
        !pointerEvent(1,right,bottom,900,580) || !pointerEvent(2,0,0,900,580) ||
        vectorGet(0,1)!=66 || vectorGet(0,2)!=92 || vectorGet(0,3) || vectorGet(0,4)) { [] return 0; }
    [keyEvent,vectorNudge,pointerEvent,right,bottom,vectorGet] if (!keyEvent(46,0,900,580) ||
        vectorNudge(1,10) || !pointerEvent(1,right,bottom,900,580) ||
        !pointerEvent(2,899,579,900,580) || vectorGet(0,1)!=66 || vectorGet(0,2)!=92) { [] return 0; }
    [vectorReset] vectorReset();
    [] return 1;
}

unverified proc testVectorTools(canvas) uses [keyEvent,keyReleased,state,pointerEvent,vectorMode,vectorEditing,vectorGet,vectorCount,vectorSelected,vectorComposite,vTest,drawToolOverlay,toolOverlayOpen,drawUI,load32,rasterOffset,vectorNudge,vectorReset] {
    [keyEvent,vectorMode,state] if (!keyEvent(40,0,900,580) || !vectorMode() || state[3]!=8) { [] return 131; }
    [pointerEvent,vectorCount,vectorGet,load32,canvas,rasterOffset] if (!pointerEvent(1,352,305,900,580) ||
        !pointerEvent(2,400,329,900,580) || vectorCount()!=1 || vectorGet(0,3)!=700 ||
        load32(canvas,rasterOffset(600,400))!=4294967295) { [] return 132; }
    [pointerEvent,vectorEditing,vectorSelected,toolOverlayOpen] if (!pointerEvent(1,340,568,900,580) ||
        !vectorEditing() || vectorSelected()!=0 || !toolOverlayOpen()) { [] return 133; }
    [pointerEvent,keyEvent] if (pointerEvent(1,826,28,900,580)!=14 || keyEvent(1,1048576,900,580)!=14 ||
        keyEvent(1,1179648,900,580)!=6 || keyEvent(1,1572864,900,580)!=3) { [] return 141; }
    [keyEvent,state,vectorSelected] if (!keyEvent(48,0,900,580) || !state[14] ||
        !keyEvent(53,0,900,580) || state[14] || vectorSelected()!=0) { [] return 142; }
    [drawUI] drawUI(900,580);
    [drawToolOverlay] drawToolOverlay(900,580);
    // Move via the centre handle. Check that preview geometry is transient.
    [pointerEvent,vectorComposite,canvas,vectorGet,vTest] if (!pointerEvent(1,376,317,900,580) ||
        !pointerEvent(6,400,341,900,580) || !vectorComposite(canvas) || !vTest[0] ||
        vTest[1]!=650 || vTest[2]!=450 || vTest[3]!=750 || vTest[4]!=500 ||
        vectorGet(0,1)!=600 || !pointerEvent(2,400,341,900,580) || vectorGet(0,1)!=650) { [] return 134; }
    [pointerEvent,vectorGet] if (!pointerEvent(1,26,28,900,580) || vectorGet(0,1)!=600 ||
        !pointerEvent(1,67,28,900,580) || vectorGet(0,1)!=650) { [] return 135; }
    // Resize at the top-right corner only. Escape aborts a second drag.
    [pointerEvent,keyEvent,vectorGet] if (!pointerEvent(1,424,329,900,580) ||
        !pointerEvent(2,448,305,900,580) || vectorGet(0,1)!=650 || vectorGet(0,2)!=400 ||
        vectorGet(0,3)!=800 || vectorGet(0,4)!=500 || !pointerEvent(1,448,305,900,580) ||
        !pointerEvent(6,470,275,900,580) || !keyEvent(53,0,900,580) ||
        pointerEvent(2,470,275,900,580) || vectorGet(0,3)!=800) { [] return 136; }
    [pointerEvent,vectorGet,keyEvent] if (!pointerEvent(1,204,28,900,580) || vectorGet(0,5)!=0 ||
        !pointerEvent(1,608,28,900,580) || !pointerEvent(6,681,28,900,580) ||
        vectorGet(0,7)!=100 || !pointerEvent(2,659,28,900,580) || vectorGet(0,7)!=50 ||
        !keyEvent(6,1048576,900,580) || vectorGet(0,7)!=100) { [] return 137; }
    [keyEvent,keyReleased,vectorEditing,vectorNudge,vectorGet] if (!keyEvent(49,0,900,580) ||
        vectorEditing() || !keyReleased(49) || !vectorEditing() ||
        !vectorNudge(1,10) || vectorGet(0,1)!=660) { [] return 138; }
    [keyEvent,vectorCount,vectorSelected,toolOverlayOpen,pointerEvent] if (!keyEvent(53,0,900,580) ||
        vectorSelected()!= -1 || toolOverlayOpen() || !pointerEvent(1,425,335,900,580) ||
        !pointerEvent(2,425,335,900,580) || vectorSelected()!=0 || !keyEvent(51,0,900,580) ||
        vectorCount() || !keyEvent(6,1048576,900,580) || vectorCount()!=1) { [] return 139; }
    [pointerEvent,keyEvent,vectorMode,vectorEditing,state] if (!pointerEvent(1,279,568,900,580) ||
        vectorMode() || !keyEvent(46,0,900,580) || !vectorEditing() ||
        !keyEvent(11,0,900,580) || vectorMode() || state[3]!=0) { [] return 140; }
    [keyEvent,pointerEvent] if (keyEvent(1,1048576,900,580)!=7 || pointerEvent(1,826,28,900,580)!=7) { [] return 143; }
    [vectorReset] vectorReset();
    [] return 0;
}

unverified proc curveTrace(closed) uses [] { [closed] return closed; }
unverified proc pathPreview(base,i,kind,radius,rgb,opacity) uses [] { [base] return base; }
unverified proc objectThumb(i,x,y) uses [] { [] return 1; }
