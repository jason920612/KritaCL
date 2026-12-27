// Krita pixel presets. Two banks of 32 integers describe the live nib
// and a temporary preview. Neither has to call Cocoa while drawing.
// The shelf owns the padded masks. Copy curves to separate sampling tables.
buffer kpResponse[1600];
unverified proc kpPressure(bank,channel,p) uses [kpNib,kpResponse] {
    [kpNib,bank,channel] if (!kpNib[bank+13+channel]) { [] return 256; }
    [kpNib,bank,channel] var table = kpNib[bank+16+channel];
    [table,p,kpResponse,bank,channel] return table ? (kpResponse[bank*25+channel*257+p]*256+127)/255 : p;
}

unverified proc kpDiameter(bank,radius,p) uses [kpNib,kpPressure] {
    // Keep odd nominal diameters even though the toolbar edits a radius.
    [kpNib,bank] var base = kpNib[bank+1];
    [radius,base] var full = radius==(base+1)/2 ? base : radius*2;
    [full,kpPressure,bank,p] var d = (full*kpPressure(bank,0,p)+128)/256;
    [d] return d>0 ? d : 1;
}

unverified proc kpDistance(d,percent) uses [] {
    [d,percent] var n = (d*percent*256+50)/100;
    [n] return n<256 ? 256 : n;
}

// Coordinates are doubled so odd and even brush extents have equal
// coverage on opposite edges. Texture repeats in document coordinates.
unverified proc kpShape(bank,d,px,py) uses [kpNib,load32] {
    [px,d] var u = 2*px+d-2+d%2;
    [py,d] var v = 2*py+d-2+d%2;
    [u,v,d] if (u<0 || v<0 || u>=2*d || v>=2*d) { [] return 0; }
    [kpNib,bank] var image = kpNib[bank+5];
    [image] if (image) {
        [kpNib,bank] var w = kpNib[bank+3];
        [kpNib,bank] var h = kpNib[bank+4];
        [w,h] var side = w>h ? w : h;
        [u,side,d,w] var x = ((u+1)*side)/d-(side-w);
        [v,side,d,h] var y = ((v+1)*side)/d-(side-h);
        [x,y,w,h] if (x<0 || y<0 || x>=w*2 || y>=h*2) { [] return 0; }
        [load32,image,y,w,x] return load32(image,(y/2)*w+x/2)%256;
    }
    [u,d] var a = u+1-d;
    [v,d] var b = v+1-d;
    [kpNib,bank,a,b] var distance = kpNib[bank+11] ? (a*a>b*b ? a*a : b*b) : a*a+b*b;
    [d,distance] var remain = d*d-distance;
    [remain,kpNib,bank] if (remain<=0 && !kpNib[bank+20]) { [] return 0; }
    [d,kpNib,bank] var fade = d*d*kpNib[bank+10]/100;
    [fade,remain] if (fade && remain<fade) { [remain,fade] return remain>0 ? (remain*255+fade/2)/fade : 0; }
    [kpNib,bank,d,remain] if (kpNib[bank+20] && d>=3 && remain<2*d) {
        [remain,d] return remain<= -2*d ? 0 : (remain+2*d)*255/(4*d);
    }
    [] return 255;
}

unverified proc kpTexture(bank,x,y,mask) uses [kpNib,load32] {
    [kpNib,bank] var pattern = kpNib[bank+8];
    [pattern,mask] if (!pattern || !mask) { [mask] return mask; }
    [kpNib,bank] var w = kpNib[bank+6];
    [kpNib,bank] var h = kpNib[bank+7];
    [kpNib,bank] var zoom = kpNib[bank+2];
    [y,zoom,h,w,x] var i = (y*100/zoom%h)*w+x*100/zoom%w;
    [load32,pattern,i] var value = load32(pattern,i)%256;
    [kpNib,bank] if (kpNib[bank+21]) { [value] value = 255-value; }
    [value,kpNib,bank] var reduction = (255-value)*kpNib[bank+9];
    [mask,reduction] return (mask*(25500-reduction)+12750)/25500;
}

// Flow accumulates across neighboring dabs. Wash mode limits the
// accumulated coverage by the current pressure-dependent opacity.
unverified proc kpDeposit(old,mask,limit,flow,build) uses [] {
    [build,limit] var want = build ? 255 : limit;
    [build,limit,flow] var rate = build ? (limit*flow+127)/255 : flow;
    [mask,rate,old,want] if (!mask || !rate || old>=want) { [old] return old; }
    [old,want,rate,mask] return old+((want-old)*rate*mask+32512)/65025;
}

unverified proc kpInk(p,dst,x,y,mask,limit,flow) uses [load64,coverageStamp,rasterOffset,pen,kpDeposit,kpTexture,kpNib,paintPixel,slotLock] {
    [load64,coverageStamp,rasterOffset,x,y,pen] var score = load64(coverageStamp[0]+2*rasterOffset(x,y))-pen[7]*16777216;
    [score] var old = score>0 && score<=255 ? score : 0;
    [kpDeposit,old,kpTexture,x,y,mask,limit,flow,kpNib] var alpha = kpDeposit(old,kpTexture(0,x,y,mask),limit,flow,kpNib[19]);
    [alpha,old,paintPixel,p,dst,pen,slotLock,x,y] return alpha>old && paintPixel(p,dst,pen[5],slotLock(p),pen[7],alpha,x,y);
}

unverified proc kpDab(cx,cy,pressure) uses [kpDiameter,pen,kpPressure,kpNib,editPlane,brushSurface,docWidth,docHeight,kpShape,kpInk] {
    [kpDiameter,pen,pressure] var diameter = kpDiameter(0,pen[4],pressure);
    [diameter] var radius = diameter/2;
    [pen,kpPressure,pressure] var limit = (pen[6]*255*kpPressure(0,1,pressure)+12800)/25600;
    [kpNib,kpPressure,pressure] var flow = (kpNib[12]*255*kpPressure(0,2,pressure)+12800)/25600;
    [limit,flow,kpNib,kpPressure,pressure] if (!limit || !flow || (kpNib[13] && !kpPressure(0,0,pressure))) { [] return 0; }
    [editPlane] var p = editPlane[0];
    [brushSurface,p] var dst = brushSurface(p);
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [pen] var mirror = pen[12];
    [] var changed = 0;
    [cy,radius] var y = cy-radius;
    [y,cy,radius] while (y<=cy+radius) {
        [cx,radius] var x = cx-radius;
        [y,height,x,cx,radius] while (y>=0 && y<height && x<=cx+radius) {
            [x,width] if (x>=0 && x<width) {
                [kpShape,diameter,x,cx,y,cy] var ink = kpShape(0,diameter,x-cx,y-cy);
                [ink] if (ink) {
                    [width,x] var mx = width-x-1;
                    [height,y] var my = height-y-1;
                    [kpInk,p,dst,x,y,ink,limit,flow] if (kpInk(p,dst,x,y,ink,limit,flow)) { [] changed = 1; }
                    [mirror,mx,x,kpInk,p,dst,y,ink,limit,flow] if (mirror%2 && mx!=x && kpInk(p,dst,mx,y,ink,limit,flow)) { [] changed = 1; }
                    [mirror,my,y,kpInk,p,dst,x,ink,limit,flow] if (mirror>=2 && my!=y && kpInk(p,dst,x,my,ink,limit,flow)) { [] changed = 1; }
                    [mirror,mx,x,my,y,kpInk,p,dst,ink,limit,flow] if (mirror==3 && mx!=x && my!=y && kpInk(p,dst,mx,my,ink,limit,flow)) { [] changed = 1; }
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] return changed;
}
