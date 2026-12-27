// Measure in Q16 along the primitive integer direction. Multiples of
// that direction then sum exactly even if a tablet splits a straight line.
// The legacy engines retain their original Q8 spacing and stored residual.
unverified proc artPrecision(dx,dy) uses [] {
    [dx] var g = dx<0 ? -dx : dx;
    [dy] var b = dy<0 ? -dy : dy;
    [b] while (b) {
        [g,b] var rem = g%b;
        [b] g = b;
        [rem] b = rem;
    }
    [g] if (!g) { [] return 0; }
    [dx,g] dx = dx/g;
    [dy,g] dy = dy/g;
    [dx,dy] var square = (dx*dx+dy*dy)*4294967296;
    [] var low = 0;
    [] var high = 2147483648;
    [low,high] while (low+1<high) {
        [low,high] var mid = (low+high)/2;
        [mid,square] if (mid*mid<=square) { [mid] low = mid; } else { [mid] high = mid; }
    }
    [g,square,low] return g*(square-low*low>low ? low+1 : low);
}
// Distribute dabs in arc length, never in event count. A varying size
// changes the next interval only at a dab. Fractional distances survive
// event boundaries, reversals and the final smoothing segment.
unverified proc dynStep() uses [dynStroke,brushSpacing,pen,kpDistance,art,artInterval] {
    [dynStroke] var d = dynStroke[10];
    [art] if (art[1]) { [artInterval,d] return artInterval(d); }
    [brushSpacing] var spacing = brushSpacing();
    [spacing,pen] if (spacing || pen[11]==11) { [kpDistance,d,spacing] return kpDistance(d,spacing); }
    [pen] if (pen[11]==10) { [d] return (d+1)*281; }
    [pen] if (pen[11]==4) { [kpDistance,d] return kpDistance(d,25); }
    [pen] if (pen[11]==5 || pen[11]==6 || pen[11]==8 || pen[11]==9) { [kpDistance,d] return kpDistance(d,20); }
    [d] return d<8 ? 256 : d>32 ? 1024 : d*32;
}
unverified proc dynStart(x,y,freehand) uses [dynStroke,dynSample,dynRead,pen,dynShift,dynWants,dynNode,sprayBegin,dynDab,dynStep,special,art] {
    [dynStroke] dynStroke[0] = 0;
    [freehand] if (!freehand) { [dynSample] dynSample[11] = 0; [] return 0; }
    [dynRead,x,y,pen] dynRead(12,x,y,pen[17]);
    [dynShift] dynShift();
    [dynWants,pen,dynNode] var mode = dynWants(pen[11],dynNode[5],dynNode[4]);
    [mode,special,art] if (!mode && (special[4] || art[1])) { [] mode = 1; }
    [mode] if (!mode) { [] return 0; }
    [dynStroke] dynStroke[0] = 1;
    [dynStroke,mode] dynStroke[1] = mode==2;
    [dynStroke,dynNode] dynStroke[2] = dynNode[4] ? 0 : -1;
    [dynStroke] dynStroke[3] = -1;
    [dynStroke] dynStroke[12] = 0;
    [dynStroke] dynStroke[13] = -1;
    [pen] if (pen[11]==5) { [sprayBegin] sprayBegin(); }
    // A velocity- or direction-sensitive stroke needs the first segment
    // before its first deposit. A stationary tap is resolved on lift.
    [dynStroke] if (!dynStroke[1]) {
        [dynDab,x,y] dynDab(x,y,0,1);
        [pen,dynStep] pen[14] = dynStep();
    }
    [] return 1;
}

unverified proc dynLine(x,y) uses [pen,brushLength,art,artPrecision,dynStroke,dynDab,dynStep,brushSample] {
    [pen] var x0 = pen[2];
    [pen] var y0 = pen[3];
    [art] var units = art[1] ? 256 : 1;
    [units,artPrecision,brushLength,x,x0,y,y0] var length = units>1 ? artPrecision(x-x0,y-y0) : brushLength(x-x0,y-y0);
    [] var changed = 0;
    [dynStroke] if (dynStroke[1]) {
        [dynDab,x0,y0] changed = dynDab(x0,y0,0,1);
        [pen,dynStep] pen[14] = dynStep();
        [dynStroke] dynStroke[1] = 0;
    }
    [pen] var step = pen[14];
    [step,pen,units] var at = step*units-pen[15];
    [at,length] while (at<=length && length>0) {
        [brushSample,x0,x,at,length] var xx = brushSample(x0,x,at,length);
        [brushSample,y0,y,at,length] var yy = brushSample(y0,y,at,length);
        [pen,step] pen[14] = step;
        [dynDab,xx,yy,at,length] if (dynDab(xx,yy,at,length)) { [] changed = 1; }
        [dynStep] step = dynStep();
        [at,step,units] at = at+step*units;
    }
    [pen,step] pen[14] = step;
    [pen,length,step,units,at] pen[15] = length+step*units-at;
    [pen,x] pen[2] = x;
    [pen,y] pen[3] = y;
    [changed] return changed;
}

// A pen may enter the app mid-proximity. A nonzero tilt/rotation can
// identify an axis only after the initial point. Keep the existing
// contact and undo record when activating those mappings.
unverified proc dynLate() uses [dynSample,dynWants,pen,dynStroke,dynStep] {
    [dynSample,dynWants,pen] if (!dynSample[11] || !dynWants(pen[11],dynSample[5],dynSample[4])) { [] return 0; }
    [dynStroke] dynStroke[0] = 1;
    [dynStroke] dynStroke[1] = 0;
    [dynStroke,dynSample] dynStroke[2] = dynSample[4] ? 0 : -1;
    [dynStroke] dynStroke[3] = -1;
    [dynStroke,pen] dynStroke[10] = pen[8]*2;
    [dynStroke] dynStroke[12] = 1;
    [dynStroke] dynStroke[13] = -1;
    [pen,dynStep] pen[14] = dynStep();
    [pen] pen[15] = 0;
    [] return 1;
}

unverified proc dynMove(x,y) uses [dynSample,dynRead,pen,dynInterval,dynLine,dynStroke,dynNode,dynDab,dynStep,dynShift] {
    [dynSample] var up = dynSample[11] && dynSample[12];
    [dynRead,pen] dynRead(12,pen[9],pen[10],pen[18]);
    // A newly detected axis has no earlier sample to interpolate from.
    // Hold its first value through this interval instead of treating an
    // unavailable reading as a real zero, then resume interpolation.
    [] var bit = 1;
    [bit] while (bit<=4) {
        [dynNode,bit] if (dynNode[17]/bit%2 && !(dynNode[5]/bit%2)) {
            [dynNode,bit] dynNode[5] = dynNode[5]+bit;
            [bit] var axis = bit==1 ? 0 : bit==2 ? 1 : 3;
            [dynNode,axis] dynNode[axis] = dynNode[12+axis];
            [bit] if (bit==2) { [dynNode] dynNode[2] = dynNode[14]; }
        }
        [bit] bit = bit*2;
    }
    [x,pen] var dx = x-pen[2];
    [y,pen] var dy = y-pen[3];
    [] var changed = 0;
    [dx,dy] if (dx || dy) {
        [dynInterval,dx,dy] dynInterval(dx,dy);
        [dynLine,x,y] changed = dynLine(x,y);
    } else {
        // Tablet drivers can report a new pressure while standing still.
        // Repeated identical points, including mouse-up, deposit nothing.
        [up,dynStroke,dynNode] if (!up && !dynStroke[1] && (dynNode[10]!=dynNode[22] || dynNode[1]!=dynNode[13] ||
            dynNode[2]!=dynNode[14] || dynNode[3]!=dynNode[15])) {
            [dynInterval] dynInterval(0,0);
            [dynDab,x,y] changed = dynDab(x,y,1,1);
            [pen,dynStep] pen[14] = dynStep();
            [pen] pen[15] = 0;
        }
    }
    [dynShift] dynShift();
    [pen] pen[17] = pen[18];
    [changed] return changed;
}
unverified proc dynEnd() uses [dynStroke,pen,dynDirection,dynLine,brushSpacing,dynDab,art,artFinish] {
    [dynStroke,pen] if (dynStroke[1] || pen[2]!=pen[9] || pen[3]!=pen[10]) {
        [pen] if (pen[2]!=pen[9] || pen[3]!=pen[10]) { [dynStroke,dynDirection,pen] dynStroke[3] = dynDirection(pen[9]-pen[2],pen[10]-pen[3]); }
        [dynLine,pen] dynLine(pen[9],pen[10]);
    }
    [brushSpacing,pen,art] if ((art[1] ? art[1]!=8 : !brushSpacing()) && pen[11]!=4 && pen[11]<10 && pen[15] &&
        (pen[22]!=pen[9] || pen[23]!=pen[10])) { [dynDab,pen] dynDab(pen[9],pen[10],1,1); }
    [art,artFinish] if (art[1] && artFinish()) { [pen] pen[1] = 1; }
    [dynStroke] dynStroke[0] = 0;
    [pen] return pen[1];
}

unverified proc dynSpray() uses [dynStroke,dynNode,dynDab,pen,dynStep] {
    [dynStroke,dynNode] dynStroke[2] = dynNode[4] ? 0 : -1;
    [dynStroke] dynStroke[1] = 0;
    [dynDab,pen] var changed = dynDab(pen[2],pen[3],1,1);
    [pen,dynStep] pen[14] = dynStep();
    [pen] if (pen[15]>=pen[14]) { [pen] pen[15] = 0; }
    [changed] return changed;
}
