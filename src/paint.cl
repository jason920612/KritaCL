// A stable 1200 x 800 BGRA8 composite over white, twelve transparent paint
// planes, twelve history slots, a working snapshot and two blank templates.
// Plane allocations are contiguous for direct use by macOS. Repainting is
// tracked independently in 64 x 64 tiles.
buffer paper[1];
buffer original[1];
buffer snapshots[12];
buffer historyCursor[3]; // insertion point, undo count, redo count
buffer revision[3];      // current, saved, last assigned ID
buffer snapshotVersion[12];

// Every transaction modifies at most one physical plane. Capture all stack
// metadata, the affected plane (-1 for metadata only) and its dirty tiles.
buffer editPlane[1];
buffer editStack[3050];
buffer editTiles[247];
buffer historyPlane[12];
buffer historyStack[36600];
buffer historyTiles[2964];

// Pen state = down, changed, last X/Y, radius, premultiplied ink, opacity,
// epoch, effective radius, last unfiltered X/Y, nib style, symmetry,
// pressure curve, dab step, distance since last dab, smoothing level.
// All mirrored paths share the strongest coverage in a single stroke.
buffer pen[17];
buffer coverageStamp[960000];
// Store inverse pressure so the zero-initialized default is a full mouse
// stroke. Smoothing is opt-in and is applied before rasterization.
buffer penSettings[2];
// Optional inclusive selection rectangle [active, left, top, right, bottom].
buffer selection[5];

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

unverified proc paintInit() uses [memAlloc,paper,original,snapshots,store32,copyMem,planes,blankPlanes,stackInfo] {
    [paper] if (paper[0]) { [paper] return paper[0]; }
    [memAlloc] var start = memAlloc(107520000);
    [start] if (!start) { [] return 0; }
    [paper,start] paper[0] = start;
    [original,start] original[0] = start+3840000;
    [] var i = 0;
    [i] while (i<12) {
        [snapshots,i,start] snapshots[i] = start+(i+2)*3840000;
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<12) {
        [planes,i,start] planes[i] = start+(i+14)*3840000;
        [stackInfo,i] stackInfo[2+i] = i;
        [i] i = i+1;
    }
    [stackInfo] stackInfo[0] = 1;
    [stackInfo] stackInfo[14] = 1;
    [stackInfo] stackInfo[26] = 100;
    [blankPlanes,start] blankPlanes[0] = start+99840000;
    [blankPlanes,start] blankPlanes[1] = start+103680000;
    [store32,start] store32(start,0,4294967295);
    [] var filled = 4;
    [filled] while (filled<3840000) {
        [filled] var length = filled>3840000-filled ? 3840000-filled : filled;
        [copyMem,start,filled,length] copyMem(start+filled,start,length);
        [filled,length] filled = filled+length;
    }
    [copyMem,blankPlanes,start] copyMem(blankPlanes[1],start,3840000);
    [start] return start;
}

unverified proc editBegin(p) uses [editPlane,stackInfo,editStack,editTiles,copyMem,original,planes] {
    [editPlane,p] editPlane[0] = p;
    [p] if (p>=0) { [copyMem,original,planes,p] copyMem(original[0],planes[p],3840000); }
    [] var i = 0;
    [i] while (i<3050) {
        [editStack,i,stackInfo] editStack[i] = stackInfo[i];
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<247) {
        [editTiles,i] editTiles[i] = 0;
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc editCommit(redraw) uses [historyCursor,historyPlane,editPlane,historyStack,editStack,historyTiles,editTiles,layerTile,snapshots,original,revision,snapshotVersion] {
    [historyCursor] var next = historyCursor[0];
    [snapshotVersion,next,revision] snapshotVersion[next] = revision[0];
    [revision] revision[2] = revision[2]+1;
    [revision] revision[0] = revision[2];
    [historyPlane,next,editPlane] historyPlane[next] = editPlane[0];
    [editPlane] if (editPlane[0]>=0) {
        [snapshots,next] var spare = snapshots[next];
        [snapshots,next,original] snapshots[next] = original[0];
        [original,spare] original[0] = spare;
    }
    [] var i = 0;
    [i] while (i<3050) {
        [historyStack,next,i,editStack] historyStack[next*3050+i] = editStack[i];
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<247) {
        [historyTiles,next,i,editTiles] historyTiles[next*247+i] = editTiles[i];
        [redraw,editTiles,i] if (redraw && editTiles[i]) { [layerTile,i] layerTile(i); }
        [i] i = i+1;
    }
    [historyCursor,next] historyCursor[0] = (next+1)%12;
    [historyCursor] if (historyCursor[1]<12) { [historyCursor] historyCursor[1] = historyCursor[1]+1; }
    [historyCursor] historyCursor[2] = 0;
    [] return 1;
}

unverified proc paintUp() uses [pen,editCommit,paintSegment] {
    [pen] if (!pen[0]) { [] return 0; }
    // The filtered stroke may trail the last pointer sample. Flush that
    // short tail before committing, including on an interrupted drag.
    [pen] if (pen[2]!=pen[9] || pen[3]!=pen[10]) {
        [pen,paintSegment] paintSegment(pen[2],pen[3],pen[9],pen[10],pen[8],pen[8]);
    }
    [pen] pen[0] = 0;
    [pen,editCommit] return pen[1] ? editCommit(0) : 0;
}

unverified proc paintDirty() uses [pen,revision] {
    [pen,revision] return (pen[0] && pen[1]) || revision[0]!=revision[1];
}

unverified proc paintSaved() uses [paintUp,revision] {
    [paintUp] paintUp();
    [revision] revision[1] = revision[0];
    [] return 1;
}

unverified proc paintHistory(direction) uses [paintUp,historyCursor,snapshots,copyMem,planes,original,revision,snapshotVersion,historyPlane,historyStack,stackInfo,historyTiles,layerTile] {
    [paintUp] paintUp();
    [historyCursor,direction] if (!historyCursor[direction]) { [] return 0; }
    [historyCursor,direction] var chosen = (historyCursor[0]+(direction==1 ? 11 : 0))%12;
    [revision] var current = revision[0];
    [revision,snapshotVersion,chosen] revision[0] = snapshotVersion[chosen];
    [snapshotVersion,chosen,current] snapshotVersion[chosen] = current;
    [historyPlane,chosen] var p = historyPlane[chosen];
    [p] if (p>=0) {
        [snapshots,chosen] var destination = snapshots[chosen];
        [copyMem,original,planes,p] copyMem(original[0],planes[p],3840000);
        [copyMem,planes,p,destination] copyMem(planes[p],destination,3840000);
        [snapshots,chosen,original] snapshots[chosen] = original[0];
        [original,destination] original[0] = destination;
    }
    [] var i = 0;
    [i] while (i<3050) {
        [stackInfo,i] var tmp = stackInfo[i];
        [historyStack,chosen,i,stackInfo] stackInfo[i] = historyStack[chosen*3050+i];
        [historyStack,chosen,i,tmp] historyStack[chosen*3050+i] = tmp;
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<247) {
        [historyTiles,chosen,i] if (historyTiles[chosen*247+i]) { [layerTile,i] layerTile(i); }
        [i] i = i+1;
    }
    [historyCursor,direction,chosen] historyCursor[0] = direction==1 ? chosen : (chosen+1)%12;
    [historyCursor,direction] historyCursor[direction] = historyCursor[direction]-1;
    [historyCursor,direction] historyCursor[3-direction] = historyCursor[3-direction]+1;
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
unverified proc paintPixel(p,dst,ink,locked,epoch,alpha,x,y) uses [selection,coverageStamp,rasterOffset,load32,original,brushMix,store32,brushTile,editTiles,stackInfo,layerPixel] {
    [selection,x,y] if (selection[0] && (x<selection[1] || y<selection[2] ||
        x>selection[3] || y>selection[4])) { [] return 0; }
    [x,y] var index = 1200*y+x;
    [coverageStamp,index,epoch,alpha] if (coverageStamp[index]>=epoch+alpha) { [] return 0; }
    [coverageStamp,index,epoch,alpha] coverageStamp[index] = epoch+alpha;
    [rasterOffset,x,y] var pos = rasterOffset(x,y);
    [load32,original,pos] var before = load32(original[0],pos);
    // Alpha lock paints toward ink premultiplied by the old pixel alpha.
    [locked,brushMix,ink,before] var target = locked ? brushMix(0,ink,before/16777216) : ink;
    [brushMix,before,target,alpha] var color = brushMix(before,target,alpha);
    [load32,dst,pos,color] if (load32(dst,pos)==color) { [] return 0; }
    [store32,dst,pos,color] store32(dst,pos,color);
    [brushTile,x,y] var tile = brushTile(x,y);
    [editTiles,tile] editTiles[tile] = 1;
    [stackInfo,p,tile] stackInfo[38+p*247+tile] = 1;
    [layerPixel,pos,tile] layerPixel(pos,tile);
    [] return 1;
}

// Rasterize the exact swept circle (capsule) between successive samples.
// Its continuous footprint cannot leave gaps even on sparse input. Compute
// squared distance to the segment in quarter-pixel-squared units.
unverified proc paintFootprint(x0,y0,x1,y1,r0,r1) uses [pen,brushCoverage,planes,editPlane,stackInfo,selection,inkDistance,brushFalloff,paintPixel] {
    [editPlane] var p = editPlane[0];
    [planes,p] var dst = planes[p];
    [stackInfo,p] var locked = stackInfo[3014+p];
    [r0,r1] var r = r0>r1 ? r0 : r1;
    [pen] var ink = pen[5];
    [pen] var opacity = pen[6];
    [pen] var epoch = pen[7];
    [pen] var style = pen[11];
    [pen] var mirror = pen[12];
    [x1,x0] var dx = x1-x0;
    [y1,y0] var dy = y1-y0;
    [dx,dy] var norm = dx*dx+dy*dy;
    [style] if (style==1) { [norm,dx,dy] norm = norm+2*(dx+dy)*(dx+dy); }
    [x0,x1,r] var left = (x0<x1 ? x0 : x1)-r;
    [x0,x1,r] var right = (x0>x1 ? x0 : x1)+r;
    [y0,y1,r] var top = (y0<y1 ? y0 : y1)-r;
    [y0,y1,r] var bottom = (y0>y1 ? y0 : y1)+r;
    [left] if (left<0) { [] left = 0; }
    [right] if (right>1199) { [] right = 1199; }
    [top] if (top<0) { [] top = 0; }
    [bottom] if (bottom>799) { [] bottom = 799; }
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
            [tail] if (tail>0) {
                [tail,size,solid,brushCoverage,opacity] var alpha = tail>=8*size ? solid : brushCoverage(size,tail,opacity);
                [style] if (style>=2) {
                    [brushFalloff,style,size,dist,x,y,epoch,alpha] alpha = brushFalloff(style,size,dist,x,y,epoch/256,alpha);
                }
                [alpha] if (alpha) {
                    [paintPixel,p,dst,ink,locked,epoch,alpha,x,y] if (paintPixel(p,dst,ink,locked,epoch,alpha,x,y)) { [] changed = 1; }
                    [mirror,paintPixel,p,dst,ink,locked,epoch,alpha,x,y] if (mirror%2 &&
                        paintPixel(p,dst,ink,locked,epoch,alpha,1199-x,y)) { [] changed = 1; }
                    [mirror,paintPixel,p,dst,ink,locked,epoch,alpha,x,y] if (mirror>=2 &&
                        paintPixel(p,dst,ink,locked,epoch,alpha,x,799-y)) { [] changed = 1; }
                    [mirror,paintPixel,p,dst,ink,locked,epoch,alpha,x,y] if (mirror==3 &&
                        paintPixel(p,dst,ink,locked,epoch,alpha,1199-x,799-y)) { [] changed = 1; }
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] if (changed) { [pen] pen[1] = 1; }
    [changed] return changed;
}

// Spacing zero preserves the continuous swept footprint. For separated
// dabs carry fractional arc length through corners and pointer events.
// Base diameter fixes the step while tablet pressure changes each radius.
unverified proc paintSegment(x0,y0,x1,y1,r0,r1) uses [pen,paintFootprint,brushLength,brushSample] {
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
        [paintFootprint,x,y,r] if (paintFootprint(x,y,x,y,r,r)) { [] changed = 1; }
        [at,step] at = at+step;
    }
    [pen,length,step] pen[15] = (pen[15]+length)%step;
    [changed] return changed;
}

unverified proc paintStart(x,y,radius,rgb,opacity,erase,freehand) uses [paintUp,paper,pen,brushCoord,paintFootprint,layerSlot,layerActive,stackInfo,editBegin,tabletRadius,penSettings,brushStyle,brushSymmetry,pressureCurve,brushResponse,brushSpacing] {
    [paintUp] paintUp();
    [paper,radius,opacity,rgb] if (!paper[0] || radius<1 || radius>100 || opacity<1 || opacity>100 || rgb<0) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [stackInfo,p,erase] if (!stackInfo[14+p] || !stackInfo[26+p] || (erase && stackInfo[3014+p])) { [] return 0; }
    [editBegin,p] editBegin(p);
    [pen] pen[0] = 1;
    [pen] pen[1] = 0;
    [pen,brushCoord,x] pen[2] = brushCoord(x);
    [pen,brushCoord,y] pen[3] = brushCoord(y);
    [pen,radius] pen[4] = radius;
    [pen,erase,rgb] pen[5] = erase ? 0 : 4278190080+rgb%16777216;
    [pen,opacity] pen[6] = opacity;
    [pen] pen[7] = pen[7]+256;
    [pen] pen[9] = pen[2];
    [pen] pen[10] = pen[3];
    [pen,brushStyle,erase,freehand] pen[11] = erase || !freehand ? 0 : brushStyle();
    [pen,freehand,brushSymmetry] pen[12] = freehand ? brushSymmetry() : 0;
    [pen,freehand,pressureCurve] pen[13] = freehand ? pressureCurve() : 0;
    [pen,freehand,radius,brushSpacing] pen[14] = freehand ? (radius*512*brushSpacing()+50)/100 : 0;
    [pen] if (pen[14] && pen[14]<256) { [pen] pen[14] = 256; }
    [pen] pen[15] = 0;
    [pen,freehand,penSettings] pen[16] = freehand ? penSettings[1] : 0;
    [pen,freehand,tabletRadius,radius,penSettings,brushResponse] pen[8] = freehand ?
        tabletRadius(radius,brushResponse(256-penSettings[0],pen[13])) : radius;
    [paintFootprint,pen] return paintFootprint(pen[2],pen[3],pen[2],pen[3],pen[8],pen[8]);
}

unverified proc paintDown(x,y,radius,rgb,opacity,erase) uses [paintStart] {
    [paintStart,x,y,radius,rgb,opacity,erase] return paintStart(x,y,radius,rgb,opacity,erase,1);
}
unverified proc paintLineDown(x,y,radius,rgb,opacity) uses [paintStart] {
    [paintStart,x,y,radius,rgb,opacity] return paintStart(x,y,radius,rgb,opacity,0,0);
}

unverified proc paintMove(x,y) uses [pen,brushCoord,paintSegment,brushSmooth,tabletRadius,penSettings,brushResponse] {
    [pen] if (!pen[0]) { [] return 0; }
    [pen,brushCoord,x] pen[9] = brushCoord(x);
    [pen,brushCoord,y] pen[10] = brushCoord(y);
    [pen,brushSmooth] var xx = pen[16] ? brushSmooth(pen[2],pen[9]) : pen[9];
    [pen,brushSmooth] var yy = pen[16] ? brushSmooth(pen[3],pen[10]) : pen[10];
    [pen] if (pen[16]==2) {
        [pen,brushSmooth,xx] xx = brushSmooth(pen[2],xx);
        [pen,brushSmooth,yy] yy = brushSmooth(pen[3],yy);
    }
    [tabletRadius,pen,penSettings,brushResponse] var radius = tabletRadius(pen[4],brushResponse(256-penSettings[0],pen[13]));
    [pen,xx,yy,radius] if (pen[2]==xx && pen[3]==yy && pen[8]==radius) { [] return 0; }
    [paintSegment,pen,xx,yy,radius] var changed = paintSegment(pen[2],pen[3],xx,yy,pen[8],radius);
    [pen,xx] pen[2] = xx;
    [pen,yy] pen[3] = yy;
    [pen,radius] pen[8] = radius;
    [changed] return changed;
}
