// A stable BGRA8 composite over white or transparency, dynamic paint
// views over sparse tile directories, a temporary copy-on-write snapshot
// and two blank templates. Track repainting separately in 64 x 64 tiles.
buffer paper[1];
buffer original[1];
buffer historyCursor[3]; // insertion point, undo count, redo count
buffer revision[3];      // current, saved, last assigned ID
buffer snapshotVersion[100];

// Optional alternate view of one dense layer before its visibility change.
// [memory, current revision, opposite revision, physical slot + 1,
//  width, height, background]. Not used as document or undo storage.
buffer alternate[7];

// Ordinary transactions modify at most one physical plane. Whole-canvas
// transactions supply their own plane snapshots in canvas_history.cl.
buffer editPlane[1];
buffer editTiles[8448];
buffer historyPlane[100];

// Pen state = down, changed, last X/Y, radius, premultiplied ink, opacity,
// epoch, effective radius, last unfiltered X/Y, nib style, symmetry,
// pressure curve, dab step, distance since last dab, smoothing level.
// [17,18] pressure endpoints, [19] paper grain, [20] implicit spacing,
// [21] current stamp pressure, [22,23] last stamped point. Brush
// parameters stay fixed until pen-up.
buffer pen[24];
// The high word is the stroke ID. The low word holds coverage, a spray
// accumulator, or the unmasked BGRA pixel for a smudge on a soft edge.
buffer coverageStamp[1];
// Store inverse pressure so the zero-initialized default is a full mouse
// stroke. Smoothing is opt-in and is applied before rasterization.
buffer penSettings[2];
// Optional selection [active, left, top, right, bottom, kind].
// Bounds are inclusive. 0 rectangle, 1 ellipse, 2 byte coverage mask.
buffer selection[6];

unverified proc setPenPressure(value) uses [penSettings] {
    [penSettings,value] penSettings[0] = value>=256 ? 0 : value<=0 ? 256 : 256-value;
    [] return 1;
}
unverified proc smoothLevel() uses [penSettings] { [penSettings] return penSettings[1]; }
unverified proc setSmoothLevel(level) uses [penSettings] {
    [level] if (level<0 || level>2) { [] return 0; }
    [penSettings,level] penSettings[1] = level;
    [] return 1;
}
unverified proc smoothing() uses [penSettings] { [penSettings] return penSettings[1]!=0; }
unverified proc toggleSmooth() uses [penSettings] {
    [penSettings] penSettings[1] = !penSettings[1];
    [penSettings] return penSettings[1];
}

unverified proc rasterOffset(x,y) uses [canvasOffset,docWidth] {
    [canvasOffset,x,y,docWidth] return canvasOffset(x,y,docWidth());
}
unverified proc brushTile(x,y) uses [canvasTile,docColumns] {
    [canvasTile,x,y,docColumns] return canvasTile(x,y,docColumns());
}

// Reusable native windows, composite, working image and templates.
// Both ordinary and whole-canvas history own sparse tile payloads.
unverified proc paintInit() uses [memAlloc,memFree,paper,original,coverageStamp,copyMem,blankPlanes,stackInfo,abiCall,symbol,docBytes,tileInit,putSlotVisible,putSlotOpacity,maxPlaneBytes,tileState] {
    [paper] if (paper[0]) { [paper] return paper[0]; }
    [memAlloc,maxPlaneBytes] var stamp = memAlloc(2*maxPlaneBytes());
    [stamp] if (!stamp) { [] return 0; }
    [tileInit] var start = tileInit();
    [start] if (!start) { [memFree,stamp] memFree(stamp); [] return 0; }
    [coverageStamp,stamp] coverageStamp[0] = stamp;
    [paper,start] paper[0] = start;
    [original,start,maxPlaneBytes] original[0] = start+maxPlaneBytes();
    [stackInfo] stackInfo[0] = 1;
    [putSlotVisible] putSlotVisible(0,1);
    [putSlotOpacity] putSlotOpacity(0,100);
    [blankPlanes,start,maxPlaneBytes] blankPlanes[0] = start+2*maxPlaneBytes();
    [blankPlanes,start,maxPlaneBytes] blankPlanes[1] = start+3*maxPlaneBytes();
    // A single opaque page supplies the white background template.
    // Double its mapped extent by copy-on-write without filling 126 MiB.
    [blankPlanes] var white = blankPlanes[1];
    [] var filled = 16384;
    [abiCall,symbol,white,filled] abiCall(symbol("memset"),white,255,filled,0,0,0,0);
    [filled,maxPlaneBytes] while (filled<maxPlaneBytes()) {
        [filled,maxPlaneBytes] var span = filled<maxPlaneBytes()-filled ? filled : maxPlaneBytes()-filled;
        [abiCall,tileState,white,span,filled] if (abiCall(tileState[5],tileState[4],white,span,white+filled,0,0,0)) {
            [copyMem,white,filled,span] copyMem(white+filled,white,span);
        }
        [filled,span] filled = filled+span;
    }
    [copyMem,blankPlanes,start,docBytes] copyMem(start,blankPlanes[1],docBytes());
    [start] return start;
}

unverified proc editBegin(p) uses [editPlane,editTiles,tileBegin,historyStartSize,docBytes,historyMove,snapshotStack,tileCapacity,historyStartTiles,editSpan,matteInkReset,cloneLayerLive] {
    [historyStartTiles,editSpan,p] historyStartTiles[0] = editSpan(p);
    [historyStartSize,docBytes] historyStartSize[0] = docBytes()/4+4;
    [historyMove] historyMove[0] = 0;
    [matteInkReset] matteInkReset();
    [cloneLayerLive] cloneLayerLive[0] = 0;
    [editPlane,p] editPlane[0] = p;
    [tileBegin,p] tileBegin(p);
    [] var i = 0;
    [snapshotStack] snapshotStack(0);
    [i,tileCapacity] while (i<tileCapacity()) {
        [editTiles,i] editTiles[i] = 0;
        [i] i = i+1;
    }
    [] return 0;
}

// Nonnegative slots store one plane. -1 stores metadata, -2 the whole canvas.
unverified proc editCommit(redraw) uses [tileReleaseViews,tileClone,original,blankPlanes,canvasCommitHook,historyCursor,historyPlane,editPlane,editTiles,layerTile,tilePrepare,tileRollback,tileCommit,revision,snapshotVersion,docTiles,historyMove,installMovedSelection,historyReserve,historyStore,historyTrim,historyWarning,historySpan,historyStartTiles,mattePivot,matteList,markStack,matteRepaint,cloneLayerRedraw,cloneLayerLive,matteSpatial] {
    [historyCursor] var next = historyCursor[0];
    [editPlane] var slot = editPlane[0];
    [slot,tilePrepare] if (slot>=0 && !tilePrepare(slot)) {
        [historyMove] historyMove[0] = 0;
        [tileRollback,slot] return tileRollback(slot);
    }
    [slot,mattePivot,matteList] if (slot>=0 && mattePivot(matteList(slot))) {
        [matteRepaint] if (!matteRepaint(1)) { [markStack] markStack(); }
        [] redraw = 1;
    }
    [cloneLayerRedraw,slot,cloneLayerLive,matteSpatial] if (cloneLayerRedraw(slot) && (slot<0 || !cloneLayerLive[0] || matteSpatial())) { [] redraw = 1; }
    [historyReserve] historyReserve();
    [historySpan,next,historyStartTiles,docTiles] historySpan[next] = historyStartTiles[0]>docTiles() ? historyStartTiles[0] : docTiles();
    [canvasCommitHook,next] canvasCommitHook(next);
    [snapshotVersion,next,revision] snapshotVersion[next] = revision[0];
    [revision] revision[2] = revision[2]+1;
    [revision] revision[0] = revision[2];
    [historyPlane,next,slot] historyPlane[next] = slot;
    [slot] if (slot>=0) { [tileCommit,slot,next] tileCommit(slot,next); }
    [historyStore,next] historyStore(next);
    [historyMove] if (historyMove[0]) {
        [installMovedSelection,next,historyMove] installMovedSelection(next,historyMove[0]);
        [historyMove] historyMove[0] = 0;
    }
    [] var i = 0;
    [docTiles] var count = docTiles();
    [redraw,i,count] while (redraw && i<count) {
        [editTiles,i] if (editTiles[i]) { [layerTile,i] layerTile(i); }
        [i] i = i+1;
    }
    [historyCursor,next] historyCursor[0] = (next+1)%100;
    [historyCursor] historyCursor[1] = historyCursor[1]+1;
    [historyTrim] historyTrim();
    [historyCursor] if (!historyCursor[1]) { [historyWarning] historyWarning[0] = 1; }
    [tileReleaseViews,slot,redraw] tileReleaseViews(redraw ? -1 : slot);
    [tileClone,original,blankPlanes] tileClone(original[0],blankPlanes[0]);
    [] return 1;
}

unverified proc paintUp() uses [opacityUp,opacityState,pen,editCommit,paintSegment,engineDab,dynStroke,dynEnd,myb,mybFinish] {
    [pen] if (!pen[0]) { [] return 0; }
    [dynStroke,myb] if (myb[1] || dynStroke[0]) {
        [myb] if (myb[1]) { [mybFinish] mybFinish(); } else { [dynEnd] dynEnd(); }
        [pen] pen[0] = 0;
        [opacityState] if (opacityState[1]) { [opacityUp,pen] return opacityUp(pen[1]); }
        [pen,editCommit] return pen[1] ? editCommit(0) : 0;
    }
    // The filtered stroke may trail the last pointer sample. Flush that
    // short tail before committing, including on an interrupted drag.
    [pen] if (pen[2]!=pen[9] || pen[3]!=pen[10]) {
        [pen,paintSegment] paintSegment(pen[2],pen[3],pen[9],pen[10],pen[8],pen[8]);
    }
    // With automatic spacing, even a short pull reaches the pointer.
    [pen] if (pen[20] && pen[15] && (pen[22]!=pen[9] || pen[23]!=pen[10])) {
        [engineDab,pen] engineDab(pen[9],pen[10],pen[8],pen[18]);
    }
    [pen] pen[0] = 0;
    [opacityState] if (opacityState[1]) { [opacityUp,pen] return opacityUp(pen[1]); }
    [pen,editCommit] return pen[1] ? editCommit(0) : 0;
}

// A missing mouse release must not let the next command silently run
// against the previous revision when the implicit commit fails.
unverified proc finishStroke() uses [pen,paintUp,tileState] {
    [pen] if (!pen[0]) { [] return 1; }
    [paintUp] paintUp();
    [tileState] return !tileState[9];
}

// A pending stroke and its rollback both use the old scanline stride.
unverified proc openExtent(w,h) uses [validExtent,finishStroke,setExtent] {
    [validExtent,w,h,finishStroke,setExtent] return validExtent(w,h) && finishStroke() ? setExtent(w,h) : 0;
}

unverified proc paintDirty() uses [pen,revision] {
    [pen,revision] return (pen[0] && pen[1]) || revision[0]!=revision[1];
}

unverified proc paintSaved() uses [finishStroke,revision] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [revision] revision[1] = revision[0];
    [] return 1;
}

// The source revision determines all pixels, ordering, masks and modes.
// The physical slot identifies the only visibility bit that may differ.
unverified proc alternateMatches(current) uses [alternate,docWidth,docHeight,stackInfo] {
    [alternate,current,docWidth,docHeight,stackInfo] return alternate[3] && alternate[1]==current &&
        alternate[4]==docWidth() && alternate[5]==docHeight() && alternate[6]==stackInfo[6];
}

// Only called for a metadata edit. The working plane is spare and never
// aliases a live plane, a history snapshot or the stable viewport pointer.
unverified proc swapAlternate() uses [alternate,paper,original,copyMem,docBytes] {
    [docBytes] var bytes = docBytes();
    [copyMem,original,paper,bytes] copyMem(original[0],paper[0],bytes);
    [copyMem,paper,alternate,bytes] copyMem(paper[0],alternate[0],bytes);
    [copyMem,alternate,original,bytes] copyMem(alternate[0],original[0],bytes);
    [alternate] var other = alternate[1];
    [alternate] alternate[1] = alternate[2];
    [alternate,other] alternate[2] = other;
    [] return 1;
}

unverified proc commitVisibility(p) uses [revision,alternateMatches,alternate,swapAlternate,editCommit,editTiles,docTiles,memAlloc,paper,copyMem,docBytes,docWidth,docHeight,stackInfo,maxPlaneBytes] {
    [revision] var before = revision[0];
    [alternateMatches,before,alternate,p] var hit = alternateMatches(before) && alternate[3]==p+1;
    [hit] if (hit) { [swapAlternate] swapAlternate(); }
    else {
        [docTiles] var total = docTiles();
        [] var changed = 0;
        [] var i = 0;
        [i,total] while (i<total) {
            [editTiles,i] if (editTiles[i]) { [changed] changed = changed+1; }
            [i] i = i+1;
        }
        // Small or sparse layers redraw only their dirty tiles. Cache
        // allocation is optional, failing it cannot reject the edit.
        [total,changed] if (total<8 || changed*4<total) { [editCommit] return editCommit(1); }
        [alternate] if (!alternate[0]) { [alternate,memAlloc,maxPlaneBytes] alternate[0] = memAlloc(maxPlaneBytes()); }
        [alternate] if (!alternate[0]) { [editCommit] return editCommit(1); }
        [copyMem,alternate,paper,docBytes] copyMem(alternate[0],paper[0],docBytes());
    }
    // Even on a hit record the same changed tile set. Older undo steps
    // must still work if a later edit has evicted this cached bitmap.
    [editCommit,hit] var result = editCommit(!hit);
    [alternate,revision] alternate[1] = revision[0];
    [alternate,before] alternate[2] = before;
    [alternate,p] alternate[3] = p+1;
    [alternate,docWidth] alternate[4] = docWidth();
    [alternate,docHeight] alternate[5] = docHeight();
    [alternate,stackInfo] alternate[6] = stackInfo[6];
    [result] return result;
}

unverified proc paintHistory(direction) uses [swapFetchHistory,tileReleaseViews,swapMovedSelection,opacityEditing,opacityState,canvasHistorySwap,alternate,alternateMatches,swapAlternate,finishStroke,historyCursor,tileExchange,revision,snapshotVersion,historyPlane,historySwap,historyAfterSwap,docBytes,load32,layerTile,docTiles,undoTagOffset] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [historyCursor,direction] if (!historyCursor[direction]) { [] return 0; }
    [historyCursor,direction] var chosen = (historyCursor[0]+(direction==1 ? 99 : 0))%100;
    [swapFetchHistory,chosen] if (!swapFetchHistory(chosen)) { [] return 0; }
    [docBytes] var outgoing = docBytes()/4+4;
    [historyPlane,chosen,canvasHistorySwap,direction] if (historyPlane[chosen]== -2 && !canvasHistorySwap(chosen,direction)) { [] return 0; }
    [tileReleaseViews] tileReleaseViews(-1);
    [swapMovedSelection,chosen] swapMovedSelection(chosen);
    [revision] var current = revision[0];
    [revision,snapshotVersion,chosen] revision[0] = snapshotVersion[chosen];
    [snapshotVersion,chosen,current] snapshotVersion[chosen] = current;
    [historyPlane,chosen] var p = historyPlane[chosen];
    [p] if (p>=0) { [tileExchange,p,chosen] tileExchange(p,chosen); }
    [historySwap,chosen,outgoing] var row = historySwap(chosen,outgoing);
    [opacityEditing] if (!opacityEditing()) { [opacityState] opacityState[0] = 0; [opacityState] opacityState[5] = 0; }
    [p,alternateMatches,current,alternate,revision] if (p== -1 && alternateMatches(current) && alternate[2]==revision[0]) {
        [swapAlternate] swapAlternate();
    } else {
        [] var i = 0;
        [docTiles] var count = docTiles();
        [i,count] while (i<count) {
            [load32,row,i,p,undoTagOffset,chosen] if (p== -2 || load32(row,undoTagOffset(chosen)+4*i)%2) { [layerTile,i] layerTile(i); }
            [i] i = i+1;
        }
    }
    [historyCursor,direction,chosen] historyCursor[0] = direction==1 ? chosen : (chosen+1)%100;
    [historyCursor,direction] historyCursor[direction] = historyCursor[direction]-1;
    [historyCursor,direction] historyCursor[3-direction] = historyCursor[3-direction]+1;
    [historyAfterSwap,direction] historyAfterSwap(direction);
    [] return 1;
}

unverified proc paintUndo() uses [paintHistory] { [paintHistory] return paintHistory(1); }
unverified proc paintRedo() uses [paintHistory] { [paintHistory] return paintHistory(2); }

unverified proc brushMix(base,ink,alpha) uses [brushChannel] {
    [alpha] if (alpha==255) { [ink] return ink; }
    [base,ink,alpha,brushChannel] var a = brushChannel(base/16777216,ink/16777216,alpha);
    [base,ink,alpha,brushChannel] var red = brushChannel(base/65536%256,ink/65536%256,alpha);
    [base,ink,alpha,brushChannel] var green = brushChannel(base/256%256,ink/256%256,alpha);
    [base,ink,alpha,brushChannel] var blue = brushChannel(base%256,ink%256,alpha);
    [a,red,green,blue] return 16777216*a+65536*red+256*green+blue;
}

// Reflect the coverage itself. This mirrors the tilted nib and even the
// individual chalk grains. Check the selection after reflection so a
// gesture outside it can still paint a reflected copy inside it.
unverified proc paintPixel(p,dst,ink,locked,epoch,alpha,x,y) uses [selection,selectionContains,coverageStamp,rasterOffset,load64,store64,load32,original,brushMix,wetWrite] {
    [selection,selectionContains,x,y] if (selection[0] && !selectionContains(x,y)) { [] return 0; }
    [rasterOffset,x,y] var pos = rasterOffset(x,y);
    [coverageStamp,pos] var stamp = coverageStamp[0]+2*pos;
    [epoch,alpha] var score = epoch*16777216+alpha;
    [load64,stamp,score] if (load64(stamp)>=score) { [] return 0; }
    [store64,stamp,score] store64(stamp,score);
    [load32,original,pos] var before = load32(original[0],pos);
    // Alpha lock paints toward ink premultiplied by the old pixel alpha.
    [locked,brushMix,ink,before] var target = locked ? brushMix(0,ink,before/16777216) : ink;
    [brushMix,before,target,alpha] var color = brushMix(before,target,alpha);
    [wetWrite,p,dst,x,y,color] return wetWrite(p,dst,x,y,color);
}

// Mask a whole stroke once against its pre-stroke snapshot. Dabs can
// increase brush coverage without repeatedly painting over the feather.
// Smudge also needs the unmasked evolving pixel for the next contact.
unverified proc wetWrite(p,dst,x,y,color) uses [rasterOffset,selection,selectionWeight,pen,coverageStamp,store64,brushMix,original,load32,wetDeposit,myb] {
    [rasterOffset,x,y] var pos = rasterOffset(x,y);
    [pen,selection] if (pen[0] && selection[5]==2) {
        [selectionWeight,x,y] var weight = selectionWeight(x,y);
        [weight] if (!weight) { [] return 0; }
        [weight] if (weight<255) {
            [pen,myb] if (pen[11]==6 || myb[1]) {
                [store64,coverageStamp,pos,pen,color] store64(coverageStamp[0]+2*pos,pen[7]*16777216+color);
            }
            [brushMix,load32,original,pos,color,weight] color = brushMix(load32(original[0],pos),color,weight);
        }
    }
    [wetDeposit,p,dst,x,y,color] return wetDeposit(p,dst,x,y,color);
}

// Some brushes must combine selection weights before normalizing colors.
unverified proc wetDeposit(p,dst,x,y,color) uses [rasterOffset,opacityState,opacityGray,load32,store32,brushTile,editTiles,maskByte,putSlotTag,layerPixel] {
    [rasterOffset,x,y] var pos = rasterOffset(x,y);
    [opacityState] if (opacityState[1]) {
        [color,opacityGray] color = 4278190080+65793*opacityGray(color);
    }
    [load32,dst,pos,color] if (load32(dst,pos)==color) { [] return 0; }
    [store32,dst,pos,color] store32(dst,pos,color);
    [brushTile,x,y] var tile = brushTile(x,y);
    [editTiles,tile] editTiles[tile] = 1;
    [opacityState] if (opacityState[1]) {
        [maskByte,opacityState,pos,color] maskByte(opacityState[1],pos/4,color%256);
    } else { [p,tile,putSlotTag] putSlotTag(p,tile,1); }
    [layerPixel,pos,tile] layerPixel(pos,tile);
    [] return 1;
}

// Rasterize the exact swept circle (capsule) between successive samples.
// Its continuous footprint cannot leave gaps even on sparse input. Compute
// squared distance to the segment in quarter-pixel-squared units.
unverified proc paintFootprint(x0,y0,x1,y1,r0,r1) uses [pen,pencilAlpha,brushCoverage,brushSurface,editPlane,selection,inkDistance,brushFalloff,paintPixel,docWidth,docHeight,prepareTip,tipStamp,slotLock] {
    [editPlane] var p = editPlane[0];
    [brushSurface,p] var dst = brushSurface(p);
    [p,slotLock] var locked = slotLock(p);
    [r0,r1] var r = r0>r1 ? r0 : r1;
    [pen] var ink = pen[5];
    [pen] var opacity = pen[6];
    [pen] var epoch = pen[7];
    [pen] var style = pen[11];
    // Imported tips use discrete dabs. They can occupy the corners of
    // the square stamp, outside the bounds of a round brush.
    [style,x0,x1,y0,y1,prepareTip,r] if (style==4 && (x0!=x1 || y0!=y1 || !prepareTip(r))) { [] return 0; }
    [pen] var mirror = pen[12];
    [docWidth] var lastX = docWidth()-1;
    [docHeight] var lastY = docHeight()-1;
    [x1,x0] var dx = x1-x0;
    [y1,y0] var dy = y1-y0;
    [dx,dy] var norm = dx*dx+dy*dy;
    [style] if (style==1) { [norm,dx,dy] norm = norm+2*(dx+dy)*(dx+dy); }
    [x0,x1,r] var left = (x0<x1 ? x0 : x1)-r;
    [x0,x1,r] var right = (x0>x1 ? x0 : x1)+r;
    [y0,y1,r] var top = (y0<y1 ? y0 : y1)-r;
    [y0,y1,r] var bottom = (y0>y1 ? y0 : y1)+r;
    [left] if (left<0) { [] left = 0; }
    [right,lastX] if (right>lastX) { [lastX] right = lastX; }
    [top] if (top<0) { [] top = 0; }
    [bottom,lastY] if (bottom>lastY) { [lastY] bottom = lastY; }
    [selection,mirror] if (selection[0] && !mirror) {
        [left,selection] if (left<selection[1]) { [selection] left = selection[1]; }
        [top,selection] if (top<selection[2]) { [selection] top = selection[2]; }
        [right,selection] if (right>selection[3]) { [selection] right = selection[3]; }
        [bottom,selection] if (bottom>selection[4]) { [selection] bottom = selection[4]; }
    }
    [left,right,top,bottom,opacity] if (left>right || top>bottom || !opacity) { [] return 0; }
    [opacity] var solid = (255*opacity+50)/100;
    [] var changed = 0;
    [top] var y = top;
    [y,bottom] while (y<=bottom) {
        [y,y0] var py = y-y0;
        [left] var x = left;
        [right] var end = right;
        // On a diagonal only visit pixels near the path. One extra column
        // on each side accounts for signed integer division truncation.
        [dy] if (dy) {
            [x0,dx,py,r,dy] var a = x0+dx*(py-r-1)/dy;
            [x0,dx,py,r,dy] var b = x0+dx*(py+r+1)/dy;
            [a,b,r] var lo = (a<b ? a : b)-r-1;
            [a,b,r] var hi = (a>b ? a : b)+r+1;
            [lo,x] if (lo>x) { [lo] x = lo; }
            [hi,end] if (hi<end) { [hi] end = hi; }
        }
        [x,end] while (x<=end) {
            [x,x0] var px = x-x0;
            [px,py,dx,dy] var dot = px*dx+py*dy;
            [px,py,dx,dy] var cross = px*dy-py*dx;
            [style] if (style==1) { [dot,px,py,dx,dy] dot = dot+2*(px+py)*(dx+dy); }
            [style,inkDistance,dot,norm,px,py,dx,dy,cross] var dist = style==1 ?
                inkDistance(px,py,dx,dy,cross,dot,norm) : dot<=0 ? 4*(px*px+py*py) :
                dot>=norm ? 4*((px-dx)*(px-dx)+(py-dy)*(py-dy)) : (4*cross*cross+norm/2)/norm;
            // Interpolate the radius between successive pressure samples.
            [r0,r1,r,norm,dot] var size = !norm || r0==r1 ? r : dot<=0 ? r0 :
                dot>=norm ? r1 : (r0*(norm-dot)+r1*dot+norm/2)/norm;
            [size,dist] var tail = (2*size+1)*(2*size+1)-dist;
            [tail,style] if (tail>0 || style==4) {
                [style,tipStamp,px,py,r,opacity,tail,size,solid,brushCoverage] var alpha = style==4 ?
                    (tipStamp[(py+r)*(2*r+1)+px+r]*opacity+50)/100 :
                    tail>=8*size ? solid : brushCoverage(size,tail,opacity);
                [style] if (style==2 || style==3) {
                    [brushFalloff,style,size,dist,x,y,epoch,alpha] alpha = brushFalloff(style,size,dist,x,y,epoch/256,alpha);
                }
                [style] if (style==7) {
                    [pen,norm,dot] var pressure = pen[14] ? pen[21] : !norm || dot>=norm ? pen[18] :
                        dot<=0 ? pen[17] : (pen[17]*(norm-dot)+pen[18]*dot+norm/2)/norm;
                    [pencilAlpha,size,dist,x,y,epoch,alpha,pressure,pen] alpha = pencilAlpha(size,dist,x,y,epoch/256,alpha,pressure,pen[19]);
                }
                [alpha] if (alpha) {
                    [paintPixel,p,dst,ink,locked,epoch,alpha,x,y] if (paintPixel(p,dst,ink,locked,epoch,alpha,x,y)) { [] changed = 1; }
                    [mirror,paintPixel,p,dst,ink,locked,epoch,alpha,x,y,lastX] if (mirror%2 &&
                        paintPixel(p,dst,ink,locked,epoch,alpha,lastX-x,y)) { [] changed = 1; }
                    [mirror,paintPixel,p,dst,ink,locked,epoch,alpha,x,y,lastY] if (mirror>=2 &&
                        paintPixel(p,dst,ink,locked,epoch,alpha,x,lastY-y)) { [] changed = 1; }
                    [mirror,paintPixel,p,dst,ink,locked,epoch,alpha,x,y,lastX,lastY] if (mirror==3 &&
                        paintPixel(p,dst,ink,locked,epoch,alpha,lastX-x,lastY-y)) { [] changed = 1; }
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] if (changed) { [pen] pen[1] = 1; }
    [changed] return changed;
}

unverified proc engineDab(x,y,radius,pressure) uses [pen,sprayDab,smudgeDab,watercolorDab,particleDab,customDab,kpDab] {
    [pen,pressure] pen[21] = pressure;
    [pen,x] pen[22] = x;
    [pen,y] pen[23] = y;
    [pen,sprayDab,smudgeDab,watercolorDab,particleDab,customDab,x,y,radius,pressure,kpDab] var changed = pen[11]==11 ? kpDab(x,y,pressure) : pen[11]==5 ?
        sprayDab(x,y,radius,pressure) : pen[11]==6 ? smudgeDab(x,y,radius) :
        pen[11]==8 ? watercolorDab(x,y,radius,pressure) :
        pen[11]==9 ? particleDab(x,y,radius,pressure) : customDab(x,y,radius,pressure);
    [changed] if (changed) { [pen] pen[1] = 1; }
    [changed] return changed;
}

// Spacing zero preserves the continuous swept footprint. For separated
// dabs carry fractional arc length through corners and pointer events.
// Base diameter fixes the step while tablet pressure changes each radius.
unverified proc paintSegment(x0,y0,x1,y1,r0,r1) uses [pen,paintFootprint,engineDab,brushLength,brushSample,kpDistance,kpDiameter,brushSpacing] {
    [pen] var step = pen[14];
    [step] if (!step) { [paintFootprint,x0,y0,x1,y1,r0,r1] return paintFootprint(x0,y0,x1,y1,r0,r1); }
    [brushLength,x0,y0,x1,y1] var length = brushLength(x1-x0,y1-y0);
    [length] if (!length) { [] return 0; }
    [step,pen] var at = step-pen[15];
    [] var changed = 0;
    [at,length] while (at<=length) {
        [brushSample,x0,x1,at,length] var x = brushSample(x0,x1,at,length);
        [brushSample,y0,y1,at,length] var y = brushSample(y0,y1,at,length);
        [brushSample,r0,r1,at,length] var r = brushSample(r0,r1,at,length);
        [pen,brushSample,at,length] pen[21] = brushSample(pen[17],pen[18],at,length);
        [pen] if (pen[11]==5 || pen[11]==6 || pen[11]>=8) {
            [engineDab,x,y,r,pen] if (engineDab(x,y,r,pen[21])) { [] changed = 1; }
        } else {
            [paintFootprint,x,y,r] if (paintFootprint(x,y,x,y,r,r)) { [] changed = 1; }
        }
        // Narrow, low-pressure washes need closer deposits. Compute
        // the next step at a dab, independent of pointer event density.
        [pen] if (pen[11]==8 && pen[20]) {
            [r] step = r<5 ? 256 : (r*256+2)/5;
            [pen,step] pen[14] = step;
        }
        [pen] if (pen[11]==11) {
            [kpDistance,kpDiameter,pen,brushSpacing] step = kpDistance(kpDiameter(0,pen[4],pen[21]),brushSpacing());
            [pen,step] pen[14] = step;
        }
        [at,step] at = at+step;
    }
    [pen,length,step,at] pen[15] = length+step-at;
    [changed] return changed;
}

unverified proc paintStart(x,y,radius,rgb,opacity,erase,freehand) uses [swapCheckPlane,opacityEditing,opacityDown,opacityGray,abiCall,symbol,coverageStamp,finishStroke,paper,pen,brushCoord,paintFootprint,layerSlot,layerActive,stackInfo,editBegin,tabletRadius,penSettings,brushStyle,brushSymmetry,pressureCurve,brushResponse,brushSpacing,smudgeBegin,sprayBegin,engineDab,pencilGrain,watercolorBegin,customBegin,particleBegin,slotFilter,slotLock,planeState,maxPlaneBytes,kpDistance,kpDiameter,dynStart,specialBegin,artStart,mybActive,mybBegin,matteCanPaint,generatedKind] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [paper,radius,opacity,rgb] if (!paper[0] || radius<1 || radius>100 || opacity<1 || opacity>100 || rgb<0) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [opacityEditing] var masking = opacityEditing();
    [stackInfo,p,erase,masking,slotFilter,slotLock,matteCanPaint,generatedKind] if (p<0 || !matteCanPaint(p) || (!masking && (generatedKind(p) || slotFilter(p) || stackInfo[2]==p+1 || (erase && slotLock(p))))) { [] return 0; }
    [masking,p,swapCheckPlane,planeState] if (!masking && !planeState(p) && !swapCheckPlane(p,0)) { [] return 0; }
    [specialBegin,freehand,erase,x,y] if (!specialBegin(freehand,erase,x,y)) { [] return 0; }
    [freehand,erase,brushStyle] if (freehand && !erase && brushStyle()==10) { [customBegin] customBegin(); }
    [masking] if (masking) {
        [opacityDown,p] if (!opacityDown(p)) { [] return 0; }
    } else { [editBegin,p] editBegin(p); }
    [pen] pen[0] = 1;
    [pen] pen[1] = 0;
    [pen,brushCoord,x] pen[2] = brushCoord(x);
    [pen,brushCoord,y] pen[3] = brushCoord(y);
    [pen,radius] pen[4] = radius;
    [pen,erase,rgb,masking,opacityGray] pen[5] = masking ? 4278190080+(erase ? 0 : 65793*opacityGray(rgb)) :
        erase ? 0 : 4278190080+rgb%16777216;
    [pen,opacity] pen[6] = opacity;
    // The stamp must stay positive in the signed 64-bit arena. Reset
    // the complete cache on wrap, including pixels outside the document.
    [pen] if (pen[7]>=549755813632) {
        [abiCall,symbol,coverageStamp,maxPlaneBytes] abiCall(symbol("memset"),coverageStamp[0],0,2*maxPlaneBytes(),0,0,0,0);
        [pen] pen[7] = 0;
    }
    [pen] pen[7] = pen[7]+256;
    [pen] pen[9] = pen[2];
    [pen] pen[10] = pen[3];
    [pen,brushStyle,erase,freehand] pen[11] = !freehand || (erase && brushStyle()!=4 && brushStyle()!=11) ? 0 : brushStyle();
    [pen,freehand,brushSymmetry] pen[12] = freehand ? brushSymmetry() : 0;
    [pen,freehand,pressureCurve] pen[13] = freehand ? pressureCurve() : 0;
    [pen,freehand,radius,brushSpacing] pen[14] = freehand ? (radius*512*brushSpacing()+50)/100 : 0;
    // A continuous freehand setting stamps the imported image every
    // quarter diameter. Explicit spacing overrides this default.
    [pen] if (pen[11]==4 && !pen[14]) { [pen,radius] pen[14] = radius*128; }
    // A programmed tip is a stamp. Leave a narrow gap by default.
    [pen] if (pen[11]==10 && !pen[14]) { [pen,radius] pen[14] = (radius*2+1)*281; }
    [pen] pen[20] = (pen[11]==5 || pen[11]==6 || pen[11]==8 || pen[11]==9) && !pen[14];
    [pen] if (pen[20]) { [pen,radius] pen[14] = (radius*256+2)/5; }
    [pen] if (pen[14] && pen[14]<256) { [pen] pen[14] = 256; }
    [pen] pen[15] = 0;
    [pen,freehand,penSettings] pen[16] = freehand ? penSettings[1] : 0;
    [pen,freehand,penSettings,brushResponse] pen[17] = freehand ? brushResponse(256-penSettings[0],pen[13]) : 256;
    [pen] pen[18] = pen[17];
    [pen] pen[21] = pen[17];
    [pen] pen[22] = pen[2];
    [pen] pen[23] = pen[3];
    [pen,pencilGrain] pen[19] = pencilGrain();
    [pen,tabletRadius,radius] pen[8] = tabletRadius(radius,pen[17]);
    [artStart,freehand,erase] artStart(freehand,erase);
    [freehand,erase,mybActive] if (freehand && !erase && mybActive()) { [mybBegin] return mybBegin(); }
    [dynStart,pen,freehand] if (dynStart(pen[2],pen[3],freehand)) { [pen] return pen[1]; }
    [pen] if (pen[11]==11) { [pen,kpDistance,kpDiameter,radius,brushSpacing] pen[14] = kpDistance(kpDiameter(0,radius,pen[17]),brushSpacing()); }
    [pen] if (pen[11]==6) {
        [pen,smudgeBegin] pen[1] = smudgeBegin(pen[2],pen[3],pen[8]);
        [pen] return pen[1];
    }
    [pen] if (pen[11]==9) {
        [pen,particleBegin] pen[1] = particleBegin(pen[2],pen[3],pen[8],pen[17]);
        [pen] return pen[1];
    }
    [pen] if (pen[11]==8) {
        [pen] if (pen[20]) { [pen] pen[14] = pen[8]<5 ? 256 : (pen[8]*256+2)/5; }
        [pen,watercolorBegin] pen[1] = watercolorBegin(pen[2],pen[3],pen[8],pen[17]);
        [pen] return pen[1];
    }
    [pen] if (pen[11]==5 || pen[11]==10 || pen[11]==11) {
        [pen] if (pen[11]==5) { [sprayBegin] sprayBegin(); }
        [engineDab,pen] return engineDab(pen[2],pen[3],pen[8],pen[17]);
    }
    [paintFootprint,pen] return paintFootprint(pen[2],pen[3],pen[2],pen[3],pen[8],pen[8]);
}

unverified proc paintDown(x,y,radius,rgb,opacity,erase) uses [paintStart] {
    [paintStart,x,y,radius,rgb,opacity,erase] return paintStart(x,y,radius,rgb,opacity,erase,1);
}
unverified proc paintLineDown(x,y,radius,rgb,opacity) uses [paintStart] {
    [paintStart,x,y,radius,rgb,opacity] return paintStart(x,y,radius,rgb,opacity,0,0);
}

unverified proc paintMove(x,y) uses [pen,brushCoord,paintSegment,brushSmooth,tabletRadius,penSettings,brushResponse,dynStroke,dynLate,dynMove,myb,mybMove] {
    [pen] if (!pen[0]) { [] return 0; }
    [pen,brushCoord,x] pen[9] = brushCoord(x);
    [pen,brushCoord,y] pen[10] = brushCoord(y);
    [pen,brushSmooth] var xx = pen[16] ? brushSmooth(pen[2],pen[9]) : pen[9];
    [pen,brushSmooth] var yy = pen[16] ? brushSmooth(pen[3],pen[10]) : pen[10];
    [pen] if (pen[16]==2) {
        [pen,brushSmooth,xx] xx = brushSmooth(pen[2],xx);
        [pen,brushSmooth,yy] yy = brushSmooth(pen[3],yy);
    }
    [pen,penSettings,brushResponse] pen[18] = brushResponse(256-penSettings[0],pen[13]);
    [myb] if (myb[1]) { [mybMove,xx,yy] return mybMove(xx,yy); }
    [dynStroke,dynLate] if (dynStroke[0] || dynLate()) { [dynMove,xx,yy] return dynMove(xx,yy); }
    [tabletRadius,pen] var radius = tabletRadius(pen[4],pen[18]);
    [pen,xx,yy,radius] if (pen[2]==xx && pen[3]==yy && pen[8]==radius && pen[17]==pen[18]) { [] return 0; }
    [paintSegment,pen,xx,yy,radius] var changed = paintSegment(pen[2],pen[3],xx,yy,pen[8],radius);
    [pen,xx] pen[2] = xx;
    [pen,yy] pen[3] = yy;
    [pen,radius] pen[8] = radius;
    [pen] pen[17] = pen[18];
    [changed] return changed;
}
