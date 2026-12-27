// Nibs share one pressure-aware swept footprint. Save the style on press so
// changing a preset cannot change an in-progress stroke.
buffer brushSettings[1];
unverified proc brushStyle() uses [brushSettings] { [brushSettings] return brushSettings[0]; }
unverified proc setBrushStyle(style) uses [brushSettings] {
    [style] if (style<0 || style>3) { [] return 0; }
    [brushSettings,style] brushSettings[0] = style;
    [] return 1;
}

// The ink nib is an ellipse tilted 45 degrees. Applying the positive
// quadratic form x²+y²+2(x+y)² to a segment stretches the perpendicular
// distance by its determinant (5). No gaps appear between tablet samples.
unverified proc inkDistance(px,py,dx,dy,cross,dot,norm) uses [] {
    [dot,norm] if (dot>0 && dot<norm) { [cross,norm] return (20*cross*cross+norm/2)/norm; }
    [dot] if (dot>0) {
        [px,dx] px = px-dx;
        [py,dy] py = py-dy;
    }
    [px,py] return 4*(px*px+py*py+2*(px+py)*(px+py));
}

// Grain is anchored to document pixels within a stroke. Only another
// stroke deposits fresh pigment, regardless of the pointer sample rate.
unverified proc chalkGrain(x,y,stroke) uses [] {
    [x,y,stroke] var n = (347*x+5711*y+7919*(stroke%65521))%65521;
    [n] n = (n*n+8191*n+433)%65521;
    [n] return (n*n+4093*n+59)%65521;
}

unverified proc brushFalloff(style,size,dist,x,y,stroke,alpha) uses [chalkGrain] {
    [size] var limit = (2*size+1)*(2*size+1);
    [limit,dist] if (dist>=limit) { [] return 0; }
    [style] if (style==2) {
        // A smooth radial falloff, with a horizontal tangent at the edge.
        [limit,dist] var excess = limit-dist;
        [alpha,excess,limit] return (alpha*excess*excess+limit*limit/2)/(limit*limit);
    }
    [chalkGrain,x,y,stroke] var texture = chalkGrain(x,y,stroke);
    [texture,dist,limit] if (texture%256<21+155*dist/limit) { [] return 0; }
    [alpha,texture] return (alpha*(125+texture/512)+127)/255;
}
