// Nibs share one pressure-aware swept footprint. Save the style on press so
// changing a preset cannot change an in-progress stroke.
buffer brushSettings[4]; // nib style, symmetry, pressure response, spacing
unverified proc brushStyle() uses [brushSettings] { [brushSettings] return brushSettings[0]; }
unverified proc setBrushStyle(style) uses [brushSettings] {
    [style] if (style<0 || style>3) { [] return 0; }
    [brushSettings,style] brushSettings[0] = style;
    [] return 1;
}

// Reflect about the center between canvas pixels. Bit 0 pairs left and
// right and bit 1 pairs top and bottom. Neither changes the visible view.
unverified proc brushSymmetry() uses [brushSettings] { [brushSettings] return brushSettings[1]; }
unverified proc setBrushSymmetry(mode) uses [brushSettings] {
    [mode] if (mode<0 || mode>3) { [] return 0; }
    [brushSettings,mode] brushSettings[1] = mode;
    [] return 1;
}
unverified proc pressureCurve() uses [brushSettings] { [brushSettings] return brushSettings[2]; }
unverified proc setPressureCurve(mode) uses [brushSettings] {
    [mode] if (mode<0 || mode>2) { [] return 0; }
    [brushSettings,mode] brushSettings[2] = mode;
    [] return 1;
}
unverified proc brushSpacing() uses [brushSettings] { [brushSettings] return brushSettings[3]; }
unverified proc setBrushSpacing(percent) uses [brushSettings] {
    [percent] if (percent<0 || percent>300) { [] return 0; }
    [brushSettings,percent] brushSettings[3] = percent;
    [] return 1;
}

// The three monotone responses share exact 0 and 256 endpoints. Thus a
// mouse or fully pressed pen produces the same size on all curves.
unverified proc brushResponse(value,curve) uses [] {
    [curve,value] return curve==1 ? 256-((256-value)*(256-value)+128)/256 :
        curve==2 ? (value*value+128)/256 : value;
}

// Euclidean length in 1/256 pixel units, nearest integer. The bounded
// pointer coordinates give |dx| and |dy| <= 16384.
unverified proc brushLength(dx,dy) uses [] {
    [dx,dy] var square = (dx*dx+dy*dy)*65536;
    [] var low = 0;
    [] var high = 8388608;
    [low,high] while (low+1<high) {
        [low,high] var mid = (low+high)/2;
        [mid,square] if (mid*mid<=square) { [mid] low = mid; } else { [mid] high = mid; }
    }
    [low,square] return square-low*low>low ? low+1 : low;
}
unverified proc brushSample(start,finishValue,travel,length) uses [] {
    [start,finishValue,travel,length] var value = start*(length-travel)+finishValue*travel;
    [value,length] return (value+(value<0 ? -(length/2) : length/2))/length;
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
