// A group is isolated from its backdrop. Children paint onto transparent
// black, then the completed group is blended exactly once into its parent.
// Reserve six words each for at most one leaf and one group per slot.
// The same sequence drives the screen, live brush strokes and 16-bit output.
//
// Each step: slot + 1 for paint, -(slot + 1) for a filter, capacity + ID for a
// completed group. Subsequent fields are the destination ID
// (zero for paper), opacity, blend mode, physical mask slot + 1,
// and a byte map or negative ordered mask list, including for groups.
buffer folderStroke[3]; // cached pen epoch, tile, instruction limit

unverified proc folderContribution(p,tile) uses [slotVisible,slotOpacity,slotFilter,slotTag,slotParent,layerCapacity,recordWord,cloneLayerOccupies] {
    [p,tile,slotVisible,slotOpacity,slotFilter,slotTag,cloneLayerOccupies] if (!slotVisible(p) || !slotOpacity(p) ||
        (tile>=0 && !slotFilter(p) && !slotTag(p,tile) && !cloneLayerOccupies(p,tile))) { [] return 0; }
    [p,slotParent] var id = slotParent(p);
    [] var hops = 0;
    [id] while (id) {
        [id,hops,layerCapacity] if (id<1 || id>layerCapacity() || hops>=layerCapacity()) { [] return 0; }
        [id] var base = 224*(id-1)+114;
        [base,recordWord] if (!recordWord(base) || !recordWord(base+2) || !recordWord(base+3)) { [] return 0; }
        [base,recordWord] id = recordWord(base+1);
        [hops] hops = hops+1;
    }
    [] return 1;
}

// A skipped leaf cannot keep a group open. Close immediately after the
// highest contributing leaf, including any ancestors ending at that leaf.
// Tile -1 includes the whole image and never relies on 8-bit occupancy.
unverified proc folderPlan(tile) uses [stackInfo,folderContribution,folderStroke,renderMaskMap,orderSlot,putRenderKeep,renderKeep,slotParent,putRenderStop,recordWord,putRenderOp,slotFilter,slotOpacity,slotMode,slotLink,renderStop,layerCapacity,matteList] {
    [folderStroke] folderStroke[0] = 0;
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [i,orderSlot] var slot = orderSlot(i);
        [i,folderContribution,slot,tile,putRenderKeep] putRenderKeep(i,folderContribution(slot,tile));
        [i,renderKeep] if (renderKeep(i)) {
            [slot,slotParent] var group = slotParent(slot);
            [group] while (group) {
                [group,i,putRenderStop] putRenderStop(group,i);
                [group,recordWord] group = recordWord(224*(group-1)+115);
            }
        }
        [i] i = i+1;
    }
    [] var end = 0;
    [] i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [i,renderKeep] if (renderKeep(i)) {
            [i,orderSlot] var p = orderSlot(i);
            [p,slotParent] var id = slotParent(p);
            [end,p,putRenderOp,slotFilter] putRenderOp(end,slotFilter(p) ? -1-p : p+1);
            [end,id,putRenderOp] putRenderOp(end+1,id);
            [end,p,putRenderOp,slotOpacity] putRenderOp(end+2,slotOpacity(p));
            [end,p,putRenderOp,slotMode] putRenderOp(end+3,slotMode(p));
            [end,p,putRenderOp,slotLink] putRenderOp(end+4,slotLink(p));
            [end,renderMaskMap,p,putRenderOp] putRenderOp(end+5,renderMaskMap(p));
            [end] end = end+6;
            [id,i,renderStop] while (id && renderStop(id)==i) {
                [id] var base = 224*(id-1)+114;
                [end,id,putRenderOp,layerCapacity] putRenderOp(end,layerCapacity()+id);
                [end,base,putRenderOp,recordWord] putRenderOp(end+1,recordWord(base+1));
                [end,base,putRenderOp,recordWord] putRenderOp(end+2,recordWord(base+2));
                [end,base,putRenderOp,recordWord] putRenderOp(end+3,recordWord(base+4));
                [end,base,putRenderOp,recordWord] putRenderOp(end+4,recordWord(base+5));
                [end,putRenderOp,matteList,id] putRenderOp(end+5,-matteList(-id));
                [end] end = end+6;
                [base,recordWord] id = recordWord(base+1);
            }
        }
        [i] i = i+1;
    }
    [end] return end;
}

// A filter has no paint tiles. It affects only the immediate parent.
unverified proc folderAdjust(pos,i,key) uses [tileView,adjustSample,renderOp,renderInk,putRenderInk] {
    [i,renderOp] var id = renderOp(i+1);
    [id,renderInk] if (!renderInk(id)) { [] return 0; }
    [i,renderOp] var source = renderOp(i+4);
    [id,adjustSample,key,pos,i,source,tileView,putRenderInk,renderInk,renderOp]
        putRenderInk(id,adjustSample(-key-1,renderInk(id),pos,renderOp(i+2),source ? tileView(source-1) : 0,renderOp(i+5)));
    [] return 1;
}

unverified proc folderSample(pos,end) uses [stackInfo,tilePixel,transparentOver,tileCoverage,layerBlend,folderAdjust,putRenderInk,renderOp,layerCapacity,renderInk,matteColor,mattePivot,matteProjected,cloneLayerCount,cloneLayerKind,cloneLayerPixel] {
    [stackInfo,putRenderInk] putRenderInk(0,stackInfo[6] ? 0 : 4294967295);
    [] var i = 0;
    [i,end] while (i<end) {
        [i,renderOp] var key = renderOp(i);
        [key] if (key<0) {
            [folderAdjust,pos,i,key] folderAdjust(pos,i,key);
        } else {
            // Each touched group is consumed once, leaving a zero accumulator
            // ready for the next pixel, even if every child was transparent.
            [renderOp,i] var map = renderOp(i+5);
            [key,layerCapacity,map,mattePivot] var pivot = key<=layerCapacity() && map<0 ? mattePivot(-map) : 0;
            [key,layerCapacity,renderInk,pivot,matteProjected,pos,tilePixel,cloneLayerCount,cloneLayerKind,cloneLayerPixel] var fg = key>layerCapacity() ? renderInk(key-layerCapacity()) :
                pivot ? matteProjected(key-1,pos/4,pivot) : cloneLayerCount() && cloneLayerKind(key-1) ? cloneLayerPixel(key-1,pos) : tilePixel(key-1,pos);
            [key,layerCapacity] if (key>layerCapacity()) { [key,putRenderInk,layerCapacity] putRenderInk(key-layerCapacity(),0); }
            [map,pivot] if (map<0 && !pivot) { [matteColor,fg,map,pos] fg = matteColor(fg,-map,pos/4); }
            [fg] if (fg) {
                [i,renderOp] var id = renderOp(i+1);
                [i,renderOp] var pct = renderOp(i+2);
                [i,renderOp] var mode = renderOp(i+3);
                [i,renderOp] var source = renderOp(i+4);
                [source,map,tileCoverage,pos] var coverage = source || map>0 ? tileCoverage(source,map,pos) : 255;
                [id] if (id) {
                    [id,transparentOver,fg,pct,coverage,mode,putRenderInk,renderInk]
                        putRenderInk(id,transparentOver(renderInk(id),fg,pct*coverage,mode));
                } else {
                    [layerBlend,fg,pct,mode,coverage,putRenderInk,renderInk]
                        putRenderInk(0,layerBlend(renderInk(0),fg,pct,mode,coverage));
                }
            }
        }
        [i] i = i+6;
    }
    [renderInk] return renderInk(0);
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
    [blankPlanes,stackInfo] var base = blankPlanes[1-stackInfo[6]];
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
