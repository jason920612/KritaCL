// A damped tip follows the stylus. Integrate at constant arc-length
// intervals instead of once per window event. Coordinates are Q8.
// Larger mass delays a turn. Higher drag removes residual motion.
buffer artSpring[6];
unverified proc artDyna(x,y,r,first) uses [artParam,artSpring,artDot,artLine] {
    [artParam] var mass = artParam(5,0);
    [artParam] var drag = artParam(5,1);
    [r,artParam] var width = (2*r*artParam(5,2)+50)/100;
    [width] if (width<1) { [] width = 1; }
    [first] if (first) {
        [artSpring,x] artSpring[0] = x*256;
        [artSpring,y] artSpring[1] = y*256;
        [artSpring] artSpring[2] = 0;
        [artSpring] artSpring[3] = 0;
        [artSpring,x] artSpring[4] = x;
        [artSpring,y] artSpring[5] = y;
        [artDot,x,y,width] return artDot(x,y,width,255);
    }
    [] var axis = 0;
    [axis] while (axis<2) {
        [axis,y,x,artSpring] var force = (axis ? y : x)*256-artSpring[axis];
        [artSpring,axis,drag,force,mass] var speed = artSpring[axis+2]*(100-drag)/100+force*24/(40+3*mass);
        [r] var cap = (r+8)*512;
        [speed,cap] speed = speed< -cap ? -cap : speed>cap ? cap : speed;
        [artSpring,axis,speed] artSpring[axis+2] = speed;
        [artSpring,axis,speed] artSpring[axis] = artSpring[axis]+speed;
        [axis] axis = axis+1;
    }
    [artSpring] var px = (artSpring[0]+(artSpring[0]<0 ? -128 : 128))/256;
    [artSpring] var py = (artSpring[1]+(artSpring[1]<0 ? -128 : 128))/256;
    [artSpring] var vx = artSpring[2];
    [artSpring] var vy = artSpring[3];
    [vx,vy] var motion = ((vx<0 ? -vx : vx)+(vy<0 ? -vy : vy))/256;
    [width,r,motion] width = 1+(width-1)*(r+4)/(r+4+motion);
    [artLine,artSpring,px,py,width] var ok = artLine(artSpring[4],artSpring[5],px,py,width,255);
    [artSpring,px] artSpring[4] = px;
    [artSpring,py] artSpring[5] = py;
    [ok] return ok;
}

unverified proc artUse(kind) uses [finishStroke,setBrushStyle,art] {
    [kind,finishStroke] if (kind<0 || kind>8 || !finishStroke()) { [] return 0; }
    [kind,setBrushStyle] if (kind && !setBrushStyle(0)) { [] return 0; }
    [art,kind] art[0] = kind;
    [] return 1;
}

unverified proc artStart(freehand,erase) uses [art,brushStyle,special,artActive,docWidth,docHeight,opacityState,slotLock,editPlane,pen,brushSurface,artStored] {
    [art,freehand,erase,brushStyle,special,artActive] art[1] = freehand && !erase && !brushStyle() && !special[0] ? artActive() : 0;
    [art] if (!art[1]) { [] return 0; }
    [art] art[2] = 0;
    [art] art[3] = 0;
    [art,docWidth] art[4] = docWidth();
    [art,docHeight] art[5] = docHeight();
    [art,opacityState,slotLock,editPlane] art[11] = !opacityState[1] && slotLock(editPlane[0]);
    [art,pen] art[12] = pen[12];
    [art,editPlane] art[13] = editPlane[0];
    [art,brushSurface,editPlane] art[14] = brushSurface(editPlane[0]);
    [art,pen] art[15] = pen[5];
    [art,pen] art[20] = (pen[6]*255+50)/100;
    [] var i = 0;
    [i] while (i<3) {
        [art,i,artStored] art[21+i] = artStored(art[1],i);
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc artInterval(d) uses [art,artParam] {
    [art] var kind = art[1];
    [kind,d,artParam] var gap = kind==8 ? (d*256*artParam(8,2)+50)/100 : kind==7 ? 512 :
        kind==2 ? d*64 : d*256/6;
    [gap,kind] if (gap>2048 && kind!=8) { [] gap = 2048; }
    [kind,gap,artParam] if (kind==6 && gap>128*artParam(6,0)) { [artParam] gap = 128*artParam(6,0); }
    [gap,kind] return gap<(kind==8 ? 256 : 512) ? (kind==8 ? 256 : 512) : gap;
}

unverified proc artRender(x,y,r,pressure) uses [art,fiberDab,artHatch,artDyna,artGrid,artShapePoint,artQuick] {
    [art] var kind = art[1];
    [art] var first = !art[2];
    // Closing the polygon after lifting a pressure-sensitive pen should
    // not reduce its entire fill to the last, almost transparent sample.
    [kind] if (kind==7) {
        [art] var strength = (art[6]*art[25]+128)/256;
        [first,strength,art] if (first || strength>art[24]) { [art,strength] art[24] = strength; }
    }
    [] var changed = 0;
    [kind] if (kind==1 || kind==3 || kind==4) { [fiberDab,kind,x,y,r,pressure,first] changed = fiberDab(kind,x,y,r,pressure,first); }
    [kind] if (kind==2) { [artHatch,x,y,r,pressure] changed = artHatch(x,y,r,pressure); }
    [kind] if (kind==5) { [artDyna,x,y,r,first] changed = artDyna(x,y,r,first); }
    [kind] if (kind==6) { [artGrid,x,y,r] changed = artGrid(x,y,r); }
    [kind] if (kind==7) { [artShapePoint,x,y,r,first] changed = artShapePoint(x,y,r,first); }
    [kind] if (kind==8) { [artQuick,x,y,r] changed = artQuick(x,y,r); }
    [art] art[2] = 1;
    [art,x] art[7] = x;
    [art,y] art[8] = y;
    [art,r] art[9] = r;
    [art] art[19] = art[25]==256 ? art[6] : 0;
    [changed] return changed;
}
unverified proc artDab(x,y,r,pressure) uses [art,dynStroke,dynScale,artParam,artRender] {
    // A zero-strength lift must not invalidate a pending shape fill.
    [art,dynScale] var limit = (art[20]*dynScale(3)+128)/256;
    [dynScale] var flow = dynScale(2);
    [art] if (art[1]==8) { [flow,artParam] flow = (flow*artParam(8,1)+50)/100; }
    [limit,flow] if (!limit || !flow) { [] return 0; }
    [art,dynStroke] art[10] = dynStroke[5]<0 ? 0 : (dynStroke[5]*360+128)/256;
    [art,limit] art[6] = limit;
    [art,flow] art[25] = flow;
    [artRender,x,y,r,pressure] return artRender(x,y,r,pressure);
}
unverified proc artFinish() uses [art,artShapeClose,artDyna] {
    [] var changed = 0;
    [art] if (art[2] && art[1]==7) {
        [art] art[6] = art[24];
        [art] art[25] = 256;
        [artShapeClose] changed = artShapeClose();
    }
    [art] if (art[2] && art[1]==5) {
        [] var n = 0;
        [n] while (n<4) {
            [artDyna,art] if (artDyna(art[7],art[8],art[9],0)) { [] changed = 1; }
            [n] n = n+1;
        }
    }
    [art] art[1] = 0;
    [art] art[2] = 0;
    [changed] return changed;
}
