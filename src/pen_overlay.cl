// The canvas has already been clipped and rotated by the viewport. Apply
// only mirror and zoom here. Controls outside the artwork stay reachable
// in the surrounding pasteboard, even after a canvas crop.
unverified proc curveDisplay(point,y) uses [viewColumn,state,pathX,pathY,viewRound] {
    [y,pathX,pathY,point,viewColumn] var pixel = y ? pathY(point) : viewColumn(pathX(point));
    [state,viewRound,y,pixel] return state[5+y]+viewRound((2*pixel+1)*state[4],200);
}
unverified proc curveArm(a,b) uses [curveDisplay,line,disk] {
    [a,b] if (a==b) { [] return 0; }
    [curveDisplay,a] var x = curveDisplay(a,0);
    [curveDisplay,a] var y = curveDisplay(a,1);
    [curveDisplay,b] var u = curveDisplay(b,0);
    [curveDisplay,b] var v = curveDisplay(b,1);
    [line,x,y,u,v] line(x,y,u,v,3,1451821);
    [line,x,y,u,v] line(x,y,u,v,1,7726335);
    [disk,u,v] disk(u,v,6,1451821);
    [disk,u,v] disk(u,v,5,16777215);
    [disk,u,v] return disk(u,v,3,2602942);
}
unverified proc curveOverlay() uses [curvePending,curveItem,curveDrawing,curveSize,curveNode,pathWork,pathRead,bezier,curveDisplay,curveArm,curveTrace,vectorGet,disk,rect] {
    [curveItem] var i = curveItem();
    [curvePending] var draft = curvePending();
    [curveDrawing] var drawing = curveDrawing();
    [draft] if (!draft) {
        [i] if (i<0) {
            [curveSize] if (!curveSize()) { [] return 0; }
            [pathWork] pathWork[0] = 1;
            [pathWork,bezier] pathWork[1] = bezier[1];
            [pathWork,bezier] pathWork[2] = bezier[2];
            [pathWork,bezier] pathWork[3] = bezier[3];
        } else { [pathRead,i] if (!pathRead(i)) { [] return 0; } }
    }
    [pathWork] var count = pathWork[0];
    [drawing,draft,bezier,vectorGet,i] var closed = drawing ? draft && bezier[14] : vectorGet(i,0)==21;
    [count] if (count>1) { [curveTrace,closed] curveTrace(closed); }
    [curveNode,drawing,count,closed] var focus = drawing ? (closed ? 0 : count-1) : curveNode();
    [] var j = 0;
    [j,count] while (j<count) {
        [j] var k = j*3+1;
        [pathWork,k] var anchor = pathWork[k];
        [focus,j,drawing,count] if (j==focus || (drawing && j==count-2)) {
            [closed,j,drawing] if (closed || j || drawing) { [curveArm,anchor,pathWork,k] curveArm(anchor,pathWork[k+1]); }
            [closed,j,count,drawing] if (closed || j<count-1 || drawing) { [curveArm,anchor,pathWork,k] curveArm(anchor,pathWork[k+2]); }
        }
        [curveDisplay,anchor] var x = curveDisplay(anchor,0);
        [curveDisplay,anchor] var y = curveDisplay(anchor,1);
        [drawing,j] if (drawing && !j) {
            [disk,x,y] disk(x,y,8,1451821);
            [disk,x,y] disk(x,y,7,8453881);
            [disk,x,y] disk(x,y,4,1451821);
        } else {
            [focus,j] var r = focus==j ? 7 : 5;
            [rect,x,y,r] rect(x-r,y-r,r*2,r*2,1451821);
            [rect,x,y,r] rect(x-r+1,y-r+1,r*2-2,r*2-2,16777215);
            [rect,x,y,r,focus,j] rect(x-r+2,y-r+2,r*2-4,r*2-4,focus==j ? 2377440 : 10217215);
        }
        [j] j = j+1;
    }
    [] return 1;
}
