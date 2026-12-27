// J starts a path. Commit every completed segment so saving, recovery and
// undo see the same drawing as the user. A lone first anchor is only a guide.
// 0..3 first node, 4 extending, 5..7 focused node + 1, item + 1, version,
// 8 pointer modifiers, 9 hover point + 1, 10..16 capture, 17 seed version.
buffer bezier[18];

unverified proc curveReset() uses [bezier] {
    [] var k = 0;
    [k] while (k<18) {
        [bezier,k] bezier[k] = 0;
        [k] k = k+1;
    }
    [] return 1;
}

unverified proc curveFocus(j) uses [bezier,vectorSelected,vectorState] {
    [bezier,j] bezier[5] = j+1;
    [bezier,vectorSelected] bezier[6] = vectorSelected()+1;
    [bezier,vectorState] bezier[7] = vectorState[2];
    [] return 1;
}
unverified proc curveNode() uses [bezier,vectorSelected,vectorState,pathCount] {
    [vectorSelected] var i = vectorSelected();
    [bezier,i,vectorState,pathCount] return bezier[6]==i+1 && bezier[7]==vectorState[2] &&
        bezier[5]<=pathCount(i) ? bezier[5]-1 : -1;
}
unverified proc curveDrawing() uses [state] {
    [state] return state[19] && (state[3]==12 || state[13]==13);
}
unverified proc curveItem() uses [curveDrawing,bezier,vectorSelected,vectorGet,vectorState,pathCount,vectorEditing] {
    [vectorSelected] var i = vectorSelected();
    [curveDrawing] if (curveDrawing()) {
        [bezier,vectorState,i,vectorGet] return bezier[4] && bezier[6]==i+1 && bezier[7]==vectorState[2] && vectorGet(i,0)==20 ? i : -1;
    }
    [vectorEditing,pathCount,i] return vectorEditing() && pathCount(i) ? i : -1;
}
unverified proc curveActive() uses [curveDrawing,curveItem] {
    [curveDrawing,curveItem] return curveDrawing() || curveItem()>=0;
}
unverified proc curveSize() uses [curveItem,pathCount,bezier,curveDrawing,vectorState] {
    [curveItem] var i = curveItem();
    [i,pathCount,curveDrawing,bezier,vectorState] return i>=0 ? pathCount(i) : curveDrawing() && bezier[0] && bezier[17]==vectorState[2];
}
unverified proc curveStopDrag() uses [state,bezier] {
    [bezier] var hover = bezier[9];
    [bezier] bezier[9] = 0;
    [state] if (state[10]==10 || state[10]==11) {
        [state] state[10] = 0;
        [] return 1;
    }
    [hover] return hover ? 2 : 0;
}

unverified proc curveStart(extend) uses [opacityEditing,vectorSelected,vectorGet,pathCount,curveReset,paintUp,vectorReadStyle,vectorSelect,state,curveFocus,bezier,dismissPickers] {
    [vectorSelected] var i = vectorSelected();
    [opacityEditing,extend,vectorGet,i,pathCount] if (opacityEditing() || (extend && (vectorGet(i,0)!=20 || pathCount(i)>=64))) { [] return 0; }
    [paintUp] paintUp();
    [dismissPickers] dismissPickers();
    [curveReset] curveReset();
    [state] state[19] = 1;
    [state] state[10] = 0;
    [state] state[13] = 0;
    [state] state[3] = 12;
    [state] if (!state[2]) { [state] state[2] = 1; }
    [extend] if (extend) {
        [vectorReadStyle] vectorReadStyle();
        [bezier] bezier[4] = 1;
        [curveFocus,pathCount,i] curveFocus(pathCount(i)-1);
    } else {
        [vectorSelect] vectorSelect(-1);
    }
    [] return 1;
}

unverified proc curveFinish() uses [curveItem,curveFinishAt] {
    [curveFinishAt,curveItem] return curveFinishAt(curveItem());
}
unverified proc curveFinishAt(i) uses [curveReset,enterVectorEdit,vectorSelect,vectorReadStyle,curveFocus,pathCount] {
    [curveReset] curveReset();
    [enterVectorEdit] enterVectorEdit();
    [vectorSelect,i] vectorSelect(i);
    [i] if (i>=0) {
        [vectorReadStyle] vectorReadStyle();
        [curveFocus,pathCount,i] curveFocus(pathCount(i)-1);
    }
    [] return 1;
}

unverified proc curveOffset(p,dx,dy) uses [pathPoint,pathX,pathY,uiClamp] {
    [pathPoint,pathX,pathY,p,dx,dy,uiClamp] return pathPoint(uiClamp(pathX(p)+dx,-16384,16383),uiClamp(pathY(p)+dy,-16384,16383));
}
unverified proc curveMid(a,b) uses [pathPoint,pathX,pathY,viewRound] {
    [pathPoint,pathX,pathY,viewRound,a,b] return pathPoint(viewRound(pathX(a)+pathX(b),2),viewRound(pathY(a)+pathY(b),2));
}

// Combine the original integer controls before rounding. This keeps
// the new middle point within half a pixel per axis of the original.
unverified proc curveQuarter(a,b,c) uses [pathPoint,pathX,pathY,viewRound] {
    [pathPoint,pathX,pathY,viewRound,a,b,c] return pathPoint(viewRound(pathX(a)+2*pathX(b)+pathX(c),4),
        viewRound(pathY(a)+2*pathY(b)+pathY(c),4));
}
unverified proc curveHalf(a,b,c,d) uses [pathPoint,pathX,pathY,viewRound] {
    [pathPoint,pathX,pathY,viewRound,a,b,c,d] return pathPoint(viewRound(pathX(a)+3*(pathX(b)+pathX(c))+pathX(d),8),
        viewRound(pathY(a)+3*(pathY(b)+pathY(c))+pathY(d),8));
}

// Subdivide a cubic at t = 1/2 using de Casteljau, including the closing
// segment. Only the two adjacent tangents change. Round at pixel centers.
unverified proc curveDivide(j,closed) uses [pathWork,curveMid,curveQuarter,curveHalf] {
    [pathWork] var n = pathWork[0];
    [n,j,closed] if (n>=64 || j<0 || j>=n-1+closed) { [] return 0; }
    [j] var a = 1+j*3;
    [j,n] var b = 1+((j+1)%n)*3;
    [curveMid,pathWork,a] var p = curveMid(pathWork[a],pathWork[a+2]);
    [curveQuarter,pathWork,a,b] var s = curveQuarter(pathWork[a],pathWork[a+2],pathWork[b+1]);
    [curveQuarter,pathWork,a,b] var t = curveQuarter(pathWork[a+2],pathWork[b+1],pathWork[b]);
    [curveHalf,pathWork,a,b] var center = curveHalf(pathWork[a],pathWork[a+2],pathWork[b+1],pathWork[b]);
    [curveMid,pathWork,b] var r = curveMid(pathWork[b+1],pathWork[b]);
    [pathWork,a,p] pathWork[a+2] = p;
    [pathWork,b,r] pathWork[b+1] = r;
    [n] var k = 3*n;
    [k,a] while (k>a+2) {
        [pathWork,k] pathWork[k+3] = pathWork[k];
        [k] k = k-1;
    }
    [pathWork,a,center] pathWork[a+3] = center;
    [pathWork,a,s] pathWork[a+4] = s;
    [pathWork,a,t] pathWork[a+5] = t;
    [pathWork,n] pathWork[0] = n+1;
    [] return 1;
}

unverified proc curveAction(op) uses [curveFinishAt,curveStart,curveActive,curveDrawing,curveFinish,curveStopDrag,curveItem,curveNode,curveFocus,vectorGet,state,pathRead,pathWork,pathX,pathY,curveOffset,curveDivide,pathCommit,vectorReadStyle] {
    [op] if (!op || op==3) { [curveStart,op] return curveStart(op==3); }
    [curveActive] if (!curveActive()) { [] return 0; }
    [curveStopDrag] curveStopDrag();
    [op] if (op==1) { [curveFinish] return curveFinish(); }
    [curveItem] var i = curveItem();
    [i,pathRead] if (i<0 || !pathRead(i)) { [] return 0; }
    [vectorGet,i] var kind = vectorGet(i,0);
    [vectorGet,i] var radius = vectorGet(i,5);
    [curveDrawing] var drawing = curveDrawing();
    [pathWork] var n = pathWork[0];
    [curveNode] var j = curveNode();
    [op] if (op==8 || op==9) {
        [curveFocus,op,j,n] return curveFocus(j<0 ? (op==8 ? n-1 : 0) : (j+(op==8 ? n-1 : 1))%n);
    }
    [op] if (op==2) {
        [kind] kind = kind==20 ? 21 : 20;
        [radius,drawing,state,kind] radius = kind==21 && drawing ?
            (state[15] ? 0 : radius>100 && state[0]==100 ? radius : state[0]) : radius ? radius : state[0];
    } else {
        [j] if (j<0) { [] return 0; }
        [j] var k = 1+3*j;
        [op] if (op==4) {
            [j,n,kind] if (j==n-1 && kind==20) { [j] j = j-1; }
            [curveDivide,j,kind] if (!curveDivide(j,kind==21)) { [] return 0; }
            [j] j = j+1;
        } else {
            [op] if (op==7) {
                [n] if (n<=2) { [] return 0; }
                [k,n] while (k<=3*(n-1)) {
                    [pathWork,k] pathWork[k] = pathWork[k+3];
                    [k] k = k+1;
                }
                [pathWork,n] pathWork[0] = n-1;
                [j,n] if (j==n-1) { [j] j = j-1; }
            } else {
                [op] if (op!=5 && op!=6) { [] return 0; }
                [pathWork,k] var center = pathWork[k];
                [pathWork,j,n,kind,center] var left = !j && kind==20 ? center : pathWork[1+3*((j+n-1)%n)];
                [pathWork,j,n,kind,center] var right = j==n-1 && kind==20 ? center : pathWork[1+3*((j+1)%n)];
                [left,center,right] var d = left==center || right==center ? 3 : 6;
                [left,right,op,pathX,d] var dx = op==5 ? (pathX(right)-pathX(left))/d : 0;
                [left,right,op,pathY,d] var dy = op==5 ? (pathY(right)-pathY(left))/d : 0;
                [pathWork,k,curveOffset,center,dx,dy] pathWork[k+1] = curveOffset(center,-dx,-dy);
                [pathWork,k,curveOffset,center,dx,dy] pathWork[k+2] = curveOffset(center,dx,dy);
            }
        }
    }
    [pathCommit,i,kind,radius,vectorGet,drawing,state] if (!pathCommit(i,kind,radius,drawing ? state[1] : vectorGet(i,6),drawing ? state[2] : vectorGet(i,7))) { [] return 0; }
    [drawing,op] if (drawing && op==2) {
        [curveFinishAt,i] return curveFinishAt(i);
    }
    [drawing] if (!drawing) { [vectorReadStyle] vectorReadStyle(); }
    [curveFocus,j] return curveFocus(j);
}

unverified proc curveNear(p,x,y) uses [pathX,pathY,state] {
    [pathX,p,x] var dx = pathX(p)-x;
    [pathY,p,y] var dy = pathY(p)-y;
    [state] var tolerance = (650+state[4]-1)/state[4];
    [dx,dy,tolerance] return dx*dx+dy*dy<=tolerance*tolerance;
}

// Prepare the next segment from the saved path, never from a previous
// hover sample. Drag direction defines the outgoing tangent.
unverified proc curveAppend(x,y) uses [curveItem,curveSize,curveNear,bezier,pathRead,pathPoint,pathWork,vectorCount] {
    [curveItem] var i = curveItem();
    [curveSize] var n = curveSize();
    [i,vectorCount,pathRead] if (i<0 ? vectorCount()>=128 : !pathRead(i)) { [] return 0; }
    [n] if (n==1) {
        [pathWork,bezier] pathWork[1] = bezier[1];
        [pathWork,bezier] pathWork[2] = bezier[2];
        [pathWork,bezier] pathWork[3] = bezier[3];
    }
    [bezier,n,pathWork,curveNear,x,y] bezier[14] = n>=2 && curveNear(pathWork[1],x,y);
    [bezier] if (bezier[14]) { [] return 1; }
    [pathPoint,x,y] var p = pathPoint(x,y);
    [n,p,pathWork] if (n>=64 || p<0 || (n && pathWork[3*n-2]==p)) { [] return 0; }
    [pathWork,n] pathWork[0] = n+1;
    [pathWork,n,p] pathWork[3*n+1] = p;
    [pathWork,n,p] pathWork[3*n+2] = p;
    [pathWork,n,p] pathWork[3*n+3] = p;
    [] return 1;
}
unverified proc curveHover(x,y) uses [state,curveSize,curveDrawing,bezier,curveAppend,pathPoint,curveItem,vectorState] {
    [state,curveDrawing,curveSize] if (state[10] || state[3]!=12 || !curveDrawing() || !curveSize()) { [] return 0; }
    [bezier] var old = bezier[9];
    [bezier,vectorState] bezier[15] = vectorState[2];
    [bezier,curveItem] bezier[10] = curveItem()+1;
    [bezier,x,y,curveAppend,pathPoint] bezier[9] = x>=0 && y>=0 && curveAppend(x,y) ? pathPoint(x,y)+1 : 0;
    [bezier,old] return old==bezier[9] ? 0 : 2;
}
unverified proc curvePress(x,y) uses [curveAppend,curveItem,bezier,state,vectorState] {
    [bezier] bezier[9] = 0;
    [state,curveAppend,x,y] if (!state[2] || !curveAppend(x,y)) { [] return 1; }
    [bezier,curveItem] bezier[10] = curveItem()+1;
    [bezier,x] bezier[12] = x;
    [bezier,y] bezier[13] = y;
    [bezier,vectorState] bezier[15] = vectorState[2];
    [state] state[10] = 10;
    [] return 1;
}

unverified proc curveRadius() uses [bezier,state,curveItem,vectorGet] {
    [bezier,state] if (bezier[14] && state[15]) { [] return 0; }
    [curveItem] var i = curveItem();
    [state,vectorGet,i] return state[0]==100 && vectorGet(i,5)>100 ? vectorGet(i,5) : state[0];
}
unverified proc curveDrawDrag(x,y,release) uses [bezier,pathWork,vectorState,curveItem,curveOffset,pathCommit,curveRadius,state,curveFocus,curveFinishAt] {
    [bezier] var i = bezier[10]-1;
    [curveItem,i,bezier,vectorState] if (i!=curveItem() || bezier[15]!=vectorState[2]) { [] return 1; }
    [pathWork] var n = pathWork[0];
    [x,bezier] var dx = x-bezier[12];
    [y,bezier] var dy = y-bezier[13];
    [bezier] if (!bezier[14]) {
        [pathWork,n] var p = pathWork[3*n-2];
        [pathWork,n,curveOffset,p,dx,dy] pathWork[3*n-1] = curveOffset(p,-dx,-dy);
        [pathWork,n,curveOffset,p,dx,dy] pathWork[3*n] = curveOffset(p,dx,dy);
    }
    [release] if (!release) { [] return 2; }
    [n] if (n==1) {
        [bezier] bezier[0] = 1;
        [bezier,pathWork] bezier[1] = pathWork[1];
        [bezier,pathWork] bezier[2] = pathWork[2];
        [bezier,pathWork] bezier[3] = pathWork[3];
        [bezier,vectorState] bezier[17] = vectorState[2];
        [] return 1;
    }
    [pathCommit,i,bezier,curveRadius,state] if (pathCommit(i,20+bezier[14],curveRadius(),state[1],state[2])) {
        [bezier] bezier[0] = 0;
        [bezier] bezier[4] = 1;
        [curveFocus,n] curveFocus(n-1);
        [bezier] if (bezier[14]) { [curveFinishAt,i] return curveFinishAt(i); }
    }
    [] return 1;
}

// Hit the nearest visible handle or anchor. Hidden tangents of an open
// path are retained for closing or extending, but cannot intercept clicks.
unverified proc curveGrip(i,x,y) uses [pathCount,pathGet,vectorGet,pathX,pathY,state,curveNode] {
    [pathCount,i] var n = pathCount(i);
    [vectorGet,i] var closed = vectorGet(i,0)==21;
    [curveNode] var focus = curveNode();
    [state] var r = (750+state[4]-1)/state[4];
    [r] var best = r*r+1;
    [] var hit = 0;
    [] var k = 0;
    [k,n] while (k<3*n) {
        [k] var j = k/3;
        [k] var side = k%3;
        [side,focus,j,closed,n] if (!side || (j==focus && (closed || (side==1 ? j>0 : j<n-1)))) {
            [pathGet,i,j,side] var p = pathGet(i,j,side);
            [pathX,p,x] var dx = pathX(p)-x;
            [pathY,p,y] var dy = pathY(p)-y;
            [dx,dy] var dist = dx*dx+dy*dy;
            [dist,best] if (dist<best) { [dist] best = dist; [k] hit = k+1; }
        }
        [k] k = k+1;
    }
    [hit] return hit;
}
unverified proc curveEditPress(i,k,x,y) uses [bezier,state,curveFocus,pathRead,vectorState] {
    [pathRead,i] if (!pathRead(i)) { [] return 0; }
    [curveFocus,k] curveFocus(k ? (k-1)/3 : -1);
    [bezier,i] bezier[10] = i+1;
    [bezier,k] bezier[11] = k;
    [bezier,x] bezier[12] = x;
    [bezier,y] bezier[13] = y;
    [bezier,vectorState] bezier[15] = vectorState[2];
    [bezier] bezier[16] = bezier[8]/524288%2;
    [state] state[10] = 11;
    [] return 1;
}

// All motion is absolute relative to the press. Dragging an anchor moves
// both tangents rigidly. Option pulls a paired tangent from a corner.
unverified proc curveShift(i,k,dx,dy,paired) uses [pathWork,pathRead,vectorGet,vectorClampDelta,docWidth,docHeight,curveOffset,pathX,pathY,uiClamp] {
    [pathRead,i] if (!pathRead(i)) { [] return 0; }
    [k] if (!k) {
        [vectorClampDelta,vectorGet,i,dx,docWidth] dx = vectorClampDelta(vectorGet(i,1),vectorGet(i,3),dx,docWidth()-1);
        [vectorClampDelta,vectorGet,i,dy,docHeight] dy = vectorClampDelta(vectorGet(i,2),vectorGet(i,4),dy,docHeight()-1);
        [] var m = 1;
        [m,pathWork] while (m<=3*pathWork[0]) {
            [pathWork,m,dx,dy] pathWork[m] = pathWork[m]+dx*32768+dy;
            [m] m = m+1;
        }
        [] return 1;
    }
    [k,pathWork] if (k<1 || k>3*pathWork[0]) { [] return 0; }
    [k] var side = (k-1)%3;
    [k,side] var a = k-side;
    [pathWork,a] var p = pathWork[a];
    [side] if (side) {
        [pathWork,k,curveOffset,dx,dy] pathWork[k] = curveOffset(pathWork[k],dx,dy);
        [paired] if (paired) {
            [pathX,p,pathWork,k] dx = pathX(pathWork[k])-pathX(p);
            [pathY,p,pathWork,k] dy = pathY(pathWork[k])-pathY(p);
            [pathWork,a,side,curveOffset,p,dx,dy] pathWork[a+3-side] = curveOffset(p,-dx,-dy);
        }
    } else {
        [paired] if (paired) {
            [pathWork,a,curveOffset,p,dx,dy] pathWork[a+1] = curveOffset(p,-dx,-dy);
            [pathWork,a,curveOffset,p,dx,dy] pathWork[a+2] = curveOffset(p,dx,dy);
        } else {
            [] var end = 0;
            [end] while (end<3) {
                [pathWork,a,end] var pt = pathWork[a+end];
                [uiClamp,dx,pathX,pt] dx = uiClamp(dx,-16384-pathX(pt),16383-pathX(pt));
                [uiClamp,dy,pathY,pt] dy = uiClamp(dy,-16384-pathY(pt),16383-pathY(pt));
                [end] end = end+1;
            }
            [] end = 0;
            [end] while (end<3) {
                [pathWork,a,end,dx,dy] pathWork[a+end] = pathWork[a+end]+dx*32768+dy;
                [end] end = end+1;
            }
        }
    }
    [] return 1;
}
unverified proc curveWrite(i,j) uses [pathCommit,vectorGet,curveFocus] {
    [pathCommit,i,vectorGet] if (!pathCommit(i,vectorGet(i,0),vectorGet(i,5),vectorGet(i,6),vectorGet(i,7))) { [] return 0; }
    [curveFocus,j] return curveFocus(j);
}
unverified proc curveEditDrag(x,y,release) uses [bezier,vectorState,curveItem,curveShift,curveWrite,curveNode] {
    [bezier] var i = bezier[10]-1;
    [bezier,vectorState,curveItem,i] if (bezier[15]!=vectorState[2] || curveItem()!=i) { [] return 1; }
    [curveShift,bezier,i,x,y] if (!curveShift(i,bezier[11],x-bezier[12],y-bezier[13],
        bezier[16] || (bezier[11] && (bezier[11]-1)%3 && bezier[8]/131072%2))) { [] return 1; }
    [release] if (!release) { [] return 2; }
    [curveWrite,i,curveNode] curveWrite(i,curveNode());
    [] return 1;
}

unverified proc curveNudge(dx,dy) uses [curveNode,curveItem,curveShift,curveWrite,vectorMove] {
    [curveItem] var i = curveItem();
    [curveNode] var j = curveNode();
    [j] if (j<0) { [vectorMove,dx,dy] return vectorMove(dx,dy); }
    [curveShift,i,j,dx,dy,curveWrite] return curveShift(i,1+3*j,dx,dy,0) && curveWrite(i,j);
}
unverified proc curvePending() uses [state,bezier,curveDrawing,curveSize,curveItem,vectorState] {
    [state] if (state[10]==10 || state[10]==11) {
        [bezier,vectorState,curveItem] return bezier[15]==vectorState[2] && bezier[10]==curveItem()+1;
    }
    [state,bezier,curveDrawing,curveSize,vectorState,curveItem] return !state[10] && state[3]==12 && curveDrawing() && bezier[9] &&
        bezier[15]==vectorState[2] && bezier[10]==curveItem()+1 && curveSize()>0;
}
unverified proc curveComposite(base) uses [pathPreview,bezier,curveDrawing,curveRadius,state,vectorGet,pathWork,vectorPixels] {
    [pathWork] if (pathWork[0]<2) { [vectorPixels,base] return vectorPixels(base); }
    [bezier] var i = bezier[10]-1;
    [curveDrawing] if (curveDrawing()) {
        [pathPreview,base,i,bezier,curveRadius,state] return pathPreview(base,i,20+bezier[14],curveRadius(),state[1],state[2]);
    }
    [pathPreview,base,i,vectorGet] return pathPreview(base,i,vectorGet(i,0),vectorGet(i,5),vectorGet(i,6),vectorGet(i,7));
}

// The pasteboard is editable for cropped nodes. At zooms over 100%,
// truncation toward zero would shift every control left of the artwork.
unverified proc curveSample(x,y,vertical) uses [viewAngle,viewSample,viewColumn,state,viewFloor] {
    [viewAngle] if (viewAngle()) { [viewSample,x,y,vertical] return viewSample(x,y,vertical); }
    [vertical,viewFloor,y,state,viewColumn,x] return vertical ? viewFloor((y-state[6])*100,state[4]) : viewColumn(viewFloor((x-state[5])*100,state[4]));
}
