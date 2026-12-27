// Rotate the displayed image clockwise in window coordinates, after the
// optional horizontal mirror. The nominal (unrotated) origin stays in
// state[5..6]. Width/height are rounded only for UI layout, never used as
// the center of the image. The exact center has units of 1/200 pt.
unverified proc viewAngle() uses [state] { [state] return state[21]; }

unverified proc wrappedAngle(degrees) uses [] {
    [degrees] return (degrees%360+539)%360-179;
}

unverified proc viewAbs(n) uses [] { [n] return n<0 ? -n : n; }
unverified proc viewRound(n,d) uses [] {
    [n,d] return n<0 ? -((-n+d/2)/d) : (n+d/2)/d;
}
unverified proc viewFloor(n,d) uses [] {
    [n,d] return n<0 ? -((-n+d-1)/d) : n/d;
}

// One inverse rotation. The center of the pointer's logical pixel is
// sampled on rotated axes so a reversed axis has a half-open last edge.
// Preserve the original pixel mapping exactly when the view is upright.
unverified proc viewSample(x,y,vertical) uses [state,viewAngle,docWidth,docHeight,affineSin,viewFloor,viewColumn,canvasColumn] {
    [state] var z = state[4];
    [viewAngle] var angle = viewAngle();
    [angle] if (!angle) {
        [vertical,state,y,z,canvasColumn,x] return vertical ? (y-state[6])*100/z : canvasColumn(x);
    }
    [docWidth,z] var width = docWidth()*z;
    [docHeight,z] var height = docHeight()*z;
    [state,x,width] var dx = (x-state[5])*200+100-width;
    [state,y,height] var dy = (y-state[6])*200+100-height;
    [angle,affineSin] var c = affineSin(angle+90);
    [angle,affineSin] var s = affineSin(angle);
    [vertical,dx,dy,c,s,width,height] var local = vertical ?
        dy*c-dx*s+height*16777216 : dx*c+dy*s+width*16777216;
    // At Fit, a long single-row image can be narrower than the logical
    // pointer grid. Let the nearest screen pixel hit that thin axis up to
    // half a grid diagonal away. Never widen a normal-sized document.
    [vertical,width,height] var span = vertical ? height : width;
    [span,local] if (span<100 && local>= -142*16777216 && local<(2*span+142)*16777216) {
        [local,span] local = local<0 ? 0 : local>=2*span*16777216 ? 2*span*16777216-1 : local;
    }
    [local,z,viewFloor] var pixel = viewFloor(local,33554432*z);
    [vertical,pixel,viewColumn] return vertical ? pixel : viewColumn(pixel);
}
unverified proc viewContains(x,y) uses [state,viewAngle,viewSample,docWidth,docHeight] {
    [viewAngle] if (!viewAngle()) {
        [state,x,y] return x>=state[5] && y>=state[6] && x<state[5]+state[7] && y<state[6]+state[8];
    }
    [viewSample,x,y] var col = viewSample(x,y,0);
    [viewSample,x,y] var row = viewSample(x,y,1);
    [col,row,docWidth,docHeight] return col>=0 && row>=0 && col<docWidth() && row<docHeight();
}

// Screen-axis arrows are transformed back into document space. Round
// just once, after the full requested distance, including Shift nudges.
unverified proc viewNudge(direction,step,vertical) uses [viewAngle,affineSin,mirroredView,viewRound] {
    [direction,step] var x = direction==0 ? -step : direction==1 ? step : 0;
    [direction,step] var y = direction==2 ? step : direction==3 ? -step : 0;
    [affineSin,viewAngle] var c = affineSin(viewAngle()+90);
    [affineSin,viewAngle] var s = affineSin(viewAngle());
    [vertical,x,y,c,s,mirroredView,viewRound] return viewRound(vertical ? y*c-x*s :
        (x*c+y*s)*(mirroredView() ? -1 : 1),16777216);
}
