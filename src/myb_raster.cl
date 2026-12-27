// All colors are premultiplied ARGB8. Feathering is applied only once
// to the cumulative stroke, so partial selection edges stay soft.
unverified proc mybRead(x,y) uses [myb,selection,load64,coverageStamp,pen,load32] {
    [myb,y,x] var pos = 4*(myb[4]*y+x);
    [myb,selection] if (!myb[2] && selection[5]==2) {
        [load64,coverageStamp,pos,pen] var held = load64(coverageStamp[0]+2*pos)-pen[7]*16777216;
        [held] if (held>=0 && held<4294967296) { [held] return held; }
    }
    [load32,myb,pos] return load32(myb[3],pos);
}
unverified proc mybSample(cx,cy,radius) uses [mybBound,myb,mybRead] {
    [mybBound,radius] var r = mybBound((radius+128)/256,1,100);
    [r] var rr = r*r;
    [r] var stride = 1+r/24;
    [] var a = 0;
    [] var red = 0;
    [] var green = 0;
    [] var blue = 0;
    [] var total = 0;
    [r,stride] var dy = -(r/stride)*stride;
    [dy,r] while (dy<=r) {
        [cy,dy] var y = cy+dy;
        [y,myb] if (y>=0 && y<myb[5]) {
            [r,stride] var dx = -(r/stride)*stride;
            [dx,r] while (dx<=r) {
                [cx,dx] var x = cx+dx;
                [rr,dx,dy] var weight = rr-dx*dx-dy*dy;
                [x,myb,weight] if (x>=0 && x<myb[4] && weight>0) {
                    [mybRead,x,y] var c = mybRead(x,y);
                    [a,weight,c] a = a+weight*(c/16777216);
                    [red,weight,c] red = red+weight*(c/65536%256);
                    [green,weight,c] green = green+weight*(c/256%256);
                    [blue,weight,c] blue = blue+weight*(c%256);
                    [total,weight] total = total+weight;
                }
                [dx,stride] dx = dx+stride;
            }
        }
        [dy,stride] dy = dy+stride;
    }
    [total] if (!total) { [] return 0; }
    [total] var half = total/2;
    [a,half,total,red,green,blue] return (a+half)/total*16777216+(red+half)/total*65536+
        (green+half)/total*256+(blue+half)/total;
}
// Sample all branches before touching the target. The left pen never
// carries the right pen's pigment across the axis of symmetry.
buffer mybPaints[4];
unverified proc mybPickup(cx,cy,branch) uses [myb,mybBound,mybParam,mybExp,mybSample,smudgeMix,mybPaints] {
    [myb] var ink = myb[8];
    [mybBound,mybParam] var strength = mybBound((mybParam[7]*255+32768)/65536,0,255);
    [strength] if (strength) {
        [mybExp,mybBound,mybParam] var factor = mybExp(mybBound(mybParam[9],-393216,196608));
        [cx] var x = (cx+128)/256;
        [cy] var y = (cy+128)/256;
        [mybSample,branch,myb,x,y,factor] var sample = mybSample(branch%2 ? myb[4]-1-x : x,branch>=2 ? myb[5]-1-y : y,myb[15]*factor/65536);
        [mybBound,mybParam] var keep = mybBound((mybParam[8]*255+32768)/65536,0,255);
        [myb,branch] var last = myb[10+branch];
        [myb,branch,last,smudgeMix,sample,keep] myb[10+branch] = last ? smudgeMix(sample,last-1,keep)+1 : sample+1;
        [smudgeMix,ink,myb,branch,strength] ink = smudgeMix(ink,myb[10+branch]-1,strength);
    }
    [mybPaints,branch,ink] mybPaints[branch] = ink;
    [] return 1;
}
unverified proc mybPixel(x,y,ink,amount,lock,erase) uses [myb,selection,selectionContains,mybRead,smudgeMix,smudgeTransfer,store32,wetWrite,editPlane] {
    [myb,selection,selectionContains,x,y] if (!myb[2] && selection[0] && !selectionContains(x,y)) { [] return 0; }
    [mybRead,x,y] var base = mybRead(x,y);
    [erase,smudgeMix,ink] var target = erase ? smudgeMix(ink,0,erase) : ink;
    [lock] if (lock) {
        [smudgeTransfer,base,ink,erase] var tint = smudgeTransfer(base,ink,255-erase,1);
        [lock,tint,smudgeMix,target] target = lock>=255 ? tint : smudgeMix(target,tint,lock);
    }
    [smudgeMix,base,target,amount] var color = smudgeMix(base,target,amount);
    [color,base] if (color==base) { [] return 0; }
    [myb] if (myb[2]) {
        [store32,myb,y,x,color] store32(myb[3],4*(y*myb[4]+x),color);
        [] return 1;
    }
    [wetWrite,editPlane,myb,x,y,color] return wetWrite(editPlane[0],myb[3],x,y,color);
}
// Two linear slopes in squared distance meet at the hardness knee.
unverified proc mybMask(dx,dy,sine,cosine,ratio,square,hard) uses [] {
    [ratio] if (ratio>65536) {
        [dx,cosine,dy,sine] var u = (dx*cosine+dy*sine)/16777216;
        [dy,cosine,dx,sine,ratio] dy = (dy*cosine-dx*sine)*ratio/1099511627776;
        [u] dx = u;
    }
    [dx,dy] var d = dx*dx+dy*dy;
    [d,square,hard] if (d>=square || !hard) { [] return 0; }
    [d,square] var f = d*65536/square;
    [f,hard] return f<hard ? 65536-f*(65536-hard)/hard : (65536-f)*hard/(65536-hard);
}
unverified proc mybStamp(cx,cy,amount) uses [mybBound,mybParam,myb,affineSin,mybPickup,mybMask,mybPixel,mybPaints] {
    [amount] if (!amount) { [] return 0; }
    [mybBound,mybParam] var h = mybBound(mybParam[3],0,65536);
    [myb] var r = myb[15];
    [r] var square = r*r;
    [mybBound,mybParam] var ratio = mybBound(mybParam[12],65536,655360);
    [mybParam] var angle = (mybParam[13]/65536%360+360)%360;
    [affineSin,angle] var sine = affineSin(angle);
    [affineSin,angle] var cosine = affineSin(90+angle);
    [myb,mybBound,mybParam] var lock = myb[7] ? 255 : mybBound(mybParam[11]*255/65536,0,255);
    [mybBound,mybParam] var erase = mybBound(mybParam[10]*255/65536,0,255);
    [myb] var mx = myb[6]%2;
    [myb] var my = myb[6]>=2;
    [mybPickup,cx,cy] mybPickup(cx,cy,0);
    [mx] if (mx) { [mybPickup,cx,cy] mybPickup(cx,cy,1); }
    [my] if (my) { [mybPickup,cx,cy] mybPickup(cx,cy,2); }
    [mx,my] if (mx && my) { [mybPickup,cx,cy] mybPickup(cx,cy,3); }
    // The closer stamp owns each half of an overlap. Axis pixels are
    // written once, including on a canvas with odd dimensions.
    [mybBound,cx,r,myb] var left = mybBound((cx-r-256)/256,0,myb[4]);
    [mybBound,cx,r,myb] var right = mybBound((cx+r+256)/256,-1,myb[4]-1);
    [mybBound,cy,r,myb] var top = mybBound((cy-r-256)/256,0,myb[5]);
    [mybBound,cy,r,myb] var bottom = mybBound((cy+r+256)/256,-1,myb[5]-1);
    [mx] if (mx) {
        [cx,myb] if (cx*2<=(myb[4]-1)*256) { [mybBound,right,myb] right = mybBound(right,-1,(myb[4]-1)/2); }
        else { [mybBound,left,myb] left = mybBound(left,myb[4]/2,myb[4]); }
    }
    [my] if (my) {
        [cy,myb] if (cy*2<=(myb[5]-1)*256) { [mybBound,bottom,myb] bottom = mybBound(bottom,-1,(myb[5]-1)/2); }
        else { [mybBound,top,myb] top = mybBound(top,myb[5]/2,myb[5]); }
    }
    [r,ratio] var fine = r*65536<ratio*1024;
    // A hairline narrower than the sampling lattice can fall between
    // every subpixel. Widen the minor radius to a quarter pixel and
    // reduce pigment in proportion to the change in footprint area.
    [] var samples = 64;
    [] var area = 65536;
    [r,ratio] if (r*65536<ratio*128) {
        [] samples = 32;
        [r,ratio] if (r*65536<ratio*64) {
            [r] var expanded = r<64 ? 64 : r;
            [r,ratio,expanded] area = r*r*4294967296/(ratio*expanded*64);
            [expanded] ratio = expanded*1024;
            [expanded] square = expanded*expanded;
        }
    }
    [] var changed = 0;
    [top] var y = top;
    [y,bottom] while (y<=bottom) {
        [y,cy] var dy = y*256+128-cy;
        [left] var x = left;
        [x,right] while (x<=right) {
            [x,cx] var dx = x*256+128-cx;
            [] var mask = 0;
            [fine] if (fine) {
                [samples] var j = samples/2-128;
                [j] while (j<128) {
                    [samples] var i = samples/2-128;
                    [i] while (i<128) {
                        [mask,mybMask,dx,i,dy,j,sine,cosine,ratio,square,h] mask = mask+mybMask(dx+i,dy+j,sine,cosine,ratio,square,h);
                        [i,samples] i = i+samples;
                    }
                    [j,samples] j = j+samples;
                }
                [mask,area,samples] mask = mask*area/(samples==64 ? 1048576 : 4194304);
            } else {
                [mybMask,dx,dy,sine,cosine,ratio,square,h] mask = mybMask(dx,dy,sine,cosine,ratio,square,h);
            }
            [amount,mask] var alpha = (amount*mask+32768)/65536;
            [alpha] if (alpha) {
                [myb,x] var xx = myb[4]-1-x;
                [myb,y] var yy = myb[5]-1-y;
                [mybPixel,x,y,mybPaints,alpha,lock,erase] if (mybPixel(x,y,mybPaints[0],alpha,lock,erase)) { [] changed = 1; }
                [mx,xx,x,mybPixel,y,mybPaints,alpha,lock,erase] if (mx && xx!=x && mybPixel(xx,y,mybPaints[1],alpha,lock,erase)) { [] changed = 1; }
                [my,yy,y,mybPixel,x,mybPaints,alpha,lock,erase] if (my && yy!=y && mybPixel(x,yy,mybPaints[2],alpha,lock,erase)) { [] changed = 1; }
                [mx,my,xx,x,yy,y,mybPixel,mybPaints,alpha,lock,erase] if (mx && my && xx!=x && yy!=y && mybPixel(xx,yy,mybPaints[3],alpha,lock,erase)) { [] changed = 1; }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] return changed;
}
