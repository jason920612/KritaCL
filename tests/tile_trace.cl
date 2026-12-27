// Shared event sequence for make check (fixed CRCs) and make compare-tiles
// (byte-for-byte against the archived engine, with and without raw aliases).
// Arguments are width, height, active layer, then expected CRCs for
// each raw layer, the active transparency mask, selection and composite.
unverified proc tileBaseline(id) uses [tileReference] {
    [id] if (id==1) { [tileReference] return tileReference(193,131,0,1199921119,-1,-1,-1,1199921119); } // Pressure stroke
    [id] if (id==2) { [tileReference] return tileReference(193,131,0,2290319661,-1,-1,-1,2290319661); } // Partial erase
    [id] if (id==3) { [tileReference] return tileReference(193,131,1,2290319661,2882150132,-1,-1,2290319661); } // Second layer
    [id] if (id==4) { [tileReference] return tileReference(193,131,1,2290319661,3303330525,-1,-1,1322334726); } // Crossed strokes
    [id] if (id==5) { [tileReference] return tileReference(193,131,1,2290319661,1845338492,-1,2123791184,1277078511); } // Feathered selection
    [id] if (id==6) { [tileReference] return tileReference(193,131,1,2290319661,1845338492,2123791184,2123791184,3665463435); } // Selection as mask
    [id] if (id==7) { [tileReference] return tileReference(193,131,1,2290319661,1845338492,3766619075,2123791184,849532706); } // Edited mask
    [id] if (id==8) { [tileReference] return tileReference(131,193,1,326353621,1307333660,336298875,-1,968391990); } // Quarter turn
    [id] if (id==9) { [tileReference] return tileReference(129,65,1,3788594366,2779795559,3010780987,-1,1316069263); } // Downsampled
    [id] if (id==10) { [tileReference] return tileReference(193,131,1,2290319661,2340406559,-1,-1,3565054924); } // Baked mask
    [id] if (id==11) { [tileReference] return tileReference(193,131,0,3565054924,-1,-1,-1,3565054924); } // Merged
    [id] if (id==12) { [tileReference] return tileReference(193,131,1,3565054924,2882150132,-1,-1,3565054924); } // Reused slot
    [id] if (id==13) { [tileReference] return tileReference(193,131,1,3565054924,1938649102,-1,-1,3822378797); } // New corner
    [id] if (id==14) { [tileReference] return tileReference(193,131,0,2495395735,3565054924,-1,-1,574371969); } // Moved duplicate
    [id] if (id==15) { [tileReference] return tileReference(193,131,0,574371969,-1,-1,-1,574371969); } // Flattened
    [] return 0;
}

// A 4 × 3 grid ends in a one-column by three-row tile. Re-enter the
// center more than once per stroke to exercise original-pixel coverage.
unverified proc tileReferenceLines() uses [createCanvas,paintDown,paintMove,paintUp,setPenPressure,tileBaseline,paintUndo,paintRedo,paintSaved,paintDirty,layerAdd,layerSetOpacity] {
    [createCanvas] if (createCanvas(193,131,1)!=1) { [] return 3501; }
    [paintDown,paintMove,paintUp,setPenPressure,tileBaseline] if (!paintDown(0,0,13,15428036,76,0) ||
        !paintMove(64,64) || !setPenPressure(149) || !paintMove(192,130) ||
        !paintMove(63,62) || !setPenPressure(256) || !paintMove(1,128) ||
        !paintUp() || !tileBaseline(1)) { [] return 3502; }
    [paintSaved,paintDown,paintMove,paintUp,tileBaseline] if (!paintSaved() ||
        !paintDown(192,130,9,0,62,1) || !paintMove(127,99) || !paintMove(64,63) ||
        !paintUp() || !tileBaseline(2)) { [] return 3503; }
    [paintUndo,paintDirty,tileBaseline,paintRedo] if (!paintUndo() || paintDirty() ||
        !tileBaseline(1) || !paintRedo() || !paintDirty() || !tileBaseline(2)) { [] return 3504; }
    [layerAdd,tileBaseline,paintDown,paintMove,paintUp,layerSetOpacity] if (!layerAdd() ||
        !tileBaseline(3) || !paintDown(192,0,27,1842431,100,0) ||
        !paintMove(8,124) || !paintMove(192,130) || !paintUp() || !layerSetOpacity(75) ||
        !tileBaseline(4)) { [] return 3505; }
    [] return 0;
}

// Compare feather weights, the separate mask and the original paint.
// Rotating changes the row stride and the identity of every edge tile.
unverified proc tileReferenceMasks() uses [selectEllipse,selectFeather,paintDown,paintMove,paintUp,tileBaseline,opacityCommand,opacityExit,canvasTransform,paintUndo,paintRedo,canvasChange] {
    [selectEllipse,selectFeather,paintDown,paintMove,paintUp,tileBaseline] if (
        !selectEllipse(29,8,192,130) || !selectFeather(5) || !paintDown(63,64,11,11862018,92,0) ||
        !paintMove(160,64) || !paintMove(128,128) || !paintUp() || !tileBaseline(5)) { [] return 3506; }
    [opacityCommand,tileBaseline,paintDown,paintMove,paintUp,opacityExit] if (!opacityCommand(2) ||
        !tileBaseline(6) || !paintDown(63,63,15,0,100,0) ||
        !paintMove(188,90) || !paintUp() || !opacityExit() || !tileBaseline(7)) { [] return 3507; }
    [paintUndo,tileBaseline,paintRedo] if (!paintUndo() || !tileBaseline(6) ||
        !paintRedo() || !tileBaseline(7)) { [] return 3508; }
    [canvasTransform,tileBaseline,canvasChange] if (!canvasTransform(3) || !tileBaseline(8) ||
        !canvasChange(129,65,2,0) || !tileBaseline(9)) { [] return 3509; }
    [paintUndo,paintRedo,tileBaseline] if (!paintUndo() || !tileBaseline(8) ||
        !paintUndo() || !tileBaseline(7) || !paintRedo() || !tileBaseline(8) || !paintUndo()) { [] return 3510; }
    [] return 0;
}

// Fork before the canvas change. A merge retires a nonempty slot.
// Reusing it as a blank layer must not destroy the merge's inverse.
unverified proc tileReferenceReuse() uses [deselect,opacityCommand,paintRedo,paintUndo,tileBaseline,layerMergeDown,layerAdd,paintDown,paintUp,layerDelete,layerDuplicate,layerShift,layerFlatten] {
    [deselect,opacityCommand,paintRedo,tileBaseline] if (!deselect() || !opacityCommand(7) ||
        paintRedo() || !tileBaseline(10)) { [] return 3511; }
    [layerMergeDown,layerAdd,tileBaseline,paintDown,paintUp,layerDelete] if (
        !layerMergeDown() || !tileBaseline(11) || !layerAdd() || !tileBaseline(12) ||
        !paintDown(192,130,2,255,100,0) || !paintUp() || !tileBaseline(13) ||
        !layerDelete() || !tileBaseline(11)) { [] return 3512; }
    [paintUndo,tileBaseline,paintRedo] if (!paintUndo() || !tileBaseline(13) ||
        !paintUndo() || !paintUndo() || !paintUndo() || !tileBaseline(10) ||
        !paintRedo() || !tileBaseline(11)) { [] return 3513; }
    [paintUndo,layerDuplicate,paintDown,paintUp,layerShift,tileBaseline,layerFlatten] if (
        !layerDuplicate() || !paintDown(192,130,5,0,100,1) || !paintUp() ||
        !layerShift(-1) || !tileBaseline(14) || !layerFlatten() || !tileBaseline(15) ||
        !paintUndo() || !tileBaseline(14)) { [] return 3514; }
    [] return 0;
}

unverified proc testTileCompare() uses [setSmoothLevel,setPenPressure,setBrushSymmetry,setPressureCurve,setBrushStyle,setBrushSpacing,tileReferenceLines,tileReferenceMasks,tileReferenceReuse] {
    [setSmoothLevel] setSmoothLevel(0);
    [setPenPressure] setPenPressure(256);
    [setBrushSymmetry] setBrushSymmetry(0);
    [setPressureCurve] setPressureCurve(0);
    [setBrushStyle] setBrushStyle(0);
    [setBrushSpacing] setBrushSpacing(0);
    [tileReferenceLines] var code = tileReferenceLines();
    [code] if (!code) { [tileReferenceMasks] code = tileReferenceMasks(); }
    [code] if (!code) { [tileReferenceReuse] code = tileReferenceReuse(); }
    [code] return code;
}
