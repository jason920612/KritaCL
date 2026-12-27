// Geometry lives in document pixels. Edge coordinates keep a one-pixel
// box one pixel wide, with its center between the left and right edges.
// [0] active, [1..4] source left/top/width/height, [5..6] doubled center,
// [7..9] width/height/clockwise angle, [10..12] smooth/flip X/flip Y.
// [13] captured handle, [14..15] press in window points, [16..20] initial
// center, size and angle, [21..23] initial bearing and rotation pivot.
buffer warp[32];

// Handles 3..10 run clockwise from the top-left. Handle 1 is the center,
// handle 2 is a rotation grip, 28 logical points above the top midpoint.
unverified proc warpSide(handle,vertical) uses [] {
    [vertical] if (vertical) {
        [handle] return handle>=2 && handle<=5 ? -1 : handle>=7 && handle<=9;
    }
    [handle] return handle==3 || handle>=9 ? -1 : handle>=5 && handle<=7;
}

// R(view) M R(object) = R(view + sign * object) M, where M is the
// optional view reflection. Flipping the pixels within the box never
// moves the handles. Keep offsets in 1/200 point, with Q24 coefficients,
// until the final rounding so even the pivot follows fractional zoom.
unverified proc warpAxis() uses [viewAngle,mirroredView,warp] {
    [viewAngle,mirroredView,warp] return viewAngle()+(mirroredView() ? -warp[9] : warp[9]);
}

unverified proc warpCenter(vertical) uses [docWidth,docHeight,state,warp,mirroredView,affineSin,viewAngle] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [state] var z = state[4];
    [state,vertical,w,h,z] var base = state[5+vertical]*200+(vertical ? h : w)*z;
    [warp,w,z,mirroredView] var dx = (warp[5]-w)*z*(mirroredView() ? -1 : 1);
    [warp,h,z] var dy = (warp[6]-h)*z;
    [affineSin,viewAngle] var c = affineSin(viewAngle()+90);
    [affineSin,viewAngle] var s = affineSin(viewAngle());
    [base,vertical,dx,dy,c,s] return base*16777216+(vertical ? dx*s+dy*c : dx*c-dy*s);
}

unverified proc warpPoint(handle,vertical) uses [warpSide,warp,state,mirroredView,warpAxis,affineSin,viewRound,warpCenter] {
    [warpSide,handle,warp,state,mirroredView] var u = warpSide(handle,0)*warp[7]*state[4]*(mirroredView() ? -1 : 1);
    [warpSide,handle,warp,state] var v = warpSide(handle,1)*warp[8]*state[4]-(handle==2 ? 5600 : 0);
    [warpAxis] var angle = warpAxis();
    [affineSin,angle] var c = affineSin(angle+90);
    [affineSin,angle] var s = affineSin(angle);
    [viewRound,warpCenter,vertical,u,v,c,s] return viewRound(warpCenter(vertical)+(vertical ? u*s+v*c : u*c-v*s),3355443200);
}

// Omit a side's midpoint when its neighbors are too close for a
// separate handle. Share this rule with the drawing code.
unverified proc warpGripVisible(handle) uses [warp,state] {
    [handle] if (handle==4 || handle==8) { [warp,state] return warp[7]*state[4]>=2400; }
    [handle] if (handle==6 || handle==10) { [warp,state] return warp[8]*state[4]>=2400; }
    [] return 1;
}

// Resolve overlaps by proximity. On a very small box the center remains
// a move target even if every resize handle rounds to the same point.
unverified proc warpHit(x,y) uses [warp,state,warpPoint,warpGripVisible,warpCenter,warpAxis,viewRound,affineSin,viewAbs] {
    [warp,state] if (!warp[0] || state[4]<1) { [] return 0; }
    [] var hit = 0;
    [] var best = 101;
    [] var i = 1;
    [i] while (i<=10) {
        [x,warpPoint,i] var dx = x-warpPoint(i,0);
        [y,warpPoint,i] var dy = y-warpPoint(i,1);
        [dx,dy] var dist = dx*dx+dy*dy;
        [dist,best,i,warpGripVisible] if (dist<best && (i==2 || dist<=64) && warpGripVisible(i)) { [i] hit = i; [dist] best = dist; }
        [i] i = i+1;
    }
    [hit] if (hit) { [hit] return hit; }
    [x,viewRound,warpCenter] var px = x*200-viewRound(warpCenter(0),16777216);
    [y,viewRound,warpCenter] var py = y*200-viewRound(warpCenter(1),16777216);
    [warpAxis] var angle = warpAxis();
    [affineSin,angle] var c = affineSin(angle+90);
    [affineSin,angle] var s = affineSin(angle);
    [viewAbs,px,py,c,s,warp,state] return viewAbs(px*c+py*s)<=warp[7]*state[4]*16777216 &&
        viewAbs(py*c-px*s)<=warp[8]*state[4]*16777216 ? 1 : 2;
}

unverified proc warpSetPose(cx,cy,w,h,angle) uses [warp,uiClamp] {
    [uiClamp,cx] cx = uiClamp(cx,-32768,32768);
    [uiClamp,cy] cy = uiClamp(cy,-32768,32768);
    [warp,cx,cy,w,h,angle] if (warp[5]==cx && warp[6]==cy && warp[7]==w &&
        warp[8]==h && warp[9]==angle) { [] return 0; }
    [warp,cx] warp[5] = cx;
    [warp,cy] warp[6] = cy;
    [warp,w] warp[7] = w;
    [warp,h] warp[8] = h;
    [warp,angle] warp[9] = angle;
    [] return 1;
}

// Project a screen displacement into the document or the box axes.
// Round only once, after inverse rotation, reflection and zoom.
unverified proc warpDelta(dx,dy,axis,vertical) uses [affineSin,mirroredView,viewRound,state] {
    [affineSin,axis] var c = affineSin(axis+90);
    [affineSin,axis] var s = affineSin(axis);
    [vertical,dx,dy,c,s,mirroredView] var value = vertical ? dy*c-dx*s :
        (dx*c+dy*s)*(mirroredView() ? -1 : 1);
    [viewRound,value,state] return viewRound(100*value,state[4]*16777216);
}

unverified proc warpResize(handle,dx,dy,locked) uses [warp,warpSide,warpAxis,warpDelta,viewRound,uiClamp,affineSin,warpSetPose] {
    [warpSide,handle] var u = warpSide(handle,0);
    [warpSide,handle] var v = warpSide(handle,1);
    [warp] var w = warp[18];
    [warp] var h = warp[19];
    [warp] var maxW = 10*warp[3];
    [warp] var maxH = 10*warp[4];
    [u,warpDelta,dx,dy,warpAxis] var dw = u*warpDelta(dx,dy,warpAxis(),0);
    [v,warpDelta,dx,dy,warpAxis] var dh = v*warpDelta(dx,dy,warpAxis(),1);
    [locked] if (locked) {
        // A corner follows the projection onto the initial diagonal.
        // A side controls one scale and expands its other axis evenly.
        [u,v,w,h] var den = u*u*w*w+v*v*h*h;
        [den,dw,w,dh,h] var scale = den+dw*w+dh*h;
        // Limit one common fraction. Clamping each dimension separately
        // would squash the box at either end of a constrained drag.
        [scale,w,den] if (scale*w<den) { [] scale = 1; [w] den = w; }
        [scale,h,den] if (scale*h<den) { [] scale = 1; [h] den = h; }
        [scale,w,maxW,den] if (scale*w>maxW*den) { [maxW] scale = maxW; [w] den = w; }
        [scale,h,maxH,den] if (scale*h>maxH*den) { [maxH] scale = maxH; [h] den = h; }
        [viewRound,w,scale,den] dw = viewRound(w*scale,den)-w;
        [viewRound,h,scale,den] dh = viewRound(h*scale,den)-h;
    }
    [dw,w,maxW,uiClamp] dw = uiClamp(dw,1-w,maxW-w);
    [dh,h,maxH,uiClamp] dh = uiClamp(dh,1-h,maxH-h);
    // Translate by half the change in the rotated size vector. Using
    // doubled center coordinates keeps the opposite side or corner fixed.
    [warp,affineSin] var c = affineSin(warp[20]+90);
    [warp,affineSin] var s = affineSin(warp[20]);
    [warp,viewRound,u,v,dw,dh,c,s] var cx = warp[16]+viewRound(u*dw*c-v*dh*s,16777216);
    [warp,viewRound,u,v,dw,dh,c,s] var cy = warp[17]+viewRound(u*dw*s+v*dh*c,16777216);
    [warpSetPose,cx,cy,w,h,dw,dh,warp] return warpSetPose(cx,cy,w+dw,h+dh,warp[20]);
}

// Every sample starts from the original press. Revisiting the same
// location is idempotent even after crossing the rotation branch cut,
// reaching a size limit or toggling Shift during a drag.
unverified proc warpDrag(kind,flags,x,y) uses [warp,state,warpHit,warpPoint,viewBearing,warpSetPose,warpDelta,viewAngle,warpResize,mirroredView,viewRound,wrappedAngle] {
    [warp,state] if (!warp[0] || state[4]<1) { [] return 0; }
    [kind] if (kind==1) {
        [warp,warpHit,x,y] warp[13] = warpHit(x,y);
        [warp,x] warp[14] = x;
        [warp,y] warp[15] = y;
        [] var i = 0;
        [i] while (i<5) {
            [warp,i] warp[16+i] = warp[5+i];
            [i] i = i+1;
        }
        [warp,warpPoint] warp[22] = warpPoint(1,0);
        [warp,warpPoint] warp[23] = warpPoint(1,1);
        [warp,viewBearing,x,y] warp[21] = viewBearing(x-warp[22],y-warp[23]);
        [] return 0;
    }
    [warp] var handle = warp[13];
    [kind,handle] if (!handle || (kind!=6 && kind!=2)) { [] return 0; }
    [kind] if (kind==2) { [warp] warp[13] = 0; }
    [x,warp] var dx = x-warp[14];
    [y,warp] var dy = y-warp[15];
    [dx,dy] if (!dx && !dy) { [warpSetPose,warp] return warpSetPose(warp[16],warp[17],warp[18],warp[19],warp[20]); }
    [handle] if (handle==1) {
        [warp,warpDelta,dx,dy,viewAngle] var cx = warp[16]+2*warpDelta(dx,dy,viewAngle(),0);
        [warp,warpDelta,dx,dy,viewAngle] var cy = warp[17]+2*warpDelta(dx,dy,viewAngle(),1);
        [warpSetPose,cx,cy,warp] return warpSetPose(cx,cy,warp[18],warp[19],warp[20]);
    }
    [flags] var locked = flags/131072%2;
    [handle] if (handle==2) {
        [x,warp] var rx = x-warp[22];
        [y,warp] var ry = y-warp[23];
        [rx,ry] if (rx*rx+ry*ry<16) { [] return 0; }
        [viewBearing,rx,ry,warp] var delta = viewBearing(rx,ry)-warp[21];
        [warp,delta,mirroredView] var angle = warp[20]+(mirroredView() ? -delta : delta);
        [locked] if (locked) { [viewRound,angle] angle = 15*viewRound(angle,15); }
        [warpSetPose,warp,wrappedAngle,angle] return warpSetPose(warp[16],warp[17],warp[18],warp[19],wrappedAngle(angle));
    }
    [warpResize,handle,dx,dy,locked] return warpResize(handle,dx,dy,locked);
}
