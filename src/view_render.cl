// Both Core Image and the unflipped overlay use lower-left coordinates.
// A positive view angle is clockwise. Work in 1/200-point units around
// the exact center so odd image sizes and fractional zoom share a pivot.
unverified proc viewRotation(h,scale) uses [msg,classOf,msgV,vec,state,docWidth,docHeight,viewAngle] {
    [state,docWidth,scale] var cx = (state[5]*200+docWidth()*state[4])*scale;
    [state,docHeight,h,scale] var cy = ((h-state[6])*200-docHeight()*state[4])*scale;
    [msg,classOf] var transform = msg(classOf("NSAffineTransform"),"transform");
    [msgV,transform,vec] msgV(transform,"scaleBy:",0,0,0,0,vec(200,0,0,0));
    [msg,transform] msg(transform,"invert");
    [msgV,transform,vec,cx,cy] msgV(transform,"translateXBy:yBy:",0,0,0,0,vec(cx,cy,0,0));
    [msgV,transform,vec,viewAngle] msgV(transform,"rotateByDegrees:",0,0,0,0,vec(-viewAngle(),0,0,0));
    [msgV,transform,vec,cx,cy] msgV(transform,"translateXBy:yBy:",0,0,0,0,vec(-cx,-cy,0,0));
    [msgV,transform,vec] msgV(transform,"scaleBy:",0,0,0,0,vec(200,0,0,0));
    [transform] return transform;
}

// beginUI has already applied the backing scale. Concatenate only after
// the viewport clip is fixed, inside a saved graphics state.
unverified proc concatView(h) uses [viewAngle,viewRotation,msg] {
    [viewAngle] if (!viewAngle()) { [] return 1; }
    [viewRotation,h] var transform = viewRotation(h,1);
    [transform] if (!transform) { [] return 0; }
    [msg,transform] msg(transform,"concat");
    [] return 1;
}
