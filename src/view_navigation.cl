// The displayed image has its own angle, independent of canvas history.
// Rotation gestures measure the change in bearing about the visible
// workspace center. Near that center a horizontal scrub avoids a jump.
buffer turnDrag[6]; // initial angle, x, y, pointer x, bearing, horizontal
buffer turnOrigin[12]; // base angle/x/y, last angle/x/y and layout signature

unverified proc rotatedFit(span,h,border) uses [affineSin,viewAbs,viewAngle,docWidth,docHeight,uiClamp] {
    [viewAbs,affineSin,viewAngle] var c = viewAbs(affineSin(viewAngle()+90));
    [viewAbs,affineSin,viewAngle] var s = viewAbs(affineSin(viewAngle()));
    [docWidth,docHeight,c,s] var width = docWidth()*c+docHeight()*s;
    [docWidth,docHeight,c,s] var height = docWidth()*s+docHeight()*c;
    [span,width] var zx = (span-24)*1677721600/width;
    [h,border,height] var zy = (h-24-border*82)*1677721600/height;
    [uiClamp,zx,zy] return uiClamp(zx<zy ? zx : zy,1,800);
}

// A rotated rectangle can be entirely off screen even when its axis-
// aligned bounds cover a corner of the viewport. Limit the pan on the
// separating axes of BOTH rectangles, leaving a small reachable area.
unverified proc viewLimit(factor,distance,reach) uses [viewAbs] {
    [viewAbs,distance] var d = viewAbs(distance);
    [reach,d] if (d<=reach || !d) { [factor] return factor; }
    [reach,d] var f = reach*1048576/d;
    [factor,f] return f<factor ? f : factor;
}
unverified proc rotatedPan(w,h,x,y) uses [state,viewAngle,affineSin,viewAbs,viewRound,viewLimit,docWidth,docHeight,dockSpan,dockPivot] {
    [state] var border = 1-state[14];
    // Half lengths in 1/200 pt. Inset both rectangles by at most 16pt.
    [w,border,dockSpan] var vw = (dockSpan(w,border)-32)*100;
    [h,border] var vh = (h-82*border-32)*100;
    [docWidth,state] var rw = docWidth()*state[4];
    [docHeight,state] var rh = docHeight()*state[4];
    [rw] var iw = rw>3200 ? rw-3200 : 0;
    [rh] var ih = rh>3200 ? rh-3200 : 0;
    [w,border,rw,dockPivot] var baseX = dockPivot(w,border)*100-rw;
    [h,border,rh] var baseY = (h+30*border)*100-rh;
    [x,baseX] var dx = x*200-baseX;
    [y,baseY] var dy = y*200-baseY;
    [affineSin,viewAngle] var c = affineSin(viewAngle()+90);
    [affineSin,viewAngle] var s = affineSin(viewAngle());
    [viewAbs,c] var ac = viewAbs(c);
    [viewAbs,s] var asine = viewAbs(s);
    [viewLimit,dx,vw,iw,ih,ac,asine] var f = viewLimit(1048576,dx,vw+(iw*ac+ih*asine)/16777216);
    [viewLimit,dy,vh,iw,ih,ac,asine,f] f = viewLimit(f,dy,vh+(iw*asine+ih*ac)/16777216);
    [viewLimit,f,dx,dy,c,s,iw,vw,vh,ac,asine] f = viewLimit(f,(dx*c+dy*s)/16777216,iw+(vw*ac+vh*asine)/16777216);
    [viewLimit,f,dx,dy,c,s,ih,vw,vh,ac,asine] f = viewLimit(f,(dy*c-dx*s)/16777216,ih+(vw*asine+vh*ac)/16777216);
    [state,viewRound,baseX,dx,f] state[5] = viewRound(baseX+dx*f/1048576,200);
    [state,viewRound,baseY,dy,f] state[6] = viewRound(baseY+dy*f/1048576,200);
    [] return 1;
}

// Use the original pan for a series of turns. Never compound the
// rounding at each keyboard step or each pointer event. Panning, a new
// scale, different dimensions or a changed viewport start a fresh series.
unverified proc setViewAngle(degrees,w,h) uses [state,wrappedAngle,viewAngle,turnOrigin,docWidth,docHeight,viewRound,viewAbs,positionCanvas,affineSin,dockPivot] {
    [wrappedAngle,degrees] var target = wrappedAngle(degrees);
    [target,viewAngle] if (target==viewAngle()) { [] return 1; }
    [state] var border = 1-state[14];
    [w,border,docWidth,state,dockPivot] var ox = dockPivot(w,border)*100-docWidth()*state[4];
    [h,border,docHeight,state] var oy = (h+30*border)*100-docHeight()*state[4];
    [state,turnOrigin,ox,oy,w,h] if (!turnOrigin[11] || turnOrigin[3]!=state[21] ||
        turnOrigin[4]!=state[5] || turnOrigin[5]!=state[6] || turnOrigin[6]!=ox ||
        turnOrigin[7]!=oy || turnOrigin[8]!=w || turnOrigin[9]!=h || turnOrigin[10]!=state[4]) {
        [turnOrigin,state] turnOrigin[0] = state[21];
        [turnOrigin,state] turnOrigin[1] = state[5];
        [turnOrigin,state] turnOrigin[2] = state[6];
        [turnOrigin,ox] turnOrigin[6] = ox;
        [turnOrigin,oy] turnOrigin[7] = oy;
        [turnOrigin,w] turnOrigin[8] = w;
        [turnOrigin,h] turnOrigin[9] = h;
        [turnOrigin,state] turnOrigin[10] = state[4];
        [turnOrigin] turnOrigin[11] = 1;
    }
    [target,turnOrigin] var delta = target-turnOrigin[0];
    [affineSin,delta] var c = affineSin(delta+90);
    [affineSin,delta] var s = affineSin(delta);
    [turnOrigin,ox] var dx = turnOrigin[1]*200-ox;
    [turnOrigin,oy] var dy = turnOrigin[2]*200-oy;
    [state,target] state[21] = target;
    [viewAbs,dx,dy] if (viewAbs(dx)<=200 && viewAbs(dy)<=200) {
        [state,turnOrigin] state[5] = turnOrigin[1];
        [state,turnOrigin] state[6] = turnOrigin[2];
    } else {
        [viewRound,ox,dx,dy,c,s] var x = viewRound(ox*16777216+dx*c-dy*s,3355443200);
        [viewRound,oy,dx,dy,c,s] var y = viewRound(oy*16777216+dx*s+dy*c,3355443200);
        [positionCanvas,w,h,x,y] positionCanvas(w,h,x,y);
    }
    [turnOrigin,target] turnOrigin[3] = target;
    [turnOrigin,state] turnOrigin[4] = state[5];
    [turnOrigin,state] turnOrigin[5] = state[6];
    [] return 1;
}

unverified proc turnView(step,w,h) uses [state,dismissPickers,setViewAngle,viewAngle] {
    [state] if (state[10] && state[10]!=4) { [] return 0; }
    [dismissPickers] dismissPickers();
    [setViewAngle,viewAngle,step,w,h] return setViewAngle(step ? viewAngle()+step : 0,w,h);
}

// atan2 rounded to the closest integral degree using adjacent cross
// products in the first quadrant. No device-specific floating-point ABI.
unverified proc viewBearing(dx,dy) uses [viewAbs,affineSin] {
    [viewAbs,dx] var x = viewAbs(dx);
    [viewAbs,dy] var y = viewAbs(dy);
    [x] if (!x) { [dy] return dy<0 ? -90 : 90; }
    [] var low = 0;
    [] var high = 90;
    [low,high] while (high-low>1) {
        [low,high] var mid = (low+high)/2;
        [affineSin,x,y,mid] if (x*affineSin(mid)<y*affineSin(90-mid)) { [mid] low = mid; }
        else { [mid] high = mid; }
    }
    [x,y,low,high,affineSin] var angle = x*(affineSin(low)+affineSin(high))<y*(affineSin(90-low)+affineSin(90-high)) ? high : low;
    [dx] if (dx<0) { [angle] angle = 180-angle; }
    [angle,dy] return dy<0 ? -angle : angle;
}

unverified proc cancelTurn() uses [state,turnDrag,turnOrigin] {
    [state] if (state[10]!=8) { [] return 0; }
    [state,turnDrag] state[21] = turnDrag[0];
    [state,turnDrag] state[5] = turnDrag[1];
    [state,turnDrag] state[6] = turnDrag[2];
    [state] state[10] = 0;
    [turnOrigin] turnOrigin[11] = 0;
    [] return 1;
}

unverified proc turnGesture(kind,mods,x,y,w,h) uses [state,turnDrag,viewBearing,viewAngle,setViewAngle,popupOpen,blendPopup,dockPivot,dockLeft,dockRight] {
    [state] var b = 1-state[14];
    [x,w,b,dockPivot] var dx = x-dockPivot(w,b)/2;
    [y,h,b] var dy = y-(h+30*b)/2;
    [state] if (state[10]==8) {
        [kind] if (kind!=6 && kind!=2) { [] return 0; }
        [turnDrag,dx,dy] if (turnDrag[5] || dx*dx+dy*dy>=64) {
            [turnDrag,viewBearing,dx,dy,x] var change = turnDrag[5] ? (x-turnDrag[3])/2 : viewBearing(dx,dy)-turnDrag[4];
            [setViewAngle,turnDrag,change,w,h] setViewAngle(turnDrag[0]+change,w,h);
        }
        [kind] if (kind==2) { [state] state[10] = 0; }
        [] return 1;
    }
    [kind,state,mods,popupOpen,blendPopup] if (kind!=1 || !state[13] || state[10] || mods/262144%8 ||
        (!state[25] && !(mods/131072%2)) || popupOpen() || blendPopup[0]) { [] return 0; }
    [x,y,b,w,h,dockLeft,dockRight] if (x<dockLeft()*b || y<56*b || x>=w-dockRight()*b || y>=h-26*b) { [] return 0; }
    [turnDrag,viewAngle] turnDrag[0] = viewAngle();
    [turnDrag,state] turnDrag[1] = state[5];
    [turnDrag,state] turnDrag[2] = state[6];
    [turnDrag,x] turnDrag[3] = x;
    [turnDrag,dx,dy,viewBearing] turnDrag[4] = viewBearing(dx,dy);
    [turnDrag,dx,dy] turnDrag[5] = dx*dx+dy*dy<256;
    [state] state[10] = 8;
    [] return 1;
}
