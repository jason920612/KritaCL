// Independent 2D reference, deliberately with no separable sums. The
// product of the integer weights is divided only at the end.
unverified proc referenceFeather(x,y,r) uses [selectionWeight,docWidth,docHeight] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [] var sum = 0;
    [] var norm = 0;
    [r] var dy = -r;
    [dy,r] while (dy<=r) {
        [y,dy] var sy = y+dy;
        [sy,h] sy = sy<0 ? 0 : sy>=h ? h-1 : sy;
        [r,dy] var wy = r+1-(dy<0 ? -dy : dy);
        [r] var dx = -r;
        [dx,r] while (dx<=r) {
            [x,dx] var sx = x+dx;
            [sx,w] sx = sx<0 ? 0 : sx>=w ? w-1 : sx;
            [r,dx,wy] var weight = wy*(r+1-(dx<0 ? -dx : dx));
            [sum,selectionWeight,sx,sy,weight] sum = sum+selectionWeight(sx,sy)*weight;
            [norm,weight] norm = norm+weight;
            [dx] dx = dx+1;
        }
        [dy] dy = dy+1;
    }
    [sum,norm] return (sum+norm/2)/norm;
}

unverified proc checkTent() uses [createCanvas,memAlloc,memFree,maskByte,applyMask,selectMap,selectAdjustedMap,load32,referenceFeather,selectFeather,selectionWeight,selectUndo,selectRedo,canSelectUndo,canSelectRedo,selectPeak,selectBox,selectEllipse,selection,projectDirty] {
    [createCanvas] if (createCanvas(9,6,1)!=1) { [] return 1250; }
    [memAlloc] var map = memAlloc(58);
    [map] if (!map) { [] return 1251; }
    [] var i = 0;
    [i] while (i<54) {
        [maskByte,map,i] maskByte(map,i,(17*i*i+41*i+13)%256);
        [i] i = i+1;
    }
    [applyMask,map] if (!applyMask(map,0)) { [] return 1252; }
    [selectMap] var version = selectMap[1];
    [] var r = 1;
    [r] while (r<=10) {
        [selectAdjustedMap,r] var ptr = selectAdjustedMap(0,r);
        [ptr] if (!ptr) { [] return 1253; }
        [] i = 0;
        [i] while (i<54) {
            [load32,ptr,i,referenceFeather,r] if (load32(ptr,i)%256!=referenceFeather(i%9,i/9,r)) { [] return 1254; }
            [i] i = i+1;
        }
        [memFree,ptr] memFree(ptr);
        [r] r = r+1;
    }
    [selectMap,version,map,selectAdjustedMap,projectDirty] if (selectAdjustedMap(-1,2) || selectAdjustedMap(4,1) ||
        selectAdjustedMap(0,0) || selectAdjustedMap(3,129) || selectMap[0]!=map || selectMap[1]!=version ||
        projectDirty()) { [] return 1255; }
    [selectFeather,selectionWeight,selectMap,map,selectUndo,selectRedo] if (!selectFeather(128) ||
        !selectionWeight(0,0) || !selectUndo() || selectMap[0]!=map || !selectRedo()) { [] return 1256; }
    [createCanvas,canSelectUndo,canSelectRedo,selectBox,selectFeather,selectPeak,selectionWeight,selectUndo,selectRedo] if (
        createCanvas(1,1,1)!=1 || canSelectUndo() || canSelectRedo() || !selectBox(0,0,0,0) ||
        !selectFeather(128) || selectPeak()!=255 || selectionWeight(0,0)!=255 || !selectUndo() || !selectRedo()) { [] return 1257; }
    [createCanvas,selectEllipse,selectFeather,selectionWeight,selection,selectPeak] if (createCanvas(9,9,1)!=1 ||
        !selectEllipse(4,4,4,4) || !selectFeather(1) || selectPeak()!=64 || selection[1]!=3 || selection[4]!=5 ||
        selectionWeight(4,3)!=32 || selectionWeight(3,3)!=16 || selectionWeight(2,4)) { [] return 1258; }
    [] return 0;
}

unverified proc checkMorphology() uses [createCanvas,selectBox,selectAdjustedMap,memFree,load32,selectAdjust,selectionWeight,selection,selectUndo] {
    [createCanvas,selectBox] if (createCanvas(23,23,1)!=1 || !selectBox(11,11,11,11)) { [] return 1260; }
    [] var r = 1;
    [r] while (r<=10) {
        [selectAdjustedMap,r] var ptr = selectAdjustedMap(1,r);
        [ptr] if (!ptr) { [] return 1261; }
        [r] var diagonal = r==1 ? 1 : 2*(r-(292893*r+500000)/1000000);
        [] var i = 0;
        [i] while (i<529) {
            [i] var dx = i%23-11;
            [i] var dy = i/23-11;
            [dx] if (dx<0) { [dx] dx = -dx; }
            [dy] if (dy<0) { [dy] dy = -dy; }
            [dx,dy,r,diagonal] var expected = dx<=r && dy<=r && dx+dy<=diagonal;
            [ptr,load32,i,expected] if (load32(ptr,i)%256!=expected*255) { [r] return 1500+r; }
            [i] i = i+1;
        }
        [memFree,ptr] memFree(ptr);
        [r] r = r+1;
    }
    [selectBox,selectAdjust,selection,selectionWeight,selectUndo] if (!selectBox(3,3,19,19) ||
        !selectAdjust(2,4) || selection[1]!=7 || selection[4]!=15 || !selectUndo() ||
        !selectAdjust(3,2) || selectionWeight(11,11) || selectionWeight(5,5) ||
        selectionWeight(4,10)!=255 || selectionWeight(1,11)!=255 || selectionWeight(0,11)) { [] return 1262; }
    [selectBox,selectAdjust,selection,selectionWeight,selectUndo] if (!selectBox(0,0,22,22) ||
        !selectAdjust(3,2) || selectionWeight(0,0)!=255 || selectionWeight(2,2) || !selectUndo() ||
        !selectAdjust(2,128) || selection[0] || !selectUndo() || !selection[0]) { [] return 1263; }
    // Degenerate axes must stay connected under very large dilation.
    [createCanvas,selectBox,selectAdjust,selectionWeight,selection] if (createCanvas(7680,1,1)!=1 ||
        !selectBox(7679,0,7679,0) || !selectAdjust(1,128) || selection[1]!=7551 ||
        !selectionWeight(7551,0) || !selectionWeight(7679,0)) { [] return 1264; }
    [createCanvas,selectBox,selectAdjust,selectionWeight,selection] if (createCanvas(1,7680,1)!=1 ||
        !selectBox(0,7679,0,7679) || !selectAdjust(1,128) || selection[2]!=7551 ||
        !selectionWeight(0,7551) || !selectionWeight(0,7679)) { [] return 1294; }
    [] return 0;
}

unverified proc checkSelectionRing() uses [createCanvas,selectUndo,selectRedo,canSelectUndo,canSelectRedo,selectBox,selectEllipse,selectInvert,selectAdjust,selectFeather,selectionWeight,selectMap,selectPeak,selection,selectCombine,historyCursor,projectDirty,cropCanvas,paintUndo,paintRedo,docWidth,docHeight] {
    [createCanvas,selectUndo,selectRedo,selectAdjust] if (createCanvas(48,42,1)!=1 ||
        selectUndo() || selectRedo() || selectAdjust(1,2)) { [] return 1265; }
    [selectBox,selectFeather] if (!selectBox(12,8,29,27) || !selectFeather(5)) { [] return 1266; }
    [selectionWeight] var edge = selectionWeight(12,16);
    [edge,selectInvert,selectionWeight,selectCombine] if (edge<=0 || edge>=255 || !selectInvert() ||
        selectionWeight(12,16)!=255-edge || !selectInvert() || selectionWeight(12,16)!=edge ||
        !selectCombine(12,16,13,18,0,2) || selectionWeight(12,16) ||
        selectionWeight(12,15)!=edge) { [] return 1267; }
    [] var i = 0;
    [i] while (i<19) {
        [selectInvert] if (!selectInvert()) { [] return 1268; }
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<12) {
        [selectUndo,selectionWeight,edge,i] if (!selectUndo() || selectionWeight(12,15)!=(i%2 ? 255-edge : edge)) { [] return 1269; }
        [i] i = i+1;
    }
    [selectUndo,selectRedo,selectEllipse,canSelectRedo,selectFeather,selectPeak,historyCursor,projectDirty] if (selectUndo() ||
        !selectRedo() || !selectRedo() || !selectEllipse(11,8,25,21) || canSelectRedo() ||
        !selectFeather(3) || selectPeak()!=255 || historyCursor[1] || projectDirty()) { [] return 1270; }
    [selectMap] var saved = selectMap[0];
    [cropCanvas,canSelectUndo,canSelectRedo,selection] if (!cropCanvas() || canSelectUndo() || canSelectRedo() ||
        selection[0]) { [] return 1271; }
    [selectBox,selectFeather,selectPeak,canSelectUndo] if (!selectBox(4,4,4,4) || !selectFeather(1) ||
        selectPeak()!=64 || !canSelectUndo()) { [] return 1272; }
    [selectMap,saved,paintUndo,docWidth,docHeight,selectPeak,canSelectUndo,paintRedo] if (!paintUndo() ||
        docWidth()!=48 || docHeight()!=42 || selectMap[0]!=saved || selectPeak()!=255 || canSelectUndo() ||
        !paintRedo() || selectPeak()!=64 || !paintUndo() || selectMap[0]!=saved) { [] return 1273; }
    [] return 0;
}

// Test four adjacent fill pixels whose weakest coverage rounds to the
// starting color. Traversal must cross them without enqueuing duplicates.
unverified proc checkSoftTools() uses [createCanvas,memAlloc,maskByte,applyMask,layerPointer,load32,bucket,paintUndo,historyCursor,clearSelected,gradient,selectOpaque,selectionWeight,flipLayer,store32] {
    [createCanvas] if (createCanvas(4,1,1)!=1) { [] return 1274; }
    [memAlloc] var map = memAlloc(8);
    [map] if (!map) { [] return 1275; }
    [maskByte,map] maskByte(map,0,1);
    [maskByte,map] maskByte(map,1,1);
    [maskByte,map] maskByte(map,2,128);
    [maskByte,map] maskByte(map,3,255);
    [applyMask,map] if (!applyMask(map,0)) { [] return 1276; }
    [layerPointer] var src = layerPointer(0);
    [bucket,load32,src,paintUndo,historyCursor] if (!bucket(0,0,16777215,1) || load32(src,0) ||
        load32(src,4) || load32(src,8)!=33686018 || load32(src,12)!=50529027 ||
        !paintUndo() || historyCursor[1]) { [] return 1277; }
    [gradient,load32,src,clearSelected,paintUndo,selectOpaque,selectionWeight] if (!gradient(0,0,3,0,16777215,16777215,100) ||
        load32(src,0)!=16843009 || load32(src,8)!=2155905152 || load32(src,12)!=4294967295 ||
        !clearSelected() || load32(src,8)!=1077952576 || load32(src,12) || !paintUndo() ||
        !selectOpaque(0) || selectionWeight(0,0)!=1 || selectionWeight(2,0)!=128) { [] return 1278; }
    // The weaker source must not become opaque under reflection.
    [store32,src] store32(src,0,4294967295);
    [flipLayer,load32,src] if (!flipLayer(0) || load32(src,12)!=16843009) { [] return 1279; }
    [] return 0;
}

unverified proc testFeather() uses [cocoaInit,msg,classOf,host,installMenu,graphicsInit,paintInit,controlInit,checkSoftUI,checkTent,checkMorphology,checkSelectionRing,checkSoftTools,checkSoftEdits,checkOraSelection,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [installMenu,graphicsInit,paintInit] if (!installMenu() || !graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),960,620);
    [checkSoftUI] var status = checkSoftUI();
    [status] if (!status) { [checkTent] status = checkTent(); }
    [status] if (!status) { [checkMorphology] status = checkMorphology(); }
    [status] if (!status) { [checkSelectionRing] status = checkSelectionRing(); }
    [status] if (!status) { [checkSoftTools] status = checkSoftTools(); }
    [status] if (!status) { [checkSoftEdits] status = checkSoftEdits(); }
    [status] if (!status) { [checkOraSelection] status = checkOraSelection(); }
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("Feather, grow, shrink, border, selection history, weighted edits and ORA selection recovery OK\n"); }
    else { [put] put("Soft selection test failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}
