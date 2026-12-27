// The 32,234 metadata cells are stored with each history snapshot.
// Count and active index [0..1], logical-to-physical slots [2..13],
// visibility [14..25], opacity [26..37], UTF-8 names [38..1201],
// 16-bit source and controls [1202..1205], transparent paper [1206],
// animation holds [1207..1218] (zero means one frame), folders [1219..2467],
// attached mask pointers [2468..2479], disabled flags [2480..2491],
// filter type, three controls [2492..2539], count [2540], print resolution in milli-ppi [2541..2542],
// reserved [2543..3001],
// blend [3002..3013], alpha lock [3014..3025], mask source + 1 [3026..3037],
// linked group number [3038..3049], tile tags [3050..32233]. Mask keys use physical slots.
// A tag of 0 means empty, 2 means fully opaque, 1 requires a pixel check.
// A stroke can conservatively leave tag 1 on a completely erased tile.
buffer stackInfo[32234];
buffer planes[12];
buffer blankPlanes[2]; // immutable transparent and opaque white templates

unverified proc transparentPaper() uses [stackInfo] { [stackInfo] return stackInfo[1206]; }

// Document installation has its own clean history baseline. Refresh even
// if the flag is unchanged because the caller may have replaced the planes.
unverified proc setPaperTransparent(flag) uses [stackInfo,paper,pen,docTiles,layerTile,alternate] {
    [flag,paper,pen] if (flag<0 || flag>1 || !paper[0] || pen[0]) { [] return 0; }
    [alternate] alternate[3] = 0;
    [stackInfo,flag] stackInfo[1206] = flag;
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
    [stackInfo] stackInfo[1206] = !stackInfo[1206];
    [markStack] markStack();
    [editCommit] return editCommit(1);
}

unverified proc layerCount() uses [stackInfo] { [stackInfo] return stackInfo[0]; }
unverified proc layerActive() uses [stackInfo] { [stackInfo] return stackInfo[1]; }
unverified proc layerSlot(i) uses [stackInfo] {
    [stackInfo,i] return i>=0 && i<stackInfo[0] ? stackInfo[2+i] : -1;
}
unverified proc layerId(i) uses [layerSlot] { [i,layerSlot] return layerSlot(i)+1; }

// Every physical slot owns a length and 96 inline UTF-8 bytes. This keeps
// history independent of the lifetime of NSStrings, files and UI objects.
// Zero length means the slot's generated name, including after slot reuse.
unverified proc layerNameLength(slot) uses [stackInfo] {
    [slot,stackInfo] return slot<0 || slot>=12 ? 0 : stackInfo[38+slot*97];
}
unverified proc layerNameClear(slot) uses [stackInfo] {
    [slot] if (slot<0 || slot>=12) { [] return 0; }
    [slot] var base = 38+slot*97;
    [] var i = 0;
    [i] while (i<97) {
        [stackInfo,base,i] stackInfo[base+i] = 0;
        [i] i = i+1;
    }
    [] return 1;
}

// Input and output use a zero-padded 100-byte staging buffer so even
// the last four-byte access remains in bounds. Imports bypass history.
unverified proc setLayerNameBytes(slot,raw,count,record) uses [stackInfo,load32,finishStroke,editBegin,editCommit,layerNameClear] {
    [slot,raw,count] if (slot<0 || slot>=12 || count<0 || count>96 || (!raw && count)) { [] return 0; }
    [slot] var base = 38+slot*97;
    [] var i = 0;
    [stackInfo,base,count] if (stackInfo[base]==count) {
        [i,count,stackInfo,base,load32,raw] while (i<count && stackInfo[base+1+i]==load32(raw,i)%256) { [i] i = i+1; }
        [i,count] if (i==count) { [record] return !record; }
    }
    [record] if (record) {
        [finishStroke] if (!finishStroke()) { [] return 0; }
        [editBegin] editBegin(-1);
    }
    [layerNameClear,slot] layerNameClear(slot);
    [stackInfo,base,count] stackInfo[base] = count;
    [] i = 0;
    [i,count] while (i<count) {
        [stackInfo,base,i,load32,raw] stackInfo[base+1+i] = load32(raw,i)%256;
        [i] i = i+1;
    }
    [record,editCommit] return record ? editCommit(0) : 1;
}
unverified proc readLayerNameBytes(slot,raw) uses [stackInfo,store32,layerNameLength] {
    [layerNameLength,slot] var count = layerNameLength(slot);
    [count,raw] if (!raw || !count) { [] return 0; }
    [slot] var base = 39+slot*97;
    [] var i = 0;
    [i,count] while (i<count) {
        [store32,raw,i,stackInfo,base] store32(raw,i,stackInfo[base+i]+256*stackInfo[base+i+1]+
            65536*stackInfo[base+i+2]+16777216*stackInfo[base+i+3]);
        [i] i = i+4;
    }
    [store32,raw,count] store32(raw,count,0);
    [count] return count;
}

// Preserve a custom source name. Append a localized copy suffix if the UTF-8
// suffix fits. An unnamed copy retains its own unique generated number.
unverified proc copyLayerName(src,dst) uses [layerNameLength,stackInfo,english] {
    [src,dst] if (src<0 || dst<0 || src>=12 || dst>=12 || src==dst) { [] return 0; }
    [layerNameLength,src] var count = layerNameLength(src);
    [count] if (!count) { [] return 0; }
    [src] var from = 38+src*97;
    [dst] var to = 38+dst*97;
    [] var i = 0;
    [i,count] while (i<=count) {
        [stackInfo,to,i,from] stackInfo[to+i] = stackInfo[from+i];
        [i] i = i+1;
    }
    [english] if (english()) {
        [count] if (count>91) { [] return 1; }
        [stackInfo,to,count] stackInfo[to] = count+5;
        [stackInfo,to,count] stackInfo[to+count+1] = 32;
        [stackInfo,to,count] stackInfo[to+count+2] = 67;
        [stackInfo,to,count] stackInfo[to+count+3] = 111;
        [stackInfo,to,count] stackInfo[to+count+4] = 112;
        [stackInfo,to,count] stackInfo[to+count+5] = 121;
        [] return 1;
    }
    [count] if (count<=89) {
        [stackInfo,to,count] stackInfo[to] = count+7;
        [to,count] var end = to+count;
        [stackInfo,end] stackInfo[end+1] = 32;
        [stackInfo,end] stackInfo[end+2] = 229;
        [stackInfo,end] stackInfo[end+3] = 137;
        [stackInfo,end] stackInfo[end+4] = 175;
        [stackInfo,end] stackInfo[end+5] = 230;
        [stackInfo,end] stackInfo[end+6] = 156;
        [stackInfo,end] stackInfo[end+7] = 172;
    }
    [] return 1;
}
unverified proc layerVisible(i) uses [layerSlot,stackInfo] {
    [layerSlot,i] var p = layerSlot(i);
    [p,stackInfo] return p<0 ? 0 : stackInfo[14+p];
}
unverified proc layerOpacity(i) uses [layerSlot,stackInfo] {
    [layerSlot,i] var p = layerSlot(i);
    [p,stackInfo] return p<0 ? 0 : stackInfo[26+p];
}
// Borrow a read-only plane until the next layer read or edit. Archive
// writers consume layers in sequence so a twelve-layer export needs only
// one temporary native view. A live stroke must keep its drawing surface.
unverified proc layerRead(i) uses [layerSlot,tileView,pen,tileReleaseViews] {
    [layerSlot,i] var p = layerSlot(i);
    [pen] if (!pen[0]) { [tileReleaseViews,p] tileReleaseViews(p); }
    [tileView,p] return tileView(p);
}
unverified proc layerPointer(i) uses [layerSlot,tilePin] {
    [layerSlot,i] var p = layerSlot(i);
    [p,tilePin] return p<0 ? 0 : tilePin(p);
}
unverified proc layerMode(i) uses [layerSlot,stackInfo] {
    [layerSlot,i] var p = layerSlot(i);
    [p,stackInfo] return p<0 ? 0 : stackInfo[3002+p];
}
unverified proc layerLock(i) uses [layerSlot,stackInfo] {
    [layerSlot,i] var p = layerSlot(i);
    [p,stackInfo] return p<0 ? 0 : stackInfo[3014+p];
}
unverified proc layerSelect(i) uses [opacityExit,finishStroke,layerSlot,stackInfo,swapFetch,tileState] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,i,stackInfo] if (layerSlot(i)<0 || stackInfo[1]==i) { [] return 0; }
    [swapFetch,tileState,layerSlot,i] if (!swapFetch(tileState[0]+19456*layerSlot(i),2432)) { [] return 0; }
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
unverified proc renderMaskMap(p) uses [stackInfo] {
    [stackInfo,p] return stackInfo[2480+p] ? 0 : stackInfo[2468+p];
}
unverified proc renderCoverage(link,map,pos) uses [load32] {
    [link,load32,pos] var alpha = link ? load32(link,pos)/16777216 : 255;
    [map,alpha,load32,pos] return map ? (alpha*(load32(map,pos/4)%256)+127)/255 : alpha;
}

unverified proc layerBlend(bg,fg,pct,mode,coverage) uses [layerChannel,stackInfo,transparentOver,brushMix] {
    [coverage] if (!coverage) { [bg] return bg; }
    [stackInfo,mode] if (stackInfo[1206] || mode>5) {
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

// Called only for pixels actually touched by the brush.
unverified proc layerPixel(pos,tile) uses [stackInfo,renderMaskMap,tileCoverage,layerBlend,store32,paper,tilePixel,folderPixel,tileResident,load32,planes] {
    [stackInfo] if (stackInfo[1219] || stackInfo[2540]) { [store32,paper,pos,tile,folderPixel] return store32(paper[0],pos,folderPixel(pos,tile)); }
    [stackInfo] var rgb = stackInfo[1206] ? 0 : 4294967295;
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [i,stackInfo] var p = stackInfo[2+i];
        [stackInfo,p,tile] if (stackInfo[14+p] && stackInfo[26+p] && stackInfo[3050+p*2432+tile]) {
            [tileResident,p,load32,planes,pos,tilePixel] var fg = tileResident[p] ? load32(planes[p],pos) : tilePixel(p,pos);
            [fg] if (fg) {
                [stackInfo,p] var mask = stackInfo[3026+p];
                [renderMaskMap,p] var map = renderMaskMap(p);
                [mask,map,tileCoverage,pos] var coverage = mask || map ? tileCoverage(mask,map,pos) : 255;
                [layerBlend,rgb,fg,stackInfo,p,coverage] rgb = layerBlend(rgb,fg,stackInfo[26+p],stackInfo[3002+p],coverage);
            }
        }
        [i] i = i+1;
    }
    [store32,paper,pos,rgb] return store32(paper[0],pos,rgb);
}

// History and layer operations redraw only marked tiles. First copy the
// highest fully opaque source (or paper), then blend nonempty layers above.
unverified proc layerTile(tile) uses [folderTile,stackInfo,tileResident,tileState,tileHome,planes,load64,paper,blankPlanes,copyMem,load32,store32,renderMaskMap,tileCoverage,layerBlend,tileEnd,docColumns,docWidth,docHeight] {
    [stackInfo] if (stackInfo[1219] || stackInfo[2540]) { [folderTile,tile] return folderTile(tile); }
    [tile,docColumns] var left = tile%docColumns()*64;
    [tile,docColumns] var top = tile/docColumns()*64;
    [tileEnd,left,docWidth] var right = tileEnd(left,docWidth());
    [tileEnd,top,docHeight] var bottom = tileEnd(top,docHeight());
    [blankPlanes,stackInfo] var base = blankPlanes[1-stackInfo[1206]];
    [] var packed = 0;
    [stackInfo] var i = stackInfo[0];
    [] var floor = 0;
    [i,floor] while (i && !floor) {
        [stackInfo,i] var slotId = stackInfo[1+i];
        [stackInfo,slotId,tile,renderMaskMap] if (stackInfo[14+slotId] && stackInfo[26+slotId]==100 && !stackInfo[3002+slotId] && !stackInfo[3026+slotId] &&
            stackInfo[3050+2432*slotId+tile]==2 && !renderMaskMap(slotId)) {
            [tileResident,slotId,planes,tileHome] packed = !tileResident[slotId] && planes[slotId]==tileHome[slotId];
            [packed,load64,tileState,slotId,tile,planes] base = packed ?
                load64(tileState[0]+19456*slotId+8*tile) : planes[slotId];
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
        [stackInfo,i] var p = stackInfo[2+i];
        [stackInfo,p] var pct = stackInfo[26+p];
        [stackInfo,p] var mode = stackInfo[3002+p];
        [stackInfo,p,pct,tile] if (stackInfo[14+p] && pct && stackInfo[3050+2432*p+tile]) {
            [tileResident,p,planes,tileHome] packed = !tileResident[p] && planes[p]==tileHome[p];
            [packed,load64,tileState,p,tile,planes] var src = packed ? load64(tileState[0]+19456*p+8*tile) : planes[p];
            [stackInfo,p] var mask = stackInfo[3026+p];
            [renderMaskMap,p] var map = renderMaskMap(p);
            [top] y = top;
            [src,y,bottom] while (src && y<bottom) {
                [y,left,docWidth] var offset = (y*docWidth()+left)*4;
                [y,right,docWidth] var end = (y*docWidth()+right)*4;
                [packed,y,top,offset] var delta = packed ? 256*(y-top)-offset : 0;
                [offset,end] while (offset<end) {
                    [load32,src,offset,delta] var fg = load32(src,offset+delta);
                    [fg] if (fg) {
                        [mask,map,tileCoverage,offset] var coverage = mask || map ? tileCoverage(mask,map,offset) : 255;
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

unverified proc markLayer(p) uses [editTiles,stackInfo,docTiles] {
    [] var t = 0;
    [t,docTiles] while (t<docTiles()) {
        [editTiles,t,stackInfo,p] editTiles[t] = stackInfo[2492+p] ? 1 : stackInfo[3050+p*2432+t];
        [t] t = t+1;
    }
    [] return 0;
}

unverified proc layerToggle(i) uses [finishStroke,layerSlot,editBegin,markLayer,stackInfo,commitVisibility] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,i] var p = layerSlot(i);
    [p] if (p<0) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [stackInfo,p] stackInfo[14+p] = !stackInfo[14+p];
    [commitVisibility,p] return commitVisibility(p);
}

unverified proc layerSetOpacity(percent) uses [finishStroke,layerSlot,layerActive,editBegin,markLayer,stackInfo,editCommit] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,percent,stackInfo] if (p<0 || percent<0 || percent>100 || percent==stackInfo[26+p]) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [stackInfo,p,percent] stackInfo[26+p] = percent;
    [editCommit] return editCommit(1);
}

unverified proc layerSetMode(mode) uses [finishStroke,layerSlot,layerActive,editBegin,markLayer,stackInfo,editCommit] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,mode,stackInfo] if (p<0 || mode<0 || mode>11 || mode==stackInfo[3002+p]) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [stackInfo,p,mode] stackInfo[3002+p] = mode;
    [editCommit] return editCommit(1);
}

unverified proc layerToggleLock(i) uses [finishStroke,layerSlot,editBegin,stackInfo,editCommit] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,i] var p = layerSlot(i);
    [p,stackInfo] if (p<0 || stackInfo[2492+p] || stackInfo[1202]==p+1) { [] return 0; }
    [editBegin] editBegin(-1);
    [stackInfo,p] stackInfo[3014+p] = !stackInfo[3014+p];
    [editCommit] return editCommit(0);
}

unverified proc layerShift(delta) uses [folderShift,finishStroke,layerActive,layerSlot,stackInfo,editBegin,markLayer,editCommit] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [stackInfo] if (stackInfo[1219]) { [folderShift,delta] return folderShift(0,delta); }
    [delta] if (delta!=1 && delta!= -1) { [] return 0; }
    [layerActive] var from = layerActive();
    [from,delta] var to = from+delta;
    [layerSlot,from] var p = layerSlot(from);
    [layerSlot,to,p] if (p<0 || layerSlot(to)<0) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [stackInfo,from,to] stackInfo[2+from] = stackInfo[2+to];
    [stackInfo,to,p] stackInfo[2+to] = p;
    [stackInfo,to] stackInfo[1] = to;
    [editCommit] return editCommit(1);
}

// Hidden slots can still contain archived pixels after a stack merge.
// Save the slot before recycling it so a single-plane snapshot is enough
// for insert, duplicate, paste, merge or flatten, even after undo.
unverified proc layerInsert() uses [adjustSet,finishStroke,stackInfo,editBegin,clearPlane,layerNameClear] {
    [finishStroke] if (!finishStroke()) { [] return -1; }
    [stackInfo] var n = stackInfo[0];
    [n] if (n<1 || n>=12) { [] return -1; }
    [stackInfo,n] var p = stackInfo[2+n];
    [editBegin,p] editBegin(p);
    [clearPlane,p] clearPlane(p);
    [layerNameClear,p] layerNameClear(p);
    [adjustSet,p] adjustSet(p,0,0,0,0);
    [stackInfo,p] stackInfo[2468+p] = 0;
    [stackInfo,p] stackInfo[2480+p] = 0;
    [stackInfo] var at = stackInfo[1]+1;
    [n] var i = n;
    [i,at] while (i>at) {
        [stackInfo,i] stackInfo[2+i] = stackInfo[1+i];
        [i] i = i-1;
    }
    [stackInfo,p,at] stackInfo[2+at] = p;
    [stackInfo,n] stackInfo[0] = n+1;
    [stackInfo,p,at] stackInfo[1220+p] = stackInfo[1220+stackInfo[1+at]];
    [stackInfo,at] stackInfo[1] = at;
    [stackInfo,p] stackInfo[1207+p] = 0;
    [stackInfo,p] stackInfo[14+p] = 1;
    [stackInfo,p] stackInfo[26+p] = 100;
    [stackInfo,p] stackInfo[3002+p] = 0;
    [stackInfo,p] stackInfo[3014+p] = 0;
    [stackInfo,p] stackInfo[3026+p] = 0;
    [stackInfo,p] stackInfo[3038+p] = 0;
    [p] return p;
}

unverified proc layerAdd() uses [layerInsert,editCommit] {
    [layerInsert,editCommit] return layerInsert()<0 ? 0 : editCommit(0);
}

unverified proc clearPlane(p) uses [markLayer,tileClone,tileReset,planes,blankPlanes,stackInfo,docTiles] {
    [markLayer,p] markLayer(p);
    [tileClone,p,planes,blankPlanes] tileClone(planes[p],blankPlanes[0]);
    [tileReset] tileReset[0] = 1;
    [] var t = 0;
    [t,docTiles] while (t<docTiles()) {
        [stackInfo,p,t] stackInfo[3050+p*2432+t] = 0;
        [t] t = t+1;
    }
    [] return 0;
}

unverified proc layerDelete() uses [folderPrune,finishStroke,stackInfo,layerActive,layerSlot,editBegin,clearPlane,editCommit,detachSource] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [stackInfo] var n = stackInfo[0];
    [n] if (n<=1) { [] return 0; }
    [layerActive] var i = layerActive();
    [layerSlot,i] var p = layerSlot(i);
    [editBegin,p] editBegin(p);
    [clearPlane,p] clearPlane(p);
    [detachSource,p] detachSource(p);
    [stackInfo,p] if (stackInfo[2492+p]) { [stackInfo] stackInfo[2540] = stackInfo[2540]-1; [stackInfo,p] stackInfo[2492+p] = 0; }
    [stackInfo,p] stackInfo[2468+p] = 0;
    [stackInfo,p] stackInfo[2480+p] = 0;
    [p,stackInfo] if (stackInfo[1202]==p+1) { [stackInfo] stackInfo[1202] = 0; }
    [i,n] while (i<n-1) {
        [stackInfo,i] stackInfo[2+i] = stackInfo[3+i];
        [i] i = i+1;
    }
    [stackInfo,n,p] stackInfo[1+n] = p;
    [stackInfo,n] stackInfo[0] = n-1;
    [folderPrune,stackInfo,p] folderPrune(stackInfo[1220+p]);
    [stackInfo,p] stackInfo[1220+p] = 0;
    [stackInfo,n] if (stackInfo[1]>=n-1) { [stackInfo,n] stackInfo[1] = n-2; }
    [editCommit] return editCommit(1);
}

unverified proc paintClear() uses [opacityEditing,finishStroke,layerSlot,layerActive,tileView,load32,editBegin,clearPlane,editCommit,stackInfo,docBytes] {
    [opacityEditing] if (opacityEditing()) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,stackInfo] if (p<0 || stackInfo[2492+p] || stackInfo[1202]==p+1 || stackInfo[3014+p]) { [] return 0; }
    [tileView,p] var dst = tileView(p);
    [] var offset = 0;
    [offset,load32,dst,docBytes] while (offset<docBytes() && !load32(dst,offset)) { [offset] offset = offset+4; }
    [offset,docBytes] if (offset==docBytes()) { [] return 0; }
    [editBegin,p] editBegin(p);
    [clearPlane,p] clearPlane(p);
    [editCommit] return editCommit(1);
}

// Import accepts a full-size opaque image from the raster decoder.
// Its pointer must refer to a separate live allocation for the entire call.
unverified proc layerImport(ptr) uses [opacityEditing,finishStroke,layerSlot,layerActive,planes,copyMem,editBegin,stackInfo,editTiles,editCommit,docBytes,docTiles] {
    [opacityEditing] if (opacityEditing()) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,ptr,planes,stackInfo] if (p<0 || !ptr || ptr==planes[p] || stackInfo[2492+p] || stackInfo[1202]==p+1 || stackInfo[3014+p]) { [] return 0; }
    [editBegin,p] editBegin(p);
    [copyMem,planes,p,ptr,docBytes] copyMem(planes[p],ptr,docBytes());
    [] var t = 0;
    [t,docTiles] while (t<docTiles()) {
        [stackInfo,p,t] stackInfo[3050+2432*p+t] = 2;
        [editTiles,t] editTiles[t] = 1;
        [t] t = t+1;
    }
    [editCommit] return editCommit(1);
}

// These commands keep inactive slot data untouched until a later insert
// explicitly snapshots and clears it. No additional history plane needed.
unverified proc layerDuplicate() uses [swapVerifyLayers,adjustSet,layerSlot,layerActive,layerInsert,tileClone,tileView,planes,stackInfo,editTiles,editCommit,docTiles,copyLayerName] {
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [layerSlot,layerActive] var src = layerSlot(layerActive());
    [src] if (src<0) { [] return 0; }
    [layerInsert] var p = layerInsert();
    [p] if (p<0) { [] return 0; }
    [tileClone,planes,p,src,tileView] tileClone(planes[p],tileView(src));
    [copyLayerName,src,p] copyLayerName(src,p);
    [stackInfo,src] if (stackInfo[2492+src]) {
        [adjustSet,p,stackInfo,src] adjustSet(p,stackInfo[2492+src],stackInfo[2504+src],stackInfo[2516+src],stackInfo[2528+src]);
        [stackInfo] stackInfo[2540] = stackInfo[2540]+1;
    }
    [stackInfo,p,src] stackInfo[2468+p] = stackInfo[2468+src];
    [stackInfo,p,src] stackInfo[2480+p] = stackInfo[2480+src];
    [stackInfo,p,src] stackInfo[1207+p] = stackInfo[1207+src];
    [stackInfo,p,src] stackInfo[14+p] = stackInfo[14+src];
    [stackInfo,p,src] stackInfo[26+p] = stackInfo[26+src];
    [stackInfo,p,src] stackInfo[3002+p] = stackInfo[3002+src];
    [stackInfo,p,src] stackInfo[3014+p] = stackInfo[3014+src];
    [stackInfo,p,src] stackInfo[3026+p] = stackInfo[3026+src];
    [stackInfo,p,src] stackInfo[3038+p] = stackInfo[3038+src];
    [] var t = 0;
    [t,docTiles] while (t<docTiles()) {
        [stackInfo,p,t,src] stackInfo[3050+2432*p+t] = stackInfo[3050+2432*src+t];
        [editTiles,t,stackInfo,p] editTiles[t] = stackInfo[2492+p] ? 1 : stackInfo[3050+2432*p+t];
        [t] t = t+1;
    }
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

unverified proc layerFlatten() uses [swapVerifyLayers,folderReset,finishStroke,stackInfo,editBegin,copyMem,planes,paper,editTiles,editCommit,docBytes,docTiles,flattenedTag] {
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [stackInfo] var p = stackInfo[2];
    [editBegin,p] editBegin(p);
    [copyMem,planes,p,paper,docBytes] copyMem(planes[p],paper[0],docBytes());
    [folderReset] folderReset();
    [] var key = 2468;
    [key] while (key<=2540) { [stackInfo,key] stackInfo[key] = 0; [key] key = key+1; }
    [stackInfo] stackInfo[1202] = 0;
    [stackInfo,p] stackInfo[1207+p] = 0;
    [stackInfo] stackInfo[0] = 1;
    [stackInfo] stackInfo[1] = 0;
    [stackInfo,p] stackInfo[14+p] = 1;
    [stackInfo,p] stackInfo[26+p] = 100;
    [stackInfo,p] stackInfo[3002+p] = 0;
    [stackInfo,p] stackInfo[3014+p] = 0;
    [stackInfo,p] stackInfo[3026+p] = 0;
    [stackInfo,p] stackInfo[3038+p] = 0;
    [] var t = 0;
    [t,docTiles] while (t<docTiles()) {
        [stackInfo,p,t,flattenedTag,planes] stackInfo[3050+2432*p+t] = stackInfo[1206] ? flattenedTag(planes[p],t) : 2;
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

unverified proc layerMergeDown() uses [swapVerifyLayers,finishStroke,layerActive,layerSlot,stackInfo,tileView,editBegin,load32,store32,mergeSample,editTiles,editCommit,hasDependents,docBytes,docTiles] {
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerActive] var at = layerActive();
    [layerSlot,at] var p = layerSlot(at-1);
    [layerSlot,at] var q = layerSlot(at);
    [p,q,stackInfo] if (p<0 || q<0 || stackInfo[2492+p] || stackInfo[2492+q] || stackInfo[1202]==p+1 || stackInfo[1202]==q+1 || !stackInfo[14+p] || !stackInfo[14+q] || stackInfo[3002+p] ||
        stackInfo[3002+q] || stackInfo[3014+p] || stackInfo[3014+q] ||
        stackInfo[3026+p] || stackInfo[3026+q] || stackInfo[2468+p] || stackInfo[2468+q] ||
        stackInfo[3038+p]!=stackInfo[3038+q] || stackInfo[1220+p]!=stackInfo[1220+q]) { [] return 0; }
    [hasDependents,p,q] if (hasDependents(p) || hasDependents(q)) { [] return 0; }
    [editBegin,p] editBegin(p);
    [tileView,p] var dst = tileView(p);
    [tileView,q] var src = tileView(q);
    [stackInfo,p] var opL = stackInfo[26+p];
    [stackInfo,q] var opU = stackInfo[26+q];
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
        [stackInfo,p,q,t] var used = stackInfo[3050+2432*p+t] || stackInfo[3050+2432*q+t];
        [stackInfo,p,t,used] stackInfo[3050+2432*p+t] = used ? 1 : 0;
        [editTiles,t,used] editTiles[t] = used;
        [t] t = t+1;
    }
    [stackInfo,p] stackInfo[26+p] = 100;
    [stackInfo] var n = stackInfo[0]-1;
    [stackInfo,at] stackInfo[1] = at-1;
    [at,n] while (at<n) {
        [stackInfo,at] stackInfo[2+at] = stackInfo[3+at];
        [at] at = at+1;
    }
    [stackInfo,n,q] stackInfo[2+n] = q;
    [stackInfo,n] stackInfo[0] = n;
    [editCommit] return editCommit(1);
}

unverified proc layerMask(i) uses [layerSlot,stackInfo] {
    [layerSlot,i] var p = layerSlot(i);
    [p,stackInfo] if (p<0 || !stackInfo[3026+p]) { [] return 0; }
    [] var k = 0;
    [k,stackInfo] while (k<stackInfo[0]) {
        [stackInfo,k,p] if (stackInfo[2+k]+1==stackInfo[3026+p]) { [k] return k+1; }
        [k] k = k+1;
    }
    [] return 0;
}
unverified proc hasDependents(p) uses [stackInfo] {
    [] var k = 0;
    [k] while (k<12) {
        [stackInfo,k,p] if (stackInfo[1232+6*k] && stackInfo[1237+6*k]==p+1) { [] return 1; }
        [k] k = k+1;
    }
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [stackInfo,i,p] if (stackInfo[3026+stackInfo[2+i]]==p+1) { [] return 1; }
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
unverified proc detachSource(p) uses [stackInfo,markStack] {
    [] var k = 0;
    [k] while (k<12) {
        [stackInfo,k,p] if (stackInfo[1232+6*k] && stackInfo[1237+6*k]==p+1) {
            [stackInfo,k] stackInfo[1237+6*k] = 0;
            [markStack] markStack();
        }
        [k] k = k+1;
    }
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [stackInfo,i] var ref = 3026+stackInfo[2+i];
        [stackInfo,ref,p] if (stackInfo[ref]==p+1) {
            [stackInfo,ref] stackInfo[ref] = 0;
            [markStack] markStack();
        }
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc bindMask(index) uses [finishStroke,layerSlot,layerActive,stackInfo,markLayer,editBegin,editCommit] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [layerSlot,index] var src = layerSlot(index);
    [p,src,index,stackInfo] if (p<0 || src==p || (src>=0 && stackInfo[2492+src]) || (src<0 && index!= -1) || stackInfo[3026+p]==src+1) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [stackInfo,p,src] stackInfo[3026+p] = src+1;
    [editCommit] return editCommit(1);
}
unverified proc layerGroup(i) uses [layerSlot,stackInfo] {
    [layerSlot,i] var p = layerSlot(i);
    [p,stackInfo] return p<0 ? 0 : stackInfo[3038+p];
}
unverified proc assignGroup(id) uses [layerSlot,layerActive,stackInfo,finishStroke,editBegin,editCommit] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,id,stackInfo] if (p<0 || id<0 || id>3 || stackInfo[3038+p]==id) { [] return 0; }
    [editBegin] editBegin(-1);
    [stackInfo,p,id] stackInfo[3038+p] = id;
    [editCommit] return editCommit(0);
}
unverified proc toggleGroup() uses [finishStroke,layerGroup,layerActive,layerVisible,editBegin,stackInfo,markStack,editCommit] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerGroup,layerActive] var id = layerGroup(layerActive());
    [id] if (!id) { [] return 0; }
    [layerVisible,layerActive] var show = !layerVisible(layerActive());
    [editBegin] editBegin(-1);
    [] var i = 0;
    [stackInfo,i] while (i<stackInfo[0]) {
        [layerGroup,i,id] if (layerGroup(i)==id) {
            [stackInfo,i,show] stackInfo[14+stackInfo[2+i]] = show;
        }
        [i] i = i+1;
    }
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
