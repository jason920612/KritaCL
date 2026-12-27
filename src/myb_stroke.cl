// MyPaint strokes retain their fractional dab count, two low-pass
// speed histories and pigment until lift. A new document never receives
// pointers or residual paint from a previous contact.
unverified proc mybParams(pressure) uses [mybParam,mybValue,myb,mybBound] {
    [] var i = 0;
    [i] while (i<20) {
        [mybParam,i,mybValue,pressure,myb] mybParam[i] = mybValue(i,pressure,myb[22],myb[23]);
        [i] i = i+1;
    }
    [mybParam,mybBound] mybParam[4] = mybBound(mybParam[4],0,1310720);
    [mybParam,mybBound] mybParam[5] = mybBound(mybParam[5],0,1310720);
    [mybParam,mybBound] mybParam[19] = mybBound(mybParam[19],0,65536000);
    [] return 1;
}
unverified proc mybContact(size,p,time) uses [myb,mybBound,mybSpeedMap,mybBase,mybParams,mybRadius] {
    [myb] myb[1] = 1;
    [myb,mybBound,size] myb[14] = mybBound(size,1,100);
    [myb,p] myb[16] = p;
    [myb,time] myb[17] = time;
    [myb,mybSpeedMap,mybBase] myb[22] = mybSpeedMap(0,mybBase(16));
    [myb,mybSpeedMap,mybBase] myb[23] = mybSpeedMap(0,mybBase(17));
    [myb,p] myb[24] = p;
    [mybParams,p] mybParams(p);
    [myb,mybRadius] myb[15] = mybRadius();
    [] return 1;
}
unverified proc mybUpdate(p) uses [myb,mybSpeedMap,mybParam,mybParams,mybSpeedStep,mybRadius] {
    [myb,mybSpeedMap,mybParam] myb[22] = mybSpeedMap(myb[20],mybParam[16]);
    [myb,mybSpeedMap,mybParam] myb[23] = mybSpeedMap(myb[21],mybParam[17]);
    [mybParams,p] mybParams(p);
    [mybSpeedStep,myb] mybSpeedStep(0,myb[27],myb[26]);
    [mybSpeedStep,myb] mybSpeedStep(1,myb[27],myb[26]);
    [myb] myb[26] = 0;
    [myb] myb[27] = 0;
    [myb,mybRadius] myb[15] = mybRadius();
    [] return 1;
}
unverified proc mybDeposit(cx,cy,p) uses [mybUpdate,myb,mybParam,mybStamp,mybStrength] {
    [mybUpdate,p] mybUpdate(p);
    [p] if (p<=0) { [myb] myb[25] = 0; [] return 0; }
    [myb,p,mybParam] if (!myb[25] && p<mybParam[18]) { [] return 0; }
    [myb] myb[25] = 1;
    [myb] myb[19] = myb[19]+1;
    [mybStamp,cx,cy,mybStrength] return mybStamp(cx,cy,mybStrength());
}
// Relative time is Q24. Rate is Q32 and retained phase is Q56.
// The contact time rounds up to keep the event loop progressing.
// Remove the fractional overshoot before projecting onto either axis.
unverified proc mybProjection(delta,to,overshoot,rate) uses [] {
    // Large pointer jumps can otherwise overflow when multiplied
    // by the full pressure range. Preserve the fraction before scaling.
    [rate] if (rate>140737488355327) { [rate] rate = (rate+15)/16; [overshoot] overshoot = overshoot/16; }
    [delta,overshoot,rate] var correction = (delta*overshoot+(delta<0 ? 1-rate : rate-1))/rate;
    [delta,to,correction] return delta*to-correction;
}
unverified proc mybAdvance(ax,ay,bx,by,p,time,up) uses [mybProjection,artPrecision,myb,mybBound,mybParam,mybDeposit,mybUpdate] {
    [artPrecision,bx,ax,by,ay] var travel = artPrecision(bx-ax,by-ay);
    [time,myb,mybBound] var dt = time>myb[17] && myb[17] ? mybBound(time-myb[17],1,250000) : 0;
    [up,travel] if (up && !travel) { [] dt = 0; }
    [dt,travel] if (!dt && travel) { [travel,mybBound] dt = mybBound(travel*1000000/13107200,1,250000); }
    [] var t = 0;
    [] var changed = 0;
    [myb] var r0 = myb[14]*256;
    [t] while (t<16777216) {
        // Integrate distance and timer together, then recompute spacing
        // after each dab. Bound work for tiny tips and very dense presets.
        [mybParam,myb,r0] var density = mybParam[4]*256/myb[15]+mybParam[5]*256/r0;
        [mybBound,density] density = mybBound(density,0,262144);
        [dt,mybParam] var timer = dt*mybParam[19];
        [travel,density,timer] var rate = travel*density+(timer/15625)*1024+(timer%15625)*1024/15625;
        [rate,myb] var step = rate ? (72057594037927936-myb[18]+rate-1)/rate : 16777217;
        [t,step] var to = t+step;
        [to] var contact = to<=16777216;
        [contact] if (!contact) { [] to = 16777216; }
        [myb,mybBound,dt,to,t] myb[26] = mybBound(myb[26]+dt*to/16777216-dt*t/16777216,0,1000000);
        [myb,mybBound,travel,to,t] myb[27] = mybBound(myb[27]+travel*to/16777216-travel*t/16777216,0,2147483648);
        [myb,rate,to,t,contact] myb[18] = myb[18]+rate*(to-t)-contact*72057594037927936;
        [contact] if (contact) {
            [ax,bx,mybProjection,to,myb,rate] var cx = ax*256+mybProjection(bx-ax,to,myb[18],rate)/65536;
            [ay,by,mybProjection,to,myb,rate] var cy = ay*256+mybProjection(by-ay,to,myb[18],rate)/65536;
            [myb,p,to,mybProjection,rate] var force = myb[16]+mybProjection(p-myb[16],to,myb[18],rate)/16777216;
            [mybDeposit,cx,cy,force] if (mybDeposit(cx,cy,force)) { [] changed = 1; }
        }
        [to] t = to;
    }
    // A sub-dab tablet event still changes the speed and radius used to
    // locate the next stamp. Preserve the partial count across updates.
    [mybUpdate,p] mybUpdate(p);
    [p,myb] if (p>myb[24]) { [myb,p] myb[24] = p; }
    [myb,p] myb[16] = p;
    [myb,time] myb[17] = time;
    [changed] return changed;
}
unverified proc mybBegin() uses [mybRelease,dynStroke,myb,brushSurface,editPlane,docWidth,docHeight,pen,opacityState,slotLock,mybContact,dynSample,sprayBegin] {
    [mybRelease] mybRelease();
    [dynStroke] dynStroke[0] = 0;
    [sprayBegin] sprayBegin();
    [myb,brushSurface,editPlane] myb[3] = brushSurface(editPlane[0]);
    [myb,docWidth] myb[4] = docWidth();
    [myb,docHeight] myb[5] = docHeight();
    [myb,pen] myb[6] = pen[12];
    [myb,opacityState,slotLock,editPlane] myb[7] = !opacityState[1] && slotLock(editPlane[0]);
    [myb,pen] myb[8] = pen[5];
    [myb,pen] myb[9] = pen[6];
    [mybContact,pen,dynSample] mybContact(pen[4],pen[17]*256,dynSample[11] ? dynSample[4] : 0);
    [dynSample] dynSample[11] = 0;
    [] return 0;
}
unverified proc mybMove(x,y) uses [dynSample,mybAdvance,pen,sprayState] {
    [dynSample] var up = dynSample[11] && dynSample[12];
    [dynSample] var time = dynSample[11] ? dynSample[4] : 0;
    [dynSample] dynSample[11] = 0;
    [sprayState] sprayState[1] = 0;
    [mybAdvance,pen,x,y,time,up] var ok = mybAdvance(pen[2],pen[3],x,y,pen[18]*256,time,up);
    [pen,x] pen[2] = x;
    [pen,y] pen[3] = y;
    [pen] pen[17] = pen[18];
    [ok] if (ok) { [pen] pen[1] = 1; }
    [ok] return ok;
}
unverified proc mybFinish() uses [pen,mybMove,myb,mybDeposit,mybRelease] {
    [pen] if (pen[2]!=pen[9] || pen[3]!=pen[10]) { [mybMove,pen] mybMove(pen[9],pen[10]); }
    [myb,mybDeposit,pen] if (!myb[19] && myb[24] && mybDeposit(pen[9]*256,pen[10]*256,myb[24])) { [pen] pen[1] = 1; }
    [mybRelease] return mybRelease();
}

// Reuse the app's pointer-capture timer. Advance only time here,
// leaving the distance phase and the last real coordinates intact.
unverified proc mybPulse() uses [myb,mybParam,mybAdvance,pen] {
    [myb,mybParam] if (!myb[1] || !mybParam[19]) { [] return 0; }
    [myb] if (!myb[17]) { [myb] myb[17] = 1; }
    [mybAdvance,pen,myb] return mybAdvance(pen[2],pen[3],pen[2],pen[3],myb[16],myb[17]+33334,0);
}
