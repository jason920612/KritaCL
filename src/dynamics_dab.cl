// Inverse-rotate a stamp around the nib center. Keep the texture fixed
// to the document, even for rotated, mirrored and pressure-scaled tips.
unverified proc dynMask(style,x,y,dx,dy,r,pressure) uses [dynStroke,dynRound,kpTexture,kpShape,tipStamp,customCoverage,customState,brushCoverage,brushFalloff,pen,pencilAlpha] {
    [dx] var u = dx;
    [dy] var v = dy;
    [dynStroke] var oriented = dynStroke[5]>=0;
    [oriented,style] if (oriented && (style==4 || style>=10)) {
        [style,dynStroke] var half = style==11 && dynStroke[10]%2==0;
        [dx,half,dynStroke,dy] var a = (dx*2-half)*dynStroke[8]+(dy*2-half)*dynStroke[9];
        [dy,half,dynStroke,dx] var b = (dy*2-half)*dynStroke[8]-(dx*2-half)*dynStroke[9];
        [dynRound,a,half] u = dynRound((a+half*16777216)/2);
        [dynRound,b,half] v = dynRound((b+half*16777216)/2);
    }
    [style] if (style==11) { [kpTexture,x,y,kpShape,dynStroke,u,v] return kpTexture(0,x,y,kpShape(0,dynStroke[10],u,v)); }
    [style] if (style==4 || style==10) {
        [u,r,v] if (u< -r || u>r || v< -r || v>r) { [] return 0; }
        [style] if (style==4) { [tipStamp,v,r,u] return tipStamp[(v+r)*(2*r+1)+u+r]; }
        [customCoverage,u,r,v,pressure,customState] return (customCoverage(u+r,v+r,2*r+1)*pressure*customState[1]+12800)/25600;
    }
    [dx,dy] var dist = 4*(dx*dx+dy*dy);
    [oriented,style] if (oriented && (style==1 || style==7)) {
        // The broader side of a pencil follows the mapped direction.
        // Narrow its cross-section continuously as the barrel leans.
        [dy,dynStroke,dx] var minor = (dy*dynStroke[8]-dx*dynStroke[9])/65536;
        [dynStroke] var tilt = dynStroke[11];
        [style,tilt] var flat = style==1 ? 1024 : tilt<0 ? 768 : tilt*7;
        [dist,minor,flat] dist = dist+(minor*minor*flat+2097152)/4194304;
    } else {
        [style] if (style==1) { [dist,dx,dy] dist = dist+8*(dx+dy)*(dx+dy); }
    }
    [r,dist] var tail = (2*r+1)*(2*r+1)-dist;
    [tail] if (tail<=0) { [] return 0; }
    [tail,r,brushCoverage] var mask = tail>=8*r ? 255 : brushCoverage(r,tail,100);
    [style] if (style==2 || style==3) { [brushFalloff,style,r,dist,x,y,pen,mask] return brushFalloff(style,r,dist,x,y,pen[7]/256,mask); }
    [style] if (style==7) { [pencilAlpha,r,dist,x,y,pen,mask,pressure] return pencilAlpha(r,dist,x,y,pen[7]/256,mask,pressure,pen[19]); }
    [mask] return mask;
}

unverified proc dynPixel(p,dst,x,y,mask,limit,flow) uses [pen,load64,coverageStamp,rasterOffset,kpDeposit,kpNib,paintPixel,slotLock] {
    [mask,limit] var alpha = (mask*limit+127)/255;
    [flow,pen] if (flow<255 || pen[11]==11) {
        [load64,coverageStamp,rasterOffset,x,y,pen] var score = load64(coverageStamp[0]+2*rasterOffset(x,y))-pen[7]*16777216;
        [score] var old = score>0 && score<=255 ? score : 0;
        [pen] if (pen[11]==11) {
            [kpDeposit,old,mask,limit,flow,kpNib] alpha = kpDeposit(old,mask,limit,flow,kpNib[19]);
        } else {
            // Flow controls how fast successive dabs approach the ceiling.
            [alpha,old] if (alpha<=old) { [] return 0; }
            [old,alpha,flow] alpha = old+((alpha-old)*flow+127)/255;
        }
    }
    [alpha,paintPixel,p,dst,pen,slotLock,x,y] return alpha && paintPixel(p,dst,pen[5],slotLock(p),pen[7],alpha,x,y);
}

unverified proc dynStamp(cx,cy,r,pressure) uses [pen,prepareTip,dynStroke,kpPressure,dynScale,kpNib,editPlane,brushSurface,docWidth,docHeight,dynMask,dynPixel] {
    [pen] var style = pen[11];
    [style,prepareTip,r] if (style==4 && !prepareTip(r)) { [] return 0; }
    [style,dynStroke,kpPressure,pressure,dynScale] var opacity = style==11 && dynStroke[7]<0 ? kpPressure(0,1,pressure) : dynScale(3);
    [pen,opacity] var limit = (pen[6]*255*opacity+12800)/25600;
    [style,dynStroke,kpPressure,pressure,dynScale] var amount = style==11 && dynStroke[6]<0 ? kpPressure(0,2,pressure) : dynScale(2);
    [style,kpNib,amount] var flow = ((style==11 ? kpNib[12] : 100)*255*amount+12800)/25600;
    [limit,flow] if (!limit || !flow) { [] return 0; }
    [editPlane] var p = editPlane[0];
    [brushSurface,p] var dst = brushSurface(p);
    [pen] var mirror = pen[12];
    [docWidth] var mx = docWidth()-1;
    [docHeight] var my = docHeight()-1;
    [dynStroke,style,r] var reach = dynStroke[5]>=0 && (style==4 || style>=10) ? (r*3+3)/2 : r;
    [] var changed = 0;
    [cy,reach] var y = cy<reach ? 0 : cy-reach;
    [y,cy,reach,my] while (y<=cy+reach && y<=my) {
        [cx,reach] var x = cx<reach ? 0 : cx-reach;
        [x,cx,reach,mx] while (x<=cx+reach && x<=mx) {
            [dynMask,style,x,y,cx,cy,r,pressure] var mask = dynMask(style,x,y,x-cx,y-cy,r,pressure);
            [mask] if (mask) {
                [dynPixel,p,dst,x,y,mask,limit,flow] if (dynPixel(p,dst,x,y,mask,limit,flow)) { [] changed = 1; }
                [mirror,mx,x,dynPixel,p,dst,y,mask,limit,flow] if (mirror%2 && mx!=2*x && dynPixel(p,dst,mx-x,y,mask,limit,flow)) { [] changed = 1; }
                [mirror,my,y,dynPixel,p,dst,x,mask,limit,flow] if (mirror>=2 && my!=2*y && dynPixel(p,dst,x,my-y,mask,limit,flow)) { [] changed = 1; }
                [mirror,mx,x,my,y,dynPixel,p,dst,mask,limit,flow] if (mirror==3 && mx!=2*x && my!=2*y && dynPixel(p,dst,mx-x,my-y,mask,limit,flow)) { [] changed = 1; }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] return changed;
}

// Retain each accumulating engine's own reservoir and contact history.
// Scope the modulation to one dab so the toolbar never inherits it.
unverified proc dynWet(x,y,r,pressure) uses [pen,dynStroke,dynScale,sprayDab,smudgeBegin,smudgeDab,watercolorBegin,watercolorDab,particleBegin,particleDab] {
    [pen] var style = pen[11];
    [dynStroke] var initial = !dynStroke[12];
    [pen] var saved = pen[6];
    [dynScale] var rate = dynScale(2);
    [dynScale] var strength = dynScale(3);
    [pen,saved,strength] pen[6] = (saved*strength+128)/256;
    [style] if (style==5) { [pressure,rate] pressure = (pressure*rate+128)/256; }
    else { [pen,saved,strength,rate] pen[6] = (saved*strength*rate+32768)/65536; }
    [] var result = 0;
    [pen,rate] if (pen[6] && rate) {
        [style,sprayDab,x,y,r,pressure,initial,smudgeBegin,smudgeDab,watercolorBegin,watercolorDab,particleBegin,particleDab] result = style==5 ? sprayDab(x,y,r,pressure) : style==6 ?
            (initial ? smudgeBegin(x,y,r) : smudgeDab(x,y,r)) : style==8 ?
            (initial ? watercolorBegin(x,y,r,pressure) : watercolorDab(x,y,r,pressure)) :
            (initial ? particleBegin(x,y,r,pressure) : particleDab(x,y,r,pressure));
        [dynStroke] dynStroke[12] = 1;
    }
    [pen,saved] pen[6] = saved;
    [result] return result;
}

unverified proc dynDab(x,y,at,length) uses [pen,dynEvaluate,dynStroke,tabletRadius,kpNib,kpDiameter,kpPressure,dynWet,dynStamp,special,specialDab,art,artDab] {
    [pen] var style = pen[11];
    [dynEvaluate,style,at,length] var pressure = dynEvaluate(style,at,length);
    [dynStroke] var size = dynStroke[4];
    [size,tabletRadius,pen,pressure] var r = size<0 ? tabletRadius(pen[4],pressure) : (pen[4]*size+128)/256;
    [r] if (r<1) { [] r = 1; }
    [style] if (style==11) {
        [kpNib] var base = kpNib[1];
        [pen,base] var full = pen[4]==(base+1)/2 ? base : pen[4]*2;
        [size,kpDiameter,pen,pressure,full] var d = size<0 ? kpDiameter(0,pen[4],pressure) : (full*size+128)/256;
        [dynStroke,d] dynStroke[10] = d>0 ? d : 1;
        [dynStroke] r = dynStroke[10]/2;
    } else { [dynStroke,r] dynStroke[10] = 2*r; }
    [pen,r] pen[8] = r;
    [pen,pressure] pen[21] = pressure;
    [pen,x] pen[22] = x;
    [pen,y] pen[23] = y;
    [size,pressure,style,kpNib,kpPressure] if (!size || !pressure || (style==11 && size<0 && kpNib[13] && !kpPressure(0,0,pressure))) { [] return 0; }
    [style] var wet = style==5 || style==6 || style==8 || style==9;
    [wet,dynWet,x,y,r,pressure,dynStamp,special,specialDab,art,artDab] var changed = art[1] ? artDab(x,y,r,pressure) : special[4] ? specialDab(x,y,r,pressure) : wet ? dynWet(x,y,r,pressure) : dynStamp(x,y,r,pressure);
    [changed] if (changed) { [pen] pen[1] = 1; }
    [changed] return changed;
}
