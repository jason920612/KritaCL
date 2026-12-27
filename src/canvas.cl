// Whole-document operations. All raster samples are generated in private
// memory before the first live plane changes. The staging allocation then
// becomes the inverse operation in the paint history ring.
unverified proc canvasValid(nw,nh,op,param) uses [docWidth,docHeight,layerCount,canvasVectors,layerCapacity,matteFits,matteSpatial] {
    [layerCount,layerCapacity] if (layerCount()<1 || layerCount()>layerCapacity()) { [] return 0; }
    // Cropping the raw plane can discard a visible projected pixel. Other
    // geometry changes also invalidate the transform's coordinate system.
    [matteSpatial] if (matteSpatial()) { [] return 0; }
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [nw,nh,w,h,matteFits] if (nw*nh>w*h && !matteFits(nw,nh,0)) { [] return 0; }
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
unverified proc canvasDeep(row,dst,nw,nh,op,param) uses [deepSource,msg,msg1,classOf,docBytes,docWidth,docHeight,store64,canvasPlane,toneRender,stackInfo,setExtent,restoreExtent,swapReject] {
    [msg,deepSource,docBytes] if (!deepSource[0] || msg(deepSource[0],"length")!=docBytes()*2) { [] return 0; }
    [msg1,msg,classOf,nw,nh] var raw = msg1(msg(classOf("NSMutableData"),"alloc"),"initWithLength:",nw*nh*8);
    [raw] if (!raw) { [swapReject] return swapReject(1); }
    [store64,row,raw] store64(row+24,raw);
    [msg,raw] var pixels = msg(raw,"mutableBytes");
    [canvasPlane,msg,deepSource,pixels,docWidth,docHeight,nw,nh,op,param] if (!canvasPlane(
        msg(deepSource[0],"bytes"),pixels,docWidth(),docHeight(),nw,nh,op+8,param)) { [] return 0; }
    [setExtent,nw,nh] var token = setExtent(nw,nh);
    [toneRender,pixels,dst,stackInfo] toneRender(pixels,0,dst,stackInfo[3],stackInfo[4],stackInfo[5]);
    [restoreExtent,token] restoreExtent(token);
    [] return 1;
}

// Reserve a private map for each attached mask before touching the live
// stack. Expansion outside the old canvas starts white, so new paint in
// the exposed margin is visible. The new raster itself starts transparent.
unverified proc canvasMaskStage(row,p,nw,nh,op,param) uses [memAlloc,store64,slotMap,swapReject,matteList,canvasMatteMap] {
    [matteList,p] if (matteList(p)) { [] return 1; }
    [p,slotMap] var src = slotMap(p);
    [src] if (!src) { [] return 1; }
    [memAlloc,nw,nh] var dst = memAlloc(nw*nh+4);
    [dst] if (!dst) { [swapReject] return swapReject(1); }
    [store64,row,p,dst] store64(row+205672+8*p,dst);
    [canvasMatteMap,src,dst,nw,nh,op,param] return canvasMatteMap(src,dst,nw,nh,op,param,1);
}

// Old and new maps move between the two metadata snapshots automatically.
unverified proc canvasMaskInstall(row) uses [load64,store64,opacityAdopt,layerCapacity,slotDisabled] {
    [] var p = 0;
    [p,layerCapacity] while (p<layerCapacity()) {
        [row,p] var cell = row+205672+8*p;
        [load64,cell] var ptr = load64(cell);
        [ptr] if (ptr) {
            [opacityAdopt,p,ptr,slotDisabled] opacityAdopt(p,ptr,slotDisabled(p));
            [store64,cell] store64(cell,0);
        }
        [p] p = p+1;
    }
    [] return 1;
}

// Transform one layer at a time. Only the nonempty 64 x 64 tiles enter
// the private history row. In particular, a shifted plane must not
// inherit the previous layer's pixels outside the overlap.
unverified proc canvasStageLayers(row,dst,nw,nh,op,param) uses [canvasMaskStage,layerCount,stackInfo,layerSlot,layerMask,canvasDeep,canvasPlane,docWidth,docHeight,abiCall,symbol,tileSyncPin,tileView,tilePark,tilePackPlane,canvasDirectory,layerCapacity,slotLink,tileTally,tileState,tileDirBytes,docTiles,swapReject,swapStageLayer] {
    [] var i = 0;
    [] var found = 0;
    [] var staged = 0;
    [nw,nh] var span = ((nw+63)/64)*((nh+63)/64);
    [] var used = 0;
    [i,layerCount] while (i<layerCount()) {
        [layerSlot,i] var slot = layerSlot(i);
        // A malformed stack must never stage into an occupied directory.
        [i] var prior = i;
        [prior] while (prior) {
            [prior] prior = prior-1;
            [layerSlot,prior,slot] if (layerSlot(prior)==slot) { [] return 0; }
        }
        [slot,tileSyncPin,layerCapacity] if (slot<0 || slot>=layerCapacity() || !tileSyncPin(slot)) { [] return 0; }
        [slot,layerMask,i,slotLink] if (slotLink(slot) && (!layerMask(i) || layerMask(i)==i+1)) { [] return 0; }
        [canvasMaskStage,row,slot,nw,nh,op,param] if (!canvasMaskStage(row,slot,nw,nh,op,param)) { [] return 0; }
        // A blank plane remains blank under every supported transform.
        // Its mask has already been transformed independently.
        [stackInfo,slot] var deep = stackInfo[2]==slot+1;
        [deep,tileTally,tileState,tileDirBytes,slot,docTiles] if (deep || tileTally(tileState[0]+tileDirBytes()*slot,docTiles())) {
            [used,op] if (used && !op) { [abiCall,symbol,dst,nw,nh] abiCall(symbol("memset"),dst,0,nw*nh*4,0,0,0,0); }
            [] used = 1;
            [deep] if (deep) {
                [canvasDeep,row,dst,nw,nh,op,param] if (!canvasDeep(row,dst,nw,nh,op,param)) { [] return 0; }
                [slot] found = slot+1;
            } else {
                [canvasPlane,tileView,slot,dst,docWidth,docHeight,nw,nh,op,param] var sampled = canvasPlane(
                    tileView(slot),dst,docWidth(),docHeight(),nw,nh,op,param);
                [tilePark,slot] tilePark(slot);
                [sampled] if (!sampled) { [] return 0; }
            }
            [canvasDirectory,row,slot] var dir = canvasDirectory(row,slot);
            [tilePackPlane,dir,dst,nw,nh] if (!tilePackPlane(dir,dst,nw,nh)) { [swapReject] return swapReject(1); }
            [swapStageLayer,dir,span,staged] staged = swapStageLayer(dir,span,staged);
            [staged] if (staged<0) { [] return 0; }
        }
        [i] i = i+1;
    }
    [found,stackInfo] return found==stackInfo[2];
}

unverified proc canvasStage(nw,nh,op,param) uses [canvasPathReserve,opacityState,memAlloc,memFree,canvasBook,store64,canvasStageLayers,layerCapacity,canvasBytes,tileClass,docTiles,swapReject] {
    // Keep room for all staged masks until the old branch is retired.
    [opacityState,layerCapacity] if (opacityState[4]>101*layerCapacity()) { [swapReject] return swapReject(1); }
    [nw,nh] var target = ((nw+63)/64)*((nh+63)/64);
    [tileClass,target,docTiles] var span = tileClass(target>docTiles() ? target : docTiles());
    [memAlloc,canvasBytes,layerCapacity,span] var row = memAlloc(canvasBytes(layerCapacity(),span));
    [row] if (!row) { [swapReject] return swapReject(1); }
    [store64,row,span] store64(row+205560,span);
    [store64,row,layerCapacity] store64(row+205664,layerCapacity());
    [canvasBook,row] canvasBook[100] = row;
    [store64,row,nw] store64(row,nw);
    [store64,row,nh] store64(row+8,nh);
    [memAlloc,nw,nh] var dst = memAlloc(nw*nh*4);
    [dst] if (!dst) { [swapReject] return swapReject(1); }
    [canvasStageLayers,row,dst,nw,nh,op,param] var ok = canvasStageLayers(row,dst,nw,nh,op,param);
    [memFree,dst] memFree(dst);
    [ok,canvasPathReserve,row] return ok && canvasPathReserve(row);
}

unverified proc canvasRetag() uses [layerCount,layerSlot,tileView,tilePark,docTiles,flattenedTag,putSlotTag,tileState,tileDirBytes,load64,planeState,planeAt,planeHome] {
    [] var i = 0;
    [docTiles] var count = docTiles();
    [i,layerCount] while (i<layerCount()) {
        [layerSlot,i] var p = layerSlot(i);
        [tileState,tileDirBytes,p] var dir = tileState[0]+tileDirBytes()*p;
        [planeState,p,planeAt,planeHome] var raw = planeState(p)==2 || planeAt(p)!=planeHome(p);
        [] var t = 0;
        [t,count] while (t<count) {
            [t,flattenedTag,putSlotTag,p,load64,dir,tileView,raw] putSlotTag(p,t,(raw || load64(dir+8*t)) ? flattenedTag(tileView(p),t) : 0);
            [t] t = t+1;
        }
        [tilePark,p] tilePark(p);
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc canvasChange(nw,nh,op,param) uses [swapBeforeEdit,swapFetch,tileState,canvasSwapDir,docXRes,docYRes,setResolution,canvasMaskInstall,canvasBook,canvasValid,finishStroke,canvasStage,freeCanvasSlot,canvasSheet,editBegin,canvasVectors,vectorState,resetSelection,canvasSwapPlanes,canvasBarrier,canvasRetag,markStack,editCommit,layerCapacity,tileCapacity,matteAdvanced,canvasMatteStage,swapReject,canvasMatteFinish] {
    [canvasBook,canvasValid,nw,nh,op,param] if (canvasBook[100] || !canvasValid(nw,nh,op,param)) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [swapFetch,tileState,layerCapacity,tileCapacity] if (!swapFetch(tileState[0],tileCapacity()*layerCapacity())) { [] return 0; }
    [canvasStage,nw,nh,op,param,swapBeforeEdit,canvasSwapDir] if (!canvasStage(nw,nh,op,param) ||
        !swapBeforeEdit(-2,canvasSwapDir(100))) {
        [freeCanvasSlot] freeCanvasSlot(100);
        [] return 0;
    }
    [canvasBook] var row = canvasBook[100];
    [matteAdvanced,canvasMatteStage,nw,nh,op,param] var stage = matteAdvanced() ? canvasMatteStage(nw,nh,op,param) : 0;
    [stage,matteAdvanced] if (!stage && matteAdvanced()) {
        [freeCanvasSlot] freeCanvasSlot(100);
        [swapReject] return swapReject(1);
    }
    [canvasSheet,row] canvasSheet(row,0);
    [editBegin] editBegin(-2);
    [canvasVectors,nw,nh,op,param] if (!canvasVectors(nw,nh,op,param,1)) {
        [canvasSheet,row] canvasSheet(row,1);
        [canvasMatteFinish,stage] canvasMatteFinish(stage,0);
        [freeCanvasSlot] freeCanvasSlot(100);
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
    [canvasMaskInstall,row] canvasMaskInstall(row);
    [canvasMatteFinish,stage] canvasMatteFinish(stage,1);
    [canvasSwapPlanes,row] canvasSwapPlanes(row);
    // A quarter turn exchanges the two physical axes, even on a square
    // pixel grid. The old values were captured by editBegin above.
    [op] if (op==3 || op==4) { [setResolution,docXRes,docYRes] setResolution(docYRes(),docXRes()); }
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

unverified proc canvasCommand(id,w,h) uses [finishStroke,dismissPickers,state,cursorHide,canvasPanel,cropCanvas,canvasTransform,selection,msg1,host,vectorEditing,vectorReadStyle,controlResize,docWidth,docHeight,statusTitle,matteSpatial] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [cursorHide] cursorHide();
    [id,selection] if (id==2 && !selection[0]) {
        [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   請先建立選區","KritaCL   ·   Make a selection first"));
        [] return 1;
    }
    [id,selection,docWidth,docHeight] if (id==2 && selection[3]-selection[1]+1==docWidth() && selection[4]-selection[2]+1==docHeight()) { [] return 1; }
    [matteSpatial] if (matteSpatial()) {
        [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle(
            "KritaCL   ·   請先停用所有變形遮罩，再變更畫布",
            "KritaCL   ·   Disable all transform masks before changing the canvas"));
        [] return 1;
    }
    [id,canvasPanel,cropCanvas,canvasTransform] var result = id<2 ? canvasPanel(id) :
        (id==2 ? cropCanvas() : canvasTransform(id)) ? 1 : -1;
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [result] if (result<0) {
        [msg1,host,statusTitle] msg1(host[1],"setTitle:",
            statusTitle("KritaCL   ·   無法轉換影像，請檢查尺寸與向量範圍","KritaCL   ·   Couldn’t transform the image. Check the dimensions and vector bounds."));
    }
    [result] if (result!=1) { [] return 1; }
    [vectorEditing] if (vectorEditing()) { [vectorReadStyle] vectorReadStyle(); }
    [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   影像已更新","KritaCL   ·   Image updated"));
    [controlResize,w,h] return controlResize(w,h);
}

// Transform every list, including disabled rows. Selections exclude
// exposed margins. Transparency masks reveal new paint there.
unverified proc canvasMatteMap(src,dst,nw,nh,op,param,reveal) uses [docWidth,docHeight,abiCall,symbol,shiftCanvasPlane,turnCanvasPlane,nearestCanvasPlane,linearCanvasPlane] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [op] if (!op) {
        [reveal] if (reveal) { [abiCall,symbol,dst,nw,nh] abiCall(symbol("memset"),dst,255,nw*nh,0,0,0,0); }
        [shiftCanvasPlane,src,dst,w,h,nw,nh,param] return shiftCanvasPlane(src,dst,w,h,nw,nh,1,param);
    }
    [op] if (op>=3) { [turnCanvasPlane,src,dst,w,h,op] return turnCanvasPlane(src,dst,w,h,op,1); }
    [op,nearestCanvasPlane,src,dst,w,h,nw,nh,linearCanvasPlane] return op==1 ? nearestCanvasPlane(src,dst,w,h,nw,nh,1) : linearCanvasPlane(src,dst,w,h,nw,nh,1);
}
unverified proc canvasMatteList(owner,nw,nh,op,param) uses [matteList,load64,matteMake,matteRow,memAlloc,matteBind,memFree,matteDiscard,copyMem,canvasMatteMap,matteAt,matteReused,canvasTintPlanes] {
    [matteList,owner] var src = matteList(owner);
    [load64,src] var n = load64(src);
    [matteMake,n,load64,src] var list = matteMake(n,load64(src+8));
    [list] if (!list) { [] return 0; }
    [] var i = 0;
    [i,n] while (i<n) {
        [matteReused,src,list,i] if (!matteReused(src,list,i)) {
            [matteRow,list,i] var row = matteRow(list,i);
            [memAlloc,nw,nh] var dst = memAlloc(nw*nh+4);
            [dst,matteBind,row] if (!dst || !matteBind(row,dst)) {
                [dst] if (dst) { [memFree,dst] memFree(dst); }
                [matteDiscard,list] matteDiscard(list);
                [] return 0;
            }
            [copyMem,row,matteRow,src,i] copyMem(row+8,matteRow(src,i)+8,216);
            [canvasMatteMap,matteAt,src,i,dst,nw,nh,op,param,owner,load64,row,canvasTintPlanes,matteRow] if (!canvasMatteMap(matteAt(src,i),dst,nw,nh,op,param,owner!= -1000000) ||
                (load64(row+128)==3 && !canvasTintPlanes(matteRow(src,i),row,nw,nh,op,param))) {
                [matteDiscard,list] matteDiscard(list);
                [] return 0;
            }
        }
        [i] i = i+1;
    }
    [list] return list;
}
unverified proc canvasMatteFinish(stage,commit) uses [load64,matteInstall,matteDiscard,memFree] {
    [stage] if (!stage) { [] return 0; }
    [load64,stage] var count = load64(stage);
    [count] while (count) {
        [load64,stage,count] var list = load64(stage+count*16);
        [commit] if (commit) { [matteInstall,load64,stage,count,list] matteInstall(load64(stage+count*16-8),list); }
        else { [matteDiscard,list] matteDiscard(list); }
        [count] count = count-1;
    }
    [memFree,stage] memFree(stage);
    [] return 1;
}
unverified proc canvasMatteStage(nw,nh,op,param) uses [layerCapacity,memAlloc,matteList,matteValid,canvasMatteList,canvasMatteFinish,store64] {
    [layerCapacity] var limit = layerCapacity();
    [memAlloc,limit] var stage = memAlloc(24+32*limit);
    [stage] if (!stage) { [] return 0; }
    [limit] var k = -limit;
    [] var n = 0;
    [k,limit] while (k<=limit) {
        [k,limit] var owner = k==limit ? -1000000 : k;
        [matteList,owner,matteValid] if (matteList(owner) && matteValid(owner)) {
            [canvasMatteList,owner,nw,nh,op,param] var list = canvasMatteList(owner,nw,nh,op,param);
            [list] if (!list) {
                [canvasMatteFinish,stage] canvasMatteFinish(stage,0);
                [] return 0;
            }
            [n] n = n+1;
            [store64,stage,n] store64(stage,n);
            [store64,stage,n,owner] store64(stage+n*16-8,owner);
            [store64,stage,n,list] store64(stage+n*16,list);
        }
        [k] k = k+1;
    }
    [stage] return stage;
}

// A label must stay a label. Interpolation can turn the transparent hint
// (word 1) into a different, invalid color, so use nearest for both maps.
unverified proc canvasTintPlanes(source,row,nw,nh,op,param) uses [memAlloc,matteTintAdopt,memFree,canvasPlane,matteTintHints,docWidth,docHeight,matteTintBase] {
    [memAlloc,nw,nh] var hints = memAlloc(nw*nh*4);
    [memAlloc,nw,nh] var base = memAlloc(nw*nh*4);
    [matteTintAdopt,row,hints,base] if (!matteTintAdopt(row,hints,base)) {
        [hints] if (hints) { [memFree,hints] memFree(hints); }
        [base] if (base) { [memFree,base] memFree(base); }
        [] return 0;
    }
    [op] var method = op==2 ? 1 : op;
    [canvasPlane,matteTintHints,source,hints,docWidth,docHeight,nw,nh,method,param,matteTintBase,base] return canvasPlane(matteTintHints(source),hints,docWidth(),docHeight(),nw,nh,method,param) &&
        canvasPlane(matteTintBase(source),base,docWidth(),docHeight(),nw,nh,method,param);
}
