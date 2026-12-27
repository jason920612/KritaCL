// The first four values are choices. [4] identifies a live stroke,
// [5,6] are its previous dab, [7] is the deferred write count.
// The ordinary round tip supplies pressure, spacing and dynamic curves.

unverified proc specialSet(kind,strength,azimuth,elevation) uses [finishStroke,setBrushStyle,cloneClear,special,brushStyle,art,mybActive] {
    [kind,strength,azimuth,elevation,finishStroke] if (kind<0 || kind>5 || strength<1 || strength>100 || azimuth<0 ||
        azimuth>=360 || elevation<0 || elevation>90 || !finishStroke()) { [] return 0; }
    [kind,setBrushStyle,brushStyle,mybActive] if (kind && (brushStyle()!=0 || mybActive()) && !setBrushStyle(0)) { [] return 0; }
    [kind] if (kind!=1) { [cloneClear] cloneClear(); }
    [kind] if (kind) { [art] art[0] = 0; }
    [special,kind] special[0] = kind;
    [special,strength] special[1] = strength;
    [special,azimuth] special[2] = azimuth;
    [special,elevation] special[3] = elevation;
    [special] special[4] = 0;
    [] return 1;
}
unverified proc specialBegin(freehand,erase,x,y) uses [special,brushStyle,cloneAlign] {
    [special,freehand,erase,brushStyle] special[4] = freehand && !erase && !brushStyle() ? special[0] : 0;
    [special,x] special[5] = x;
    [special,y] special[6] = y;
    [special,cloneAlign,x,y] if (special[4]==1 && !cloneAlign(x,y)) { [special] special[4] = 0; [] return 0; }
    [] return 1;
}

// Change only the opacity of a premultiplied color.
unverified proc specialAlpha(color,a) uses [] {
    [color] var old = color/16777216;
    [old,a] if (!old || !a) { [] return 0; }
    [color,a,old] var rr = (color/65536%256*a+old/2)/old;
    [color,a,old] var gg = (color/256%256*a+old/2)/old;
    [color,a,old] var bb = (color%256*a+old/2)/old;
    [a,rr,gg,bb] return a*16777216+rr*65536+gg*256+bb;
}

unverified proc specialSample(dst,x,y,dx,dy,r,alpha,branch) uses [rasterOffset,special,opacityState,slotLock,editPlane,load32,original,clonePixel,docWidth,docHeight,coverageStamp,pen,load64,store64,selectionWeight,normalMix,smudgeMix,specialAlpha,localBrushPixel,smudgeChanges] {
    [rasterOffset,x,y] var pos = rasterOffset(x,y);
    [special] var kind = special[4];
    [opacityState,slotLock,editPlane] var locked = !opacityState[1] && slotLock(editPlane[0]);
    [load32,original,pos] var before = load32(original[0],pos);
    [locked,before] if (locked && !before) { [] return 0; }
    [] var out = 0;
    [kind] if (kind==1 || kind==5) {
        [special,branch] var target = special[8+branch];
        [kind] if (kind==1) {
            [clonePixel,branch,docWidth,x,docHeight,y] target = clonePixel(branch%2 ? docWidth()-1-x : x,branch>=2 ? docHeight()-1-y : y);
            [target] if (!target) { [] return 0; }
        }
        [coverageStamp,pos] var stamp = coverageStamp[0]+2*pos;
        [pen] var epoch = pen[7]*16777216;
        [load64,stamp,epoch] var score = load64(stamp)-epoch;
        [score] var old = score>0 && score<=255 ? score : 0;
        [alpha,old] if (alpha<=old) { [] return 0; }
        [old,alpha,special] alpha = old+((alpha-old)*special[12]+128)/256;
        [alpha,old] if (alpha<=old) { [] return 0; }
        [store64,stamp,epoch,alpha] store64(stamp,epoch+alpha);
        [kind] if (kind==5) {
            [selectionWeight,x,y] var weight = selectionWeight(x,y);
            [normalMix,before,target,alpha,weight,locked] out = normalMix(before,target,(alpha*weight+127)/255,locked);
        } else {
            [alpha,target] var a = (alpha*(target/16777216)+127)/255;
            [a] if (!a) { [] return 0; }
            [smudgeMix,before,specialAlpha,target,locked,a] out = smudgeMix(before,specialAlpha(target,locked ? before/16777216 : 255),a);
        }
    } else {
        [load32,dst,pos] var prior = load32(dst,pos);
        [localBrushPixel,kind,dst,x,y,dx,dy,r,special] var pixel = localBrushPixel(kind,dst,x,y,dx,dy,r,special[1]);
        [locked] if (locked) {
            [pixel] if (!pixel) { [] return 0; }
            [specialAlpha,pixel,before] pixel = specialAlpha(pixel,before/16777216);
        }
        [smudgeMix,prior,pixel,alpha,special] out = smudgeMix(prior,pixel,(alpha*special[12]+128)/256);
    }
    [out,load32,dst,pos] if (out==load32(dst,pos)) { [] return 0; }
    [smudgeChanges,special,y,docWidth,x,out] smudgeChanges[special[7]] = (y*docWidth()+x)*4294967296+out;
    [special] special[7] = special[7]+1;
    [] return 1;
}

// Stage the entire stamp, including all reflected centers, before painting
// any pixels. This avoids scan-direction artifacts in a moving source.
unverified proc specialPath(dst,cx,cy,r,pressure,branch,alpha) uses [localBrushMotion,special,docWidth,docHeight,selection,selectionContains,dynMask,specialSample] {
    [branch] var sx = branch%2 ? -1 : 1;
    [branch] var sy = branch>=2 ? -1 : 1;
    [localBrushMotion,sx,cx,special,sy,cy] localBrushMotion(sx*(cx-special[5]),sy*(cy-special[6]));
    [sx] if (sx<0) { [docWidth,cx] cx = docWidth()-1-cx; }
    [sy] if (sy<0) { [docHeight,cy] cy = docHeight()-1-cy; }
    [cy,r] var y = cy<r ? 0 : cy-r;
    [y,cy,r,docHeight] while (y<=cy+r && y<docHeight()) {
        [cx,r] var x = cx<r ? 0 : cx-r;
        [x,cx,r,docWidth] while (x<=cx+r && x<docWidth()) {
            [selection,selectionContains,x,y,sx,docWidth,sy,docHeight] if ((!selection[0] || selectionContains(x,y)) &&
                (sx>0 || 2*x!=docWidth()-1) && (sy>0 || 2*y!=docHeight()-1)) {
                [dynMask,x,y,cx,cy,r,pressure] var mask = dynMask(0,x,y,x-cx,y-cy,r,pressure);
                [mask,alpha] var weight = (mask*alpha+127)/255;
                [weight] if (weight) { [specialSample,dst,x,y,cx,cy,r,weight,branch] specialSample(dst,x,y,x-cx,y-cy,r,weight,branch); }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}
unverified proc specialDab(x,y,r,pressure) uses [pen,dynScale,special,editPlane,brushSurface,docWidth,dynStroke,normalInk,specialPath,smudgeChanges,wetDeposit,wetWrite] {
    [pen,dynScale] var alpha = (pen[6]*255*dynScale(3)+12800)/25600;
    [special] if (special[4]==1 || special[4]==5) { [alpha,special] alpha = (alpha*special[1]+50)/100; }
    [special,dynScale] special[12] = dynScale(2);
    [alpha,special,r] if (!alpha || !special[12] || r<1 || r>100) { [] return 0; }
    [editPlane] var p = editPlane[0];
    [brushSurface,p] var dst = brushSurface(p);
    [docWidth] var stride = docWidth();
    [special,dynStroke] var angle = special[2]+(dynStroke[5]>=0 ? (dynStroke[5]*360+128)/256 : 0);
    [special] special[7] = 0;
    [] var branch = 0;
    [branch] while (branch<4) {
        [branch,pen] if (!branch || branch==pen[12] || pen[12]==3) {
            [special] if (special[4]==5) { [special,branch,normalInk,angle] special[8+branch] = normalInk(angle%360,special[3],branch); }
            [specialPath,dst,x,y,r,pressure,branch,alpha] specialPath(dst,x,y,r,pressure,branch,alpha);
        }
        [branch] branch = branch+1;
    }
    [special,x] special[5] = x;
    [special,y] special[6] = y;
    [] var changed = 0;
    [] var i = 0;
    [i,special] while (i<special[7]) {
        [smudgeChanges,i] var record = smudgeChanges[i];
        [record] var at = record/4294967296;
        [record] var color = record%4294967296;
        [special,wetDeposit,p,dst,at,stride,color,wetWrite] if (special[4]==5 ? wetDeposit(p,dst,at%stride,at/stride,color) :
            wetWrite(p,dst,at%stride,at/stride,color)) { [] changed = 1; }
        [i] i = i+1;
    }
    [changed] return changed;
}
