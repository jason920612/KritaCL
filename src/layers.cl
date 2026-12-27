buffer blankPlanes[2]; // immutable transparent and opaque white templates

unverified proc transparentPaper() uses [stackInfo] { [stackInfo] return stackInfo[6]; }

// Document installation has its own clean history baseline. Refresh even
// if the flag is unchanged because the caller may have replaced the planes.
unverified proc setPaperTransparent(flag) uses [stackInfo,paper,pen,docTiles,layerTile,alternate] {
    [flag,paper,pen] if (flag<0 || flag>1 || !paper[0] || pen[0]) { [] return 0; }
    [alternate] alternate[3] = 0;
    [stackInfo,flag] stackInfo[6] = flag;
    [docTiles] var count = docTiles();
    [] var tile = 0;
    [tile,count] while (tile<count) {
        [layerTile,tile] layerTile(tile);
        [tile] tile = tile+1;
    }
    [] return 1;
}

unverified proc togglePaper() uses [paper,finishStroke,editBegin,markStack,stackInfo,editCommit] {
    [paper] if (!paper[0]) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [editBegin] editBegin(-1);
    [stackInfo] stackInfo[6] = !stackInfo[6];
    [markStack] markStack();
    [editCommit] return editCommit(1);
}

unverified proc layerCount() uses [stackInfo] { [stackInfo] return stackInfo[0]; }
unverified proc layerActive() uses [stackInfo] { [stackInfo] return stackInfo[1]; }
unverified proc layerSlot(i) uses [stackInfo,orderSlot] {
    [stackInfo,i,orderSlot] return i>=0 && i<stackInfo[0] ? orderSlot(i) : -1;
}
unverified proc layerId(i) uses [layerSlot] { [i,layerSlot] return layerSlot(i)+1; }

// Every physical slot owns a length and 96 inline UTF-8 bytes. This keeps
// history independent of the lifetime of NSStrings, files and UI objects.
// Zero length means the slot's generated name, including after slot reuse.
unverified proc layerNameLength(slot) uses [layerCapacity,recordWord] {
    [slot,layerCapacity,recordWord] return slot<0 || slot>=layerCapacity() ? 0 : recordWord(224*slot+16);
}
unverified proc layerNameClear(slot) uses [layerCapacity,putRecordWord] {
    [slot,layerCapacity] if (slot<0 || slot>=layerCapacity()) { [] return 0; }
    [slot] var base = slot*224+16;
    [] var i = 0;
    [i] while (i<97) {
        [base,i,putRecordWord] putRecordWord(base+i,0);
        [i] i = i+1;
    }
    [] return 1;
}

// Input and output use a zero-padded 100-byte staging buffer so even
// the last four-byte access remains in bounds. Imports bypass history.
unverified proc setLayerNameBytes(slot,raw,count,record) uses [load32,finishStroke,editBegin,editCommit,layerNameClear,layerCapacity,recordWord,putRecordWord] {
    [slot,raw,count,layerCapacity] if (slot<0 || slot>=layerCapacity() || count<0 || count>96 || (!raw && count)) { [] return 0; }
    [slot] var base = slot*224+16;
    [] var i = 0;
    [base,count,recordWord] if (recordWord(base)==count) {
        [i,count,base,load32,raw,recordWord] while (i<count && recordWord(base+1+i)==load32(raw,i)%256) { [i] i = i+1; }
        [i,count] if (i==count) { [record] return !record; }
    }
    [record] if (record) {
        [finishStroke] if (!finishStroke()) { [] return 0; }
        [editBegin] editBegin(-1);
    }
    [layerNameClear,slot] layerNameClear(slot);
    [base,count,putRecordWord] putRecordWord(base,count);
    [] i = 0;
    [i,count] while (i<count) {
        [base,i,load32,raw,putRecordWord] putRecordWord(base+1+i,load32(raw,i)%256);
        [i] i = i+1;
    }
    [record,editCommit] return record ? editCommit(0) : 1;
}
unverified proc readLayerNameBytes(slot,raw) uses [store32,layerNameLength,recordWord] {
    [layerNameLength,slot] var count = layerNameLength(slot);
    [count,raw] if (!raw || !count) { [] return 0; }
    [slot] var base = slot*224+17;
    [] var i = 0;
    [i,count] while (i<count) {
        [store32,raw,i,base,recordWord] store32(raw,i,recordWord(base+i)+256*recordWord(base+i+1)+
            65536*recordWord(base+i+2)+16777216*recordWord(base+i+3));
        [i] i = i+4;
    }
    [store32,raw,count] store32(raw,count,0);
    [count] return count;
}

// Preserve a custom source name. Append a localized copy suffix if the UTF-8
// suffix fits. An unnamed copy retains its own unique generated number.
unverified proc copyLayerName(src,dst) uses [layerNameLength,english,layerCapacity,putRecordWord,recordWord] {
    [src,dst,layerCapacity] if (src<0 || dst<0 || src>=layerCapacity() || dst>=layerCapacity() || src==dst) { [] return 0; }
    [layerNameLength,src] var count = layerNameLength(src);
    [count] if (!count) { [] return 0; }
    [src] var from = src*224+16;
    [dst] var to = dst*224+16;
    [] var i = 0;
    [i,count] while (i<=count) {
        [to,i,from,putRecordWord,recordWord] putRecordWord(to+i,recordWord(from+i));
        [i] i = i+1;
    }
    [english] if (english()) {
        [count] if (count>91) { [] return 1; }
        [to,count,putRecordWord] putRecordWord(to,count+5);
        [to,count,putRecordWord] putRecordWord(to+count+1,32);
        [to,count,putRecordWord] putRecordWord(to+count+2,67);
        [to,count,putRecordWord] putRecordWord(to+count+3,111);
        [to,count,putRecordWord] putRecordWord(to+count+4,112);
        [to,count,putRecordWord] putRecordWord(to+count+5,121);
        [] return 1;
    }
    [count] if (count<=89) {
        [to,count,putRecordWord] putRecordWord(to,count+7);
        [to,count] var end = to+count;
        [end,putRecordWord] putRecordWord(end+1,32);
        [end,putRecordWord] putRecordWord(end+2,229);
        [end,putRecordWord] putRecordWord(end+3,137);
        [end,putRecordWord] putRecordWord(end+4,175);
        [end,putRecordWord] putRecordWord(end+5,230);
        [end,putRecordWord] putRecordWord(end+6,156);
        [end,putRecordWord] putRecordWord(end+7,172);
    }
    [] return 1;
}
unverified proc layerVisible(i) uses [layerSlot,slotVisible] {
    [layerSlot,i] var p = layerSlot(i);
    [p,slotVisible] return p<0 ? 0 : slotVisible(p);
}
unverified proc layerOpacity(i) uses [layerSlot,slotOpacity] {
    [layerSlot,i] var p = layerSlot(i);
    [p,slotOpacity] return p<0 ? 0 : slotOpacity(p);
}
// Borrow a read-only plane until the next layer read or edit. Archive
// writers consume layers in sequence so a twelve-layer export needs only
// one temporary native view. A live stroke must keep its drawing surface.
unverified proc layerRead(i) uses [layerSlot,tileView,pen,tileReleaseViews,cloneLayerCount,cloneLayerKind,cloneLayerView] {
    [layerSlot,i] var p = layerSlot(i);
    [pen] if (!pen[0]) { [tileReleaseViews,p] tileReleaseViews(p); }
    [tileView,p,cloneLayerCount,cloneLayerKind,cloneLayerView] return cloneLayerCount() && cloneLayerKind(p) ? cloneLayerView(p) : tileView(p);
}
unverified proc layerPointer(i) uses [layerSlot,tilePin,generatedKind] {
    [layerSlot,i] var p = layerSlot(i);
    [p,tilePin,generatedKind] return p<0 || generatedKind(p) ? 0 : tilePin(p);
}
unverified proc layerMode(i) uses [layerSlot,slotMode] {
    [layerSlot,i] var p = layerSlot(i);
    [p,slotMode] return p<0 ? 0 : slotMode(p);
}
unverified proc layerLock(i) uses [layerSlot,slotLock] {
    [layerSlot,i] var p = layerSlot(i);
    [p,slotLock] return p<0 ? 0 : slotLock(p);
}
unverified proc layerSelect(i) uses [opacityExit,finishStroke,layerSlot,stackInfo,swapFetch,tileState,tileDirBytes,tileCapacity] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,i,stackInfo] if (layerSlot(i)<0 || stackInfo[1]==i) { [] return 0; }
    [swapFetch,tileState,layerSlot,i,tileDirBytes,tileCapacity] if (!swapFetch(tileState[0]+tileDirBytes()*layerSlot(i),tileCapacity())) { [] return 0; }
    [opacityExit] opacityExit();
    [stackInfo,i] stackInfo[1] = i;
    [] return 1;
}

unverified proc layerChannel(bg,fg,a,pct,mode) uses [compositeChannel,blendColor] {
    [mode] if (!mode) { [compositeChannel,bg,fg,a,pct] return compositeChannel(bg,fg,a,pct); }
    [a,fg] var ink = (fg*255+a/2)/a;
    [blendColor,bg,ink,mode] var mixed = blendColor(bg,ink,mode);
    [a,pct,mixed,bg] return (mixed*a*pct+bg*(25500-a*pct)+12750)/25500;
}

// SVG soft light uses a cubic shadow curve up to 1/4, then a square
// root. Evaluate the curve in premultiplied coordinates. For the upper
// segment, the root starts within a factor of two of its final value.
// Fifteen fractional bits keep the largest square below 2^62 for RGBA16.
unverified proc softLightOverlap(bg,fg,ab,af) uses [] {
    [bg,af] var base = bg*af;
    [bg,ab] if (!bg || bg==ab) { [base] return base; }
    [fg,af] if (2*fg<=af) {
        [base,af,fg,bg,ab] return base-((af-2*fg)*bg*(ab-bg)+ab/2)/ab;
    }
    [bg,ab] if (4*bg<=ab) {
        [bg,ab] var curve = 16*bg*bg-12*bg*ab+3*ab*ab;
        [base,fg,af,bg,curve,ab] return base+((2*fg-af)*bg*curve+ab*ab/2)/(ab*ab);
    }
    [bg,ab] var square = bg*ab*1073741824;
    [ab] var root = ab*32768;
    [root,square] var step = (root+square/root)/2;
    [step,root] while (step<root) {
        [step] root = step;
        [root,square] step = (root+square/root)/2;
    }
    [base,fg,af,root,bg] return base+((2*fg-af)*(root-32768*bg)+16384)/32768;
}

// Return ab * af * B(bg/ab,fg/af). Both the 8-bit preview and the 16-bit
// export use these same products. u = ab*fg and v = af*bg. The overlap
// vanishes when either sample is transparent, including at singularities.
unverified proc blendProduct(bg,fg,ab,af,mode,u,v) uses [softLightOverlap] {
    [mode] if (mode<=5) {
        [mode,u,v,fg,bg,ab,af] return mode==0 ? u : mode==1 ? bg*fg :
            mode==2 ? u+v-bg*fg : mode==3 ? (2*bg<=ab ? 2*bg*fg : ab*af-2*(ab-bg)*(af-fg)) :
            mode==4 ? (u<v ? u : v) : (u>v ? u : v);
    }
    [mode] if (mode==6) { [u,v] return u>v ? u-v : v-u; } // Difference
    [mode] if (mode==7) { [u,v,bg,fg] return u+v-2*bg*fg; } // Exclusion
    [ab,af] var area = ab*af;
    [area] if (!area) { [] return 0; }
    [mode] if (mode==8) { // Hard light
        [fg,af,bg,area,ab] return 2*fg<=af ? 2*bg*fg : area-2*(ab-bg)*(af-fg);
    }
    // Dodge preserves black. Burn preserves white. Test saturation
    // before dividing, including full-white and full-black source ink.
    [mode] if (mode==9) {
        [bg,u,v,area,af,fg] return !bg ? 0 : u+v>=area ? area : (v*af+(af-fg)/2)/(af-fg);
    }
    [mode] if (mode==10) {
        [bg,ab,area,u,v,af,fg] return bg==ab ? area : u+v<=area ? 0 : ((u+v-area)*af+fg/2)/fg;
    }
    [softLightOverlap,bg,fg,ab,af] return softLightOverlap(bg,fg,ab,af);
}

// Apply the blend function only where the two layers overlap. Keep the
// mask and opacity as a single weight in 0..25500 until final rounding.
unverified proc blendOverlap(bg,fg,ab,af,mode,weight) uses [blendProduct] {
    [ab,fg] var u = ab*fg;
    [af,bg] var v = af*bg;
    [blendProduct,bg,fg,ab,af,mode,u,v] var overlap = blendProduct(bg,fg,ab,af,mode,u,v);
    [bg,fg,u,v,overlap,weight] return (bg*6502500+(fg*255-u-v+overlap)*weight+3251250)/6502500;
}

unverified proc transparentOver(bg,fg,weight,mode) uses [blendOverlap] {
    [weight,fg] if (!weight || !fg) { [bg] return bg; }
    [fg] var af = fg/16777216;
    [bg,weight,af,mode] if (weight==25500 && (!bg || af==255 && !mode)) { [fg] return fg; }
    [bg] var ab = bg/16777216;
    [ab,af,weight] var alpha = ab+(af*(255-ab)*weight+3251250)/6502500;
    [mode,ab] if (!mode || !ab) {
        [af,weight] var lower = 6502500-af*weight;
        [weight] var upper = 255*weight;
        [alpha,bg,fg,lower,upper] return alpha*16777216+
            ((bg/65536%256*lower+fg/65536%256*upper+3251250)/6502500)*65536+
            ((bg/256%256*lower+fg/256%256*upper+3251250)/6502500)*256+
            (bg%256*lower+fg%256*upper+3251250)/6502500;
    }
    [alpha,blendOverlap,bg,fg,ab,af,mode,weight] return alpha*16777216+
        blendOverlap(bg/65536%256,fg/65536%256,ab,af,mode,weight)*65536+
        blendOverlap(bg/256%256,fg/256%256,ab,af,mode,weight)*256+
        blendOverlap(bg%256,fg%256,ab,af,mode,weight);
}

// A mask uses the source's raw alpha even if the artist hides the source.
// Keep the opaque paper path's original per-channel rounding.
unverified proc layerOver(bg,fg,pct,mode,mask,pos) uses [layerBlend,renderCoverage] {
    [layerBlend,bg,fg,pct,mode,renderCoverage,mask,pos] return layerBlend(bg,fg,pct,mode,renderCoverage(mask,0,pos));
}

// Attached maps use one padded byte per pixel. A linked mask always
// supplies its paint plane's original alpha, independent of its own map.
unverified proc renderMaskMap(p) uses [slotDisabled,slotMap,matteList,load64,matteRow,matteAt] {
    [matteList,p] var list = matteList(p);
    [list] if (list) {
        // Disabled rows must never change the rounding of the only
        // enabled map, even with translucent ink or layer opacity.
        [] var i = 0;
        [load64,list] var n = load64(list);
        [] var single = 0;
        [i,n] while (i<n) {
            [load64,matteRow,list,i] if (load64(matteRow(list,i)+8)) {
                [single,load64,matteRow,list,i] if (single || load64(matteRow(list,i)+128)) { [list] return -list; }
                [matteAt,list,i] single = matteAt(list,i);
            }
            [i] i = i+1;
        }
        [single] return single;
    }
    [slotDisabled,p,slotMap] return slotDisabled(p) ? 0 : slotMap(p);
}
unverified proc renderCoverage(link,map,pos) uses [load32] {
    [link,load32,pos] var alpha = link ? load32(link,pos)/16777216 : 255;
    [map,alpha,load32,pos] return map>0 ? (alpha*(load32(map,pos/4)%256)+127)/255 : alpha;
}

unverified proc layerBlend(bg,fg,pct,mode,coverage) uses [layerChannel,stackInfo,transparentOver,brushMix] {
    [coverage] if (!coverage) { [bg] return bg; }
    [stackInfo,mode] if (stackInfo[6] || mode>5) {
        [transparentOver,bg,fg,pct,coverage,mode] return transparentOver(bg,fg,pct*coverage,mode);
    }
    [coverage] if (coverage<255) { [brushMix,fg,coverage] fg = brushMix(0,fg,coverage); }
    [fg] var a = fg/16777216;
    [a,pct] if (!a || !pct) { [bg] return bg; }
    // Share compositeChannel's exact weights and rounding across RGB.
    // This avoids separate layerChannel and compositeChannel calls per
    // channel while redrawing normal paint over opaque paper.
    [mode,a] if (!mode && a<255) {
        [a,pct] var lower = 25500-a*pct;
        [pct] var upper = 255*pct;
        [bg,fg,lower,upper] return 4278190080+
            ((bg/65536%256*lower+fg/65536%256*upper+12750)/25500)*65536+
            ((bg/256%256*lower+fg/256%256*upper+12750)/25500)*256+
            (bg%256*lower+fg%256*upper+12750)/25500;
    }
    // An opaque normal source has no per-pixel alpha term, so opacity
    // changes on imported photographs avoid three channel calls per pixel.
    [a,mode] if (a==255 && !mode) {
        [pct] if (pct==100) { [fg] return fg; }
        [pct] var inv = 100-pct;
        [bg,fg,pct,inv] return 4278190080+
            ((bg/65536%256*inv+fg/65536%256*pct+50)/100)*65536+
            ((bg/256%256*inv+fg/256%256*pct+50)/100)*256+
            (bg%256*inv+fg%256*pct+50)/100;
    }
    [bg,fg,a,pct,mode,layerChannel] var red = layerChannel(bg/65536%256,fg/65536%256,a,pct,mode);
    [bg,fg,a,pct,mode,layerChannel] var green = layerChannel(bg/256%256,fg/256%256,a,pct,mode);
    [bg,fg,a,pct,mode,layerChannel] var blue = layerChannel(bg%256,fg%256,a,pct,mode);
    [red,green,blue] return 4278190080+65536*red+256*green+blue;
}

// Sparse tags describe only stored paint. Projection and colorization
// can contribute pixels in tiles that have no stored paint at all.
unverified proc layerGenerated(p) uses [matteList,mattePivot,matteTintOn,matteState,cloneLayerCount,cloneLayerKind] {
    [cloneLayerCount,cloneLayerKind,p] if (cloneLayerCount() && cloneLayerKind(p)) { [] return 1; }
    [matteState] if (!matteState[0]) { [] return 0; }
    [matteList,p] var list = matteList(p);
    [list,mattePivot,matteTintOn] return list && (mattePivot(list) || matteTintOn(list));
}

// Called only for pixels actually touched by the brush.
unverified proc layerPixel(pos,tile) uses [stackInfo,renderMaskMap,tileCoverage,layerBlend,store32,paper,tilePixel,folderPixel,load32,orderSlot,slotVisible,slotOpacity,slotTag,planeState,planeAt,slotLink,slotMode,matteColor,matteTouch,layerGenerated,cloneLayerCount,cloneLayerBrush] {
    [cloneLayerCount] if (cloneLayerCount()) { [cloneLayerBrush,pos] cloneLayerBrush(pos); }
    [matteTouch,pos,stackInfo,cloneLayerCount] if (matteTouch(pos) || stackInfo[7] || stackInfo[8] || cloneLayerCount()) { [store32,paper,pos,tile,folderPixel] return store32(paper[0],pos,folderPixel(pos,tile)); }
    [stackInfo] var rgb = stackInfo[6] ? 0 : 4294967295;
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [i,orderSlot] var p = orderSlot(i);
        [p,tile,slotVisible,slotOpacity,slotTag,layerGenerated] if (slotVisible(p) && slotOpacity(p) && (slotTag(p,tile) || layerGenerated(p))) {
            [p,load32,pos,tilePixel,planeState,planeAt] var fg = planeState(p) ? load32(planeAt(p),pos) : tilePixel(p,pos);
            [renderMaskMap,p] var map = renderMaskMap(p);
            [map] if (map<0) { [matteColor,fg,map,pos] fg = matteColor(fg,-map,pos/4); }
            [fg] if (fg) {
                [slotLink,p] var mask = slotLink(p);
                [mask,map,tileCoverage,pos] var coverage = mask || map>0 ? tileCoverage(mask,map,pos) : 255;
                [layerBlend,rgb,fg,p,coverage,slotOpacity,slotMode] rgb = layerBlend(rgb,fg,slotOpacity(p),slotMode(p),coverage);
            }
        }
        [i] i = i+1;
    }
    [store32,paper,pos,rgb] return store32(paper[0],pos,rgb);
}

// History and layer operations redraw only marked tiles. First copy the
// highest fully opaque source (or paper), then blend nonempty layers above.
unverified proc layerTile(tile) uses [folderTile,stackInfo,tileState,load64,paper,blankPlanes,copyMem,load32,store32,renderMaskMap,tileCoverage,layerBlend,tileEnd,docColumns,docWidth,docHeight,orderSlot,slotVisible,slotOpacity,slotMode,slotLink,slotTag,planeState,planeAt,planeHome,tileDirBytes,matteColor,matteSpatial,layerGenerated,matteTintOn,cloneLayerCount] {
    [stackInfo,matteSpatial,cloneLayerCount] if (stackInfo[7] || stackInfo[8] || matteSpatial() || cloneLayerCount()) { [folderTile,tile] return folderTile(tile); }
    [tile,docColumns] var left = tile%docColumns()*64;
    [tile,docColumns] var top = tile/docColumns()*64;
    [tileEnd,left,docWidth] var right = tileEnd(left,docWidth());
    [tileEnd,top,docHeight] var bottom = tileEnd(top,docHeight());
    [blankPlanes,stackInfo] var base = blankPlanes[1-stackInfo[6]];
    [] var packed = 0;
    [stackInfo] var i = stackInfo[0];
    [] var floor = 0;
    [i,floor] while (i && !floor) {
        [i,orderSlot] var slotId = orderSlot(i-1);
        [slotId,tile,renderMaskMap,slotVisible,slotOpacity,slotMode,slotLink,slotTag] if (slotVisible(slotId) && slotOpacity(slotId)==100 && !slotMode(slotId) && !slotLink(slotId) &&
            slotTag(slotId,tile)==2 && !renderMaskMap(slotId)) {
            [slotId,planeState,planeAt,planeHome] packed = !planeState(slotId) && planeAt(slotId)==planeHome(slotId);
            [packed,load64,tileState,slotId,tile,planeAt,tileDirBytes] base = packed ?
                load64(tileState[0]+tileDirBytes()*slotId+8*tile) : planeAt(slotId);
            [base] if (!base) { [blankPlanes] base = blankPlanes[0]; }
            [i] floor = i;
        }
        [i] i = i-1;
    }
    [paper] var dst = paper[0];
    [top] var y = top;
    [y,bottom] while (y<bottom) {
        [y,left,docWidth] var row = (y*docWidth()+left)*4;
        [copyMem,dst,row,base,right,left,packed,y,top] copyMem(dst+row,base+(packed ? 256*(y-top) : row),(right-left)*4);
        [y] y = y+1;
    }
    [floor] i = floor;
    [i,stackInfo] while (i<stackInfo[0]) {
        [i,orderSlot] var p = orderSlot(i);
        [p,slotOpacity] var pct = slotOpacity(p);
        [p,slotMode] var mode = slotMode(p);
        [p,pct,tile,slotVisible,slotTag,layerGenerated] if (slotVisible(p) && pct && (slotTag(p,tile) || layerGenerated(p))) {
            [p,planeState,planeAt,planeHome] packed = !planeState(p) && planeAt(p)==planeHome(p);
            [packed,load64,tileState,p,tile,planeAt,tileDirBytes] var src = packed ? load64(tileState[0]+tileDirBytes()*p+8*tile) : planeAt(p);
            [p,slotLink] var mask = slotLink(p);
            [renderMaskMap,p] var map = renderMaskMap(p);
            // A missing packed tile is a transparent input. Keep its
            // directory entry empty and sample the shared clear plane.
            [src,map,matteTintOn] if (!src && map<0 && matteTintOn(-map)) {
                [blankPlanes] src = blankPlanes[0];
                [] packed = 0;
            }
            [top] y = top;
            [src,y,bottom] while (src && y<bottom) {
                [y,left,docWidth] var offset = (y*docWidth()+left)*4;
                [y,right,docWidth] var end = (y*docWidth()+right)*4;
                [packed,y,top,offset] var delta = packed ? 256*(y-top)-offset : 0;
                [offset,end] while (offset<end) {
                    [load32,src,offset,delta] var fg = load32(src,offset+delta);
                    [map] if (map<0) { [matteColor,fg,map,offset] fg = matteColor(fg,-map,offset/4); }
                    [fg] if (fg) {
                        [mask,map,tileCoverage,offset] var coverage = mask || map>0 ? tileCoverage(mask,map,offset) : 255;
                        [store32,dst,offset,layerBlend,load32,fg,pct,mode,coverage]
                            store32(dst,offset,layerBlend(load32(dst,offset),fg,pct,mode,coverage));
                    }
                    [offset] offset = offset+4;
                }
                [y] y = y+1;
            }
        }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc markLayer(p) uses [editTiles,docTiles,slotFilter,slotTag,markStack,layerGenerated] {
    [p,layerGenerated] if (layerGenerated(p)) { [markStack] return markStack(); }
    [] var t = 0;
    [t,docTiles] while (t<docTiles()) {
        [editTiles,t,p,slotFilter,slotTag] editTiles[t] = slotFilter(p) ? 1 : slotTag(p,t);
        [t] t = t+1;
    }
    [] return 0;
}

unverified proc layerToggle(i) uses [finishStroke,layerSlot,editBegin,markLayer,commitVisibility,putSlotVisible,slotVisible] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,i] var p = layerSlot(i);
    [p] if (p<0) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [p,putSlotVisible,slotVisible] putSlotVisible(p,!slotVisible(p));
    [commitVisibility,p] return commitVisibility(p);
}

unverified proc layerSetOpacity(percent) uses [finishStroke,layerSlot,layerActive,editBegin,markLayer,editCommit,slotOpacity,putSlotOpacity] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,percent,slotOpacity] if (p<0 || percent<0 || percent>100 || percent==slotOpacity(p)) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [p,percent,putSlotOpacity] putSlotOpacity(p,percent);
    [editCommit] return editCommit(1);
}

unverified proc layerSetMode(mode) uses [finishStroke,layerSlot,layerActive,editBegin,markLayer,editCommit,slotMode,putSlotMode] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,mode,slotMode] if (p<0 || mode<0 || mode>11 || mode==slotMode(p)) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [p,mode,putSlotMode] putSlotMode(p,mode);
    [editCommit] return editCommit(1);
}

unverified proc layerToggleLock(i) uses [finishStroke,layerSlot,editBegin,stackInfo,editCommit,slotFilter,putSlotLock,slotLock,generatedKind] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,i] var p = layerSlot(i);
    [p,stackInfo,slotFilter,generatedKind] if (p<0 || generatedKind(p) || slotFilter(p) || stackInfo[2]==p+1) { [] return 0; }
    [editBegin] editBegin(-1);
    [p,putSlotLock,slotLock] putSlotLock(p,!slotLock(p));
    [editCommit] return editCommit(0);
}

unverified proc layerShift(delta) uses [folderShift,finishStroke,layerActive,layerSlot,stackInfo,editBegin,markLayer,editCommit,putOrderSlot,orderSlot] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [stackInfo] if (stackInfo[7]) { [folderShift,delta] return folderShift(0,delta); }
    [delta] if (delta!=1 && delta!= -1) { [] return 0; }
    [layerActive] var from = layerActive();
    [from,delta] var to = from+delta;
    [layerSlot,from] var p = layerSlot(from);
    [layerSlot,to,p] if (p<0 || layerSlot(to)<0) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [from,to,putOrderSlot,orderSlot] putOrderSlot(from,orderSlot(to));
    [to,p,putOrderSlot] putOrderSlot(to,p);
    [stackInfo,to] stackInfo[1] = to;
    [editCommit] return editCommit(1);
}

// Hidden slots can still contain archived pixels after a stack merge.
// Save the slot before recycling it so a single-plane snapshot is enough
// for insert, duplicate, paste, merge or flatten, even after undo.
unverified proc layerInsert() uses [adjustSet,finishStroke,stackInfo,editBegin,clearPlane,layerNameClear,layerReserve,orderSlot,putSlotMap,putSlotDisabled,putOrderSlot,putSlotParent,slotParent,putSlotHold,putSlotVisible,putSlotOpacity,putSlotMode,putSlotLock,putSlotLink,putSlotGroup,putRecordWord,matteWord,cloneLayerReset] {
    [finishStroke] if (!finishStroke()) { [] return -1; }
    [stackInfo] var n = stackInfo[0];
    [n,layerReserve] if (n<1 || !layerReserve(n+1)) { [] return -1; }
    [n,orderSlot] var p = orderSlot(n);
    [editBegin,p] editBegin(p);
    [clearPlane,p] clearPlane(p);
    [layerNameClear,p] layerNameClear(p);
    [cloneLayerReset,p] cloneLayerReset(p);
    [adjustSet,p] adjustSet(p,0,0,0,0);
    [putRecordWord,matteWord,p] putRecordWord(matteWord(p),0);
    [putSlotMap,p] putSlotMap(p,0);
    [p,putSlotDisabled] putSlotDisabled(p,0);
    [stackInfo] var at = stackInfo[1]+1;
    [n] var i = n;
    [i,at] while (i>at) {
        [i,putOrderSlot,orderSlot] putOrderSlot(i,orderSlot(i-1));
        [i] i = i-1;
    }
    [p,at,putOrderSlot] putOrderSlot(at,p);
    [stackInfo,n] stackInfo[0] = n+1;
    [p,at,putSlotParent,slotParent,orderSlot] putSlotParent(p,slotParent(orderSlot(at-1)));
    [stackInfo,at] stackInfo[1] = at;
    [p,putSlotHold] putSlotHold(p,0);
    [p,putSlotVisible] putSlotVisible(p,1);
    [p,putSlotOpacity] putSlotOpacity(p,100);
    [p,putSlotMode] putSlotMode(p,0);
    [p,putSlotLock] putSlotLock(p,0);
    [p,putSlotLink] putSlotLink(p,0);
    [p,putSlotGroup] putSlotGroup(p,0);
    [p] return p;
}

unverified proc layerAdd() uses [layerInsert,editCommit] {
    [layerInsert,editCommit] return layerInsert()<0 ? 0 : editCommit(0);
}

unverified proc clearPlane(p) uses [markLayer,tileClone,tileReset,blankPlanes,docTiles,planeAt,putSlotTag] {
    [markLayer,p] markLayer(p);
    [tileClone,p,blankPlanes,planeAt] tileClone(planeAt(p),blankPlanes[0]);
    [tileReset] tileReset[0] = 1;
    [] var t = 0;
    [t,docTiles] while (t<docTiles()) {
        [p,t,putSlotTag] putSlotTag(p,t,0);
        [t] t = t+1;
    }
    [] return 0;
}

unverified proc layerDelete() uses [folderPrune,finishStroke,stackInfo,layerActive,layerSlot,editBegin,clearPlane,editCommit,detachSource,slotFilter,putSlotFilter,putSlotMap,putSlotDisabled,putOrderSlot,orderSlot,slotParent,putSlotParent,putRecordWord,matteWord,generatedDeleteSlot] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [stackInfo] var n = stackInfo[0];
    [n] if (n<=1) { [] return 0; }
    [layerActive] var i = layerActive();
    [layerSlot,i] var p = layerSlot(i);
    [editBegin,p] editBegin(p);
    [clearPlane,p] clearPlane(p);
    [detachSource,p] detachSource(p);
    [generatedDeleteSlot,p] generatedDeleteSlot(p);
    [p,slotFilter] if (slotFilter(p)) { [stackInfo] stackInfo[8] = stackInfo[8]-1; [p,putSlotFilter] putSlotFilter(p,0); }
    [putRecordWord,matteWord,p] putRecordWord(matteWord(p),0);
    [putSlotMap,p] putSlotMap(p,0);
    [p,putSlotDisabled] putSlotDisabled(p,0);
    [p,stackInfo] if (stackInfo[2]==p+1) { [stackInfo] stackInfo[2] = 0; }
    [i,n] while (i<n-1) {
        [i,putOrderSlot,orderSlot] putOrderSlot(i,orderSlot(i+1));
        [i] i = i+1;
    }
    [n,p,putOrderSlot] putOrderSlot(n-1,p);
    [stackInfo,n] stackInfo[0] = n-1;
    [folderPrune,p,slotParent] folderPrune(slotParent(p));
    [p,putSlotParent] putSlotParent(p,0);
    [stackInfo,n] if (stackInfo[1]>=n-1) { [stackInfo,n] stackInfo[1] = n-2; }
    [editCommit] return editCommit(1);
}

unverified proc paintClear() uses [opacityEditing,finishStroke,layerSlot,layerActive,tileView,load32,editBegin,clearPlane,editCommit,stackInfo,docBytes,slotFilter,slotLock,generatedKind] {
    [opacityEditing] if (opacityEditing()) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,stackInfo,slotFilter,slotLock,generatedKind] if (p<0 || generatedKind(p) || slotFilter(p) || stackInfo[2]==p+1 || slotLock(p)) { [] return 0; }
    [tileView,p] var dst = tileView(p);
    [] var offset = 0;
    [offset,load32,dst,docBytes] while (offset<docBytes() && !load32(dst,offset)) { [offset] offset = offset+4; }
    [offset,docBytes] if (offset==docBytes()) { [] return 0; }
    [editBegin,p] editBegin(p);
    [clearPlane,p] clearPlane(p);
    [editCommit] return editCommit(1);
}

// Import accepts a full-size premultiplied plane. Derive each tile tag
// from alpha so ink above a new color layer never hides the background.
// Its pointer must refer to a separate live allocation for the entire call.
unverified proc layerImport(ptr) uses [opacityEditing,finishStroke,layerSlot,layerActive,copyMem,editBegin,stackInfo,editTiles,editCommit,docBytes,docTiles,planeAt,slotFilter,slotLock,putSlotTag,flattenedTag,generatedKind] {
    [opacityEditing] if (opacityEditing()) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,ptr,stackInfo,planeAt,slotFilter,slotLock,generatedKind] if (p<0 || generatedKind(p) || !ptr || ptr==planeAt(p) || slotFilter(p) || stackInfo[2]==p+1 || slotLock(p)) { [] return 0; }
    [editBegin,p] editBegin(p);
    [copyMem,p,ptr,docBytes,planeAt] copyMem(planeAt(p),ptr,docBytes());
    [] var t = 0;
    [t,docTiles] while (t<docTiles()) {
        [p,t,putSlotTag,flattenedTag,ptr] putSlotTag(p,t,flattenedTag(ptr,t));
        [editTiles,t] editTiles[t] = 1;
        [t] t = t+1;
    }
    [editCommit] return editCommit(1);
}

// These commands keep inactive slot data untouched until a later insert
// explicitly snapshots and clears it. No additional history plane needed.
unverified proc layerDuplicate() uses [swapVerifyLayers,adjustSet,layerSlot,layerActive,layerInsert,tileClone,tileView,stackInfo,editCommit,docTiles,copyLayerName,planeAt,slotFilter,slotFirst,slotSecond,slotThird,putSlotMap,slotMap,putSlotDisabled,slotDisabled,putSlotHold,slotHold,putSlotVisible,slotVisible,putSlotOpacity,slotOpacity,putSlotMode,slotMode,putSlotLock,slotLock,putSlotLink,slotLink,putSlotGroup,slotGroup,putSlotTag,slotTag,putRecordWord,matteWord,matteList,matteCount,matteFits,docWidth,docHeight,matteTint,matteTintFits,markLayer,generatedCopySlot] {
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [layerSlot,layerActive] var src = layerSlot(layerActive());
    [src] if (src<0) { [] return 0; }
    [matteCount,src] var count = matteCount(src);
    [count,matteFits,docWidth,docHeight,matteTint,matteList,src,matteTintFits] if (count && (matteTint(matteList(src)) ?
        !matteTintFits(docWidth(),docHeight(),count) : !matteFits(docWidth(),docHeight(),count))) { [] return 0; }
    [layerInsert] var p = layerInsert();
    [p] if (p<0) { [] return 0; }
    [tileClone,p,src,tileView,planeAt] tileClone(planeAt(p),tileView(src));
    [copyLayerName,src,p] copyLayerName(src,p);
    [generatedCopySlot,p,src] generatedCopySlot(p,src);
    [src,slotFilter] if (slotFilter(src)) {
        [adjustSet,p,src,slotFilter,slotFirst,slotSecond,slotThird] adjustSet(p,slotFilter(src),slotFirst(src),slotSecond(src),slotThird(src));
        [stackInfo] stackInfo[8] = stackInfo[8]+1;
    }
    [p,src,putSlotMap,slotMap] putSlotMap(p,slotMap(src));
    [putRecordWord,matteWord,p,matteList,src] putRecordWord(matteWord(p),matteList(src));
    [p,src,putSlotDisabled,slotDisabled] putSlotDisabled(p,slotDisabled(src));
    [p,src,putSlotHold,slotHold] putSlotHold(p,slotHold(src));
    [p,src,putSlotVisible,slotVisible] putSlotVisible(p,slotVisible(src));
    [p,src,putSlotOpacity,slotOpacity] putSlotOpacity(p,slotOpacity(src));
    [p,src,putSlotMode,slotMode] putSlotMode(p,slotMode(src));
    [p,src,putSlotLock,slotLock] putSlotLock(p,slotLock(src));
    [p,src,putSlotLink,slotLink] putSlotLink(p,slotLink(src));
    [p,src,putSlotGroup,slotGroup] putSlotGroup(p,slotGroup(src));
    [] var t = 0;
    [t,docTiles] while (t<docTiles()) {
        [p,t,src,putSlotTag,slotTag] putSlotTag(p,t,slotTag(src,t));
        [t] t = t+1;
    }
    [markLayer,p] markLayer(p);
    [editCommit] return editCommit(1);
}

// A transparent flatten can contain empty, mixed and fully opaque tiles.
// Only the last kind may skip all lower layers on a later reorder.
unverified proc flattenedTag(ptr,tile) uses [docWidth,docHeight,docColumns,tileEnd,load32] {
    [docWidth] var width = docWidth();
    [tile,docColumns] var left = tile%docColumns()*64;
    [tile,docColumns] var y = tile/docColumns()*64;
    [tileEnd,left,width] var right = tileEnd(left,width);
    [tileEnd,y,docHeight] var bottom = tileEnd(y,docHeight());
    [] var tag = -1;
    [y,bottom] while (y<bottom) {
        [y,left,width] var pos = (y*width+left)*4;
        [y,right,width] var end = (y*width+right)*4;
        [pos,end] while (pos<end) {
            [load32,ptr,pos] var alpha = load32(ptr,pos)/16777216;
            [alpha,tag] if (alpha>0 && alpha<255 || tag==2 && !alpha || tag==0 && alpha) { [] return 1; }
            [alpha] tag = alpha ? 2 : 0;
            [pos] pos = pos+4;
        }
        [y] y = y+1;
    }
    [tag] return tag;
}

unverified proc layerFlatten() uses [swapVerifyLayers,folderReset,finishStroke,stackInfo,editBegin,copyMem,paper,editTiles,editCommit,docBytes,docTiles,flattenedTag,orderSlot,planeAt,layerCapacity,putSlotMap,putSlotDisabled,adjustSet,putSlotHold,putSlotVisible,putSlotOpacity,putSlotMode,putSlotLock,putSlotLink,putSlotGroup,putSlotTag,putRecordWord,matteWord,cloneLayerReset] {
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [orderSlot] var p = orderSlot(0);
    [editBegin,p] editBegin(p);
    [copyMem,p,paper,docBytes,planeAt] copyMem(planeAt(p),paper[0],docBytes());
    [folderReset] folderReset();
    [] var key = 0;
    [key,layerCapacity] while (key<layerCapacity()) {
        [putRecordWord,matteWord,key] putRecordWord(matteWord(key),0);
        [putSlotMap,key] putSlotMap(key,0);
        [putSlotDisabled,key] putSlotDisabled(key,0);
        [adjustSet,key] adjustSet(key,0,0,0,0);
        [cloneLayerReset,key] cloneLayerReset(key);
        [key] key = key+1;
    }
    [putRecordWord] putRecordWord(113,0);
    [stackInfo] stackInfo[8] = 0;
    [stackInfo] stackInfo[2] = 0;
    [p,putSlotHold] putSlotHold(p,0);
    [stackInfo] stackInfo[0] = 1;
    [stackInfo] stackInfo[1] = 0;
    [p,putSlotVisible] putSlotVisible(p,1);
    [p,putSlotOpacity] putSlotOpacity(p,100);
    [p,putSlotMode] putSlotMode(p,0);
    [p,putSlotLock] putSlotLock(p,0);
    [p,putSlotLink] putSlotLink(p,0);
    [p,putSlotGroup] putSlotGroup(p,0);
    [] var t = 0;
    [t,docTiles] while (t<docTiles()) {
        [stackInfo,p,t,flattenedTag,putSlotTag,planeAt] putSlotTag(p,t,stackInfo[6] ? flattenedTag(planeAt(p),t) : 2);
        [editTiles,t] editTiles[t] = 1;
        [t] t = t+1;
    }
    [editCommit] return editCommit(0);
}

// Bake opacity in premultiplied space. A normal-over-normal merge can be
// represented as one RGBA plane independently of the backdrop.
unverified proc mergeSample(lower,upper,opacityL,opacityU) uses [] {
    [upper,opacityU] var a = 25500-upper/16777216*opacityU;
    [opacityL,a] var l = opacityL*a;
    [opacityU] var u = opacityU*25500;
    [lower,l,upper,u] return ((lower/16777216*l+upper/16777216*u+1275000)/2550000)*16777216+
        ((lower/65536%256*l+upper/65536%256*u+1275000)/2550000)*65536+
        ((lower/256%256*l+upper/256%256*u+1275000)/2550000)*256+
        (lower%256*l+upper%256*u+1275000)/2550000;
}

unverified proc layerMergeDown() uses [swapVerifyLayers,finishStroke,layerActive,layerSlot,stackInfo,tileView,editBegin,load32,store32,mergeSample,editTiles,editCommit,hasDependents,docBytes,docTiles,slotFilter,slotVisible,slotMode,slotLock,slotLink,slotMap,slotGroup,slotParent,slotOpacity,slotTag,putSlotTag,putSlotOpacity,putOrderSlot,orderSlot,generatedKind] {
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerActive] var at = layerActive();
    [layerSlot,at] var p = layerSlot(at-1);
    [layerSlot,at] var q = layerSlot(at);
    [p,q,stackInfo,slotFilter,slotVisible,slotMode,slotLock,slotLink,slotMap,slotGroup,slotParent,generatedKind] if (p<0 || q<0 || generatedKind(p) || generatedKind(q) || slotFilter(p) || slotFilter(q) || stackInfo[2]==p+1 || stackInfo[2]==q+1 || !slotVisible(p) || !slotVisible(q) || slotMode(p) ||
        slotMode(q) || slotLock(p) || slotLock(q) ||
        slotLink(p) || slotLink(q) || slotMap(p) || slotMap(q) ||
        slotGroup(p)!=slotGroup(q) || slotParent(p)!=slotParent(q)) { [] return 0; }
    [hasDependents,p,q] if (hasDependents(p) || hasDependents(q)) { [] return 0; }
    [editBegin,p] editBegin(p);
    [tileView,p] var dst = tileView(p);
    [tileView,q] var src = tileView(q);
    [p,slotOpacity] var opL = slotOpacity(p);
    [q,slotOpacity] var opU = slotOpacity(q);
    [] var pos = 0;
    [pos,docBytes] while (pos<docBytes()) {
        [load32,dst,pos] var lower = load32(dst,pos);
        [load32,src,pos] var upper = load32(src,pos);
        [lower,upper] if (lower || upper) {
            [store32,dst,pos,mergeSample,lower,upper,opL,opU] store32(dst,pos,mergeSample(lower,upper,opL,opU));
        }
        [pos] pos = pos+4;
    }
    [] var t = 0;
    [t,docTiles] while (t<docTiles()) {
        [p,q,t,slotTag] var used = slotTag(p,t) || slotTag(q,t);
        [p,t,used,putSlotTag] putSlotTag(p,t,used ? 1 : 0);
        [editTiles,t,used] editTiles[t] = used;
        [t] t = t+1;
    }
    [p,putSlotOpacity] putSlotOpacity(p,100);
    [stackInfo] var n = stackInfo[0]-1;
    [stackInfo,at] stackInfo[1] = at-1;
    [at,n] while (at<n) {
        [at,putOrderSlot,orderSlot] putOrderSlot(at,orderSlot(at+1));
        [at] at = at+1;
    }
    [n,q,putOrderSlot] putOrderSlot(n,q);
    [stackInfo,n] stackInfo[0] = n;
    [editCommit] return editCommit(1);
}

unverified proc layerMask(i) uses [layerSlot,stackInfo,slotLink,orderSlot] {
    [layerSlot,i] var p = layerSlot(i);
    [p,slotLink] if (p<0 || !slotLink(p)) { [] return 0; }
    [] var k = 0;
    [k,stackInfo] while (k<stackInfo[0]) {
        [k,p,orderSlot,slotLink] if (orderSlot(k)+1==slotLink(p)) { [k] return k+1; }
        [k] k = k+1;
    }
    [] return 0;
}
unverified proc hasDependents(p) uses [stackInfo,layerCapacity,recordWord,slotLink,orderSlot,cloneLayerLinked] {
    [cloneLayerLinked,p] if (cloneLayerLinked(p)) { [] return 1; }
    [] var k = 0;
    [k,layerCapacity] while (k<layerCapacity()) {
        [k,p,recordWord] if (recordWord(224*k+114) && recordWord(224*k+119)==p+1) { [] return 1; }
        [k] k = k+1;
    }
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [i,p,slotLink,orderSlot] if (slotLink(orderSlot(i))==p+1) { [] return 1; }
        [i] i = i+1;
    }
    [] return 0;
}
unverified proc markStack() uses [editTiles,docTiles] {
    [] var i = 0;
    [i,docTiles] while (i<docTiles()) {
        [editTiles,i] editTiles[i] = 1;
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc detachSource(p) uses [stackInfo,markStack,layerCapacity,recordWord,putRecordWord,orderSlot] {
    [] var k = 0;
    [k,layerCapacity] while (k<layerCapacity()) {
        [k,p,recordWord] if (recordWord(224*k+114) && recordWord(224*k+119)==p+1) {
            [k,putRecordWord] putRecordWord(224*k+119,0);
            [markStack] markStack();
        }
        [k] k = k+1;
    }
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [i,orderSlot] var ref = 224*orderSlot(i)+13;
        [ref,p,recordWord] if (recordWord(ref)==p+1) {
            [ref,putRecordWord] putRecordWord(ref,0);
            [markStack] markStack();
        }
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc bindMask(index) uses [finishStroke,layerSlot,layerActive,markLayer,editBegin,editCommit,slotFilter,slotLink,putSlotLink,cloneLayerKind] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [layerSlot,index] var src = layerSlot(index);
    [p,src,index,slotFilter,slotLink,cloneLayerKind] if (p<0 || src==p || (src>=0 && (slotFilter(src) || cloneLayerKind(src))) || (src<0 && index!= -1) || slotLink(p)==src+1) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [p,src,putSlotLink] putSlotLink(p,src+1);
    [editCommit] return editCommit(1);
}
unverified proc layerGroup(i) uses [layerSlot,slotGroup] {
    [layerSlot,i] var p = layerSlot(i);
    [p,slotGroup] return p<0 ? 0 : slotGroup(p);
}
unverified proc assignGroup(id) uses [layerSlot,layerActive,finishStroke,editBegin,editCommit,slotGroup,putSlotGroup] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,id,slotGroup] if (p<0 || id<0 || id>3 || slotGroup(p)==id) { [] return 0; }
    [editBegin] editBegin(-1);
    [p,id,putSlotGroup] putSlotGroup(p,id);
    [editCommit] return editCommit(0);
}
unverified proc toggleGroup() uses [finishStroke,layerGroup,layerActive,layerVisible,editBegin,stackInfo,markStack,editCommit,putSlotVisible,orderSlot] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerGroup,layerActive] var id = layerGroup(layerActive());
    [id] if (!id) { [] return 0; }
    [layerVisible,layerActive] var show = !layerVisible(layerActive());
    [editBegin] editBegin(-1);
    [] var i = 0;
    [stackInfo,i] while (i<stackInfo[0]) {
        [layerGroup,i,id] if (layerGroup(i)==id) {
            [i,show,putSlotVisible,orderSlot] putSlotVisible(orderSlot(i),show);
        }
        [i] i = i+1;
    }
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
