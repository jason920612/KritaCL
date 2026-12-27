// One wash per stroke. The four reflected paths have separate colour
// reservoirs, while wetness and brush travel are shared. Water changes
// pigment strength, pickup, drying and the intensity of the wet edge.
buffer waterState[10]; // wetness, charge, last x/y, four colours, first contact, texture ready
buffer waterPaper[65536];

// Periodic bilinear value noise. Combining three scales gives soft pools
// of pigment, smaller fibres and individual grains in the paper.
unverified proc waterCloud(x,y,size,waterSeed) uses [pencilNoise] {
    [x,size] var x0 = x/size;
    [y,size] var y0 = y/size;
    [x,size] var x1 = (x+size)%256/size;
    [y,size] var y1 = (y+size)%256/size;
    [x,size] var u = x%size;
    [y,size] var v = y%size;
    [pencilNoise,x0,x1,y0,waterSeed,size,u] var top = pencilNoise(x0,y0,waterSeed)*(size-u)+pencilNoise(x1,y0,waterSeed)*u;
    [pencilNoise,x0,x1,y1,waterSeed,size,u] var bottom = pencilNoise(x0,y1,waterSeed)*(size-u)+pencilNoise(x1,y1,waterSeed)*u;
    [top,bottom,size,v] return (top*(size-v)+bottom*v)/(size*size);
}
unverified proc waterTexture() uses [waterState,waterPaper,waterCloud,pencilNoise] {
    [waterState] if (waterState[9]) { [] return 1; }
    [] var i = 0;
    [i] while (i<65536) {
        [i] var x = i%256;
        [i] var y = i/256;
        [waterPaper,i,waterCloud,x,y,pencilNoise] waterPaper[i] =
            2*waterCloud(x,y,16,73)+waterCloud(x,y,4,331)+2*pencilNoise(x,y,0)-638;
        [i] i = i+1;
    }
    [waterState] waterState[9] = 1;
    [] return 1;
}

// Sample the actual layer before any path deposits this dab. Sum
// premultiplied channels first, then normalize only the collected paint.
// Bare paper supplies no pigment, even on an opaque white background.
unverified proc waterDip(cx,cy,r,branch,dst) uses [docWidth,docHeight,waterState,pen,selectionWeight,load32,smudgeMix] {
    [waterState] var wet = waterState[0];
    [wet] if (!wet) { [] return 0; }
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [r] var step = r<3 ? 1 : (r+1)/3;
    [] var total = 0;
    [] var red = 0;
    [] var green = 0;
    [] var blue = 0;
    [] var alpha = 0;
    [step] var dy = -2*step;
    [dy,step] while (dy<=2*step) {
        [cy,dy] var y = cy+dy;
        [y,h] if (y>=0 && y<h) {
            [step] var dx = -2*step;
            [dx,step] while (dx<=2*step) {
                [cx,dx] var x = cx+dx;
                [x,w,dx,dy,r,selectionWeight,y] var strength = x>=0 && x<w && dx*dx+dy*dy<=r*r ? selectionWeight(x,y) : 0;
                [strength] if (strength) {
                    [load32,dst,y,w,x] var sample = load32(dst,(y*w+x)*4);
                    [dx,dy,strength] var weight = (!dx && !dy ? 4 : 1)*strength;
                    [total,weight] total = total+weight;
                    [red,sample,weight] red = red+sample/65536%256*weight;
                    [green,sample,weight] green = green+sample/256%256*weight;
                    [blue,sample,weight] blue = blue+sample%256*weight;
                    [alpha,sample,weight] alpha = alpha+sample/16777216*weight;
                }
                [dx,step] dx = dx+step;
            }
        }
        [dy,step] dy = dy+step;
    }
    [smudgeMix,waterState,branch,pen,wet] var pigment = smudgeMix(waterState[4+branch],pen[5],8+(100-wet)/3);
    [alpha] if (alpha) {
        [red,green,blue,alpha] var pickup = 4278190080+((red*255+alpha/2)/alpha)*65536+
            ((green*255+alpha/2)/alpha)*256+(blue*255+alpha/2)/alpha;
        [waterState,wet,alpha,total] var flow = (waterState[8] ? 9 : 4)*wet*alpha/(2550*total);
        [smudgeMix,pigment,pickup,flow] pigment = smudgeMix(pigment,pickup,flow);
    }
    [waterState,branch,pigment] waterState[4+branch] = pigment;
    [] return 1;
}

// Four times squared distance to the nominal outside rim, measured
// inward. Wick a little further on raised paper and leave a darker line
// just inside the antialiased edge as the wash recedes.
unverified proc waterDensity(tail,r,relief,wet) uses [] {
    [r] var band = 8*r;
    [r,tail,band,relief,wet] var inside = r<4 ? tail : tail-band*(638-relief)*wet*(1+r/36)/127600;
    [inside] if (inside<=0) { [] return 0; }
    [wet,relief] var density = 221-3*wet/2+relief*(12+wet/3)/640;
    [inside,band,r] var depth = inside>band ? (inside-band)*1024/((2*r-1)*(2*r-1)) : 0;
    [depth] if (depth<230) {
        [density,wet,depth] density = density+wet*(230-depth)*(230-depth)/52900;
    }
    [density,inside,band] return inside<band ? (density*inside+band/2)/band : density;
}

// The wet rim must move outwards as the stroke advances. Prefer the
// deepest contact at each pixel and recompute from the dry surface. A
// stack of translucent ring stamps would leave stripes across the wash.
unverified proc waterPath(cx,cy,r,branch,pressure,p,dst) uses [docWidth,docHeight,pen,waterState,waterPaper,selectionLeft,selectionRight,selection,selectionContains,coverageStamp,load64,store64,original,load32,waterDensity,smudgeMix,wetWrite,slotLock] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [pen] var mirror = pen[12];
    [pen] var epoch = pen[7]*16777216;
    [waterState] var wet = waterState[0];
    [waterState,branch] var pigment = waterState[4+branch];
    [waterState,pressure,pen] var strength = waterState[1]*pressure*pen[6];
    [p,slotLock] var locked = slotLock(p);
    [r] var edge = (2*r+1)*(2*r+1);
    [cx,r] var left = cx<r ? 0 : cx-r;
    [cx,r,w] var right = cx+r>=w ? w-1 : cx+r;
    [cy,r] var top = cy<r ? 0 : cy-r;
    [cy,r,h] var bottom = cy+r>=h ? h-1 : cy+r;
    // Clip overlapping paths at the bisectors. At a coincident centre
    // give each path one half of the wash, including on odd-sized layers.
    [mirror] if (mirror%2) {
        [cx,w,branch] if (2*cx>w-1 || (2*cx==w-1 && branch%2)) {
            [left,w] if (left<(w+1)/2) { [w] left = (w+1)/2; }
        } else {
            [right,w] if (right>(w-1)/2) { [w] right = (w-1)/2; }
        }
    }
    [mirror] if (mirror>=2) {
        [cy,h,branch] if (2*cy>h-1 || (2*cy==h-1 && branch>=2)) {
            [top,h] if (top<(h+1)/2) { [h] top = (h+1)/2; }
        } else {
            [bottom,h] if (bottom>(h-1)/2) { [h] bottom = (h-1)/2; }
        }
    }
    [] var changed = 0;
    [top] var y = top;
    [y,bottom] while (y<=bottom) {
        [selectionLeft,y] var x = selectionLeft(y);
        [selectionRight,y] var last = selectionRight(y);
        [x,left] if (x<left) { [left] x = left; }
        [last,right] if (last>right) { [right] last = right; }
        [mirror,y,h] var textureRow = (mirror>=2 && 2*y>=h ? h-1-y : y)%256*256;
        [y,cy,edge] var span = edge-4*(y-cy)*(y-cy);
        [x,last] while (x<=last) {
            [x,cx,span] var tail = span-4*(x-cx)*(x-cx);
            [tail,selection,selectionContains,x,y] if (tail>0 && (selection[5]!=2 || selectionContains(x,y))) {
                [x,w,y] var pos = (y*w+x)*4;
                [coverageStamp,pos] var address = coverageStamp[0]+2*pos;
                [epoch,tail,pressure,edge] var score = epoch+tail*16384*(256+pressure)/edge;
                [load64,address,score] if (load64(address)<score) {
                    [mirror,x,w] var col = (mirror%2 && 2*x>=w ? w-1-x : x)%256;
                    [waterDensity,tail,r,waterPaper,textureRow,col,wet] var density = waterDensity(tail,r,waterPaper[textureRow+col],wet);
                    [strength,density] var amount = (strength*density+838860800)/1677721600;
                    [amount] if (amount) {
                        [store64,address,score] store64(address,score);
                        [load32,original,pos] var base = load32(original[0],pos);
                        [locked,smudgeMix,pigment,base] var target = locked ? smudgeMix(0,pigment,base/16777216) : pigment;
                        [wetWrite,p,dst,x,y,smudgeMix,base,target,amount] if (wetWrite(p,dst,x,y,smudgeMix(base,target,amount))) { [] changed = 1; }
                    }
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] return changed;
}

unverified proc watercolorDab(x,y,radius,pressure) uses [pen,editPlane,brushSurface,brushLength,waterState,docWidth,docHeight,waterDip,waterPath,layerCapacity] {
    [editPlane] var p = editPlane[0];
    [pen,p,radius,pressure,layerCapacity] if (!pen[0] || p<0 || p>=layerCapacity() || radius<1 || radius>100 || pressure<0 || pressure>256) { [] return 0; }
    [brushLength,waterState,x,y] var travel = brushLength(x-waterState[2],y-waterState[3]);
    [waterState,x] waterState[2] = x;
    [waterState,y] waterState[3] = y;
    [pressure] if (!pressure) { [] return 0; }
    // Consume paint by distance in brush radii. A little pigment remains
    // on the fibres even at the end of a very long, dilute wash.
    [radius] var capacity = radius*256000;
    [travel,waterState] var spent = travel*(14+waterState[0]);
    [waterState,capacity,spent] waterState[1] = 16384+(waterState[1]-16384)*capacity/(capacity+spent);
    [brushSurface,p] var dst = brushSurface(p);
    [pen] var mirror = pen[12];
    [docWidth,x] var mx = docWidth()-1-x;
    [docHeight,y] var my = docHeight()-1-y;
    [waterDip,x,y,radius,dst] waterDip(x,y,radius,0,dst);
    [mirror] if (mirror%2) { [waterDip,mx,y,radius,dst] waterDip(mx,y,radius,1,dst); }
    [mirror] if (mirror>=2) { [waterDip,x,my,radius,dst] waterDip(x,my,radius,2,dst); }
    [mirror] if (mirror==3) { [waterDip,mx,my,radius,dst] waterDip(mx,my,radius,3,dst); }
    [waterState] waterState[8] = 0;
    [waterPath,x,y,radius,pressure,p,dst] var changed = waterPath(x,y,radius,0,pressure,p,dst);
    [mirror,waterPath,mx,y,radius,pressure,p,dst] if (mirror%2 && waterPath(mx,y,radius,1,pressure,p,dst)) { [] changed = 1; }
    [mirror,waterPath,x,my,radius,pressure,p,dst] if (mirror>=2 && waterPath(x,my,radius,2,pressure,p,dst)) { [] changed = 1; }
    [mirror,waterPath,mx,my,radius,pressure,p,dst] if (mirror==3 && waterPath(mx,my,radius,3,pressure,p,dst)) { [] changed = 1; }
    [changed] return changed;
}

unverified proc watercolorBegin(x,y,radius,pressure) uses [waterTexture,waterState,waterWetness,pen,watercolorDab] {
    [waterTexture] waterTexture();
    [waterState,waterWetness] waterState[0] = waterWetness();
    [waterState] waterState[1] = 65536;
    [waterState,x] waterState[2] = x;
    [waterState,y] waterState[3] = y;
    [] var i = 4;
    [i] while (i<8) {
        [waterState,i,pen] waterState[i] = pen[5];
        [i] i = i+1;
    }
    [waterState] waterState[8] = 1;
    [watercolorDab,x,y,radius,pressure] return watercolorDab(x,y,radius,pressure);
}
