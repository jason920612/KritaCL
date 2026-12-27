// Drag capture belongs to state[10]==9. The layout stays unchanged while
// tracking. A release commits one move, a click folds the panel, and Esc,
// focus loss or a drop outside both columns abandons the operation.
// id, press X/Y, latest X/Y, exceeded threshold, close button
buffer dockDrag[7];

unverified proc cancelDock() uses [state] {
    [state] if (state[10]!=9) { [] return 0; }
    [state] state[10] = 0;
    [] return 1;
}
unverified proc dockBegin(x,y,w,h) uses [state,blendPopup,popupOpen,dockAt,dockY,dockX,dockFolded,dockDrag] {
    [state,blendPopup,popupOpen] if (state[10] || state[14] || blendPopup[0] || popupOpen()) { [] return 0; }
    [dockAt,x,y,w,h] var id = dockAt(x,y,w,h);
    [id] if (id<0) { [] return 0; }
    [x,dockX,id,w] var sx = x-dockX(id,w);
    [y,dockY,id,h] var sy = y-dockY(id,h);
    [dockFolded,id] var folded = dockFolded(id);
    [folded,id,sx,sy,h] if (!folded && (sx>=(id==1 ? 20 : !id ? 60 : 55) ||
        sy>=(!id ? 36 : id==1 ? (h<650 ? 20 : 28) : 30))) { [] return 0; }
    [dockDrag,id] dockDrag[0] = id;
    [dockDrag,x] dockDrag[1] = x;
    [dockDrag,y] dockDrag[2] = y;
    [dockDrag,x] dockDrag[3] = x;
    [dockDrag,y] dockDrag[4] = y;
    [dockDrag] dockDrag[5] = 0;
    [dockDrag,folded,sx] dockDrag[6] = folded && sx>=210;
    [state] state[10] = 9;
    [] return 1;
}
unverified proc dockTarget(w,h) uses [dockDrag] {
    [dockDrag] var x = dockDrag[3];
    [dockDrag] var y = dockDrag[4];
    [x,y,w,h] if (x<0 || x>=w || y<56 || y>=h-26) { [] return -1; }
    [x,w] return x<300 ? 1 : x>=w-248 ? 0 : -1;
}
// Each destination midpoint splits the drop area into before and after.
// Ignore the source panel. Its placeholder is left visible until release.
unverified proc dockBefore(side,h) uses [dockDrag,dockSide,dockShown,dockY,dockHeight] {
    [] var before = -1;
    [h] var best = h;
    [] var i = 0;
    [i] while (i<3) {
        [i,dockDrag,dockSide,side,dockShown] if (i!=dockDrag[0] && dockSide(i)==side && dockShown(i)) {
            [dockY,i,h] var top = dockY(i,h);
            [dockDrag,top,dockHeight,i,h,best] if (dockDrag[4]<top+dockHeight(i,h)/2 && top<best) {
                [i] before = i;
                [top] best = top;
            }
        }
        [i] i = i+1;
    }
    [before] return before;
}
unverified proc dockFinish(w,h) uses [dockDrag,dockLeft,dockRight,dockToggle,dockFold,dockTarget,dockBefore,dockMove,dockReframe,state,dockAt,dockX] {
    [state] state[10] = 0;
    [dockDrag] var id = dockDrag[0];
    [dockLeft] var left = dockLeft();
    [dockRight] var right = dockRight();
    [dockDrag] if (!dockDrag[5]) {
        [dockAt,dockDrag,w,h,id] if (dockAt(dockDrag[3],dockDrag[4],w,h)!=id) { [] return 1; }
        [dockDrag] if (dockDrag[6]) {
            [dockDrag,dockX,id,w] if (dockDrag[3]<dockX(id,w)+210) { [] return 1; }
            [dockToggle,id] dockToggle(id);
        } else { [dockFold,id] dockFold(id); }
    } else {
        [dockTarget,w,h] var side = dockTarget(w,h);
        [side,dockDrag] if (side<0 || dockDrag[6]) { [] return 1; }
        [dockMove,id,side,dockBefore,h] dockMove(id,side,dockBefore(side,h));
    }
    [state] state[17] = 0;
    [dockReframe,w,h,left,right] return dockReframe(w,h,left,right);
}
unverified proc dockGesture(kind,x,y,w,h) uses [dockBegin,state,dockDrag,cancelDock,dockFinish] {
    [state] if (state[10]!=9) {
        [kind,dockBegin,x,y,w,h] return kind==1 && dockBegin(x,y,w,h);
    }
    [kind] if (kind!=6 && kind!=2) { [cancelDock] return cancelDock(); }
    [dockDrag,x] var dx = x-dockDrag[1];
    [dockDrag,y] var dy = y-dockDrag[2];
    [dockDrag,x] dockDrag[3] = x;
    [dockDrag,y] dockDrag[4] = y;
    [dx,dy] if (dx*dx+dy*dy>=25) { [dockDrag] dockDrag[5] = 1; }
    [kind] if (kind==2) { [dockFinish,w,h] return dockFinish(w,h); }
    [] return 2;
}

// This pass is composited over the artwork so the insertion cue remains
// visible even on the side which does not yet have a dock.
unverified proc drawDockDrag(w,h) uses [dockDrag,dockTarget,dockBefore,dockY,dockHeight,dockSide,dockShown,uiClamp,rect,uiRound,label,dockTitle,english,tr] {
    [dockDrag] if (!dockDrag[5] || dockDrag[6]) { [] return 0; }
    [dockTarget,w,h] var side = dockTarget(w,h);
    [side] if (side>=0) {
        [side,w] var edge = side ? 52 : w-248;
        [dockBefore,side,h] var before = dockBefore(side,h);
        [] var rail = 56;
        [before] if (before>=0) { [dockY,before,h] rail = dockY(before,h); }
        else {
            [] var i = 0;
            [i] while (i<3) {
                [dockSide,i,side,dockShown,dockDrag] if (dockSide(i)==side && dockShown(i) && i!=dockDrag[0]) {
                    [dockY,i,h,dockHeight] var end = dockY(i,h)+dockHeight(i,h);
                    [end,rail] if (end>rail) { [end] rail = end; }
                }
                [i] i = i+1;
            }
        }
        [uiClamp,rail,h] rail = uiClamp(rail-2,56,h-30);
        [rect,edge,rail] rect(edge+3,rail,242,4,7715308);
        [rect,edge,rail] rect(edge+3,rail+1,242,1,16777215);
    }
    [uiClamp,dockDrag,w] var px = uiClamp(dockDrag[3]-71,6,w-148);
    [uiClamp,dockDrag,h] var py = uiClamp(dockDrag[4]+14,60,h-62);
    [uiRound,px,py,side] uiRound(px,py,142,30,side<0 ? 6448746 : 7715308);
    [uiRound,px,py] uiRound(px+1,py+1,140,28,1710877);
    [label,px,py,dockTitle,dockDrag] label(px+12,py+6,14,16053750,dockTitle(dockDrag[0]));
    [label,px,py,side,english,tr] label(px+(english() ? 67 : 52),py+7,english() ? 11 : 12,side<0 ? 12041670 : 7715308,
        side<0 ? tr("移至左或右側","Drag to edge") : side ? tr("停靠在左側","Dock left") : tr("停靠在右側","Dock right"));
    [] return 1;
}
