// Nibs share one pressure-aware swept footprint. Save the style on press so
// changing a preset cannot change an in-progress stroke.
buffer kpNib[64]; // Live and preview banks. Zero in slot 0 disables imported presets.
buffer brushSettings[4]; // nib style, symmetry, pressure response, spacing
buffer tipInfo[3]; // width, height, last rendered radius
buffer tipIntegral[66049]; // 257 x 257 summed-area table of opacity
buffer tipRow[202];
buffer tipStamp[40401]; // up to 201 x 201 coverage values
unverified proc tipReady() uses [tipInfo] { [tipInfo] return tipInfo[0]!=0; }
unverified proc brushStyle() uses [brushSettings] { [brushSettings] return brushSettings[0]; }
unverified proc setBrushStyle(style) uses [brushSettings,tipReady,kpNib,special,cloneClear,art,mybDrop] {
    [style,tipReady,kpNib] if (style<0 || style>11 || (style==11 && !kpNib[0]) || (style==4 && !tipReady())) { [] return 0; }
    [special] if (special[0]==1) { [cloneClear] cloneClear(); }
    [art] art[0] = 0;
    [mybDrop] mybDrop();
    [special] special[0] = 0;
    [brushSettings,style] brushSettings[0] = style;
    [] return 1;
}
unverified proc useSavedTip() uses [setBrushStyle] { [setBrushStyle] return setBrushStyle(4); }

// An image with transparency supplies opacity directly. A fully opaque
// image supplies inverse luminance so black ink on white becomes a tip.
unverified proc tipValue(pixel,alphaMask) uses [] {
    [alphaMask] if (alphaMask) { [pixel] return pixel/16777216; }
    [pixel] return 255-(77*(pixel/65536%256)+150*(pixel/256%256)+29*(pixel%256)+128)/256;
}

// Validate the complete image before replacing the previous brush. The
// summed-area table also lets the PNG allocation be released immediately.
unverified proc installTip(raw,w,h) uses [load32,tipValue,tipIntegral,tipInfo,paintUp,useSavedTip] {
    [raw,w,h] if (!raw || w<1 || w>256 || h<1 || h>256) { [] return 0; }
    [] var alphaMask = 0;
    [] var hasAlpha = 0;
    [] var hasInk = 0;
    [] var i = 0;
    [i,w,h] while (i<w*h) {
        [load32,raw,i] var pixel = load32(raw,4*i);
        [pixel] if (pixel<4278190080) { [] alphaMask = 1; }
        [pixel] if (pixel>=16777216) { [] hasAlpha = 1; }
        [tipValue,pixel] if (tipValue(pixel,0)) { [] hasInk = 1; }
        [i] i = i+1;
    }
    [alphaMask,hasAlpha,hasInk] if (!hasAlpha || (!alphaMask && !hasInk)) { [] return 0; }
    [paintUp] paintUp();
    [] var y = 0;
    [y,h] while (y<h) {
        [] var x = 0;
        [] var sum = 0;
        [x,w] while (x<w) {
            [sum,tipValue,load32,raw,y,w,x,alphaMask] sum = sum+tipValue(load32(raw,4*(y*w+x)),alphaMask);
            [tipIntegral,y,x,sum] tipIntegral[(y+1)*257+x+1] = tipIntegral[y*257+x+1]+sum;
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [tipInfo,w] tipInfo[0] = w;
    [tipInfo,h] tipInfo[1] = h;
    [tipInfo] tipInfo[2] = 0;
    [useSavedTip] return useSavedTip();
}

// Area under the mask from (0,0) to (x/den,y/den), scaled by den squared.
// Clamp corners to the source so non-square tips have transparent margins.
unverified proc tipArea(x,y,den) uses [tipInfo,tipIntegral] {
    [x,y] if (x<=0 || y<=0) { [] return 0; }
    [x,tipInfo,den] if (x>tipInfo[0]*den) { [tipInfo,den] x = tipInfo[0]*den; }
    [y,tipInfo,den] if (y>tipInfo[1]*den) { [tipInfo,den] y = tipInfo[1]*den; }
    [x,y,den] var i = y/den*257+x/den;
    [x,den] var fx = x%den;
    [y,den] var fy = y%den;
    [tipIntegral,i,den,fx] var a = tipIntegral[i]*(den-fx)+(fx ? tipIntegral[i+1]*fx : 0);
    [fy] if (!fy) { [a,den] return a*den; }
    [tipIntegral,i,den,fx] var b = tipIntegral[i+257]*(den-fx)+(fx ? tipIntegral[i+258]*fx : 0);
    [a,b,den,fy] return a*(den-fy)+b*fy;
}

// Integrate each destination pixel exactly. This keeps thin ink strokes
// visible at small sizes without resampling the original PNG at every dab.
unverified proc prepareTip(radius) uses [tipInfo,tipRow,tipArea,tipStamp] {
    [tipInfo,radius] if (!tipInfo[0] || radius<1 || radius>100) { [] return 0; }
    [tipInfo,radius] if (tipInfo[2]==radius) { [] return 1; }
    [radius] var d = radius*2+1;
    [tipInfo] var n = tipInfo[0]>tipInfo[1] ? tipInfo[0] : tipInfo[1];
    [tipInfo,n,d] var left = (tipInfo[0]-n)*d;
    [tipInfo,n,d] var top = (tipInfo[1]-n)*d;
    [n] var area = 4*n*n;
    [] var k = 0;
    [k,d] while (k<=d) {
        [tipRow,k] tipRow[k] = 0;
        [k] k = k+1;
    }
    [] var y = 0;
    [y,d] while (y<d) {
        [] var x = 0;
        [] var before = 0;
        [x,d] while (x<d) {
            [tipArea,left,top,x,y,n,d] var value = tipArea(left+(x+1)*2*n,top+(y+1)*2*n,2*d);
            [value,tipRow,x] var sum = value-tipRow[x];
            [tipRow,x,value] tipRow[x] = value;
            [tipStamp,y,d,x,sum,before,area] tipStamp[y*d+x] = (sum-before+area/2)/area;
            [sum] before = sum;
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [tipInfo,radius] tipInfo[2] = radius;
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
