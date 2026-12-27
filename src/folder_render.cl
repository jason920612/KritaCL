// A group is isolated from its backdrop. Children paint onto transparent
// black, then the completed group is blended exactly once into its parent.
// Compile at most 12 paint or filter leaves and 12 group composites.
// The same sequence drives the screen, live brush strokes and 16-bit output.
//
// Each step: slot + 1 for paint, -(slot + 1) for a filter, 13..24 for a
// completed group. Subsequent fields are the destination ID
// (zero for paper), opacity, blend mode, physical mask slot + 1,
// and the enabled byte map. Group results have no attached byte map.
buffer folderOps[144];
buffer folderStop[13];
buffer folderKeep[12];
buffer folderInk[13];
buffer folderStroke[3]; // cached pen epoch, tile, instruction limit

unverified proc folderContribution(p,tile) uses [stackInfo] {
    [stackInfo,p,tile] if (!stackInfo[14+p] || !stackInfo[26+p] ||
        (tile>=0 && !stackInfo[2492+p] && !stackInfo[3050+2432*p+tile])) { [] return 0; }
    [stackInfo,p] var id = stackInfo[1220+p];
    [] var hops = 0;
    [id] while (id) {
        [id,hops] if (id<1 || id>12 || hops>=12) { [] return 0; }
        [id] var base = 1232+6*(id-1);
        [stackInfo,base] if (!stackInfo[base] || !stackInfo[base+2] || !stackInfo[base+3]) { [] return 0; }
        [stackInfo,base] id = stackInfo[base+1];
        [hops] hops = hops+1;
    }
    [] return 1;
}

// A skipped leaf cannot keep a group open. Close immediately after the
// highest contributing leaf, including any ancestors ending at that leaf.
// Tile -1 includes the whole image and never relies on 8-bit occupancy.
unverified proc folderPlan(tile) uses [stackInfo,folderOps,folderStop,folderKeep,folderContribution,folderStroke,renderMaskMap] {
    [folderStroke] folderStroke[0] = 0;
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [stackInfo,i] var slot = stackInfo[2+i];
        [folderKeep,i,folderContribution,slot,tile] folderKeep[i] = folderContribution(slot,tile);
        [folderKeep,i] if (folderKeep[i]) {
            [stackInfo,slot] var group = stackInfo[1220+slot];
            [group] while (group) {
                [folderStop,group,i] folderStop[group] = i;
                [stackInfo,group] group = stackInfo[1233+6*(group-1)];
            }
        }
        [i] i = i+1;
    }
    [] var end = 0;
    [] i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [folderKeep,i] if (folderKeep[i]) {
            [stackInfo,i] var p = stackInfo[2+i];
            [stackInfo,p] var id = stackInfo[1220+p];
            [folderOps,end,p,stackInfo] folderOps[end] = stackInfo[2492+p] ? -1-p : p+1;
            [folderOps,end,id] folderOps[end+1] = id;
            [folderOps,end,stackInfo,p] folderOps[end+2] = stackInfo[26+p];
            [folderOps,end,stackInfo,p] folderOps[end+3] = stackInfo[3002+p];
            [folderOps,end,stackInfo,p] folderOps[end+4] = stackInfo[3026+p];
            [folderOps,end,renderMaskMap,p] folderOps[end+5] = renderMaskMap(p);
            [end] end = end+6;
            [id,folderStop,i] while (id && folderStop[id]==i) {
                [id] var base = 1232+6*(id-1);
                [folderOps,end,id] folderOps[end] = 12+id;
                [folderOps,end,stackInfo,base] folderOps[end+1] = stackInfo[base+1];
                [folderOps,end,stackInfo,base] folderOps[end+2] = stackInfo[base+2];
                [folderOps,end,stackInfo,base] folderOps[end+3] = stackInfo[base+4];
                [folderOps,end,stackInfo,base] folderOps[end+4] = stackInfo[base+5];
                [folderOps,end] folderOps[end+5] = 0;
                [end] end = end+6;
                [stackInfo,base] id = stackInfo[base+1];
            }
        }
        [i] i = i+1;
    }
    [end] return end;
}

// A filter has no paint tiles. It affects only the immediate parent.
unverified proc folderAdjust(pos,i,key) uses [folderOps,planes,folderInk,adjustSample] {
    [folderOps,i] var id = folderOps[i+1];
    [folderInk,id] if (!folderInk[id]) { [] return 0; }
    [folderOps,i] var source = folderOps[i+4];
    [folderInk,id,adjustSample,key,pos,folderOps,i,source,planes]
        folderInk[id] = adjustSample(-key-1,folderInk[id],pos,folderOps[i+2],source ? planes[source-1] : 0,folderOps[i+5]);
    [] return 1;
}

unverified proc folderSample(pos,end) uses [stackInfo,folderOps,folderInk,load32,planes,transparentOver,renderCoverage,layerBlend,folderAdjust] {
    [folderInk,stackInfo] folderInk[0] = stackInfo[1206] ? 0 : 4294967295;
    [] var i = 0;
    [i,end] while (i<end) {
        [folderOps,i] var key = folderOps[i];
        [key] if (key<0) {
            [folderAdjust,pos,i,key] folderAdjust(pos,i,key);
        } else {
            // Each touched group is consumed once, leaving a zero accumulator
            // ready for the next pixel, even if every child was transparent.
            [key,load32,planes,pos,folderInk] var fg = key<=12 ? load32(planes[key-1],pos) : folderInk[key-12];
            [key] if (key>12) { [folderInk,key] folderInk[key-12] = 0; }
            [fg] if (fg) {
                [folderOps,i] var id = folderOps[i+1];
                [folderOps,i] var pct = folderOps[i+2];
                [folderOps,i] var mode = folderOps[i+3];
                [folderOps,i] var source = folderOps[i+4];
                [source,planes] var mask = source ? planes[source-1] : 0;
                [folderOps,i] var map = folderOps[i+5];
                [mask,map,renderCoverage,pos] var coverage = mask || map ? renderCoverage(mask,map,pos) : 255;
                [id] if (id) {
                    [folderInk,id,transparentOver,fg,pct,coverage,mode]
                        folderInk[id] = transparentOver(folderInk[id],fg,pct*coverage,mode);
                } else {
                    [folderInk,layerBlend,fg,pct,mode,coverage]
                        folderInk[0] = layerBlend(folderInk[0],fg,pct,mode,coverage);
                }
            }
        }
        [i] i = i+6;
    }
    [folderInk] return folderInk[0];
}

// Metadata stays fixed while the pen is down. The brush sets occupancy
// before calling this function, including the first mark on a blank tile.
unverified proc folderPixel(pos,tile) uses [pen,folderStroke,folderPlan,folderSample] {
    [pen,folderStroke,tile] if (!pen[0] || !folderStroke[0] || folderStroke[0]!=pen[7] || folderStroke[1]!=tile) {
        [folderStroke,folderPlan,tile] folderStroke[2] = folderPlan(tile);
        [folderStroke,pen] folderStroke[0] = pen[0] ? pen[7] : 0;
        [folderStroke,tile] folderStroke[1] = tile;
    }
    [folderSample,pos,folderStroke] return folderSample(pos,folderStroke[2]);
}

unverified proc folderTile(tile) uses [folderPlan,docColumns,docWidth,docHeight,tileEnd,paper,blankPlanes,stackInfo,copyMem,store32,folderSample] {
    [folderPlan,tile] var end = folderPlan(tile);
    [docWidth] var width = docWidth();
    [tile,docColumns] var left = tile%docColumns()*64;
    [tile,docColumns] var y = tile/docColumns()*64;
    [tileEnd,left,width] var right = tileEnd(left,width);
    [tileEnd,y,docHeight] var bottom = tileEnd(y,docHeight());
    [paper] var dst = paper[0];
    [blankPlanes,stackInfo] var base = blankPlanes[1-stackInfo[1206]];
    [y,bottom] while (y<bottom) {
        [y,width,left] var pos = (y*width+left)*4;
        [y,width,right] var limit = (y*width+right)*4;
        [end] if (!end) {
            [copyMem,dst,pos,base,limit] copyMem(dst+pos,base+pos,limit-pos);
        } else {
            [pos,limit] while (pos<limit) {
                [store32,dst,pos,folderSample,end] store32(dst,pos,folderSample(pos,end));
                [pos] pos = pos+4;
            }
        }
        [y] y = y+1;
    }
    [] return 0;
}
