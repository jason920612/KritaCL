// Seven straight sections form three tight return passes. At radius
// twelve this travels farther than the entire 160-sample history.
// Subdividing a move must not change any fiber or connection decision.
unverified proc fiberTestStroke(stride) uses [paintDown,paintMove,paintUp] {
    [paintDown] paintDown(24,24,12,2118553,100,0);
    [] var row = 0;
    [row] while (row<4) {
        [row] var y = 24+36*row;
        [stride] var i = stride;
        [i] while (i<=144) {
            [paintMove,row,i,y] paintMove(row%2 ? 168-i : 24+i,y);
            [i,stride] i = i+stride;
        }
        [row] if (row<3) { [paintMove,row,y] paintMove(row%2 ? 24 : 168,y+36); }
        [row] row = row+1;
    }
    [paintUp] return paintUp();
}
unverified proc fiberSame(image) uses [abiCall,symbol,layerPointer,docBytes] {
    [abiCall,symbol,image,layerPointer,docBytes] return !abiCall(symbol("memcmp"),image,layerPointer(0),docBytes(),0,0,0,0);
}
// The previous pass ended near the bottom of the layer. Open a new
// one-pixel contact near the top, then let its loose strands separate.
// Every strand must start there, never at a previous stroke's endpoint.
unverified proc fiberTestWiden(image) uses [copyMem,layerPointer,docBytes,setPenPressure,paintDown,paintMove,paintUp,abiCall,symbol,rasterOffset,paintUndo,fiberSame] {
    [copyMem,image,layerPointer,docBytes] copyMem(image,layerPointer(0),docBytes());
    [setPenPressure] setPenPressure(1);
    [paintDown] paintDown(120,24,16,2118553,100,0);
    [setPenPressure] setPenPressure(256);
    [paintMove] paintMove(150,32);
    [paintUp] if (!paintUp()) { [] return 0; }
    [rasterOffset] var start = rasterOffset(0,90);
    [abiCall,symbol,image,start,layerPointer,docBytes] if (abiCall(symbol("memcmp"),image+start,
        layerPointer(0)+start,docBytes()-start,0,0,0,0)) { [] return 0; }
    [paintUndo,fiberSame,image] return paintUndo() && fiberSame(image);
}
unverified proc fiberTestKind(kind,image) uses [artReset,artUse,fiberTestStroke,copyMem,layerPointer,docBytes,paintUndo,paintRedo,fiberSame,artSet] {
    [artReset,artUse,kind,fiberTestStroke] if (!artReset(kind) || !artUse(kind) || !fiberTestStroke(144)) { [] return 1; }
    [copyMem,image,layerPointer,docBytes] copyMem(image,layerPointer(0),docBytes());
    [paintUndo,paintRedo,fiberSame,image] if (!paintUndo() || fiberSame(image) || !paintRedo() || !fiberSame(image)) { [] return 2; }
    [paintUndo,fiberTestStroke,fiberSame,image] if (!paintUndo() || !fiberTestStroke(3) || !fiberSame(image)) { [] return 3; }

    // Vary each control independently. Keep all other properties and
    // the path identical, comparing the full premultiplied layer.
    [] var i = 0;
    [i] while (i<3) {
        [kind,i] var value = kind==1 ? (i==0 ? 4 : i==1 ? 0 : 90) :
            kind==3 ? (i==0 ? 5 : i==1 ? 8 : 0) : (i==0 ? 7 : i==1 ? 36 : 1);
        [paintUndo,artReset,kind,artSet,i,value,fiberTestStroke,fiberSame,image] if (!paintUndo() || !artReset(kind) ||
            !artSet(kind,i,value) || !fiberTestStroke(144) || fiberSame(image)) { [i] return 4+i; }
        [i] i = i+1;
    }
    [paintUndo,artReset,kind] if (!paintUndo() || !artReset(kind)) { [] return 7; }
    [] return 0;
}

unverified proc checkNaturalFibers() uses [newCanvas,memAlloc,docBytes,dynReset,setPenPressure,setPressureCurve,setBrushSpacing,setSmoothLevel,setBrushSymmetry,fiberTestKind,fiberTestWiden,artUse,memFree] {
    [newCanvas] if (newCanvas(192,160)!=1) { [] return 4110; }
    [memAlloc,docBytes] var image = memAlloc(docBytes());
    [image] if (!image) { [] return 4111; }
    [dynReset] dynReset(0,-1);
    [setPenPressure] setPenPressure(256);
    [setPressureCurve] setPressureCurve(0);
    [setBrushSpacing] setBrushSpacing(0);
    [setSmoothLevel] setSmoothLevel(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [] var kind = 1;
    [] var failed = 0;
    [kind,failed] while (kind<=4 && !failed) {
        [fiberTestKind,kind,image] var result = fiberTestKind(kind,image);
        [result] if (result) { [kind,result] failed = 4110+kind*10+result; }
        [failed,kind,fiberTestWiden,image] if (!failed && kind==1 && !fiberTestWiden(image)) { [] failed = 4128; }
        [kind] kind = kind==1 ? 3 : kind+1;
    }
    [artUse] artUse(0);
    [memFree,image] memFree(image);
    [failed] return failed;
}
