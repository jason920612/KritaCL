// Shape gestures commit as a single edit. Endpoints are document pixels.
// Tools 7, 8 and 9 are line, rectangle and ellipse respectively. A zero
// radius means a solid fill for the two closed shapes.
unverified proc shapeLine(x0,y0,x1,y1,radius,rgb,opacity) uses [penSettings,setPenPressure,paintDown,pen,paintSegment,paintUp,brushStyle,setBrushStyle] {
    // Lines have a constant geometric width independent of tablet pressure
    // and freehand smoothing. Reuse the brush engine's antialiased capsule.
    [penSettings] var pressure = 256-penSettings[0];
    [brushStyle] var style = brushStyle();
    [setBrushStyle] setBrushStyle(0);
    [setPenPressure] setPenPressure(256);
    [paintDown,x0,y0,radius,rgb,opacity] paintDown(x0,y0,radius,rgb,opacity,0);
    [setPenPressure,pressure] setPenPressure(pressure);
    [setBrushStyle,style] setBrushStyle(style);
    [pen] if (!pen[0]) { [] return 0; }
    [paintSegment,x0,y0,x1,y1,radius] paintSegment(x0,y0,x1,y1,radius,radius);
    [paintUp] return paintUp();
}

// Absolute offsets from pixel centre to ellipse centre in half-pixel units.
// Classify whole pixels by the nearest/farthest corners. Evaluate 4x4
// subpixels only for the edge band. Result is a count in [0,16].
unverified proc ellipseSamples(dx,dy,w,h) uses [] {
    [w,h,dx,dy] if (w<1 || h<1 || dx>w || dy>h) { [] return 0; }
    [w] var ww = w*w;
    [h] var hh = h*h;
    [ww,hh] var bound = ww*hh;
    [dx,dy,hh,ww,bound] if ((dx+1)*(dx+1)*hh+(dy+1)*(dy+1)*ww<=bound) { [] return 16; }
    [dx] var nearX = dx ? dx-1 : 0;
    [dy] var nearY = dy ? dy-1 : 0;
    [nearX,nearY,hh,ww,bound] if (nearX*nearX*hh+nearY*nearY*ww>=bound) { [] return 0; }
    [] var count = 0;
    [dy] var sy = 4*dy-3;
    [sy,dy] while (sy<=4*dy+3) {
        [bound,sy,ww] var room = bound*16-sy*sy*ww;
        [dx] var sx = 4*dx-3;
        [sx,dx] while (sx<=4*dx+3) {
            [count,sx,hh,room] count = count+(sx*sx*hh<=room);
            [sx] sx = sx+2;
        }
        [sy] sy = sy+2;
    }
    [count] return count;
}

unverified proc shapeSamples(kind,dx,dy,w,h,radius) uses [ellipseSamples] {
    [radius] var thick = radius*2;
    [kind] if (kind==8) {
        [radius,dx,dy,w,h,thick] return !radius || dx>=w-thick || dy>=h-thick ? 16 : 0;
    }
    [ellipseSamples,dx,dy,w,h,thick] var outer = ellipseSamples(dx,dy,w+thick,h+thick);
    [outer,radius] if (!outer || !radius) { [outer] return outer; }
    [outer,ellipseSamples,dx,dy,w,h,thick] return outer-ellipseSamples(dx,dy,w-thick,h-thick);
}

unverified proc shapeDraw(kind,x0,y0,x1,y1,radius,rgb,opacity) uses [shapeLine,editablePlane,selection,editBegin,planes,stackInfo,shapeSamples,load32,toolColor,toolWrite,editCommit] {
    [kind,x0,x1,y0,y1,radius,rgb,opacity] if (kind<7 || kind>9 || x0<0 || x0>=1200 || x1<0 || x1>=1200 ||
        y0<0 || y0>=800 || y1<0 || y1>=800 || radius<0 || radius>100 || rgb<0 || rgb>16777215 ||
        opacity<1 || opacity>100) { [] return 0; }
    [kind] if (kind==7) { [shapeLine,x0,y0,x1,y1,radius,rgb,opacity] return shapeLine(x0,y0,x1,y1,radius,rgb,opacity); }
    [editablePlane] var p = editablePlane();
    [p] if (p<0) { [] return 0; }

    [x0,x1] var w = (x0<x1 ? x1-x0 : x0-x1)+1;
    [y0,y1] var h = (y0<y1 ? y1-y0 : y0-y1)+1;
    [x0,x1] var cx = x0+x1;
    [y0,y1] var cy = y0+y1;
    [x0,x1,radius] var left = (x0<x1 ? x0 : x1)-radius;
    [x0,x1,radius] var right = (x0<x1 ? x1 : x0)+radius;
    [y0,y1,radius] var top = (y0<y1 ? y0 : y1)-radius;
    [y0,y1,radius] var bottom = (y0<y1 ? y1 : y0)+radius;
    [left] if (left<0) { [] left = 0; }
    [top] if (top<0) { [] top = 0; }
    [right] if (right>1199) { [] right = 1199; }
    [bottom] if (bottom>799) { [] bottom = 799; }
    [selection] if (selection[0]) {
        [left,selection] if (left<selection[1]) { [selection] left = selection[1]; }
        [top,selection] if (top<selection[2]) { [selection] top = selection[2]; }
        [right,selection] if (right>selection[3]) { [selection] right = selection[3]; }
        [bottom,selection] if (bottom>selection[4]) { [selection] bottom = selection[4]; }
    }
    [left,right,top,bottom] if (left>right || top>bottom) { [] return 0; }

    [editBegin,p] editBegin(p);
    [planes,p] var pixels = planes[p];
    [stackInfo,p] var locked = stackInfo[3014+p];
    [rgb] var ink = 4278190080+rgb;
    [] var changed = 0;
    [top] var y = top;
    [y,bottom] while (y<=bottom) {
        [y,cy] var dy = y*2>cy ? y*2-cy : cy-y*2;
        [left] var x = left;
        [x,right] while (x<=right) {
            [x,cx] var dx = x*2>cx ? x*2-cx : cx-x*2;
            [shapeSamples,kind,dx,dy,w,h,radius] var samples = shapeSamples(kind,dx,dy,w,h,radius);
            [samples] if (samples) {
                [samples,opacity] var alpha = (samples*255*opacity+800)/1600;
                [y,x] var idx = y*1200+x;
                [load32,pixels,idx] var base = load32(pixels,4*idx);
                [toolColor,base,ink,alpha,locked] var color = toolColor(base,ink,alpha,locked);
                [color,base] if (color!=base) {
                    [toolWrite,p,idx,color] toolWrite(p,idx,color);
                    [] changed = 1;
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed,editCommit] return changed ? editCommit(1) : 0;
}
