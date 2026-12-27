// Hover is transient presentation state. Never modify a paint plane, the
// composite, or the cached interface to draw the brush footprint.
buffer hoverPoint[5]; // active, view X/Y, last presented document X/Y
buffer hoverTransforms[2];

unverified proc installCursorTracking(view) uses [msgV,msg,classOf,vec,msg1] {
    [view] if (!view) { [] return 0; }
    // Enter/exit + mouse moved, active in key window, follows visible rect.
    [msgV,msg,classOf,view,vec] var area = msgV(msg(classOf("NSTrackingArea"),"alloc"),
        "initWithRect:options:owner:userInfo:",547,view,0,0,vec(0,0,0,0));
    [area] if (!area) { [] return 0; }
    [msg1,view,area] msg1(view,"addTrackingArea:",area);
    [msg,area] msg(area,"release");
    [] return 1;
}

// Narrow timelines show their frame cards above the controls. Both
// layouts share one bottom edge and reserve exactly the area drawn.
unverified proc stripTop(w,h) uses [stripY,stripWidth] {
    [stripY,h,stripWidth,w] return stripY(h)-(stripWidth(w)<579 ? 40 : 0);
}

unverified proc cursorInside(x,y,w,h) uses [viewContains,state,timeline,popupOpen,blendPopup,stripX,stripY,stripWidth,stripTop,dockLeft,dockRight] {
    [state,timeline,popupOpen,blendPopup] if (state[4]<1 || (state[14] && state[3]>1) ||
        (state[10]>=2 && state[10]<=4) || state[10]==8 || state[10]==9 || timeline[1] || popupOpen() || blendPopup[0]) { [] return 0; }
    [state] var border = 1-state[14];
    [x,y,w,h,border,viewContains,dockLeft,dockRight] if (x<dockLeft()*border || x>=w-dockRight()*border || y<56*border || y>=h-26*border ||
        !viewContains(x,y)) { [] return 0; }
    [timeline,x,y,w,h,stripX,stripY,stripWidth,stripTop] if (timeline[0] && x>=stripX(w) && x<stripX(w)+stripWidth(w)
        && y>=stripTop(w,h) && y<stripY(h)+51) { [] return 0; }
    [] return 1;
}

unverified proc cursorOpen(w,h) uses [state,hoverPoint,cursorInside] {
    [state] if (state[10]==7) { [cursorInside,state,w,h] return cursorInside(state[22],state[23],w,h); }
    [hoverPoint,cursorInside,w,h] return hoverPoint[0] && cursorInside(hoverPoint[1],hoverPoint[2],w,h);
}

unverified proc cursorHide() uses [hoverPoint] {
    [hoverPoint] var active = hoverPoint[0];
    [hoverPoint] hoverPoint[0] = 0;
    [active] return active*2;
}

// Suppress duplicate motion events, including movement within a single
// zoomed-in pixel. The event loop can sleep when the pointer is stationary.
unverified proc cursorMove(x,y,w,h) uses [cursorInside,cursorHide,hoverPoint,viewSample] {
    [cursorInside,x,y,w,h] if (!cursorInside(x,y,w,h)) { [cursorHide] return cursorHide(); }
    [x,y,viewSample] var col = viewSample(x,y,0);
    [x,y,viewSample] var row = viewSample(x,y,1);
    // A replacement document or zoom may have moved the same pixel to a
    // new screen position. Compare against the current transform as well.
    [hoverPoint,col,row,cursorInside,w,h,viewSample] var same = hoverPoint[0] && col==hoverPoint[3] && row==hoverPoint[4] &&
        cursorInside(hoverPoint[1],hoverPoint[2],w,h) &&
        col==viewSample(hoverPoint[1],hoverPoint[2],0) && row==viewSample(hoverPoint[1],hoverPoint[2],1);
    [hoverPoint,x] hoverPoint[1] = x;
    [hoverPoint,y] hoverPoint[2] = y;
    [same] if (same) { [] return 0; }
    [hoverPoint] hoverPoint[0] = 1;
    [hoverPoint,col] hoverPoint[3] = col;
    [hoverPoint,row] hoverPoint[4] = row;
    [] return 2;
}

// All paths use 1/256 logical points in a temporary context centered on
// the pixel. A double stroke is legible over both white paper and black ink.
unverified proc cursorPath(rx,ry,width,color) uses [cg,rgba,qvec,abiCall,gfx,surface] {
    [cg,rgba,color] cg(8,rgba(color));
    [cg,qvec,width] cg(9,qvec(width,0,0,0));
    [rx] if (rx>=256) {
        [cg,qvec,rx,ry] cg(23,qvec(-rx,-ry,2*rx,2*ry));
    }
    [rx] if (rx<1280) {
        // Fine nibs keep their true size, with four exterior aiming marks.
        [rx] var gap = rx+640;
        [gap] var end = gap+896;
        [] var sign = -1;
        [sign] while (sign<=1) {
            [cg,qvec,gap,sign] cg(10,qvec(gap*sign,0,0,0));
            [cg,qvec,end,sign] cg(11,qvec(end*sign,0,0,0));
            [cg,qvec,gap,sign] cg(10,qvec(0,gap*sign,0,0));
            [cg,qvec,end,sign] cg(11,qvec(0,end*sign,0,0));
            [sign] sign = sign+2;
        }
    }
    [abiCall,gfx,surface] return abiCall(gfx[12],surface[0],0,0,0,0,0,0);
}

unverified proc cursorFootprint(col,row,radius,nib,mirror) uses [hoverTransforms,symbol,state,surface,abiCall,gfx,abiVec,qvec,cg,cursorPath,viewColumn,mirroredView] {
    [hoverTransforms] if (!hoverTransforms[0]) {
        [hoverTransforms,symbol] hoverTransforms[0] = symbol("CGContextTranslateCTM");
        [hoverTransforms,symbol] hoverTransforms[1] = symbol("CGContextRotateCTM");
    }
    [state,col,viewColumn] var cx = 256*state[5]+(2*viewColumn(col)+1)*128*state[4]/100;
    [state,row,surface] var cy = 256*(surface[1]-state[6])-(2*row+1)*128*state[4]/100;
    [radius,state] var rx = radius*256*state[4]/100;
    // x²+y²+2(x+y)² has axes of length r and r/√5. A single horizontal
    // or vertical mirror reverses the original 45 degree orientation.
    [rx,nib] var ry = nib==1 ? (rx*1145+1280)/2560 : rx;
    [abiCall,gfx,surface] abiCall(gfx[18],surface[0],0,0,0,0,0,0);
    [abiVec,hoverTransforms,surface,qvec,cx,cy] abiVec(hoverTransforms[0],surface[0],0,0,0,0,0,qvec(cx,cy,0,0));
    [nib] if (nib==1) {
        [mirror,mirroredView] var flipped = (mirror==1 || mirror==2)!=mirroredView();
        [abiVec,hoverTransforms,surface,qvec,flipped] abiVec(hoverTransforms[1],surface[0],0,0,0,0,0,
            qvec(flipped ? -201 : 201,0,0,0));
    }
    [cg,qvec,mirror] cg(21,qvec(mirror ? 148 : 195,0,0,0));
    [cursorPath,rx,ry] cursorPath(rx,ry,624,592916);
    [cg,qvec,mirror] cg(21,qvec(mirror ? 227 : 256,0,0,0));
    [cursorPath,rx,ry,mirror] cursorPath(rx,ry,256,mirror==4 ? 16759935 : mirror ? 9235707 : 16777215);
    [rx] if (rx>=2048) {
        [cg,qvec] cg(8,qvec(19,23,27,224));
        [cg,qvec] cg(9,qvec(256,0,0,0));
        [cg,qvec] cg(23,qvec(-356,-356,712,712));
        [abiCall,gfx,surface] abiCall(gfx[12],surface[0],0,0,0,0,0,0);
        [cg,qvec] cg(5,qvec(256,256,256,224));
        [cg,qvec] cg(7,qvec(-228,-228,456,456));
    }
    [abiCall,gfx,surface] return abiCall(gfx[20],surface[0],0,0,0,0,0,0);
}

unverified proc cursorStatus(col,row,radius,h) uses [rect,label,uiValue,state,uiDocumentSize,tr,special,clonePick,specialName,artActive,artName,mybActive] {
    [h] var y = h-21;
    [rect,y] rect(8,y-3,242,23,2434600);
    [label,y] label(16,y,12,7715308,"X");
    [label,y,uiValue,col] label(31,y,12,16053750,uiValue(col,""));
    [label,y] label(73,y,12,7715308,"Y");
    [label,y,uiValue,row] label(88,y,12,16053750,uiValue(row,""));
    [rect,y] rect(126,y+1,1,14,4671823);
    [state] if (state[3]>1) { [label,y,uiDocumentSize] return label(140,y,12,12041670,uiDocumentSize()); }
    [state,mybActive] if (!state[3] && mybActive()) { [label,y] return label(140,y,12,15846485,"MyPaint"); }
    [state,artActive] if (!state[3] && artActive()) { [label,y,artName,artActive] return label(140,y,12,15846485,artName(artActive())); }
    [state,special] if (!state[3] && special[0]) {
        [label,y,special,clonePick,tr,specialName] return label(140,y,12,15846485,special[0]==1 && !clonePick[0] ? tr("⌥ 點擊取樣","⌥ Click to pick") : specialName(special[0]));
    }
    [label,y,tr] label(140,y,12,12041670,tr("直徑","Size"));
    [label,y,uiValue,radius] return label(175,y,12,16053750,uiValue(radius*2," px"));
}

unverified proc drawCursor(w,h) uses [cursorOpen,state,hoverPoint,pen,cursorStatus,brushStyle,brushSymmetry,beginOverlayClip,endOverlayClip,cursorFootprint,docWidth,docHeight,viewSample,concatView,dockLeft,dockSpan,special,clonePick] {
    [cursorOpen,w,h] if (!cursorOpen(w,h)) { [] return 0; }
    [state,hoverPoint] var px = state[10]==7 ? state[22] : hoverPoint[1];
    [state,hoverPoint] var py = state[10]==7 ? state[23] : hoverPoint[2];
    [viewSample,px,py] var col = viewSample(px,py,0);
    [viewSample,px,py] var row = viewSample(px,py,1);
    [state,pen] var down = state[10]==1 && pen[0];
    [state,pen,down] var radius = down ? pen[8] : state[0];
    [state] if (!state[14]) { [cursorStatus,col,row,radius,h] cursorStatus(col,row,radius,h); }
    [state] if (state[3]>1) { [] return 1; }
    [state,pen,down,brushStyle] var nib = down ? pen[11] : state[3]==1 ? 0 : brushStyle();
    [pen,down,brushSymmetry] var mirror = down ? pen[12] : brushSymmetry();
    [state] var border = 1-state[14];
    // Keep the status line and viewport in screen space, then clip the
    // nib and every symmetry copy to the actual rotated canvas.
    [beginOverlayClip,border,w,h,dockLeft,dockSpan] beginOverlayClip(dockLeft()*border,26*border,dockSpan(w,border),h-82*border);
    [concatView,h] concatView(h);
    [beginOverlayClip,state,h] beginOverlayClip(state[5],h-state[6]-state[8],state[7],state[8]);
    [docWidth,col] var reflectedX = docWidth()-1-col;
    [docHeight,row] var reflectedY = docHeight()-1-row;
    [mirror] if (mirror%2) { [cursorFootprint,reflectedX,row,radius,nib] cursorFootprint(reflectedX,row,radius,nib,1); }
    [mirror] if (mirror>=2) { [cursorFootprint,col,reflectedY,radius,nib] cursorFootprint(col,reflectedY,radius,nib,2); }
    [mirror] if (mirror==3) { [cursorFootprint,reflectedX,reflectedY,radius,nib] cursorFootprint(reflectedX,reflectedY,radius,nib,3); }
    [state,special,clonePick] if (!state[3] && special[0]==1 && clonePick[0]) {
        [clonePick,col] var sx = clonePick[5] ? col+clonePick[6] : clonePick[3];
        [clonePick,row] var sy = clonePick[5] ? row+clonePick[7] : clonePick[4];
        [sx,sy,docWidth,docHeight] if (sx>=0 && sy>=0 && sx<docWidth() && sy<docHeight()) {
            [cursorFootprint,sx,sy,radius] cursorFootprint(sx,sy,radius,0,4);
        }
    }
    [cursorFootprint,col,row,radius,nib] cursorFootprint(col,row,radius,nib,0);
    [endOverlayClip] endOverlayClip();
    [endOverlayClip] endOverlayClip();
    [] return 1;
}
