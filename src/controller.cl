// Shared view state. [0..4] brush radius, RGB, opacity, tool, zoom percent.
// [5..9] canvas rectangle in window points (top left origin), image pointer.
// [10..13] active drag, pan anchor x/y, previous tool + 1 during Space.
// Event results: 0 idle, 1 refresh view, 2 pixels changed, 3 save, 4 close.
buffer state[64];

unverified proc controlResize(w,h) uses [state,uiClamp,paintUp] {
    [paintUp] paintUp();
    [state] state[10] = 0;
    // Always allow a pasteboard margin of at least twelve points.
    [w] var zx = (w-324)/12;
    [h] var zy = (h-106)/8;
    [state,uiClamp,zx,zy] state[4] = uiClamp(zx<zy ? zx : zy,1,800);
    [state] state[7] = state[4]*12;
    [state] state[8] = state[4]*8;
    [state,w] state[5] = 52+(w-300-state[7])/2;
    [state,h] state[6] = 56+(h-82-state[8])/2;
    [] return 1;
}

unverified proc controlInit(canvas,w,h) uses [state,controlResize] {
    [state] state[0] = 6;
    [state] state[1] = 1777707;
    [state] state[2] = 100;
    [state] state[3] = 0;
    [state,canvas] state[9] = canvas;
    [state] state[13] = 0;
    [controlResize,w,h] return controlResize(w,h);
}

unverified proc zoomAround(w,h,requested,cx,cy) uses [uiClamp,state] {
    [uiClamp,requested] var zoom = uiClamp(requested,5,800);
    [state] var previous = state[4];
    [zoom,previous] if (zoom==previous) { [] return 0; }
    // Anchor to the requested point, keeping a grab area visible after zoom.
    [state,cx,zoom,previous,uiClamp,w] state[5] = uiClamp(cx-(cx-state[5])*zoom/previous,84-zoom*12,w-280);
    [state,cy,zoom,previous,uiClamp,h] state[6] = uiClamp(cy-(cy-state[6])*zoom/previous,88-zoom*8,h-58);
    [state,zoom] state[7] = zoom*12;
    [state,zoom] state[8] = zoom*8;
    [state,zoom] state[4] = zoom;
    [] return 1;
}

unverified proc controlZoom(w,h,requested) uses [zoomAround] {
    [zoomAround,w,h,requested] return zoomAround(w,h,requested,52+(w-300)/2,56+(h-82)/2);
}

// Wheel zoom is relative to the pixel under the cursor. Ignore momentum
// while the brush owns a stroke, or the controls own a slider.
unverified proc scrollZoom(delta,x,y,w,h) uses [state,uiClamp,zoomAround] {
    [state,x,y,w,h,delta] if (!delta || state[10] || x<52 || x>=w-248 || y<56 || y>=h-26) {
        [] return 0;
    }
    [state] var z = state[4];
    [delta,uiClamp] var strength = uiClamp(delta<0 ? -delta : delta,1,25);
    [z,strength] var step = 1+z*strength/100;
    [zoomAround,w,h,z,delta,step,x,y] return zoomAround(w,h,z+(delta>0 ? step : -step),x,y);
}

unverified proc controlAction(action,w,h) uses [state,paintUndo,paintRedo,paintClear,controlZoom,controlResize] {
    [action] if (action==2) { [paintUndo] return paintUndo()*2; }
    [action] if (action==3) { [paintRedo] return paintRedo()*2; }
    [action] if (action==4) { [paintClear] return paintClear()*2; }
    [action] if (action==5) { [] return 3; }
    [action] if (action==6) { [controlZoom,w,h,state] return controlZoom(w,h,state[4]*4/5); }
    [action] if (action==7) { [controlResize,w,h] return controlResize(w,h); }
    [action] if (action==8) { [controlZoom,w,h,state] return controlZoom(w,h,(state[4]*5+3)/4); }
    [action] if (action==9) { [state] state[10] = 3; }
    [] return 1;
}

unverified proc controlPress(x,y,w,h) uses [state,paintUp,uiHit,controlAction,load32,rasterOffset,paintDown] {
    // Finalize a stroke on a fresh press even if the previous release was lost.
    [paintUp] paintUp();
    [state] state[10] = 0;
    [uiHit,x,y,w,h] var hit = uiHit(x,y,w,h);
    [hit] if (hit) { [controlAction,hit,w,h] return controlAction(hit,w,h); }
    [state] if (state[3]==3) {
        [state] state[10] = 2;
        [state,x] state[11] = x-state[5];
        [state,y] state[12] = y-state[6];
        [] return 0;
    }
    [state,x,y] if (x<state[5] || y<state[6] || x>=state[5]+state[7] || y>=state[6]+state[8]) {
        [] return 0;
    }
    [state,x] var col = (x-state[5])*100/state[4];
    [state,y] var row = (y-state[6])*100/state[4];
    [state] if (state[3]==2) {
        [state,load32,rasterOffset,col,row] state[1] = load32(state[9],rasterOffset(col,row))%16777216;
        [state] state[3] = 0;
        [] return 1;
    }
    [state] state[10] = 1;
    [paintDown,col,row,state] return 2*paintDown(col,row,state[0],state[1],state[2],state[3]==1);
}

unverified proc pointerEvent(kind,x,y,w,h) uses [controlPress,state,paintMove,paintUp,uiDrag,uiClamp] {
    [kind] if (kind==1) { [controlPress,x,y,w,h] return controlPress(x,y,w,h); }
    [kind] if (kind!=2 && kind!=6) { [] return 0; }
    [state] var drag = state[10];
    [kind] if (kind==2) { [state] state[10] = 0; }
    [drag] if (drag==3) { [uiDrag,x,y,w,h] return uiDrag(x,y,w,h); }
    [drag] if (drag==2) {
        [state,uiClamp,x,w] state[5] = uiClamp(x-state[11],84-state[7],w-280);
        [state,uiClamp,y,h] state[6] = uiClamp(y-state[12],88-state[8],h-58);
        [] return 1;
    }
    [drag] if (drag!=1) { [] return 0; }
    // Capture remains with the brush through mouse-up. Crossing the toolbar
    // must not activate its controls, nor paint underneath a hidden panel.
    [uiClamp,x,w,state] var col = (uiClamp(x,52,w-249)-state[5])*100/state[4];
    [uiClamp,y,h,state] var row = (uiClamp(y,56,h-27)-state[6])*100/state[4];
    [paintMove,col,row] var changed = paintMove(col,row);
    [kind] if (kind==2) { [paintUp] paintUp(); }
    [changed] return 2*changed;
}

unverified proc keyReleased(keyCode) uses [state] {
    [keyCode,state] if (keyCode!=49 || !state[13]) { [] return 0; }
    [state] if (state[3]==3) { [state] state[3] = state[13]-1; }
    [state] state[13] = 0;
    [] return 1;
}

unverified proc keyEvent(keyCode,modifierFlags,w,h) uses [state,controlAction,controlZoom,uiClamp,paintUp] {
    [modifierFlags] var command = modifierFlags/1048576%2;
    [modifierFlags] var shift = modifierFlags/131072%2;
    [keyCode] var k = keyCode;
    [command,k] if (command && (k==12 || k==13)) { [] return 4; }
    [command,k] if (command && k==1) { [] return 3; }
    [command,k] if (command && k==6) {
        [state] state[10] = 0;
        [controlAction,shift,w,h] return controlAction(shift ? 3 : 2,w,h);
    }
    [k] if (k==24 || k==69 || k==27 || k==78 || k==29 || k==82 || k==18) {
        [paintUp] paintUp();
        [state] state[10] = 0;
        [k] if (k==18) { [controlZoom,w,h] return controlZoom(w,h,100); }
        [controlAction,k,w,h] return controlAction(k==29 || k==82 ? 7 : k==24 || k==69 ? 8 : 6,w,h);
    }
    [command] if (command) { [] return 0; }
    [k] if (k==49) {
        [state] if (state[13]) { [] return 0; }
        [state] state[13] = state[3]+1;
        [state] state[3] = 3;
        [] return 1;
    }
    [k] if (k==11 || k==14 || k==34 || k==4) {
        [state] state[13] = 0;
        [state,k] state[3] = k==11 ? 0 : k==14 ? (state[3]==1 ? 0 : 1) : k==34 ? 2 : 3;
        [] return 1;
    }
    [k] if (k==30 || k==33) {
        [state] var step = 1+state[0]/8;
        [state,uiClamp,k,step] state[0] = uiClamp(state[0]+(k==30 ? step : -step),1,100);
        [] return 1;
    }
    [] return 0;
}
