// Drawing guides live in document coordinates. They never enter paint history,
// snapshots or exports. Capture the chosen tool until the mouse is released.
buffer gesture[7]; // x0 y0 x1 y1 tool selection kind operation
buffer marquee[3]; // rectangle / ellipse / lasso / wand / similar, operation, tolerance + 1
unverified proc ellipseTool() uses [marquee] { [marquee] return marquee[0]==1; }
unverified proc selectionTolerance() uses [marquee] { [marquee] return marquee[2] ? marquee[2]-1 : 24; }
unverified proc cancelSelectionGesture() uses [gesture,state,lassoSize] {
    [gesture,state] if (state[10]!=5 || gesture[4]!=6) { [] return 0; }
    [lassoSize] lassoSize[0] = 0;
    [state] state[10] = 0;
    [] return 1;
}

unverified proc toolOverlayOpen() uses [curveDrawing,selection,state,vectorEditing,vectorSelected] {
    [curveDrawing,selection,state,vectorEditing,vectorSelected] return curveDrawing() || state[10]==5 ||
        (state[19] ? vectorEditing() && vectorSelected()>=0 : selection[0]);
}

unverified proc beginTool(col,row) uses [state,gesture,bucket,marquee,selectionTolerance,selectWand,lassoBegin] {
    [state] if (state[3]==4) {
        [bucket,col,row,state] return 2*bucket(col,row,state[1],state[2]);
    }
    [gesture,col] gesture[0] = col;
    [gesture,row] gesture[1] = row;
    [gesture,col] gesture[2] = col;
    [gesture,row] gesture[3] = row;
    [gesture,state] gesture[4] = state[3];
    [gesture,marquee] gesture[5] = marquee[0];
    [gesture,marquee] gesture[6] = marquee[1];
    [gesture] if (gesture[4]==6) {
        [gesture] if (gesture[5]>=3) {
            [selectWand,col,row,selectionTolerance,gesture] selectWand(col,row,selectionTolerance(),gesture[5]==3,gesture[6]);
            [] return 1;
        }
        [gesture] if (gesture[5]==2) { [lassoBegin,col,row] lassoBegin(col,row); }
    }
    [state] state[10] = 5;
    [] return 1;
}

unverified proc shapeRadius() uses [gesture,state] {
    [gesture,state] return gesture[4]>=8 && state[15] ? 0 : state[0];
}

unverified proc moveTool(col,row,releaseButton) uses [gesture,state,uiClamp,selectCombine,lassoPoint,lassoFinish,gradient,uiBackdrop,shapeDraw,shapeRadius,vectorAdd,docWidth,docHeight] {
    [gesture,uiClamp,col,docWidth] gesture[2] = uiClamp(col,0,docWidth()-1);
    [gesture,uiClamp,row,docHeight] gesture[3] = uiClamp(row,0,docHeight()-1);
    [gesture] if (gesture[4]==6 && gesture[5]==2) {
        [lassoPoint,gesture] lassoPoint(gesture[2],gesture[3]);
        [releaseButton] if (releaseButton) { [lassoFinish,gesture] lassoFinish(gesture[6]); }
        [] return 1;
    }
    [releaseButton] if (!releaseButton) { [] return 1; }
    [gesture] if (gesture[4]>=7) {
        [state] if (state[19]) {
            [vectorAdd,gesture,shapeRadius,state] vectorAdd(gesture[4],gesture[0],gesture[1],gesture[2],gesture[3],
                shapeRadius(),state[1],state[2]);
            [] return 1;
        }
        [shapeDraw,gesture,shapeRadius,state] shapeDraw(gesture[4],gesture[0],gesture[1],gesture[2],gesture[3],
            shapeRadius(),state[1],state[2]);
        [] return 1;
    }
    [gesture] if (gesture[4]==6) {
        [selectCombine,gesture] selectCombine(gesture[0],gesture[1],gesture[2],gesture[3],gesture[5],gesture[6]);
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

unverified proc uiSelection(w,h,x1,y1,x2,y2) uses [selectionGuide] {
    [selectionGuide,w,h,x1,y1,x2,y2] return selectionGuide(w,h,x1,y1,x2,y2,0);
}
unverified proc selectionGuide(w,h,x1,y1,x2,y2,oval) uses [state,uiDashes,uiClamp,beginOverlayClip,endOverlayClip,marqueeOutline,viewColumn,viewAngle,dockLeft,dockRight] {
    [state] var b = 1-state[14];
    [viewColumn,x1] x1 = viewColumn(x1);
    [viewColumn,x2] x2 = viewColumn(x2);
    [state,x1,x2] var x = state[5]+(x1<x2 ? x1 : x2)*state[4]/100;
    [state,y1,y2] var y = state[6]+(y1<y2 ? y1 : y2)*state[4]/100;
    [state,x1,x2] var r = state[5]+((x1>x2 ? x1+1 : x2+1)*state[4]+99)/100-1;
    [state,y1,y2] var d = state[6]+((y1>y2 ? y1+1 : y2+1)*state[4]+99)/100-1;
    // In a rotated context the screen clip is already installed. Cropping
    // to the old screen bounds would drop visible dashes on a long edge.
    [viewAngle] var turned = viewAngle()!=0;
    [turned,state,b,dockLeft] var minX = turned ? state[5] : dockLeft()*b;
    [turned,state,b] var minY = turned ? state[6] : 56*b;
    [turned,state,w,b,dockRight] var maxX = turned ? state[5]+state[7]-1 : w-dockRight()*b-1;
    [turned,state,h,b] var maxY = turned ? state[6]+state[8]-1 : h-26*b-1;
    [uiClamp,x,minX,maxX] var left = uiClamp(x,minX,maxX);
    [uiClamp,y,minY,maxY] var top = uiClamp(y,minY,maxY);
    [uiClamp,r,minX,maxX] var right = uiClamp(r,minX,maxX);
    [uiClamp,d,minY,maxY] var bottom = uiClamp(d,minY,maxY);
    [x,right,r,left,y,bottom,d,top] if (x>right || r<left || y>bottom || d<top) { [] return 0; }
    [oval] if (oval) {
        [beginOverlayClip,minX,minY,maxX,maxY,h] beginOverlayClip(minX,h-maxY-1,maxX-minX+1,maxY-minY+1);
        [marqueeOutline,x,h,d,r,y] marqueeOutline(x,h-d-1,r-x+1,d-y+1);
        [endOverlayClip] return endOverlayClip();
    }
    [left,x] if (left==x) { [uiDashes,x,top,bottom] uiDashes(x,top,bottom-top+1,1); }
    [right,r] if (right==r) { [uiDashes,r,top,bottom] uiDashes(r,top,bottom-top+1,1); }
    [top,y] if (top==y) { [uiDashes,left,y,right] uiDashes(left,y,right-left+1,0); }
    [bottom,d] if (bottom==d) { [uiDashes,left,d,right] uiDashes(left,d,right-left+1,0); }
    [] return 0;
}

unverified proc drawShapeGuide(h) uses [gesture,state,selection,shapeRadius,shapePreview,beginOverlayClip,endOverlayClip,layerActive,layerVisible,layerOpacity,clipEllipse,viewColumn,selectionMaskUI] {
    [layerActive] var active = layerActive();
    [state,layerVisible,active] if (!state[19] && !layerVisible(active)) { [] return 0; }
    [state,layerOpacity,active] var opacity = state[19] ? state[2] : (state[2]*layerOpacity(active)+50)/100;
    [opacity] if (!opacity) { [] return 0; }
    [state] var zoom = state[4];
    [state] var left = state[5];
    [state] var top = state[6];
    [state,left] var right = left+state[7];
    [state,top] var bottom = top+state[8];
    [selection,state] if (!state[19] && selection[0]) {
        [selection,viewColumn] var a = viewColumn(selection[1]);
        [selection,viewColumn] var b = viewColumn(selection[3]);
        [left,a,b,zoom] left = left+(a<b ? a : b)*zoom/100;
        [top,selection,zoom] top = top+selection[2]*zoom/100;
        [state,a,b,zoom] right = state[5]+(((a>b ? a : b)+1)*zoom+99)/100;
        [state,selection,zoom] bottom = state[6]+((selection[4]+1)*zoom+99)/100;
    }
    [beginOverlayClip,left,h,bottom,right,top] beginOverlayClip(left,h-bottom,right-left,bottom-top);
    [state,selection] if (!state[19] && selection[0] && selection[5]==2) {
        [selectionMaskUI,h] if (!selectionMaskUI(h,1)) { [endOverlayClip] return endOverlayClip(); }
    }
    [state,selection] if (!state[19] && selection[0] && selection[5]==1) {
        [clipEllipse,left,h,bottom,right,top] clipEllipse(left,h-bottom,right-left,bottom-top);
    }
    [gesture,viewColumn] var x1 = viewColumn(gesture[0]);
    [gesture] var y1 = gesture[1];
    [gesture,viewColumn] var x2 = viewColumn(gesture[2]);
    [gesture] var y2 = gesture[3];
    [gesture] var offset = gesture[4]==7 ? 128 : 0;
    [offset] if (!offset) {
        // Closed shapes include the entire final pixel, in either direction.
        [x1,x2] if (x1>x2) { [x1] var tempX = x1; [x2] x1 = x2; [tempX] x2 = tempX; }
        [y1,y2] if (y1>y2) { [y1] var tempY = y1; [y2] y1 = y2; [tempY] y2 = tempY; }
        [x2] x2 = x2+1;
        [y2] y2 = y2+1;
    }
    [state,zoom,offset,x1] x1 = 256*state[5]+(256*x1+offset)*zoom/100;
    [state,zoom,offset,y1] y1 = 256*state[6]+(256*y1+offset)*zoom/100;
    [state,zoom,offset,x2] x2 = 256*state[5]+(256*x2+offset)*zoom/100;
    [state,zoom,offset,y2] y2 = 256*state[6]+(256*y2+offset)*zoom/100;
    [shapePreview,gesture,x1,y1,x2,y2,shapeRadius,zoom,state,opacity]
        shapePreview(gesture[4],x1,y1,x2,y2,shapeRadius()*zoom*256/100,state[1],opacity);
    [endOverlayClip] return endOverlayClip();
}

unverified proc drawToolOverlay(w,h) uses [selection,state,gesture,selectionGuide,line,uiDot,uiBackdrop,drawShapeGuide,drawVectorHandles,viewColumn,selectionMaskUI] {
    [state,gesture] var selecting = state[10]==5 && gesture[4]==6;
    [state,gesture] if (state[10]==5 && gesture[4]>=7) { [drawShapeGuide,h] drawShapeGuide(h); }
    [state] if (state[19]) { [drawVectorHandles,w,h] return drawVectorHandles(w,h); }
    // Keep the source selection visible when adding, subtracting or intersecting.
    [selection,selecting,gesture] if (selection[0] && (!selecting || gesture[6])) {
        [selection] if (selection[5]==2) {
            [selectionMaskUI,h] selectionMaskUI(h,0);
        } else {
            [selectionGuide,w,h,selection] selectionGuide(w,h,selection[1],selection[2],selection[3],selection[4],selection[5]);
        }
    }
    [selecting] if (selecting) {
        [gesture] if (gesture[5]==2) { [selectionMaskUI,h] return selectionMaskUI(h,2); }
        [selectionGuide,w,h,gesture] return selectionGuide(w,h,gesture[0],gesture[1],gesture[2],gesture[3],gesture[5]);
    }
    [state,gesture] if (state[10]!=5 || gesture[4]!=5) { [] return 0; }
    [state,gesture,viewColumn] var x1 = state[5]+(viewColumn(gesture[0])*2+1)*state[4]/200;
    [state,gesture] var y1 = state[6]+(gesture[1]*2+1)*state[4]/200;
    [state,gesture,viewColumn] var x2 = state[5]+(viewColumn(gesture[2])*2+1)*state[4]/200;
    [state,gesture] var y2 = state[6]+(gesture[3]*2+1)*state[4]/200;
    [line,x1,y1,x2,y2] line(x1,y1,x2,y2,3,1052949);
    [line,x1,y1,x2,y2] line(x1,y1,x2,y2,1,16777215);
    [uiDot,x1,y1,state] uiDot(x1,y1,state[1]);
    [uiDot,x2,y2,uiBackdrop] return uiDot(x2,y2,16777215-uiBackdrop[0]);
}
