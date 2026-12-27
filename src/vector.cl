// One editable shape sheet above the paint document. Each record is
// [tool, x0, y0, x1, y1, radius, rgb, opacity]. Coordinates address pixel
// centers. Radius zero fills a closed shape. A line always has a stroke.
// For paths, (x0,y0)..(x1,y1) bounds the anchors and control polygon.
buffer vectorObjects[1024];
buffer vectorState[8]; // count, selected+1, version, saved, serial, cursor, undo, redo
buffer vectorHistory[24648]; // 24 snapshots of count, selected+1, version, 128 x 8 fields

unverified proc vectorCount() uses [vectorState] { [vectorState] return vectorState[0]; }
unverified proc vectorSelected() uses [vectorState] { [vectorState] return vectorState[1]-1; }
unverified proc vectorDirty() uses [vectorState] { [vectorState] return vectorState[2]!=vectorState[3]; }
unverified proc vectorSaved() uses [vectorState] {
    [vectorState] vectorState[3] = vectorState[2];
    [] return 1;
}
unverified proc vectorReset() uses [vectorState] {
    [] var i = 0;
    [i] while (i<8) {
        [vectorState,i] vectorState[i] = 0;
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc vectorGet(i,field) uses [vectorState,vectorObjects] {
    [i,field,vectorState] if (i<0 || i>=vectorState[0] || field<0 || field>7) { [] return -1; }
    [vectorObjects,i,field] return vectorObjects[i*8+field];
}
unverified proc vectorSelect(i) uses [vectorState] {
    [i,vectorState] if (i< -1 || i>=vectorState[0] || vectorState[1]==i+1) { [] return 0; }
    [vectorState,i] vectorState[1] = i+1;
    [] return 1;
}
// A crop may leave either endpoint outside the current document. Keep a
// bounded working space for saved shapes and integer distance tests. Even
// with a 4096 px radius and 2 px tolerance, 2 * (32768 + 8196)^4 < 2^63.
unverified proc vectorBounded(kind,x0,y0,x1,y1,radius,rgb,opacity) uses [] {
    [kind,x0,y0,x1,y1,radius,rgb,opacity] return kind>=7 && kind<=9 &&
        x0>= -16384 && x0<16384 && y0>= -16384 && y0<16384 &&
        x1>= -16384 && x1<16384 && y1>= -16384 && y1<16384 &&
        radius>=0 && radius<=4096 && rgb>=0 && rgb<=16777215 && opacity>=1 && opacity<=100;
}
// Gestures that create a shape still start and end inside the canvas.
unverified proc vectorValid(kind,x0,y0,x1,y1,radius,rgb,opacity) uses [docWidth,docHeight,vectorBounded] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [kind,x0,y0,x1,y1,radius,rgb,opacity,w,h,vectorBounded] return radius<=100 &&
        x0>=0 && x0<w && y0>=0 && y0<h && x1>=0 && x1<w && y1>=0 && y1<h &&
        vectorBounded(kind,x0,y0,x1,y1,radius,rgb,opacity);
}

// Swap whole states for undo/redo so insertion order and selection survive
// either direction. The saved revision and serial are never rolled back.
unverified proc vectorSnapshot(slot,restore) uses [vectorState,vectorObjects,vectorHistory,pathSnapshot] {
    [pathSnapshot,slot,restore] pathSnapshot(slot,restore);
    [slot] var base = slot*1027;
    [vectorState] var count = vectorState[0];
    [restore,vectorHistory,base,count] if (restore && vectorHistory[base]>count) {
        [vectorHistory,base] count = vectorHistory[base];
    }
    [] var i = 0;
    [i] while (i<3) {
        [vectorHistory,base,i] var stateValue = vectorHistory[base+i];
        [vectorHistory,base,i,vectorState] vectorHistory[base+i] = vectorState[i];
        [restore] if (restore) { [vectorState,i,stateValue] vectorState[i] = stateValue; }
        [i] i = i+1;
    }
    [] i = 0;
    [i,count] while (i<count*8) {
        [vectorHistory,base,i] var value = vectorHistory[base+3+i];
        [vectorHistory,base,i,vectorObjects] vectorHistory[base+3+i] = vectorObjects[i];
        [restore] if (restore) { [vectorObjects,i,value] vectorObjects[i] = value; }
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc vectorBegin() uses [vectorState,vectorSnapshot] {
    [vectorSnapshot,vectorState] vectorSnapshot(vectorState[5],0);
    [vectorState] vectorState[5] = (vectorState[5]+1)%24;
    [vectorState] if (vectorState[6]<24) { [vectorState] vectorState[6] = vectorState[6]+1; }
    [vectorState] vectorState[7] = 0;
    [vectorState] vectorState[4] = vectorState[4]+1;
    [vectorState] vectorState[2] = vectorState[4];
    [] return 1;
}
unverified proc vectorUndo() uses [vectorState,vectorSnapshot] {
    [vectorState] if (!vectorState[6]) { [] return 0; }
    [vectorState] vectorState[5] = (vectorState[5]+23)%24;
    [vectorState] vectorState[6] = vectorState[6]-1;
    [vectorState] vectorState[7] = vectorState[7]+1;
    [vectorSnapshot,vectorState] return vectorSnapshot(vectorState[5],1);
}
unverified proc vectorRedo() uses [vectorState,vectorSnapshot] {
    [vectorState] if (!vectorState[7]) { [] return 0; }
    [vectorSnapshot,vectorState] vectorSnapshot(vectorState[5],1);
    [vectorState] vectorState[5] = (vectorState[5]+1)%24;
    [vectorState] vectorState[6] = vectorState[6]+1;
    [vectorState] vectorState[7] = vectorState[7]-1;
    [] return 1;
}
unverified proc vectorWrite(kind,x0,y0,x1,y1,radius,rgb,opacity) uses [vectorSelected,vectorObjects] {
    [vectorSelected] var slot = vectorSelected()*8;
    [vectorObjects,slot,kind] vectorObjects[slot] = kind;
    [vectorObjects,slot,x0] vectorObjects[slot+1] = x0;
    [vectorObjects,slot,y0] vectorObjects[slot+2] = y0;
    [vectorObjects,slot,x1] vectorObjects[slot+3] = x1;
    [vectorObjects,slot,y1] vectorObjects[slot+4] = y1;
    [vectorObjects,slot,radius,kind] vectorObjects[slot+5] = !radius && kind==7 ? 1 : radius;
    [vectorObjects,slot,rgb] vectorObjects[slot+6] = rgb;
    [vectorObjects,slot,opacity] vectorObjects[slot+7] = opacity;
    [] return 1;
}
unverified proc vectorAdd(kind,x0,y0,x1,y1,radius,rgb,opacity) uses [vectorState,vectorValid,vectorBegin,vectorWrite] {
    [vectorState,vectorValid,kind,x0,y0,x1,y1,radius,rgb,opacity] if (vectorState[0]>=128 ||
        !vectorValid(kind,x0,y0,x1,y1,radius,rgb,opacity)) { [] return 0; }
    [vectorBegin] vectorBegin();
    [vectorState] vectorState[0] = vectorState[0]+1;
    [vectorState] vectorState[1] = vectorState[0];
    [vectorWrite,kind,x0,y0,x1,y1,radius,rgb,opacity] return vectorWrite(kind,x0,y0,x1,y1,radius,rgb,opacity);
}
unverified proc vectorSet(kind,x0,y0,x1,y1,radius,rgb,opacity) uses [vectorSelected,vectorBounded,vectorGet,vectorBegin,vectorWrite] {
    [vectorSelected] var i = vectorSelected();
    [i,vectorGet,vectorBounded,kind,x0,y0,x1,y1,radius,rgb,opacity] if (i<0 || vectorGet(i,0)>=20 ||
        !vectorBounded(kind,x0,y0,x1,y1,radius,rgb,opacity)) { [] return 0; }
    [kind,radius] if (kind==7 && !radius) { [] radius = 1; }
    [i,vectorGet,kind,x0,y0,x1,y1,radius,rgb,opacity] if (kind==vectorGet(i,0) &&
        x0==vectorGet(i,1) && y0==vectorGet(i,2) && x1==vectorGet(i,3) && y1==vectorGet(i,4) &&
        radius==vectorGet(i,5) && rgb==vectorGet(i,6) && opacity==vectorGet(i,7)) { [] return 0; }
    [vectorBegin] vectorBegin();
    [vectorWrite,kind,x0,y0,x1,y1,radius,rgb,opacity] return vectorWrite(kind,x0,y0,x1,y1,radius,rgb,opacity);
}
unverified proc vectorStyle(radius,rgb,opacity) uses [vectorSelected,vectorGet,vectorSet,vectorBegin,vectorObjects,pathValid] {
    [vectorSelected] var i = vectorSelected();
    [vectorGet,i] var kind = vectorGet(i,0);
    [kind] if (kind>=20) {
        [kind,radius] if (kind==20 && !radius) { [] radius = 1; }
        [kind,pathValid,vectorGet,i,radius,rgb,opacity] if (!pathValid(kind,vectorGet(i,1),vectorGet(i,2),
            vectorGet(i,3),vectorGet(i,4),radius,rgb,opacity) || (vectorGet(i,5)==radius &&
            vectorGet(i,6)==rgb && vectorGet(i,7)==opacity)) { [] return 0; }
        [vectorBegin] vectorBegin();
        [vectorObjects,i,radius] vectorObjects[i*8+5] = radius;
        [vectorObjects,i,rgb] vectorObjects[i*8+6] = rgb;
        [vectorObjects,i,opacity] vectorObjects[i*8+7] = opacity;
        [] return 1;
    }
    [vectorSet,vectorGet,i,radius,rgb,opacity] return vectorSet(vectorGet(i,0),vectorGet(i,1),vectorGet(i,2),
        vectorGet(i,3),vectorGet(i,4),radius,rgb,opacity);
}
unverified proc vectorClampDelta(a,b,delta,limit) uses [] {
    [a,b] var low = a<b ? a : b;
    [a,b] var high = a>b ? a : b;
    // Normal drags keep both points inside. A cropped shape can move
    // without snapping or stretching, even if wider than the canvas.
    [low,high,limit] if (low<0 || high>limit) {
        [high] var least = high<0 ? 0 : -high;
        [low,limit] var most = low>limit ? 0 : limit-low;
        [least,low] if (least< -16384-low) { [low] least = -16384-low; }
        [most,high] if (most>16383-high) { [high] most = 16383-high; }
        [delta,least,most] return delta<least ? least : delta>most ? most : delta;
    }
    [delta,low,high,limit] return delta< -low ? -low : delta>limit-high ? limit-high : delta;
}
unverified proc vectorMove(dx,dy) uses [pathTranslate,vectorSelected,vectorGet,vectorSet,vectorClampDelta,docWidth,docHeight] {
    [vectorSelected] var i = vectorSelected();
    [i] if (i<0) { [] return 0; }
    [vectorGet,i] var x0 = vectorGet(i,1);
    [vectorGet,i] var y0 = vectorGet(i,2);
    [vectorGet,i] var x1 = vectorGet(i,3);
    [vectorGet,i] var y1 = vectorGet(i,4);
    [vectorClampDelta,x0,x1,dx,docWidth] dx = vectorClampDelta(x0,x1,dx,docWidth()-1);
    [vectorClampDelta,y0,y1,dy,docHeight] dy = vectorClampDelta(y0,y1,dy,docHeight()-1);
    [vectorGet,i] if (vectorGet(i,0)>=20) { [pathTranslate,i,dx,dy] return pathTranslate(i,dx,dy); }
    [vectorSet,vectorGet,i,x0,y0,x1,y1,dx,dy] return vectorSet(vectorGet(i,0),x0+dx,y0+dy,x1+dx,y1+dy,
        vectorGet(i,5),vectorGet(i,6),vectorGet(i,7));
}
unverified proc vectorDelete() uses [pathRemove,vectorSelected,vectorBegin,vectorState,vectorObjects] {
    [vectorSelected] var i = vectorSelected();
    [i] if (i<0) { [] return 0; }
    [vectorBegin] vectorBegin();
    [pathRemove,i] pathRemove(i);
    [vectorState] vectorState[0] = vectorState[0]-1;
    [vectorState] vectorState[1] = 0;
    [i] var at = i*8;
    [at,vectorState] while (at<vectorState[0]*8) {
        [vectorObjects,at] vectorObjects[at] = vectorObjects[at+8];
        [at] at = at+1;
    }
    [] return 1;
}
unverified proc vectorClear() uses [vectorState,vectorBegin] {
    [vectorState] if (!vectorState[0]) { [] return 0; }
    [vectorBegin] vectorBegin();
    [vectorState] vectorState[0] = 0;
    [vectorState] vectorState[1] = 0;
    [] return 1;
}

// Squared distance to a capsule. Compare before dividing to avoid
// truncation and handle a zero-length path as a round dot.
unverified proc vectorOnLine(px,py,dx,dy,radius) uses [] {
    [dx,dy] var length2 = dx*dx+dy*dy;
    [px,py,dx,dy] var projection = px*dx+py*dy;
    [projection,length2] if (projection>0 && projection<length2) {
        [px,py,dx,dy] var cross = px*dy-py*dx;
        [cross,length2,radius] return cross*cross<=length2*radius*radius;
    }
    [projection] if (projection>0) {
        [px,dx] px = px-dx;
        [py,dy] py = py-dy;
    }
    [px,py,radius] return px*px+py*py<=radius*radius;
}
unverified proc vectorInside(kind,dx,dy,w,h) uses [] {
    [dx,dy,w,h] if (dx>w || dy>h) { [] return 0; }
    [kind,dx,dy,w,h] return kind==8 || dx*dx*h*h+dy*dy*w*w<=w*w*h*h;
}
// Keep a fully cropped shape from intercepting nearby clicks. Rendering
// and tile marking include one extra pixel for an anti-aliased fringe.
unverified proc vectorOutside(x0,y0,x1,y1,pad) uses [docWidth,docHeight] {
    [x0,y0,x1,y1,pad,docWidth,docHeight] return (x0< -pad && x1< -pad) ||
        (y0< -pad && y1< -pad) || (x0>=docWidth()+pad && x1>=docWidth()+pad) ||
        (y0>=docHeight()+pad && y1>=docHeight()+pad);
}

unverified proc vectorContains(i,x,y,tolerance) uses [pathContains,vectorGet,vectorOnLine,vectorInside,vectorOutside] {
    [vectorGet,i] var kind = vectorGet(i,0);
    [vectorGet,i] var x0 = vectorGet(i,1);
    [vectorGet,i] var y0 = vectorGet(i,2);
    [vectorGet,i] var x1 = vectorGet(i,3);
    [vectorGet,i] var y1 = vectorGet(i,4);
    [vectorGet,i] var radius = vectorGet(i,5);
    [vectorOutside,x0,y0,x1,y1,radius] if (vectorOutside(x0,y0,x1,y1,radius)) { [] return 0; }
    [kind] if (kind>=20) { [pathContains,i,x,y,tolerance] return pathContains(i,x,y,tolerance); }
    [kind] if (kind==7) {
        [vectorOnLine,x,y,x0,y0,x1,y1,radius,tolerance] return vectorOnLine(x-x0,y-y0,x1-x0,y1-y0,radius+tolerance);
    }
    [x0,x1] var w = (x0<x1 ? x1-x0 : x0-x1)+1;
    [y0,y1] var h = (y0<y1 ? y1-y0 : y0-y1)+1;
    [x,x0,x1] var dx = x*2-x0-x1;
    [y,y0,y1] var dy = y*2-y0-y1;
    [dx] if (dx<0) { [dx] dx = -dx; }
    [dy] if (dy<0) { [dy] dy = -dy; }
    [radius,tolerance] var pad = (radius+tolerance)*2;
    [vectorInside,kind,dx,dy,w,h,pad,radius] return vectorInside(kind,dx,dy,w+pad,h+pad) &&
        (!radius || !vectorInside(kind,dx,dy,w-pad,h-pad));
}
unverified proc vectorHit(x,y) uses [vectorCount,vectorContains,docWidth,docHeight] {
    [x,y,docWidth,docHeight] if (x<0 || x>=docWidth() || y<0 || y>=docHeight()) { [] return -1; }
    // Exact hits have priority over nearby strokes.
    [] var tolerance = 0;
    [tolerance] while (tolerance<=2) {
        [vectorCount] var i = vectorCount();
        [i] while (i) {
            [i] i = i-1;
            [vectorContains,i,x,y,tolerance] if (vectorContains(i,x,y,tolerance)) { [i] return i; }
        }
        [tolerance] tolerance = tolerance+2;
    }
    [] return -1;
}
