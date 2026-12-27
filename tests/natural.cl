unverified proc artImage() uses [msg2,classOf,layerPointer,docBytes] {
    [msg2,classOf,layerPointer,docBytes] return msg2(classOf("NSData"),"dataWithBytes:length:",layerPointer(0),docBytes());
}
unverified proc artPrepare(kind) uses [newCanvas,artReset,artUse,dynReset,setBrushSymmetry,setBrushSpacing,setSmoothLevel,setPenPressure,setPressureCurve] {
    [newCanvas,artReset,kind,artUse] if (newCanvas(240,160)!=1 || !artReset(kind) || !artUse(kind)) { [] return 0; }
    [dynReset] dynReset(0,-1);
    [setBrushSymmetry] setBrushSymmetry(0);
    [setBrushSpacing] setBrushSpacing(0);
    [setSmoothLevel] setSmoothLevel(0);
    [setPenPressure] setPenPressure(256);
    [setPressureCurve] setPressureCurve(0);
    [] return 1;
}

// Each brush follows the same bow-tie path. The samples are collinear
// within each of its three legs, so dense and sparse input should agree.
unverified proc artCross(count) uses [paintDown,paintMove,paintUp] {
    [paintDown] paintDown(48,32,16,10559850,86,0);
    [] var i = 1;
    [i,count] while (i<=count) { [paintMove,i,count] paintMove(48+144*i/count,32+96*i/count); [i] i = i+1; }
    [] i = 1;
    [i,count] while (i<=count) { [paintMove,i,count] paintMove(192-144*i/count,128); [i] i = i+1; }
    [] i = 1;
    [i,count] while (i<=count) { [paintMove,i,count] paintMove(48+144*i/count,128-96*i/count); [i] i = i+1; }
    [paintUp] return paintUp();
}
unverified proc artLongArc() uses [affineSin,setPenPressure,paintDown,paintMove,paintUp] {
    [] var i = 0;
    [i] while (i<=180) {
        [affineSin,i] var x = 120-88*affineSin(90+i)/16777216;
        [affineSin,i] var y = 120-80*affineSin(i)/16777216;
        [setPenPressure,i] setPenPressure(64+i);
        [i] if (!i) { [paintDown,x,y] paintDown(x,y,20,567030,100,0); }
        else { [paintMove,x,y] paintMove(x,y); }
        [i] i = i+2;
    }
    [setPenPressure] setPenPressure(256);
    [paintUp] return paintUp();
}
unverified proc artReplayKind(kind) uses [artPrepare,artImage,paintDown,paintUp,msg1,paintUndo,artLongArc,paintRedo,artCross,artPreviewPixels,artParam,artDefault,artMax,artMin,artReset,artSet] {
    [artPrepare,kind] if (!artPrepare(kind)) { [] return 1; }
    [artImage] var clear = artImage();
    [paintDown] paintDown(120,80,16,445566,100,0);
    [paintUp,msg1,clear,artImage,paintUndo] if (!paintUp() || msg1(clear,"isEqualToData:",artImage()) ||
        !paintUndo() || !msg1(clear,"isEqualToData:",artImage())) { [] return 2; }
    [artLongArc] if (!artLongArc()) { [] return 3; }
    [artImage] var arc = artImage();
    [paintUndo,msg1,clear,artImage,paintRedo,arc,artLongArc] if (!paintUndo() || !msg1(clear,"isEqualToData:",artImage()) ||
        !paintRedo() || !msg1(arc,"isEqualToData:",artImage()) || !paintUndo() ||
        !artLongArc() || !msg1(arc,"isEqualToData:",artImage()) || !paintUndo()) { [] return 4; }
    [artCross] if (!artCross(1)) { [] return 5; }
    [artImage] var both = artImage();
    [paintUndo,artCross,msg1,both,artImage] if (!paintUndo() || !artCross(48) || !msg1(both,"isEqualToData:",artImage())) { [] return 6; }
    [artPreviewPixels,kind,artParam] var preview = artPreviewPixels(kind,artParam(kind,0),artParam(kind,1),artParam(kind,2));
    [preview,msg1,artPreviewPixels,kind,artParam,both,artImage,paintUndo,clear] if (!preview || !msg1(preview,"isEqualToData:",artPreviewPixels(kind,
        artParam(kind,0),artParam(kind,1),artParam(kind,2))) || !msg1(both,"isEqualToData:",artImage()) ||
        !paintUndo() || !msg1(clear,"isEqualToData:",artImage())) { [] return 7; }
    [] var i = 0;
    [i] while (i<3) {
        [artDefault,kind,i,artMax,artMin] var value = artDefault(kind,i)==artMax(kind,i) ? artMin(kind,i) : artMax(kind,i);
        [artReset,kind,artSet,i,value,artCross,msg1,both,artImage,paintUndo] if (!artReset(kind) || !artSet(kind,i,value) || !artCross(1) ||
            msg1(both,"isEqualToData:",artImage()) || !paintUndo()) { [i] return 8+i; }
        [i] i = i+1;
    }
    [artReset,kind] artReset(kind);
    [] return 0;
}

unverified proc artMirrorKind(kind) uses [artPrepare,setBrushSymmetry,paintDown,paintMove,paintUp,layerPointer,load32,rasterOffset,paintUndo,selectBox,artCross,selectionContains,deselect,store32,layerToggleLock,paintRedo] {
    [artPrepare,kind] if (!artPrepare(kind)) { [] return 11; }
    [setBrushSymmetry] setBrushSymmetry(3);
    [paintDown] paintDown(29,27,14,14544380,85,0);
    [paintMove] paintMove(80,56);
    [paintMove] paintMove(34,49);
    [paintUp] if (!paintUp()) { [] return 12; }
    [layerPointer] var plane = layerPointer(0);
    [] var y = 0;
    [y] while (y<80) {
        [] var x = 0;
        [x] while (x<120) {
            [load32,plane,rasterOffset,x,y] var px = load32(plane,rasterOffset(x,y));
            [px,load32,plane,rasterOffset,x,y] if (px!=load32(plane,rasterOffset(239-x,y)) || px!=load32(plane,rasterOffset(x,159-y)) ||
                px!=load32(plane,rasterOffset(239-x,159-y))) { [] return 13; }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [paintUndo] if (!paintUndo()) { [] return 14; }
    [setBrushSymmetry] setBrushSymmetry(0);
    [selectBox] selectBox(90,45,146,115);
    [artCross] if (!artCross(1)) { [] return 15; }
    [layerPointer] plane = layerPointer(0);
    [] var i = 0;
    [i] while (i<38400) {
        [selectionContains,i,load32,plane] if (!selectionContains(i%240,i/240) && load32(plane,4*i)) { [] return 16; }
        [i] i = i+1;
    }
    [paintUndo] if (!paintUndo()) { [] return 17; }
    [deselect] deselect();
    [layerPointer] plane = layerPointer(0);
    [] i = 0;
    [i] while (i<38400) {
        [i] if (i%240>=60 && i%240<170) { [store32,plane,i] store32(plane,4*i,2147483648); }
        [i] i = i+1;
    }
    [layerToggleLock,artCross] if (!layerToggleLock(0) || !artCross(1)) { [] return 18; }
    [] i = 0;
    [i] while (i<38400) {
        [load32,plane,i] var col = load32(plane,4*i);
        [col,i] if (col/16777216!=(i%240>=60 && i%240<170 ? 128 : 0) ||
            col/65536%256>128 || col/256%256>128 || col%256>128) { [] return 19; }
        [i] i = i+1;
    }
    [paintUndo,paintRedo] if (!paintUndo() || !paintRedo()) { [] return 20; }
    [] return 0;
}
unverified proc testNatural() uses [cocoaInit,msg,classOf,host,graphicsInit,paintInit,controlInit,checkNaturalProfile,checkNaturalPanel,checkNaturalFibers,artReplayKind,artMirrorKind,put,num,artReleaseTests,artWindingTests] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [checkNaturalProfile] var status = checkNaturalProfile();
    [status] if (!status) { [checkNaturalPanel] status = checkNaturalPanel(); }
    [status] if (!status) { [checkNaturalFibers] status = checkNaturalFibers(); }
    [] var kind = 1;
    [kind,status] while (kind<=8 && !status) {
        [artReplayKind,kind] var failureCode = artReplayKind(kind);
        [failureCode] if (!failureCode) { [artMirrorKind,kind] failureCode = artMirrorKind(kind); }
        [failureCode] if (failureCode) { [kind,failureCode] status = 40000+kind*100+failureCode; }
        [kind] kind = kind+1;
    }
    [status] if (!status) { [artReleaseTests] status = artReleaseTests(); }
    [status] if (!status) { [artWindingTests] status = artWindingTests(); }
    [msg,pool] msg(pool,"drain");
    [status] if (status) { [put] put("Natural brush failure "); [num,status] num(status); [put] put("\n"); [] return 1; }
    [put] put("Eight natural brushes, 24 parameters, replay, previews, profiles, symmetry, alpha lock, selection and undo OK\n");
    [] return 0;
}


// A Quick stroke respects only its own spacing, including on release.
// A subsequent lift at zero dynamic opacity preserves the Shape polygon.
unverified proc artReleaseTests() uses [artPrepare,artSet,setBrushSpacing,paintDown,paintMove,paintUp,load32,layerPointer,rasterOffset,paintUndo,dynSet,dynEvent,dynReset,artUse] {
    [artPrepare,artSet] if (!artPrepare(2) || !artSet(2,1,60)) { [] return 4090; }
    [paintDown] paintDown(39,63,1,0,100,0);
    [paintUp,load32,layerPointer,rasterOffset] if (!paintUp() || !load32(layerPointer(0),rasterOffset(39,63))) { [] return 4095; }
    [artPrepare,artSet] if (!artPrepare(8) || !artSet(8,2,180)) { [] return 4091; }
    [] var n = 0;
    [n] while (n<2) {
        [setBrushSpacing,n] setBrushSpacing(20*n);
        [paintDown] paintDown(18,20,10,0,100,0);
        [paintMove] paintMove(72,20);
        [paintUp,load32,layerPointer,rasterOffset,paintUndo] if (!paintUp() || load32(layerPointer(0),rasterOffset(72,20)) ||
            !load32(layerPointer(0),rasterOffset(54,20)) || !paintUndo()) { [] return 4092; }
        [n] n = n+1;
    }
    [artPrepare,artSet] if (!artPrepare(7) || !artSet(7,0,0) || !artSet(7,1,100) || !artSet(7,2,0)) { [] return 4093; }
    [dynSet] dynSet(0,3,0,1);
    [dynSet] dynSet(0,3,2,0);
    [dynEvent] dynEvent(256,0,0,0,1000,1);
    [paintDown] paintDown(18,80,10,0,100,0);
    [dynEvent] dynEvent(256,0,0,0,9000,1);
    [paintMove] paintMove(72,80);
    [dynEvent] dynEvent(256,0,0,0,17000,1);
    [paintMove] paintMove(72,110);
    [dynEvent] dynEvent(256,0,0,0,24000,1);
    [paintMove] paintMove(18,110);
    [dynEvent] dynEvent(65,0,0,0,28000,1);
    [paintMove] paintMove(18,96);
    [dynEvent] dynEvent(64,0,0,0,32000,1);
    [paintMove] paintMove(18,82);
    [paintUp,load32,layerPointer,rasterOffset] if (!paintUp() || load32(layerPointer(0),rasterOffset(36,94))!=4278190080) { [] return 4094; }
    [dynReset] dynReset(0,-1);
    [artUse] artUse(0);
    [] return 0;
}

// Two loops running in the same direction fill the center. Reversing
// the inner loop cuts out a hole. Both contours belong to a single undo.
unverified proc artWindingTests() uses [artPrepare,artSet,artImage,paintDown,paintMove,paintUp,load32,layerPointer,rasterOffset,paintUndo,msg1,artShapeState,artVertex,artContour,artUse] {
    [artPrepare,artSet] if (!artPrepare(7) || !artSet(7,0,0) || !artSet(7,1,100) || !artSet(7,2,0)) { [] return 4096; }
    [artImage] var blank = artImage();
    [] var reverse = 0;
    [reverse] while (reverse<2) {
        [paintDown] paintDown(20,20,6,0,100,0);
        [paintMove] paintMove(180,20);
        [paintMove] paintMove(180,140);
        [paintMove] paintMove(20,140);
        [paintMove] paintMove(20,20);
        [paintMove] paintMove(60,60);
        [paintMove,reverse] paintMove(reverse ? 60 : 140,reverse ? 100 : 60);
        [paintMove] paintMove(140,100);
        [paintMove,reverse] paintMove(reverse ? 140 : 60,reverse ? 60 : 100);
        [paintMove] paintMove(60,60);
        [paintUp,load32,layerPointer,rasterOffset,reverse,paintUndo,msg1,blank,artImage] if (!paintUp() || load32(layerPointer(0),rasterOffset(100,80))!=(reverse ? 0 : 4278190080) ||
            load32(layerPointer(0),rasterOffset(100,120))!=4278190080 ||
            !paintUndo() || !msg1(blank,"isEqualToData:",artImage())) { [reverse] return 4097+reverse; }
        [reverse] reverse = reverse+1;
    }
    [artShapeState] artShapeState[0] = 0;
    [] var i = 0;
    [i] while (i<8200) {
        [artVertex,i] artVertex(i,5+i%2);
        [i] i = i+1;
    }
    [artShapeState] var n = artShapeState[0];
    [n,artContour] if (n>=8192 || n<3 || artContour[0]!=0 || artContour[1]!=5 || artContour[2*n-2]!=8199) { [] return 4099; }
    [artUse] return artUse(0) ? 0 : 4100;
}
