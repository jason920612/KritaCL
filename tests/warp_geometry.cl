// Known document-edge coordinates. Save all geometry and the original
// view so these tests can run alongside a live document and preview.
buffer savedWarp[32];
unverified proc geoBox(z,mirror,turn,angle) uses [warp,state] {
    [state,z] state[4] = z;
    [state] state[5] = 31;
    [state] state[6] = 42;
    [state,mirror] state[20] = mirror;
    [state,turn] state[21] = turn;
    [warp] warp[0] = 1;
    [warp] warp[1] = 100;
    [warp] warp[2] = 70;
    [warp] warp[3] = 120;
    [warp] warp[4] = 60;
    [warp] warp[5] = 320;
    [warp] warp[6] = 200;
    [warp] warp[7] = 120;
    [warp] warp[8] = 60;
    [warp,angle] warp[9] = angle;
    [warp] warp[11] = 0;
    [warp] warp[12] = 0;
    [warp] warp[13] = 0;
    [] return 1;
}

unverified proc geoAt(i,x,y) uses [warpPoint,warpHit] {
    [warpPoint,i,x,y,warpHit] return warpPoint(i,0)==x && warpPoint(i,1)==y && warpHit(x,y)==i;
}

unverified proc geoCapture() uses [geoBox,warp,warpHit,warpDrag,geoAt] {
    [geoBox] geoBox(100,0,0,0);
    [warp] warp[0] = 0;
    [warpHit,warpDrag,warp] if (warpHit(131,112) || warpDrag(1,0,131,112) || warp[13]) { [] return 2120; }
    [warp] warp[0] = 1;
    [geoAt] if (!geoAt(1,191,142) || !geoAt(2,191,84) || !geoAt(3,131,112) ||
        !geoAt(4,191,112) || !geoAt(5,251,112) || !geoAt(6,251,142) ||
        !geoAt(7,251,172) || !geoAt(8,191,172) || !geoAt(9,131,172) || !geoAt(10,131,142)) { [] return 2121; }
    [warpHit,warpDrag] if (warpHit(160,124)!=1 || warpHit(125,80)!=2 ||
        warpDrag(6,0,0,0) || warpDrag(2,0,0,0) || warpDrag(1,0,133,115)) { [] return 2122; }
    // Press offset by a few points, cross the opposite corner, then
    // switch aspect lock on and off without re-anchoring.
    [warpDrag,warp,geoAt] if (warp[13]!=3 || !warpDrag(6,0,333,190) || warp[7]!=1 || warp[8]!=1 ||
        !warpDrag(6,0,193,115) || warp[7]!=60 || warp[8]!=60 || !geoAt(7,251,172)) { [] return 2123; }
    [warpDrag,warp,geoAt] if (!warpDrag(6,131072,193,115) || warp[7]!=72 || warp[8]!=36 ||
        !geoAt(7,251,172) || !warpDrag(6,0,193,115) || warp[7]!=60 || warp[8]!=60) { [] return 2124; }
    [warpDrag,warp,geoAt] if (!warpDrag(6,0,-3000,-4000) || warp[7]!=1200 || warp[8]!=600 ||
        !geoAt(7,251,172) || !warpDrag(2,0,133,115) || warp[13] || !geoAt(3,131,112)) { [] return 2125; }
    [warpDrag,warp,geoAt] if (warpDrag(1,0,251,142) || warp[13]!=6 ||
        !warpDrag(6,131072,311,184) || warp[7]!=180 || warp[8]!=90 ||
        !geoAt(10,131,142) || warpDrag(2,131072,311,184) || warp[13]) { [] return 2126; }
    [warpDrag,warp] if (warpDrag(1,0,311,142) || !warpDrag(6,131072,11,142) ||
        warp[7]!=2 || warp[8]!=1 || !warpDrag(6,131072,2000,142) ||
        warp[7]!=1200 || warp[8]!=600 || !warpDrag(2,131072,311,142) || warp[13]) { [] return 2138; }
    [geoBox] geoBox(100,0,0,0);
    // Rotate across the atan2 branch cut. The change is a small
    // positive turn, then Shift snaps the resulting absolute angle.
    [warpDrag,warp] if (warpDrag(1,0,91,143) || warp[13]!=2 ||
        !warpDrag(6,0,91,133) || warp[9]!=6 || !warpDrag(6,131072,91,123) ||
        warp[9]!=15 || !warpDrag(2,0,91,143) || warp[9] || warp[13]) { [] return 2139; }
    [] return 0;
}

unverified proc geoReflection() uses [geoBox,geoAt,warpDrag,warp] {
    // Mirror before a 90 degree turn. A rightward drag follows -Y and
    // a downward drag follows -X, at two screen points per pixel.
    [geoBox] geoBox(200,1,90,0);
    [geoAt] if (!geoAt(1,951,842) || !geoAt(3,1011,962) || !geoAt(2,1039,842)) { [] return 2127; }
    [warpDrag,warp] if (warpDrag(1,0,951,842) || warp[13]!=1 ||
        !warpDrag(6,0,991,860) || warp[5]!=302 || warp[6]!=160 ||
        warpDrag(6,0,991,860) || !warpDrag(2,0,951,842) || warp[13]) { [] return 2128; }
    [warpDrag,warp,geoAt] if (warpDrag(1,0,1011,962) || !warpDrag(6,0,1051,980) ||
        warp[7]!=129 || warp[8]!=80 || warp[5]!=311 || warp[6]!=180 ||
        !geoAt(7,891,722) || !warpDrag(2,0,1011,962)) { [] return 2129; }
    // A clockwise screen rotation turns the reflected document left.
    [warpDrag,warp] if (warpDrag(1,0,1039,842) || warp[13]!=2 ||
        !warpDrag(6,0,951,930) || warp[9]!= -90 || warpDrag(6,0,951,842) ||
        !warpDrag(6,0,945,930) || warp[9]!= -94 || !warpDrag(2,131072,945,930) ||
        warp[9]!= -90 || warp[13]) { [] return 2130; }
    // The 90 degree object rotation cancels the view turn in this case.
    [geoBox] geoBox(200,1,90,90);
    [warp] warp[11] = 1;
    [warp] warp[12] = 1;
    [geoAt,warpDrag,warp] if (!geoAt(3,1071,782) || !geoAt(7,831,902) ||
        warpDrag(1,0,1071,782) || !warpDrag(2,0,1091,772) ||
        warp[5]!=325 || warp[6]!=190 || warp[7]!=130 || warp[8]!=65 ||
        !geoAt(7,831,902) || !warp[11] || !warp[12]) { [] return 2131; }
    [] return 0;
}

unverified proc geoOblique() uses [geoBox,geoAt,warp,warpPoint,warpDrag,warpHit,viewAbs,warpGripVisible] {
    [geoBox] geoBox(137,1,37,-23);
    [geoAt,warpHit] if (!geoAt(1,760,350) || !geoAt(2,820,315) ||
        !geoAt(3,837,400) || !geoAt(7,683,299) || warpHit(781,384)!=1 ||
        warpHit(828,324)!=2) { [] return 2132; }
    // All sides and corners. Verify the opposite handle stays fixed to
    // within its final pixel rounding, even with nested rotations.
    [] var handle = 3;
    [handle] while (handle<=10) {
        [handle] var opposite = handle>6 ? handle-4 : handle+4;
        [warpPoint,opposite] var ax = warpPoint(opposite,0);
        [warpPoint,opposite] var ay = warpPoint(opposite,1);
        [warpPoint,handle] var x = warpPoint(handle,0);
        [warpPoint,handle] var y = warpPoint(handle,1);
        [warpDrag,x,y,handle,warp] if (warpDrag(1,0,x,y) || warp[13]!=handle ||
            !warpDrag(6,0,x+15,y-30)) { [] return 2133; }
        [viewAbs,warpPoint,opposite,ax,ay] if (viewAbs(warpPoint(opposite,0)-ax)>1 ||
            viewAbs(warpPoint(opposite,1)-ay)>1) { [] return 2134; }
        [warpDrag,x,y,warp,geoAt,handle] if (warpDrag(6,0,x+15,y-30) || !warpDrag(2,0,x,y) ||
            warp[13] || warp[7]!=120 || warp[8]!=60 || !geoAt(handle,x,y)) { [] return 2135; }
        [handle] handle = handle+1;
    }
    // Keep one-pixel objects movable, even at the lowest supported zoom.
    [geoBox] geoBox(1,0,0,0);
    [warp] warp[3] = 1;
    [warp] warp[4] = 1;
    [warp] warp[7] = 1;
    [warp] warp[8] = 1;
    [warpGripVisible,geoAt] if (warpGripVisible(4) || warpGripVisible(10) ||
        !geoAt(1,33,43) || !geoAt(2,33,15)) { [] return 2136; }
    [warpDrag,warp] if (warpDrag(1,0,33,43) || !warpDrag(6,0,-800,900) ||
        warp[5]!= -32768 || warp[6]!=32768 || !warpDrag(2,0,33,43) ||
        warp[5]!=320 || warp[6]!=200) { [] return 2137; }
    [] return 0;
}

unverified proc testWarpGeometry() uses [state,warp,savedWarp,setExtent,restoreExtent,geoCapture,geoReflection,geoOblique] {
    [state] var z = state[4];
    [state] var x = state[5];
    [state] var y = state[6];
    [state] var mirror = state[20];
    [state] var angle = state[21];
    [] var i = 0;
    [i] while (i<32) {
        [savedWarp,i,warp] savedWarp[i] = warp[i];
        [i] i = i+1;
    }
    [setExtent] var old = setExtent(640,480);
    [geoCapture] var status = geoCapture();
    [status] if (!status) { [geoReflection] status = geoReflection(); }
    [status] if (!status) { [geoOblique] status = geoOblique(); }
    [restoreExtent,old] restoreExtent(old);
    [] i = 0;
    [i] while (i<32) {
        [warp,i,savedWarp] warp[i] = savedWarp[i];
        [i] i = i+1;
    }
    [state,z] state[4] = z;
    [state,x] state[5] = x;
    [state,y] state[6] = y;
    [state,mirror] state[20] = mirror;
    [state,angle] state[21] = angle;
    [status] return status;
}
