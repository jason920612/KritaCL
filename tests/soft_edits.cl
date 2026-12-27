// Five pixels make holes, different source and destination weights and
// single-byte rounding visible without relying on a screenshot.
unverified proc softRow(a,b,c,d,e) uses [createCanvas,memAlloc,maskByte,applyMask] {
    [createCanvas] if (createCanvas(5,1,1)!=1) { [] return 0; }
    [memAlloc] var map = memAlloc(9);
    [map] if (!map) { [] return 0; }
    [maskByte,map,a] maskByte(map,0,a);
    [maskByte,map,b] maskByte(map,1,b);
    [maskByte,map,c] maskByte(map,2,c);
    [maskByte,map,d] maskByte(map,3,d);
    [maskByte,map,e] maskByte(map,4,e);
    [applyMask,map] return applyMask(map,0);
}
unverified proc softAt(x) uses [load32,layerPointer] {
    [load32,layerPointer,x] return load32(layerPointer(0),4*x);
}

unverified proc softBrushChecks() uses [createCanvas,selectBox,selectFeather,selectionWeight,softAt,paintDown,paintMove,paintUp,paintUndo,paintRedo,softRow,paintDirty,historyCursor,shapeDraw,layerToggleLock,brushMix] {
    [createCanvas,selectBox,selectFeather] if (createCanvas(9,7,1)!=1 || !selectBox(3,1,5,5) || !selectFeather(2)) { [] return 1300; }
    [selectionWeight] var weight = selectionWeight(2,3);
    [weight,paintDown] if (!weight || weight==255 || !paintDown(2,3,3,16777215,100,0)) { [] return 1301; }
    [paintMove] paintMove(6,3);
    [paintMove] paintMove(2,3);
    [softAt,weight,paintUp,paintUndo,paintRedo] if (softAt(29)!=weight*16843009 || !paintUp() ||
        !paintUndo() || softAt(29) || !paintRedo() || softAt(29)!=weight*16843009) { [] return 1302; }
    [softRow,paintDown,paintUp] if (!softRow(255,0,128,64,1) || !paintDown(2,0,6,16711680,50,0) || !paintUp()) { [] return 1303; }
    [softAt] if (softAt(0)!=128*16842752 || softAt(1) || softAt(2)!=64*16842752 ||
        softAt(3)!=32*16842752 || softAt(4)!=16842752) { [] return 1304; }
    [paintDown,paintUp,softAt] if (!paintDown(2,0,6,0,100,1) || !paintUp() || softAt(0) ||
        softAt(2)!=32*16842752 || softAt(3)!=24*16842752) { [] return 1305; }
    [layerToggleLock,paintDown,paintUp,softAt,brushMix] if (!layerToggleLock(0) ||
        !paintDown(2,0,6,255,100,0) || !paintUp() ||
        softAt(2)!=brushMix(32*16842752,32*16777217,128) || softAt(0)) { [] return 1306; }
    // An alpha of three rounds to zero at coverage one. Neither
    // operation may consume history or mark the document as edited.
    [softRow,paintDown,paintMove,paintUp,shapeDraw,paintDirty,historyCursor] if (!softRow(1,1,1,1,1) ||
        paintDown(2,0,4,16777215,1,0) || paintMove(3,0) || paintUp() ||
        shapeDraw(8,0,0,4,0,0,16777215,1) || paintDirty() || historyCursor[1]) { [] return 1307; }
    [] return 0;
}

unverified proc softWetChecks() uses [setBrushStyle,setSprayFlow,setSmudgeLoad,setWaterWetness,softRow,softAt,paintDown,paintUp,engineDab,paintUndo,brushMix] {
    [softRow,setBrushStyle,setSprayFlow,paintDown] if (!softRow(255,0,128,64,255) ||
        !setBrushStyle(5) || !setSprayFlow(100) || !paintDown(2,0,4,16777215,50,0)) { [] return 1310; }
    [] var i = 0;
    [i] while (i<64) {
        [engineDab] engineDab(2,0,4,256);
        [i] i = i+1;
    }
    // The spray converges to half brush opacity times half coverage.
    [softAt,paintUp,paintUndo] if (softAt(1) || softAt(2)!=64*16843009 || !paintUp() || !paintUndo()) { [] return 1311; }
    [setBrushStyle,setSmudgeLoad,paintDown,softAt] if (!setBrushStyle(6) || !setSmudgeLoad(100) ||
        !paintDown(2,0,4,16777215,50,0) || softAt(2)!=64*16843009) { [] return 1312; }
    // Repeated contacts see 128 then 192 while the layer displays 64
    // then 96. The result never exceeds the selection.
    [engineDab,softAt] if (!engineDab(2,0,4,256) || softAt(2)!=96*16843009) { [] return 1313; }
    [] i = 0;
    [i] while (i<16) {
        [engineDab] engineDab(2,0,4,256);
        [i] i = i+1;
    }
    [paintUp,softAt,paintUndo] if (!paintUp() || softAt(1) || softAt(2)!=128*16843009 || !paintUndo()) { [] return 1314; }
    [setBrushStyle,setWaterWetness,softRow,paintDown,paintUp] if (!setBrushStyle(8) || !setWaterWetness(0) ||
        !softRow(255,0,255,64,255) || !paintDown(2,0,4,16711680,80,0) || !paintUp()) { [] return 1315; }
    [softAt] var full = softAt(2);
    [full,softRow,paintDown,paintUp,softAt,brushMix] if (!full || !softRow(255,0,128,64,255) ||
        !paintDown(2,0,4,16711680,80,0) || !paintUp() || softAt(1) || softAt(2)!=brushMix(0,full,128)) { [] return 1316; }
    [setBrushStyle] setBrushStyle(0);
    [setSmudgeLoad] setSmudgeLoad(0);
    [setSprayFlow] setSprayFlow(35);
    [setWaterWetness] setWaterWetness(65);
    [] return 0;
}

unverified proc softFilterChecks() uses [softRow,shapeDraw,softAt,filterLayer,paintUndo,wetWrite,layerSlot,layerPointer,layerToggleLock] {
    [softRow,shapeDraw] if (!softRow(255,0,128,64,1) || !shapeDraw(8,0,0,4,0,0,16711680,100)) { [] return 1320; }
    [softAt,filterLayer] if (softAt(0)!=4294901760 || softAt(1) || softAt(2)!=128*16842752 ||
        softAt(3)!=64*16842752 || softAt(4)!=16842752 || !filterLayer(0)) { [] return 1321; }
    [softAt] if (softAt(0)!=4278255615 || softAt(1) || softAt(2)!=128*16777216+64*65793) { [] return 1322; }
    // At horizontal offset one the Gaussian weight is 2/16. The
    // shared coverage of 128 gives an effective white contribution of
    // 16 at both a fully selected and a half-selected neighbor.
    [softRow,wetWrite,layerSlot,layerPointer] if (!softRow(255,128,128,0,255) ||
        !wetWrite(layerSlot(0),layerPointer(0),1,0,4294967295) ||
        !wetWrite(layerSlot(0),layerPointer(0),3,0,4294901760)) { [] return 1323; }
    [filterLayer,softAt] if (!filterLayer(5) || softAt(0)!=16*16843009 || softAt(1)!=223*16843009 ||
        softAt(2)!=16*16843009 || softAt(3)!=4294901760 || softAt(4)) { [] return 1324; }
    [paintUndo,layerToggleLock,filterLayer,softAt] if (!paintUndo() || !layerToggleLock(0) ||
        filterLayer(5) || filterLayer(6) || softAt(3)!=4294901760) { [] return 1325; }
    [] return 0;
}

unverified proc softTransformChecks() uses [softRow,wetWrite,layerSlot,layerPointer,moveLayer,paintUndo,softAt,affineLayer,flipLayer,createCanvas,memAlloc,maskByte,applyMask,store32,paintSaved,paintDirty,historyCursor,transformLayer] {
    [softRow,wetWrite,layerSlot,layerPointer] if (!softRow(64,255,0,128,255) ||
        !wetWrite(layerSlot(0),layerPointer(0),0,0,4294901760) ||
        !wetWrite(layerSlot(0),layerPointer(0),2,0,4278255360) ||
        !wetWrite(layerSlot(0),layerPointer(0),3,0,4278190335)) { [] return 1330; }
    [moveLayer,softAt,paintUndo] if (!moveLayer(1,0) || softAt(0)!=191*16842752 || softAt(1)!=64*16842752 ||
        softAt(2)!=4278255360 || softAt(3)!=127*16777217 || softAt(4)!=128*16777217 || !paintUndo()) { [] return 1331; }
    [] var mode = 0;
    [mode] while (mode<3) {
        [mode,affineLayer,flipLayer] var changed = mode==2 ? flipLayer(0) : affineLayer(100,100,180,mode);
        [changed,softAt,paintUndo] if (!changed || softAt(0)!=191*16842752 || softAt(1)!=128*16777217 ||
            softAt(2)!=4278255360 || softAt(3)!=127*16777217 || softAt(4)!=64*16842752 || !paintUndo()) { [mode] return 1332+mode; }
        [mode] mode = mode+1;
    }
    // The vertical scale is immaterial on a single row. Exercise the
    // actual samplers (not their identity shortcut) for every weight.
    [createCanvas] if (createCanvas(256,1,1)!=1) { [] return 1335; }
    [memAlloc] var map = memAlloc(260);
    [map] if (!map) { [] return 1336; }
    [] var i = 0;
    [i] while (i<256) {
        [maskByte,map,i] maskByte(map,i,i);
        [store32,layerPointer,i] store32(layerPointer(0),4*i,4278190080+i*65536+255-i);
        [i] i = i+1;
    }
    [applyMask,map] if (!applyMask(map,0)) { [] return 1337; }
    [paintSaved] paintSaved();
    [transformLayer,affineLayer,flipLayer,paintDirty,historyCursor] if (transformLayer(0,0,0) ||
        affineLayer(100,99,0,0) || affineLayer(100,99,0,1) || flipLayer(1) || paintDirty() || historyCursor[1]) { [] return 1338; }
    [] i = 0;
    [i] while (i<256) {
        [softAt,i] if (softAt(i)!=4278190080+i*65536+255-i) { [] return 1339; }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc softPasteChecks() uses [softRow,memAlloc,memFree,store32,clipInstall,softAt,paintUndo,selection,layerPointer,layerActive,load32,historyCursor] {
    [softRow] if (!softRow(255,0,128,64,1)) { [] return 1340; }
    [memAlloc] var raw = memAlloc(20);
    [raw] if (!raw) { [] return 1341; }
    // At the faintest edge an almost transparent paste must round
    // away without creating an undo record.
    [store32,raw] store32(raw,16,16843009);
    [clipInstall,raw,historyCursor] if (clipInstall(raw,5,1,0,0,0) || historyCursor[1]) {
        [memFree,raw] memFree(raw);
        [] return 1344;
    }
    [] var i = 0;
    [i] while (i<5) {
        [store32,raw,i] store32(raw,4*i,4294967295);
        [i] i = i+1;
    }
    [clipInstall,raw,softAt,paintUndo] var ok = clipInstall(raw,5,1,0,0,0) && softAt(0)==4294967295 &&
        !softAt(1) && softAt(2)==128*16843009 && softAt(3)==64*16843009 && softAt(4)==16843009 && paintUndo();
    [ok,clipInstall,raw,selection,layerPointer,layerActive,load32] var floated = ok && clipInstall(raw,5,1,0,0,1) &&
        !selection[0] && load32(layerPointer(layerActive()),4)==4294967295;
    [memFree,raw] memFree(raw);
    [ok,floated] return !ok ? 1342 : floated ? 0 : 1343;
}

unverified proc checkSoftEdits() uses [setBrushStyle,setBrushSpacing,setBrushSymmetry,setPenPressure,setPressureCurve,setSmoothLevel,softBrushChecks,softWetChecks,softFilterChecks,softTransformChecks,softPasteChecks] {
    [setBrushStyle] setBrushStyle(0);
    [setBrushSpacing] setBrushSpacing(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [setPenPressure] setPenPressure(256);
    [setPressureCurve] setPressureCurve(0);
    [setSmoothLevel] setSmoothLevel(0);
    [softBrushChecks] var error = softBrushChecks();
    [error] if (!error) { [softWetChecks] error = softWetChecks(); }
    [error] if (!error) { [softFilterChecks] error = softFilterChecks(); }
    [error] if (!error) { [softTransformChecks] error = softTransformChecks(); }
    [error] if (!error) { [softPasteChecks] error = softPasteChecks(); }
    [error] return error;
}
