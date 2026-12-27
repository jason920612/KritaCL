// Four independent curves per brush style. Index 12 is reserved for the
// editor's working copy. Values and sensor inputs are in units of 1/256.
// A disabled channel has no effect, regardless of its saved control points.
buffer dynMap[312];
buffer dynReady[13];

unverified proc dynReset(style,channel) uses [dynReady,dynMap] {
    [style,channel] if (style<0 || style>12 || channel< -1 || channel>3) { [] return 0; }
    [dynReady,style] if (!dynReady[style]) { [] channel = -1; }
    [channel] var i = channel<0 ? 0 : channel;
    [i,channel] while (i<4 && (channel<0 || i==channel)) {
        [style,i] var base = style*24+i*6;
        [dynMap,base] dynMap[base] = 0;
        [] var k = 0;
        [k] while (k<5) {
            [dynMap,base,k] dynMap[base+k+1] = k*64;
            [k] k = k+1;
        }
        [i] i = i+1;
    }
    [dynReady,style] dynReady[style] = 1;
    [] return 1;
}
unverified proc dynGet(style,channel,field) uses [dynReady,dynReset,dynMap] {
    [style,channel,field] if (style<0 || style>12 || channel<0 || channel>3 || field<0 || field>5) { [] return 0; }
    [dynReady,style] if (!dynReady[style]) { [dynReset,style] dynReset(style,-1); }
    [dynMap,style,channel,field] return dynMap[style*24+channel*6+field];
}
unverified proc dynSet(style,channel,field,value) uses [dynReady,dynReset,dynMap] {
    [style,channel,field,value] if (style<0 || style>12 || channel<0 || channel>3 || field<0 || field>5 ||
        value<0 || value>(field ? 256 : 6)) { [] return 0; }
    [dynReady,style] if (!dynReady[style]) { [dynReset,style] dynReset(style,-1); }
    [dynMap,style,channel,field,value] dynMap[style*24+channel*6+field] = value;
    [] return 1;
}
unverified proc dynCurve(style,channel,input) uses [dynGet] {
    [input] var x = input<0 ? 0 : input>256 ? 256 : input;
    [x] var left = x==256 ? 3 : x/64;
    [x,left] var t = x-64*left;
    [dynGet,style,channel,left,t] return (dynGet(style,channel,left+1)*(64-t)+dynGet(style,channel,left+2)*t+32)/64;
}

// Input: pressure, tilt x/y, barrel degrees, microseconds and capability
// bits (1 pressure, 2 tilt, 4 rotation). AppKit also supplies the unscaled
// pointer in points so that zoom does not change the speed response.
buffer dynSample[13];
unverified proc dynEvent(pressure,tx,ty,rotation,micros,flags) uses [dynSample,setPenPressure] {
    [dynSample,pressure] dynSample[0] = pressure<0 ? 0 : pressure>256 ? 256 : pressure;
    [dynSample,tx] dynSample[1] = tx< -256 ? -256 : tx>256 ? 256 : tx;
    [dynSample,ty] dynSample[2] = ty< -256 ? -256 : ty>256 ? 256 : ty;
    [dynSample,rotation] dynSample[3] = (rotation%360+360)%360;
    [dynSample,micros] dynSample[4] = micros>0 ? micros : 0;
    [dynSample,flags] dynSample[5] = flags>=0 && flags<8 ? flags : 0;
    [dynSample] dynSample[10] = 0;
    [dynSample] dynSample[11] = 1;
    [dynSample] dynSample[12] = 0;
    [setPenPressure,dynSample] return setPenPressure(dynSample[0]);
}
unverified proc dynPointer(x,y,angle,mirror,up) uses [dynSample,brushCoord] {
    [dynSample,brushCoord,x] dynSample[6] = brushCoord(x)*256;
    [dynSample,brushCoord,y] dynSample[7] = brushCoord(y)*256;
    [dynSample,angle] dynSample[8] = (angle%360+360)%360;
    [dynSample,mirror] dynSample[9] = mirror!=0;
    [dynSample] dynSample[10] = 1;
    [dynSample,up] dynSample[12] = up!=0;
    [] return 1;
}

// Integer atan2 with half-degree decisions. Search one quadrant, using
// exact sine table endpoints for horizontal, vertical and reverse motion.
unverified proc dynDirection(x,y) uses [affineSin] {
    [x] if (!x) { [y] return y>0 ? 90 : y<0 ? 270 : 0; }
    [y] if (!y) { [x] return x>0 ? 0 : 180; }
    [x] var a = x<0 ? -x : x;
    [y] var b = y<0 ? -y : y;
    [] var lo = 0;
    [] var hi = 90;
    [lo,hi] while (lo<hi) {
        [lo,hi] var mid = (lo+hi)/2;
        [affineSin,mid,a,b] if ((affineSin(mid)+affineSin(mid+1))*a<(affineSin(90-mid)+affineSin(89-mid))*b) {
            [mid] lo = mid+1;
        } else { [mid] hi = mid; }
    }
    [x,lo] var degrees = x<0 ? 180-lo : lo;
    [y,degrees] return y<0 ? (360-degrees)%360 : degrees;
}
unverified proc dynWrap(from,to,at,length) uses [brushSample] {
    [to,from] var delta = (to-from+540)%360-180;
    [from,brushSample,delta,at,length] return (from+brushSample(0,delta,at,length)+360)%360;
}
unverified proc dynDocumentAngle(degrees,view,mirror) uses [] {
    [degrees,view] var local = (degrees-view+360)%360;
    [mirror,local] return mirror ? (540-local)%360 : local;
}

// The stroke has two nodes (original tablet values, time and position).
// Compute speed from the interval, not a frame counter. A missing axis is
// -1, distinct from a valid zero. No mapping can create a phantom axis.
buffer dynNode[24];
buffer dynSource[7];
// active, pending first dab, speed, direction, four curve outputs,
// cosine/sine, effective diameter, current tilt, engine initialized.
buffer dynStroke[14]; // [13] smoothed speed in Q16, -1 before first motion
unverified proc dynRead(offset,x,y,pressure) uses [dynSample,dynNode] {
    [dynSample] var valid = dynSample[11];
    [] var i = 0;
    [i] while (i<10) {
        [dynNode,offset,i,valid,dynSample] dynNode[offset+i] = valid ? dynSample[i] : 0;
        [i] i = i+1;
    }
    [valid,dynSample] if (!valid || !dynSample[10]) {
        [dynNode,offset,x] dynNode[offset+6] = x*256;
        [dynNode,offset,y] dynNode[offset+7] = y*256;
        [dynNode,offset] dynNode[offset+8] = 0;
        [dynNode,offset] dynNode[offset+9] = 0;
    }
    [dynNode,offset,pressure] dynNode[offset+10] = pressure;
    [dynNode,offset,valid,dynSample] dynNode[offset+11] = valid && dynSample[10];
    [dynSample] dynSample[11] = 0;
    [] return 1;
}
unverified proc dynShift() uses [dynNode] {
    [] var i = 0;
    [i] while (i<12) {
        [dynNode,i] dynNode[i] = dynNode[i+12];
        [i] i = i+1;
    }
    [] return 1;
}

// Detect active mappings once on contact. A sensor-only profile remains
// on the original swept stroke path when used with a mouse.
unverified proc dynWants(style,flags,time) uses [dynReady,dynMap] {
    [style,dynReady] if (style<0 || style>=12 || !dynReady[style]) { [] return 0; }
    [] var result = 0;
    [] var channel = 0;
    [channel] while (channel<4) {
        [dynMap,style,channel] var id = dynMap[style*24+channel*6];
        [id,time] if (id==6 || (id==5 && time>0)) { [] return 2; }
        [id,flags] if ((id==1 && flags%2) || ((id==2 || id==3) && flags/2%2) || (id==4 && flags/4%2)) { [] result = 1; }
        [channel] channel = channel+1;
    }
    [result] return result;
}

// Pointer deltas are already in 1/256 point units. Square those
// coordinates directly, including fractional-point mouse movements.
unverified proc dynLength(dx,dy) uses [] {
    [dx,dy] var sum = dx*dx+dy*dy;
    [] var low = 0;
    [] var high = 8388608;
    [low,high] while (low+1<high) {
        [low,high] var mid = (low+high)/2;
        [mid,sum] if (mid*mid<=sum) { [mid] low = mid; } else { [mid] high = mid; }
    }
    [sum,low] return sum-low*low>low ? low+1 : low;
}

// Apply a distance-based low-pass filter at actual dab positions. A
// higher polling rate must not change how quickly a taper responds.
unverified proc dynSpeed() uses [dynStroke,pen] {
    [dynStroke] var rate = dynStroke[2];
    [rate,dynStroke] if (rate<0 || !dynStroke[0]) { [rate] return rate; }
    [dynStroke] var prior = dynStroke[13];
    [pen] var travel = pen[14];
    [prior,rate,travel] if (prior<0 || !rate || !travel) { [dynStroke,rate] dynStroke[13] = rate*65536; }
    else { [dynStroke,prior,rate,travel] dynStroke[13] = prior+(rate*65536-prior)*travel/(travel+4096); }
    [dynStroke] return (dynStroke[13]+32768)/65536;
}

unverified proc dynInterval(dx,dy) uses [dynStroke,dynDirection,dynNode,dynDocumentAngle,dynLength] {
    [dynNode] var x = dynNode[18]-dynNode[6];
    [dynNode] var y = dynNode[19]-dynNode[7];
    [dx,dy] if (dx || dy) {
        [dynStroke,dynNode,x,y,dynDocumentAngle,dynDirection,dx,dy] dynStroke[3] = dynNode[11] && dynNode[23] && (x || y) ?
            dynDocumentAngle(dynDirection(x,y),dynNode[8],dynNode[9]) : dynDirection(dx,dy);
    }
    [dynNode] var elapsed = dynNode[16]-dynNode[4];
    [dynNode,elapsed] if (dynNode[4]>0 && elapsed>0) {
        [dynLength,x,y] var distance = dynLength(x,y);
        [distance,elapsed] var speed = (distance*500+elapsed/2)/elapsed;
        [dynStroke,speed] dynStroke[2] = speed>256 ? 256 : speed;
    }
    [] return 1;
}
unverified proc dynInputs(at,length) uses [dynNode,dynSource,brushSample,brushLength,dynDocumentAngle,dynDirection,dynWrap,dynStroke,dynSpeed] {
    [dynNode] var flags = dynNode[5];
    [dynNode] var end = dynNode[17];
    [dynSource] dynSource[0] = -1;
    [dynSource,flags,end,brushSample,dynNode,at,length] dynSource[1] = flags%2 && end%2 ? brushSample(dynNode[0],dynNode[12],at,length) : -1;
    [dynSource] dynSource[2] = -1;
    [dynSource] dynSource[3] = -1;
    [dynSource] dynSource[4] = -1;
    [flags,end] if (flags/2%2 && end/2%2) {
        [brushSample,dynNode,at,length] var x = brushSample(dynNode[1],dynNode[13],at,length);
        [brushSample,dynNode,at,length] var y = brushSample(dynNode[2],dynNode[14],at,length);
        [brushLength,x,y] var tilt = (brushLength(x,y)+128)/256;
        [dynSource,tilt] dynSource[2] = tilt>256 ? 256 : tilt;
        [x,y] if (x || y) {
            [dynDocumentAngle,dynDirection,x,y,dynNode] var azimuth = dynDocumentAngle(dynDirection(x,y),dynNode[8],dynNode[9]);
            [dynSource,azimuth] dynSource[3] = (azimuth*256+180)/360;
        }
    }
    [flags,end] if (flags/4%2 && end/4%2) {
        [dynWrap,dynNode,at,length] var rotation = dynWrap(dynNode[3],dynNode[15],at,length);
        [dynSource,dynDocumentAngle,rotation,dynNode] dynSource[4] = (dynDocumentAngle(rotation,dynNode[8],dynNode[9])*256+180)/360;
    }
    [dynSource,dynSpeed] dynSource[5] = dynSpeed();
    [dynSource,dynStroke] dynSource[6] = dynStroke[3]<0 ? -1 : (dynStroke[3]*256+180)/360;
    [brushSample,dynNode,at,length] return brushSample(dynNode[10],dynNode[22],at,length);
}

unverified proc dynEvaluate(style,at,length) uses [dynInputs,dynGet,dynSource,dynStroke,dynCurve,affineSin] {
    [dynInputs,at,length] var pressure = dynInputs(at,length);
    [] var channel = 0;
    [channel] while (channel<4) {
        [dynGet,style,channel] var id = dynGet(style,channel,0);
        [dynSource,id] var value = dynSource[id];
        [dynStroke,channel,value,dynCurve,style] dynStroke[channel+4] = value<0 ? -1 : dynCurve(style,channel,value);
        [channel] channel = channel+1;
    }
    [dynStroke] var theta = dynStroke[5]<0 ? 0 : (dynStroke[5]*360+128)/256;
    [dynStroke,affineSin,theta] dynStroke[8] = affineSin(90+theta);
    [dynStroke,affineSin,theta] dynStroke[9] = affineSin(theta);
    [dynStroke,dynSource] dynStroke[11] = dynSource[2];
    [pressure] return pressure;
}
unverified proc dynRound(n) uses [] {
    [n] return (n+(n<0 ? -8388608 : 8388608))/16777216;
}
unverified proc dynScale(channel) uses [dynStroke] {
    [dynStroke,channel] var value = dynStroke[4+channel];
    [value] return value<0 ? 256 : value;
}
