// Drawing guides live in document coordinates. They never enter paint history,
// snapshots or exports. Capture the chosen tool until the mouse is released.
buffer gesture[5]; // x0 y0 x1 y1 tool

unverified proc toolOverlayOpen() uses [selection,state] {
    [selection,state] return selection[0] || state[10]==5;
}

unverified proc beginTool(col,row) uses [state,gesture,bucket] {
    [state] if (state[3]==4) {
        [bucket,col,row,state] return 2*bucket(col,row,state[1],state[2]);
    }
    [gesture,col] gesture[0] = col;
    [gesture,row] gesture[1] = row;
    [gesture,col] gesture[2] = col;
    [gesture,row] gesture[3] = row;
    [gesture,state] gesture[4] = state[3];
    [state] state[10] = 5;
    [] return 1;
}

unverified proc moveTool(col,row,releaseButton) uses [gesture,state,uiClamp,selectBox,gradient,uiBackdrop] {
    [gesture,uiClamp,col] gesture[2] = uiClamp(col,0,1199);
    [gesture,uiClamp,row] gesture[3] = uiClamp(row,0,799);
    [releaseButton] if (!releaseButton) { [] return 1; }
    [gesture] if (gesture[4]==6) {
        [selectBox,gesture] selectBox(gesture[0],gesture[1],gesture[2],gesture[3]);
    } else {
        [gesture] if (gesture[0]!=gesture[2] || gesture[1]!=gesture[3]) {
            [gradient,gesture,state,uiBackdrop] gradient(gesture[0],gesture[1],gesture[2],gesture[3],
                state[1],16777215-uiBackdrop[0],state[2]);
        }
    }
    [] return 1;
}

unverified proc uiDashes(x,y,length,vertical) uses [rect] {
    [length] if (length<=0) { [] return 0; }
    [rect,x,y,length,vertical] rect(x,y,vertical ? 1 : length,vertical ? length : 1,1052949);
    [] var i = 0;
    [i,length] while (i<length) {
        [length,i] var dash = length-i<5 ? length-i : 5;
        [rect,x,y,vertical,i,dash] rect(x+(vertical ? 0 : i),y+(vertical ? i : 0),
            vertical ? 1 : dash,vertical ? dash : 1,16777215);
        [i] i = i+10;
    }
    [] return 0;
}

unverified proc uiSelection(w,h,x1,y1,x2,y2) uses [state,uiDashes,uiClamp] {
    [state] var b = 1-state[14];
    [state,x1,x2] var x = state[5]+(x1<x2 ? x1 : x2)*state[4]/100;
    [state,y1,y2] var y = state[6]+(y1<y2 ? y1 : y2)*state[4]/100;
    [state,x1,x2] var r = state[5]+((x1>x2 ? x1+1 : x2+1)*state[4]+99)/100-1;
    [state,y1,y2] var d = state[6]+((y1>y2 ? y1+1 : y2+1)*state[4]+99)/100-1;
    [uiClamp,x,w,b] var left = uiClamp(x,52*b,w-248*b-1);
    [uiClamp,y,h,b] var top = uiClamp(y,56*b,h-26*b-1);
    [uiClamp,r,w,b] var right = uiClamp(r,52*b,w-248*b-1);
    [uiClamp,d,h,b] var bottom = uiClamp(d,56*b,h-26*b-1);
    [x,right,r,left,y,bottom,d,top] if (x>right || r<left || y>bottom || d<top) { [] return 0; }
    [left,x] if (left==x) { [uiDashes,x,top,bottom] uiDashes(x,top,bottom-top+1,1); }
    [right,r] if (right==r) { [uiDashes,r,top,bottom] uiDashes(r,top,bottom-top+1,1); }
    [top,y] if (top==y) { [uiDashes,left,y,right] uiDashes(left,y,right-left+1,0); }
    [bottom,d] if (bottom==d) { [uiDashes,left,d,right] uiDashes(left,d,right-left+1,0); }
    [] return 0;
}

unverified proc drawToolOverlay(w,h) uses [selection,state,gesture,uiSelection,line,uiDot,uiBackdrop] {
    [state,gesture] if (state[10]==5 && gesture[4]==6) {
        [uiSelection,w,h,gesture] return uiSelection(w,h,gesture[0],gesture[1],gesture[2],gesture[3]);
    }
    [selection] if (selection[0]) {
        [uiSelection,w,h,selection] uiSelection(w,h,selection[1],selection[2],selection[3],selection[4]);
    }
    [state] if (state[10]!=5) { [] return 0; }
    [state,gesture] var x1 = state[5]+(gesture[0]*2+1)*state[4]/200;
    [state,gesture] var y1 = state[6]+(gesture[1]*2+1)*state[4]/200;
    [state,gesture] var x2 = state[5]+(gesture[2]*2+1)*state[4]/200;
    [state,gesture] var y2 = state[6]+(gesture[3]*2+1)*state[4]/200;
    [line,x1,y1,x2,y2] line(x1,y1,x2,y2,3,1052949);
    [line,x1,y1,x2,y2] line(x1,y1,x2,y2,1,16777215);
    [uiDot,x1,y1,state] uiDot(x1,y1,state[1]);
    [uiDot,x2,y2,uiBackdrop] return uiDot(x2,y2,16777215-uiBackdrop[0]);
}
