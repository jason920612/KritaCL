// Exercise all Boolean combinations against an independent pixel-center
// oracle. The overlapping ellipse is intentionally non-square.
unverified proc checkMaskAlgebra() uses [createCanvas,selectBox,selectCombine,selectionContains,selectionLeft,selectionRight,selectInvert,selection,selectMap,historyCursor,projectDirty,deselect] {
    [createCanvas] if (createCanvas(31,23,1)!=1) { [] return 1101; }
    [] var op = 0;
    [op] while (op<4) {
        [selectBox,selectCombine,op] if (!selectBox(2,2,14,13) || !selectCombine(22,17,6,5,1,op)) { [] return 1102; }
        [] var y = 0;
        [y] while (y<23) {
            [] var x = 0;
            [x] while (x<31) {
                [x,y] var a = x>=2 && x<=14 && y>=2 && y<=13;
                [x,y] var b = (2*x-28)*(2*x-28)*169+(2*y-22)*(2*y-22)*289<=169*289;
                [op,a,b] var inside = op==0 ? b : op==1 ? a || b : op==2 ? a && !b : a && b;
                [selectionContains,x,y,inside] if (selectionContains(x,y)!=inside) { [op] return 1103+op; }
                [inside,x,y,selectionLeft,selectionRight] if (inside && (x<selectionLeft(y) || x>selectionRight(y))) { [] return 1107; }
                [x] x = x+1;
            }
            [y] y = y+1;
        }
        [op] op = op+1;
    }
    [selectInvert,selectionContains] if (!selectInvert() || selectionContains(12,11) ||
        !selectionContains(30,22) || !selectInvert() || !selectionContains(12,11)) { [] return 1108; }
    [selectCombine,selection,selectMap] if (!selectCombine(0,0,99,99,0,2) || selection[0] || selectMap[0]) { [] return 1109; }
    [selectInvert,selection] if (!selectInvert() || selection[3]!=30 || selection[4]!=22 || !selectInvert() || selection[0]) { [] return 1110; }
    [selectBox,selectCombine,selectionLeft,selectionRight] if (!selectBox(1,1,4,3) || !selectCombine(28,16,29,17,0,1) ||
        selectionLeft(6)<=selectionRight(6)) { [] return 1111; }
    [selectionContains,selectCombine,historyCursor,projectDirty,deselect,selectMap] if (selectionContains(30,17) ||
        selectionContains(-1,3) || selectCombine(0,0,9,8,1,4) || !selectionContains(28,16) ||
        historyCursor[1] || projectDirty() || !deselect() || selectMap[0]) { [] return 1112; }
    [] return 0;
}

unverified proc testConcavePath(reverse) uses [lassoBegin,lassoPoint,lassoFinish] {
    [lassoBegin] lassoBegin(2,2);
    [reverse] if (reverse) {
        [lassoPoint] lassoPoint(2,13);
        [lassoPoint] lassoPoint(6,13);
        [lassoPoint] lassoPoint(6,7);
        [lassoPoint] lassoPoint(14,7);
        [lassoPoint] lassoPoint(14,2);
    } else {
        [lassoPoint] lassoPoint(14,2);
        [lassoPoint] lassoPoint(14,7);
        [lassoPoint] lassoPoint(6,7);
        [lassoPoint] lassoPoint(6,13);
        [lassoPoint] lassoPoint(2,13);
        [lassoPoint] lassoPoint(2,2);
    }
    [lassoFinish] return lassoFinish(0);
}
unverified proc checkLasso() uses [createCanvas,testConcavePath,selectionContains,selection,lassoBegin,lassoPoint,lassoFinish,selectMap,lassoSize] {
    [createCanvas] if (createCanvas(17,15,1)!=1) { [] return 1113; }
    [] var rev = 0;
    [rev] while (rev<2) {
        [testConcavePath,rev,selection] if (!testConcavePath(rev) || selection[1]!=2 ||
            selection[2]!=2 || selection[3]!=14 || selection[4]!=13) { [] return 1114; }
        [] var i = 0;
        [i] while (i<255) {
            [i] var x = i%17;
            [i] var y = i/17;
            [x,y,selectionContains] if (selectionContains(x,y)!=(x>=2 && y>=2 && x<=14 && y<=13 &&
                (x<=6 || y<=7))) { [] return 1115; }
            [i] i = i+1;
        }
        [rev] rev = rev+1;
    }
    [selectMap] var saved = selectMap[0];
    [lassoBegin,lassoPoint,lassoFinish,selectMap,saved] if (!lassoBegin(0,0) || !lassoPoint(1,1) ||
        !lassoPoint(2,2) || lassoFinish(0) || !lassoBegin(3,4) || lassoPoint(17,4) || lassoFinish(0) ||
        selectMap[0]!=saved) { [] return 1116; }
    [lassoBegin] lassoBegin(1,1);
    [] var p = 1;
    [p] while (p<8192) {
        [lassoPoint,p] lassoPoint(2+p%3,p%5);
        [p] p = p+1;
    }
    [lassoSize,lassoPoint,lassoFinish,selectMap,saved] if (lassoSize[0]!=8192 || lassoPoint(1,1) || lassoFinish(0) ||
        selectMap[0]!=saved) { [] return 1117; }
    // Crossing edges use even-odd parity. Keep both lobes, exclude the sides.
    [lassoBegin,lassoPoint,lassoFinish,selectionContains] if (!lassoBegin(0,0) || !lassoPoint(16,14) ||
        !lassoPoint(0,14) || !lassoPoint(16,0) || !lassoFinish(0) || !selectionContains(8,7) ||
        !selectionContains(8,12) || !selectionContains(8,1) || selectionContains(2,8) || selectionContains(13,7)) { [] return 1118; }
    [] return 0;
}

unverified proc checkWand() uses [createCanvas,layerPointer,store32,selectWand,selectOpaque,selectionContains,selection,selectMap,historyCursor,selectBox,selectCombine,bucket,load32,paintUndo,selectInvert] {
    [createCanvas] if (createCanvas(8,6,1)!=1) { [] return 1120; }
    [layerPointer] var src = layerPointer(0);
    [store32,src] store32(src,0,4278190080);
    [store32,src] store32(src,4,4278190089);
    [store32,src] store32(src,8,4278190098);
    [store32,src] store32(src,36,4278190080);
    [store32,src] store32(src,188,16777216);
    // At 9 the diagonal is reachable via the second pixel, but the
    // third pixel cannot drift away from the original seed color.
    [selectWand,selectionContains] if (!selectWand(0,0,0,1,0) || selectionContains(1,1) ||
        !selectWand(0,0,9,1,0) || !selectionContains(1,1) || !selectionContains(1,0) ||
        selectionContains(2,0) || selectionContains(7,5)) { [] return 1121; }
    [selectWand,selectionContains] if (!selectWand(0,0,0,0,0) || !selectionContains(1,1) ||
        selectionContains(1,0) || !selectWand(7,5,0,1,1) || !selectionContains(7,5) ||
        !selectionContains(0,0)) { [] return 1122; }
    [selectOpaque,selectionContains,selection] if (!selectOpaque(0) || !selectionContains(7,5) ||
        !selectionContains(2,0) || selectionContains(6,5) || selection[3]!=7 || selection[4]!=5) { [] return 1123; }
    [selectWand,historyCursor,selectionContains] if (selectWand(-1,0,0,1,0) || selectWand(0,0,256,1,0) ||
        selectWand(0,0,-1,0,0) || !selectionContains(7,5) || historyCursor[1]) { [] return 1124; }
    [selectWand,selectInvert,selection,selectMap] if (!selectWand(7,5,255,1,0) ||
        !selectInvert() || selection[0] || selectMap[0]) { [] return 1125; }
    [selectBox,selectCombine,bucket,src,load32,paintUndo] if (!selectBox(0,2,7,4) || !selectCombine(2,2,2,4,0,2) ||
        !bucket(0,3,255,100) || load32(src,100)!=4278190335 || load32(src,104) ||
        load32(src,108) || !paintUndo() || load32(src,100)) { [] return 1126; }
    [] return 0;
}

// Each side of a canvas operation can have a distinct mask. Discard the
// redo branch after several exchanges and verify the surviving allocation.
unverified proc checkSelectionHistory() uses [createCanvas,testConcavePath,cropCanvas,selection,selectMap,selectBox,selectCombine,selectionContains,paintUndo,paintRedo,docWidth,docHeight,canvasBook,paintDown,paintUp,clearSelected,layerPointer,load32,gradient,flipLayer] {
    [createCanvas,testConcavePath] if (createCanvas(17,15,1)!=1 || !testConcavePath(1)) { [] return 1130; }
    [selectMap] var first = selectMap[0];
    [cropCanvas,selection,selectMap,docWidth,docHeight] if (!cropCanvas() || selection[0] || selectMap[0] ||
        docWidth()!=13 || docHeight()!=12) { [] return 1131; }
    [selectBox,selectCombine] if (!selectBox(0,0,12,11) || !selectCombine(2,2,10,9,1,2)) { [] return 1132; }
    [selectMap] var second = selectMap[0];
    [] var i = 0;
    [i] while (i<9) {
        [paintUndo,docWidth,selectMap,first,selectionContains] if (!paintUndo() || docWidth()!=17 ||
            selectMap[0]!=first || !selectionContains(6,13) || selectionContains(7,13)) { [] return 1133; }
        [paintRedo,docWidth,selectMap,second,selectionContains] if (!paintRedo() || docWidth()!=13 ||
            selectMap[0]!=second || !selectionContains(12,11) || selectionContains(6,6)) { [] return 1134; }
        [i] i = i+1;
    }
    [paintUndo,paintDown,paintUp,paintRedo,canvasBook,selectMap,first] if (!paintUndo() ||
        !paintDown(6,10,5,255,100,0) || !paintUp() || paintRedo() || canvasBook[101] || selectMap[0]!=first) { [] return 1135; }
    [layerPointer] var src = layerPointer(0);
    [src,load32,clearSelected] if (!load32(src,4*176) || load32(src,4*177) || !clearSelected() ||
        load32(src,4*176)) { [] return 1136; }
    [src,gradient,load32,flipLayer] if (!gradient(0,0,16,0,0,16777215,100) || !load32(src,4*176) ||
        load32(src,4*177) || !flipLayer(0) || load32(src,4*176) || load32(src,4*180)) { [] return 1137; }
    [src,paintUndo,load32,selectMap,first] if (!paintUndo() || !load32(src,4*176) || selectMap[0]!=first) { [] return 1138; }
    [] return 0;
}

unverified proc checkLargeSelection() uses [createCanvas,selectWand,selectionContains,selectCombine,selectionLeft,selectionRight,selection,selectMap,deselect,load32,selectEllipse,selectBox,bucket,rotateLayer,layerPointer,rasterOffset,setCanvasZoom,selectionOutline,abiCall,symbol] {
    // A connected fill must fit the queue even beyond 9,437,184 pixels.
    [createCanvas,selectMap] if (createCanvas(7680,1280,1)!=1 || selectMap[0]) { [] return 1140; }
    [selectWand,selection,selectionContains,load32,selectMap] if (!selectWand(7679,1279,0,1,0) ||
        !selectionContains(0,0) || selection[3]!=7679 || selection[4]!=1279 ||
        load32(selectMap[0],9830399)!=255) { [] return 1141; }
    // The 98% outline exceeds the cache after rounding both axes up.
    // A magnified viewport must still render a complete contour at 97%.
    [setCanvasZoom] setCanvasZoom(800);
    [selectionOutline] var image = selectionOutline(7680,1280,1);
    [image,abiCall,symbol] if (!image || abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0)!=7450 ||
        abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0)!=1242) { [] return 1146; }
    [selectCombine,selectionContains,selectionLeft,selectionRight] if (!selectCombine(0,1,7679,1278,0,2) ||
        !selectionContains(7679,1279) || selectionLeft(256)<=selectionRight(256)) { [] return 1142; }
    [deselect,selectMap] if (!deselect() || selectMap[0]) { [] return 1143; }
    // Exercise the final cached row, then rotate a 3×2 selection at the
    // bottom edge. Half-pixel ties must resolve the same way as at the top.
    [createCanvas,selectEllipse,selectionContains] if (createCanvas(9,7680,1)!=1 ||
        !selectEllipse(1,7673,7,7679) || !selectionContains(4,7679) || selectionContains(1,7679)) { [] return 1144; }
    [selectBox,bucket,rotateLayer,load32,layerPointer,rasterOffset] if (!selectBox(2,7678,2,7678) ||
        !bucket(2,7678,255,100) || !selectBox(2,7678,4,7679) || !rotateLayer(1) ||
        load32(layerPointer(0),rasterOffset(3,7678))!=4278190335 ||
        !rotateLayer(0) || load32(layerPointer(0),rasterOffset(2,7678))!=4278190335) { [] return 1145; }
    [] return 0;
}

unverified proc testSelection() uses [cocoaInit,msg,classOf,host,installMenu,graphicsInit,paintInit,controlInit,checkSelectionUI,checkMaskAlgebra,checkWand,checkLasso,checkSelectionHistory,checkLargeSelection,checkMaskedEdits,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [installMenu,graphicsInit,paintInit] if (!installMenu() || !graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),960,620);
    [checkSelectionUI] var status = checkSelectionUI();
    [status] if (!status) { [checkMaskAlgebra] status = checkMaskAlgebra(); }
    [status] if (!status) { [checkLasso] status = checkLasso(); }
    [status] if (!status) { [checkWand] status = checkWand(); }
    [status] if (!status) { [checkSelectionHistory] status = checkSelectionHistory(); }
    [status] if (!status) { [checkLargeSelection] status = checkLargeSelection(); }
    [status] if (!status) { [checkMaskedEdits] status = checkMaskedEdits(); }
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("Lasso, wand, mask combinations, overlays, canvas history, painting, filters, clipboard and export OK\n"); }
    else { [put] put("Selection test failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}
