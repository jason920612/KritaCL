// Whole-document operations. All raster samples are generated in private
// memory before the first live plane changes. The staging allocation then
// becomes the inverse operation in the paint history ring.
unverified proc canvasValid(nw,nh,op,param) uses [docWidth,docHeight,layerCount,canvasVectors] {
    [layerCount] if (layerCount()<1 || layerCount()>12) { [] return 0; }
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [op,nw,w,nh,h] if (op<3 && nw==w && nh==h) { [] return 0; }
    [op] if (op==0) {
        [param] var dx = param/16384-8192;
        [param] var dy = param%16384-8192;
        [dx,dy,w,h,nw,nh] if (dx<= -w || dy<= -h || dx>=nw || dy>=nh) { [] return 0; }
    }
    [canvasVectors,nw,nh,op,param] return canvasVectors(nw,nh,op,param,0);
}

// Resample the original RGBA16LE source before applying its grade. The
// preview is a derivative and must never be used as the high-depth input.
unverified proc canvasDeep(row,dst,nw,nh,op,param) uses [deepSource,msg,msg1,classOf,docBytes,docWidth,docHeight,store64,canvasPlane,toneRender,stackInfo,setExtent,restoreExtent] {
    [msg,deepSource,docBytes] if (!deepSource[0] || msg(deepSource[0],"length")!=docBytes()*2) { [] return 0; }
    [msg1,msg,classOf,nw,nh] var raw = msg1(msg(classOf("NSMutableData"),"alloc"),"initWithLength:",nw*nh*8);
    [raw] if (!raw) { [] return 0; }
    [store64,row,raw] store64(row+24,raw);
    [msg,raw] var pixels = msg(raw,"mutableBytes");
    [canvasPlane,msg,deepSource,pixels,docWidth,docHeight,nw,nh,op,param] if (!canvasPlane(
        msg(deepSource[0],"bytes"),pixels,docWidth(),docHeight(),nw,nh,op+8,param)) { [] return 0; }
    [setExtent,nw,nh] var token = setExtent(nw,nh);
    [toneRender,pixels,dst,stackInfo] toneRender(pixels,0,dst,stackInfo[1203],stackInfo[1204],stackInfo[1205]);
    [restoreExtent,token] restoreExtent(token);
    [] return 1;
}

unverified proc canvasStage(nw,nh,op,param) uses [docBytes,layerCount,memAlloc,canvasBook,store64,deepSource,stackInfo,layerSlot,layerMask,canvasDeep,canvasPlane,layerPointer,docWidth,docHeight] {
    [docBytes] var stride = docBytes();
    [nw,nh,stride] if (nw*nh*4>stride) { [nw,nh] stride = nw*nh*4; }
    [layerCount,stride] var bytes = 208896+layerCount()*stride;
    [memAlloc,bytes] var row = memAlloc(bytes);
    [row] if (!row) { [] return 0; }
    [canvasBook,row] canvasBook[12] = row;
    [store64,row,nw] store64(row,nw);
    [store64,row,nh] store64(row+8,nh);
    [store64,row,stride] store64(row+16,stride);
    // Reserve the larger mask charge even if neither side currently has
    // one. The user may select a new shape before any undo or redo.
    [store64,row,bytes,deepSource,stride] store64(row+32,bytes+stride/4+4+(deepSource[0] ? 2*stride : 0));
    [] var i = 0;
    [] var found = 0;
    [i,layerCount] while (i<layerCount()) {
        [layerSlot,i] var slot = layerSlot(i);
        [slot] if (slot<0 || slot>=12) { [] return 0; }
        [stackInfo,slot,layerMask,i] if (stackInfo[3026+slot] && (!layerMask(i) || layerMask(i)==i+1)) { [] return 0; }
        [row,i,stride] var dst = row+208896+i*stride;
        [stackInfo,slot] if (stackInfo[1202]==slot+1) {
            [canvasDeep,row,dst,nw,nh,op,param] if (!canvasDeep(row,dst,nw,nh,op,param)) { [] return 0; }
            [slot] found = slot+1;
        } else {
            [canvasPlane,layerPointer,i,dst,docWidth,docHeight,nw,nh,op,param] if (!canvasPlane(
                layerPointer(i),dst,docWidth(),docHeight(),nw,nh,op,param)) { [] return 0; }
        }
        [i] i = i+1;
    }
    [found,stackInfo] return found==stackInfo[1202];
}

unverified proc canvasRetag() uses [layerCount,layerSlot,layerPointer,docTiles,stackInfo,flattenedTag] {
    [] var i = 0;
    [docTiles] var count = docTiles();
    [i,layerCount] while (i<layerCount()) {
        [layerSlot,i] var index = 3050+layerSlot(i)*1152;
        [layerPointer,i] var ptr = layerPointer(i);
        [] var t = 0;
        [t,count] while (t<count) {
            [stackInfo,index,t,flattenedTag,ptr] stackInfo[index+t] = flattenedTag(ptr,t);
            [t] t = t+1;
        }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc canvasChange(nw,nh,op,param) uses [canvasBook,canvasValid,paintUp,canvasStage,freeCanvasSlot,canvasSheet,editBegin,canvasVectors,vectorState,resetSelection,canvasSwapPlanes,canvasBarrier,canvasRetag,markStack,editCommit] {
    [canvasBook,canvasValid,nw,nh,op,param] if (canvasBook[12] || !canvasValid(nw,nh,op,param)) { [] return 0; }
    [paintUp] paintUp();
    [canvasStage,nw,nh,op,param] if (!canvasStage(nw,nh,op,param)) {
        [freeCanvasSlot] freeCanvasSlot(12);
        [] return 0;
    }
    [canvasBook] var row = canvasBook[12];
    [canvasSheet,row] canvasSheet(row,0);
    [editBegin] editBegin(-2);
    [canvasVectors,nw,nh,op,param] if (!canvasVectors(nw,nh,op,param,1)) {
        [canvasSheet,row] canvasSheet(row,1);
        [freeCanvasSlot] freeCanvasSlot(12);
        [] return 0;
    }
    [vectorState] if (vectorState[0]) {
        [vectorState] vectorState[4] = vectorState[4]+1;
        [vectorState] vectorState[2] = vectorState[4];
    }
    [vectorState] vectorState[5] = 0;
    [vectorState] vectorState[6] = 0;
    [vectorState] vectorState[7] = 0;
    [resetSelection] resetSelection();
    [canvasSwapPlanes,row] canvasSwapPlanes(row);
    [canvasBarrier,row] canvasBarrier(row);
    [canvasRetag] canvasRetag();
    [markStack] markStack();
    [editCommit] return editCommit(1);
}

unverified proc cropCanvas() uses [selection,canvasChange] {
    [selection] if (!selection[0]) { [] return 0; }
    [canvasChange,selection] return canvasChange(selection[3]-selection[1]+1,selection[4]-selection[2]+1,
        0,(8192-selection[1])*16384+8192-selection[2]);
}
unverified proc canvasTransform(op) uses [canvasChange,docWidth,docHeight] {
    [op] if (op<3 || op>7) { [] return 0; }
    [op,canvasChange,docWidth,docHeight] return op<5 ? canvasChange(docHeight(),docWidth(),op,0) :
        canvasChange(docWidth(),docHeight(),op,0);
}

unverified proc canvasCommand(id,w,h) uses [paintUp,dismissPickers,state,cursorHide,canvasPanel,cropCanvas,canvasTransform,selection,msg1,host,ns,vectorEditing,vectorReadStyle,controlResize,docWidth,docHeight] {
    [paintUp] paintUp();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [cursorHide] cursorHide();
    [id,selection] if (id==2 && !selection[0]) {
        [msg1,host,ns] msg1(host[1],"setTitle:",ns("KritaCL   ·   請先建立選區"));
        [] return 1;
    }
    [id,selection,docWidth,docHeight] if (id==2 && selection[3]-selection[1]+1==docWidth() && selection[4]-selection[2]+1==docHeight()) { [] return 1; }
    [id,canvasPanel,cropCanvas,canvasTransform] var result = id<2 ? canvasPanel(id) :
        (id==2 ? cropCanvas() : canvasTransform(id)) ? 1 : -1;
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [result] if (result<0) {
        [msg1,host,ns] msg1(host[1],"setTitle:",ns("KritaCL   ·   無法轉換影像，請檢查尺寸與向量範圍"));
    }
    [result] if (result!=1) { [] return 1; }
    [vectorEditing] if (vectorEditing()) { [vectorReadStyle] vectorReadStyle(); }
    [msg1,host,ns] msg1(host[1],"setTitle:",ns("KritaCL   ·   影像已更新"));
    [controlResize,w,h] return controlResize(w,h);
}
