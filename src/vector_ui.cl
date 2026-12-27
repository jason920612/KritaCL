// Shape tools share the raster gesture, but editable objects live in their
// own document. Handle drags keep a candidate box outside the undo history.
buffer vDrag[8]; // x0 y0 x1 y1, press x/y, handle, object index

unverified proc vectorMode() uses [state] { [state] return state[19]; }
unverified proc vectorEditing() uses [state] { [state] return state[19] && state[3]==10; }

unverified proc vectorComposite(base) uses [state,vDrag,vectorSelected,vectorPixels,vectorPreview] {
    [state] if (!state[19]) { [base] return base; }
    [state,vDrag,vectorSelected] if (state[10]==6 && vDrag[7]==vectorSelected()) {
        [vectorPreview,base,vDrag] return vectorPreview(base,vDrag[0],vDrag[1],vDrag[2],vDrag[3]);
    }
    [vectorPixels,base] return vectorPixels(base);
}

unverified proc uiToolKind() uses [state,vectorSelected,vectorGet] {
    [state] if (state[3]!=10) { [state] return state[3]; }
    [vectorSelected] var item = vectorSelected();
    [item,vectorGet] return item<0 ? 10 : vectorGet(item,0);
}

unverified proc vectorReadStyle() uses [vectorSelected,vectorGet,state] {
    [vectorSelected] var item = vectorSelected();
    [item] if (item<0) { [] return 0; }
    [vectorGet,item] var radius = vectorGet(item,5);
    [radius] if (radius) { [state,radius] state[0] = radius; }
    [state,vectorGet,item] state[1] = vectorGet(item,6);
    [state,vectorGet,item] state[2] = vectorGet(item,7);
    [state,radius] state[15] = !radius;
    [] return 1;
}

unverified proc vectorWriteStyle() uses [vectorEditing,vectorSelected,vectorGet,state,vectorStyle] {
    [vectorEditing] if (!vectorEditing()) { [] return 0; }
    [vectorSelected] var item = vectorSelected();
    [item] if (item<0) { [] return 0; }
    [vectorGet,item,state] var radius = vectorGet(item,0)==7 || !state[15] ? state[0] : 0;
    [vectorGet,item,radius,state] if (vectorGet(item,5)==radius && vectorGet(item,6)==state[1] &&
        vectorGet(item,7)==state[2]) { [] return 0; }
    [vectorStyle,radius,state] return vectorStyle(radius,state[1],state[2]);
}

unverified proc leaveVectorMode() uses [state] {
    [state] if (!state[19]) { [] return 0; }
    [state] state[19] = 0;
    [state] state[10] = 0;
    [state] state[13] = 0;
    [state] if (state[3]==10) { [state] state[3] = 0; }
    [] return 1;
}

unverified proc enterVectorEdit() uses [paintUp,state,vectorSelected,vectorCount,vectorSelect,vectorReadStyle] {
    [paintUp] paintUp();
    [state] state[19] = 1;
    [state] state[10] = 0;
    [state] state[13] = 0;
    [state] state[3] = 10;
    [state] if (!state[2]) { [state] state[2] = 1; }
    [vectorSelected,vectorCount] if (vectorSelected()<0 && vectorCount()) {
        [vectorSelect,vectorCount] vectorSelect(vectorCount()-1);
    }
    [vectorReadStyle] vectorReadStyle();
    [] return 1;
}

unverified proc vectorToggleMode() uses [state,leaveVectorMode,paintUp] {
    [state] if (state[19]) { [leaveVectorMode] return leaveVectorMode(); }
    [paintUp] paintUp();
    [state] state[19] = 1;
    [state] state[10] = 0;
    [state] state[13] = 0;
    [state] if (!state[2]) { [state] state[2] = 1; }
    [state] if (state[3]<7 || state[3]>9) { [state] state[3] = 8; }
    [] return 1;
}

unverified proc vectorHistoryCommand(redo) uses [state,vectorUndo,vectorRedo,vectorEditing,vectorReadStyle] {
    [state] state[10] = 0;
    [redo] if (redo) { [vectorRedo] vectorRedo(); } else { [vectorUndo] vectorUndo(); }
    [vectorEditing] if (vectorEditing()) { [vectorReadStyle] vectorReadStyle(); }
    [] return 1;
}

unverified proc vectorNudge(direction,step) uses [state,vectorEditing,vectorSelected,vectorMove] {
    [vectorEditing,vectorSelected,state] if (!vectorEditing() || vectorSelected()<0 || state[10]) { [] return 0; }
    [vectorMove,direction,step] return vectorMove(direction==0 ? -step : direction==1 ? step : 0,
        direction==2 ? step : direction==3 ? -step : 0);
}

// Called only after UI activation, never while drawing raster pixels.
unverified proc vectorPanelChange() uses [state,leaveVectorMode,vectorWriteStyle] {
    [state] if (!state[19]) { [] return 0; }
    [state] if (state[3]<2 || (state[3]>=4 && state[3]<=6)) {
        [leaveVectorMode] return leaveVectorMode();
    }
    [vectorWriteStyle] return vectorWriteStyle();
}

// Handle 0 moves the whole object. The four corners keep the endpoint
// order used when the user drew the object, including reversed drags.
unverified proc vectorHandle(x,y,item) uses [vectorGet,state] {
    [item] if (item<0) { [] return -1; }
    [vectorGet,item] var x0 = vectorGet(item,1);
    [vectorGet,item] var y0 = vectorGet(item,2);
    [vectorGet,item] var x1 = vectorGet(item,3);
    [vectorGet,item] var y1 = vectorGet(item,4);
    [state] var tol = (600+state[4]-1)/state[4];
    [x,x0,tol] var left = x>=x0-tol && x<=x0+tol;
    [x,x1,tol] var right = x>=x1-tol && x<=x1+tol;
    [y,y0,tol] var top = y>=y0-tol && y<=y0+tol;
    [y,y1,tol] var bottom = y>=y1-tol && y<=y1+tol;
    [left,top] if (left && top) { [] return 1; }
    [right,bottom] if (right && bottom) { [] return 2; }
    [vectorGet,item] if (vectorGet(item,0)!=7) {
        [left,bottom] if (left && bottom) { [] return 3; }
        [right,top] if (right && top) { [] return 4; }
    }
    [x,x0,x1,tol,y,y0,y1] return x>=(x0+x1)/2-tol && x<=(x0+x1)/2+tol &&
        y>=(y0+y1)/2-tol && y<=(y0+y1)/2+tol ? 0 : -1;
}

unverified proc vectorPress(x,y) uses [state,vectorSelected,vectorHandle,vectorHit,vectorSelect,vectorReadStyle,vectorGet,vDrag] {
    [vectorSelected] var item = vectorSelected();
    [vectorHandle,x,y,item] var handle = vectorHandle(x,y,item);
    [handle] if (handle<0) {
        [vectorHit,x,y] item = vectorHit(x,y);
        [vectorSelect,item] vectorSelect(item);
        [item] if (item<0) { [] return 1; }
        [vectorReadStyle] vectorReadStyle();
        [] handle = 0;
    }
    [vDrag,vectorGet,item] vDrag[0] = vectorGet(item,1);
    [vDrag,vectorGet,item] vDrag[1] = vectorGet(item,2);
    [vDrag,vectorGet,item] vDrag[2] = vectorGet(item,3);
    [vDrag,vectorGet,item] vDrag[3] = vectorGet(item,4);
    [vDrag,x] vDrag[4] = x;
    [vDrag,y] vDrag[5] = y;
    [vDrag,handle] vDrag[6] = handle;
    [vDrag,item] vDrag[7] = item;
    [state] state[10] = 6;
    [] return 1;
}

unverified proc vectorDrag(x,y,release) uses [vDrag,vectorGet,vectorSelected,uiClamp,vectorSet,vectorClampDelta,docWidth,docHeight] {
    [vDrag] var item = vDrag[7];
    [item,vectorSelected] if (item!=vectorSelected()) { [] return 1; }
    [vectorGet,item] var x0 = vectorGet(item,1);
    [vectorGet,item] var y0 = vectorGet(item,2);
    [vectorGet,item] var x1 = vectorGet(item,3);
    [vectorGet,item] var y1 = vectorGet(item,4);
    [vDrag] var handle = vDrag[6];
    [x,vDrag] var dx = x-vDrag[4];
    [y,vDrag] var dy = y-vDrag[5];
    [docWidth] var xmax = docWidth()-1;
    [docHeight] var ymax = docHeight()-1;
    [handle] if (!handle) {
        [vectorClampDelta,dx,x0,x1,xmax] dx = vectorClampDelta(x0,x1,dx,xmax);
        [vectorClampDelta,dy,y0,y1,ymax] dy = vectorClampDelta(y0,y1,dy,ymax);
    }
    [vDrag,uiClamp,x0,handle,dx,xmax] vDrag[0] = uiClamp(x0+(handle==2 || handle==4 ? 0 : dx),0,xmax);
    [vDrag,uiClamp,y0,handle,dy,ymax] vDrag[1] = uiClamp(y0+(handle==2 || handle==3 ? 0 : dy),0,ymax);
    [vDrag,uiClamp,x1,handle,dx,xmax] vDrag[2] = uiClamp(x1+(handle==1 || handle==3 ? 0 : dx),0,xmax);
    [vDrag,uiClamp,y1,handle,dy,ymax] vDrag[3] = uiClamp(y1+(handle==1 || handle==4 ? 0 : dy),0,ymax);
    [release,vDrag,x0,y0,x1,y1] if (release && (vDrag[0]!=x0 || vDrag[1]!=y0 || vDrag[2]!=x1 || vDrag[3]!=y1)) {
        [vectorSet,vectorGet,item,vDrag] vectorSet(vectorGet(item,0),vDrag[0],vDrag[1],vDrag[2],vDrag[3],
            vectorGet(item,5),vectorGet(item,6),vectorGet(item,7));
    }
    [] return 1;
}

unverified proc vectorAnchor(x,y) uses [rect] {
    [rect,x,y] rect(x-5,y-5,10,10,1710877);
    [rect,x,y] rect(x-4,y-4,8,8,16777215);
    [rect,x,y] return rect(x-3,y-3,6,6,2915255);
}

unverified proc drawVectorHandles(w,h) uses [vectorEditing,vectorSelected,vectorGet,state,vDrag,uiSelection,vectorAnchor,disk,line,viewColumn] {
    [vectorEditing] if (!vectorEditing()) { [] return 0; }
    [vectorSelected] var item = vectorSelected();
    [item] if (item<0) { [] return 0; }
    [state] var drag = state[10]==6;
    [drag,vDrag,vectorGet,item] var x0 = drag ? vDrag[0] : vectorGet(item,1);
    [drag,vDrag,vectorGet,item] var y0 = drag ? vDrag[1] : vectorGet(item,2);
    [drag,vDrag,vectorGet,item] var x1 = drag ? vDrag[2] : vectorGet(item,3);
    [drag,vDrag,vectorGet,item] var y1 = drag ? vDrag[3] : vectorGet(item,4);
    [vectorGet,item] var box = vectorGet(item,0)!=7;
    [box] if (box) { [uiSelection,w,h,x0,y0,x1,y1] uiSelection(w,h,x0,y0,x1,y1); }
    [state,x0,viewColumn] x0 = state[5]+(viewColumn(x0)*2+1)*state[4]/200;
    [state,y0] y0 = state[6]+(y0*2+1)*state[4]/200;
    [state,x1,viewColumn] x1 = state[5]+(viewColumn(x1)*2+1)*state[4]/200;
    [state,y1] y1 = state[6]+(y1*2+1)*state[4]/200;
    [vectorAnchor,x0,y0] vectorAnchor(x0,y0);
    [vectorAnchor,x1,y1] vectorAnchor(x1,y1);
    [box] if (box) {
        [vectorAnchor,x0,y1] vectorAnchor(x0,y1);
        [vectorAnchor,x1,y0] vectorAnchor(x1,y0);
    }
    [x0,x1] var cx = (x0+x1)/2;
    [y0,y1] var cy = (y0+y1)/2;
    [disk,cx,cy] disk(cx,cy,7,1710877);
    [disk,cx,cy] disk(cx,cy,6,16777215);
    [line,cx,cy] line(cx-3,cy,cx+3,cy,2,2915255);
    [line,cx,cy] return line(cx,cy-3,cx,cy+3,2,2915255);
}

unverified proc uiVectorStatus(w,y) uses [uiRound,label,vectorMode,vectorEditing,vectorCount,uiValue] {
    [uiRound,y,vectorMode] uiRound(255,y+3,57,20,vectorMode() ? 2513283 : 3750462);
    [uiRound,y,vectorEditing] uiRound(318,y+3,57,20,vectorEditing() ? 2513283 : 3750462);
    [label,y] label(263,y+5,12,14935786,"向量 K");
    [label,y] label(326,y+5,12,14935786,"編輯 M");
    [w,vectorMode] if (w>=1000 && vectorMode()) {
        [label,y,uiValue,vectorCount] label(389,y+5,12,12041670,uiValue(vectorCount()," 個物件"));
    }
    [] return 0;
}
