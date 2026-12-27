// A user program defines one pure, 201 x 201 coverage mask. Nothing in a
// program receives a document pointer. Compilation stages the entire mask
// before it can replace the active one. This table is separate from PNG tips.
buffer customGrid[40804];
buffer customPending[40401];
// [0] active mask (0 lazy default, 1 built-in, 2 user), [1] stroke strength.
buffer customState[2];

unverified proc customPreview(x,y) uses [customState,customGrid,brushTip] {
    [x,y] if (x< -100 || y< -100 || x>100 || y>100) { [] return 0; }
    [customState] if (!customState[0]) { [brushTip,x,y] return brushTip(x,y); }
    [x,y] var i = (y+100)*202+x+100;
    [customGrid,i] return customGrid[i+203]-customGrid[i+202]-customGrid[i+1]+customGrid[i];
}

// Integral coverage preserves narrow marks when reducing a large tip.
unverified proc customCommit(userTip) uses [customGrid,customPending,brushTip,customState,paintUp] {
    [paintUp] paintUp();
    [] var y = 0;
    [y] while (y<201) {
        [] var sum = 0;
        [] var x = 0;
        [x] while (x<201) {
            [sum,userTip,customPending,y,x,brushTip] sum = sum+(userTip ? customPending[y*201+x] : brushTip(x-100,y-100));
            [customGrid,y,x,sum] customGrid[(y+1)*202+x+1] = customGrid[y*202+x+1]+sum;
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [customState,userTip] customState[0] = userTip ? 2 : 1;
    [] return 1;
}
unverified proc customBegin() uses [customState,customStrength,customCommit] {
    [customState] if (!customState[0]) { [customCommit] customCommit(0); }
    [customState,customStrength] customState[1] = customStrength();
    [] return 1;
}
unverified proc customCoverage(i,j,d) uses [customGrid] {
    [i,d] var l = (i*201+d/2)/d;
    [i,d] var r = ((i+1)*201+d/2)/d;
    [j,d] var t = (j*201+d/2)/d;
    [j,d] var b = ((j+1)*201+d/2)/d;
    [r,l,b,t] var area = (r-l)*(b-t);
    [customGrid,l,r,t,b,area] return (customGrid[b*202+r]-customGrid[t*202+r]-
        customGrid[b*202+l]+customGrid[t*202+l]+area/2)/area;
}
unverified proc customDab(cx,cy,r,pressure) uses [customState,pen,brushSurface,editPlane,stackInfo,docWidth,docHeight,customCoverage,paintPixel] {
    [pressure,r,pen] if (!pen[0] || pen[11]!=10 || !pressure || r<1 || r>100) { [] return 0; }
    [editPlane] var p = editPlane[0];
    [brushSurface,p] var dst = brushSurface(p);
    [stackInfo,p] var locked = stackInfo[3014+p];
    [pen] var mirror = pen[12];
    [docWidth] var mx = docWidth()-1;
    [docHeight] var my = docHeight()-1;
    [pen,pressure,customState] var factor = pen[6]*pressure*customState[1];
    [] var changed = 0;
    [cy,r] var y = cy<r ? 0 : cy-r;
    [y,cy,r,my] while (y<=cy+r && y<=my) {
        [cx,r] var x = cx<r ? 0 : cx-r;
        [x,cx,r,mx] while (x<=cx+r && x<=mx) {
            [customCoverage,x,cx,r,y,cy,factor] var alpha = (customCoverage(x-cx+r,y-cy+r,r*2+1)*factor+1280000)/2560000;
            [alpha] if (alpha) {
                [paintPixel,p,dst,pen,locked,alpha,x,y] if (paintPixel(p,dst,pen[5],locked,pen[7],alpha,x,y)) { [] changed = 1; }
                [mirror,paintPixel,p,dst,pen,locked,alpha,mx,x,y] if (mirror%2 && paintPixel(p,dst,pen[5],locked,pen[7],alpha,mx-x,y)) { [] changed = 1; }
                [mirror,paintPixel,p,dst,pen,locked,alpha,x,my,y] if (mirror>=2 && paintPixel(p,dst,pen[5],locked,pen[7],alpha,x,my-y)) { [] changed = 1; }
                [mirror,paintPixel,p,dst,pen,locked,alpha,mx,x,my,y] if (mirror==3 && paintPixel(p,dst,pen[5],locked,pen[7],alpha,mx-x,my-y)) { [] changed = 1; }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] return changed;
}
