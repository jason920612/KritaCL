// Stop positions are thousandths along the axis. RGB and opacity stay
// independent, so editing a transparent stop preserves its original hue.
// [count, selection, shape, spread, reverse, preset (8 = custom)]
buffer ramp[6];
buffer rampAt[12];
buffer rampRGB[12];
buffer rampAlpha[12];

unverified proc rampValid() uses [ramp,rampAt,rampRGB,rampAlpha] {
    [ramp] var n = ramp[0];
    [n,ramp,rampAt] if (n<2 || n>12 || ramp[1]<0 || ramp[1]>=n || ramp[2]<0 || ramp[2]>5 ||
        ramp[3]<0 || ramp[3]>2 || ramp[4]<0 || ramp[4]>1 || ramp[5]<0 || ramp[5]>8 ||
        rampAt[0]!=0 || rampAt[n-1]!=1000) { [] return 0; }
    [] var i = 0;
    [i,n] while (i<n) {
        [i,rampAt,rampRGB,rampAlpha] if (i && rampAt[i]<=rampAt[i-1] || rampRGB[i]<0 ||
            rampRGB[i]>16777215 || rampAlpha[i]<0 || rampAlpha[i]>100) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc rampWrite(i,pos,rgb,alpha) uses [rampAt,rampRGB,rampAlpha] {
    [rampAt,i,pos] rampAt[i] = pos;
    [rampRGB,i,rgb] rampRGB[i] = rgb;
    [rampAlpha,i,alpha] rampAlpha[i] = alpha;
    [] return 1;
}

unverified proc rampPreset(id,fg,bg) uses [ramp,rampWrite] {
    [id,fg,bg] if (id<0 || id>7 || fg<0 || fg>16777215 || bg<0 || bg>16777215) { [] return 0; }
    [ramp] ramp[1] = 0;
    [ramp,id] ramp[5] = id;
    [id] if (id<2) {
        [ramp] ramp[0] = 2;
        [rampWrite,fg] rampWrite(0,0,fg,100);
        [rampWrite,id,fg,bg] rampWrite(1,1000,id ? fg : bg,id ? 0 : 100);
    }
    [id] if (id==2) { // Aurora
        [ramp] ramp[0] = 6;
        [rampWrite] rampWrite(0,0,1054782,100); // #10183E
        [rampWrite] rampWrite(1,330,1526127,100); // #17496F
        [rampWrite] rampWrite(2,550,1484204,100); // #16A5AC
        [rampWrite] rampWrite(3,685,9496777,100); // #90E8C9
        [rampWrite] rampWrite(4,790,16766361,100); // #FFD599
        [rampWrite] rampWrite(5,1000,15956337,100); // #F37971
    }
    [id] if (id==3) { // Dusk
        [ramp] ramp[0] = 5;
        [rampWrite] rampWrite(0,0,1774904,100); // #1B1538
        [rampWrite] rampWrite(1,295,5519234,100); // #543782
        [rampWrite] rampWrite(2,550,11424146,100); // #AE5192
        [rampWrite] rampWrite(3,768,16220280,100); // #F78078
        [rampWrite] rampWrite(4,1000,16769709,100); // #FFE2AD
    }
    [id] if (id==4) { // Ocean
        [ramp] ramp[0] = 5;
        [rampWrite] rampWrite(0,0,270144,100); // #041F40
        [rampWrite] rampWrite(1,290,479885,100); // #07528D
        [rampWrite] rampWrite(2,555,2133192,100); // #208CC8
        [rampWrite] rampWrite(3,825,6284259,100); // #5FE3E3
        [rampWrite] rampWrite(4,1000,14155765,100); // #D7FFF5
    }
    [id] if (id==5) { // Ember
        [ramp] ramp[0] = 6;
        [rampWrite] rampWrite(0,0,1641760,100); // #190D20
        [rampWrite] rampWrite(1,250,7411251,100); // #711633
        [rampWrite] rampWrite(2,485,13907752,100); // #D43728
        [rampWrite] rampWrite(3,720,16748071,100); // #FF8E27
        [rampWrite] rampWrite(4,910,16770937,100); // #FFE779
        [rampWrite] rampWrite(5,1000,16774883,100); // #FFF6E3
    }
    [id] if (id==6) { // Spectrum
        [ramp] ramp[0] = 8;
        [rampWrite] rampWrite(0,0,16725074,100); // #FF3452
        [rampWrite] rampWrite(1,155,16750630,100); // #FF9826
        [rampWrite] rampWrite(2,300,16772173,100); // #FFEC4D
        [rampWrite] rampWrite(3,485,2676882,100); // #28D892
        [rampWrite] rampWrite(4,605,1888255,100); // #1CCFFF
        [rampWrite] rampWrite(5,750,4543213,100); // #4552ED
        [rampWrite] rampWrite(6,900,12594653,100); // #C02DDD
        [rampWrite] rampWrite(7,1000,16725074,100); // #FF3452
    }
    [id] if (id==7) { // Graphite
        [ramp] ramp[0] = 2;
        [rampWrite] rampWrite(0,0,0,100); // #000000
        [rampWrite] rampWrite(1,1000,16777215,100); // #FFFFFF
    }
    // The editor snapshots entire rows. Keep unused entries canonical.
    [ramp] var i = ramp[0];
    [i] while (i<12) {
        [rampWrite,i] rampWrite(i,0,0,0);
        [i] i = i+1;
    }
    [] return 1;
}

// The editor, swatches and rasterizer all interpolate straight sRGB
// channels. Convert percent opacity to a byte only after interpolation.
// Callers supply 0 <= delta <= span and a positive span.
unverified proc rampBetween(rgb0,alpha0,rgb1,alpha1,span,delta) uses [] {
    [span,delta] var left = span-delta;
    [alpha0,alpha1,left,delta,span] var a = ((alpha0*left+alpha1*delta)*255+50*span)/(100*span);
    [rgb0,rgb1,left,delta,span] var r = (rgb0/65536*left+rgb1/65536*delta+span/2)/span;
    [rgb0,rgb1,left,delta,span] var g = (rgb0/256%256*left+rgb1/256%256*delta+span/2)/span;
    [rgb0,rgb1,left,delta,span] var b = (rgb0%256*left+rgb1%256*delta+span/2)/span;
    [a,r,g,b] return a*16777216+r*65536+g*256+b;
}

// Raw editor samples ignore the direction of application.
unverified proc rampSample(pos) uses [rampValid,rampAt,rampRGB,rampAlpha,rampBetween] {
    [pos,rampValid] if (pos<0 || pos>1000 || !rampValid()) { [] return 0; }
    [] var i = 1;
    [rampAt,i,pos] while (rampAt[i]<pos) { [i] i = i+1; }
    [rampBetween,rampRGB,i,rampAlpha,rampAt,pos] return rampBetween(
        rampRGB[i-1],rampAlpha[i-1],rampRGB[i],rampAlpha[i],rampAt[i]-rampAt[i-1],pos-rampAt[i-1]);
}

unverified proc rampInsert(pos) uses [rampValid,ramp,rampAt,rampAlpha,rampBetween,rampRGB,rampWrite] {
    [pos,rampValid,ramp] if (pos<=0 || pos>=1000 || !rampValid() || ramp[0]>=12) { [] return 0; }
    [] var i = 1;
    [rampAt,i,pos] while (rampAt[i]<pos) { [i] i = i+1; }
    [rampAt,i,pos] if (rampAt[i]==pos) { [] return 0; }
    [rampAt,i] var span = rampAt[i]-rampAt[i-1];
    [pos,rampAt,i] var step = pos-rampAt[i-1];
    [rampAlpha,i,span,step] var opacity = (rampAlpha[i-1]*(span-step)+rampAlpha[i]*step+span/2)/span;
    [rampBetween,rampRGB,i,rampAlpha,span,step] var rgb = rampBetween(
        rampRGB[i-1],rampAlpha[i-1],rampRGB[i],rampAlpha[i],span,step)%16777216;
    [ramp] var j = ramp[0];
    [j,i] while (j>i) {
        [rampWrite,j,rampAt,rampRGB,rampAlpha] rampWrite(j,rampAt[j-1],rampRGB[j-1],rampAlpha[j-1]);
        [j] j = j-1;
    }
    [ramp] ramp[0] = ramp[0]+1;
    [ramp,i] ramp[1] = i;
    [ramp] ramp[5] = 8;
    [rampWrite,i,pos,rgb,opacity] return rampWrite(i,pos,rgb,opacity);
}

unverified proc rampMove(pos) uses [rampValid,ramp,rampAt] {
    [ramp] var i = ramp[1];
    [rampValid,i,ramp,pos,rampAt] if (!rampValid() || !i || i==ramp[0]-1 ||
        pos<=rampAt[i-1] || pos>=rampAt[i+1] || pos==rampAt[i]) { [] return 0; }
    [rampAt,i,pos] rampAt[i] = pos;
    [ramp] ramp[5] = 8;
    [] return 1;
}

unverified proc rampRemove() uses [rampValid,ramp,rampWrite,rampAt,rampRGB,rampAlpha] {
    [ramp] var i = ramp[1];
    [rampValid,i,ramp] if (!rampValid() || !i || i==ramp[0]-1) { [] return 0; }
    [ramp,rampAt,i] ramp[1] = rampAt[i]-rampAt[i-1]<=rampAt[i+1]-rampAt[i] ? i-1 : i;
    [ramp] ramp[0] = ramp[0]-1;
    [ramp] ramp[5] = 8;
    [i,ramp] while (i<ramp[0]) {
        [rampWrite,i,rampAt,rampRGB,rampAlpha] rampWrite(i,rampAt[i+1],rampRGB[i+1],rampAlpha[i+1]);
        [i] i = i+1;
    }
    [rampWrite,i] return rampWrite(i,0,0,0);
}

unverified proc rampSet(rgb,alpha) uses [rampValid,ramp,rampRGB,rampAlpha] {
    [ramp] var i = ramp[1];
    [rampValid,rgb,alpha,rampRGB,i,rampAlpha] if (!rampValid() || rgb<0 || rgb>16777215 ||
        alpha<0 || alpha>100 || rgb==rampRGB[i] && alpha==rampAlpha[i]) { [] return 0; }
    [rampRGB,i,rgb] rampRGB[i] = rgb;
    [rampAlpha,i,alpha] rampAlpha[i] = alpha;
    [ramp] ramp[5] = 8;
    [] return 1;
}

// 128 levels between consecutive allowed stop positions keep lookup error
// below one byte even if a black-to-white segment is only 0.1% wide.
// Cache by the full list of stops, independent of shape and endpoints.
buffer rampTable[128001];
buffer rampCache[13];
buffer rampAxis[9]; // start, direction, norm, Q14 length, mode, spread, reverse

unverified proc rampBake() uses [ramp,rampAt,rampAlpha,rampRGB,rampCache,rampTable,rampBetween] {
    [ramp] var n = ramp[0];
    [rampCache,n] var changed = rampCache[12]!=n;
    [] var i = 0;
    [i,n] while (i<n) {
        [rampAt,i,rampAlpha,rampRGB] var stop = (rampAt[i]*101+rampAlpha[i])*16777216+rampRGB[i];
        [stop,rampCache,i] if (stop!=rampCache[i]) {
            [rampCache,i,stop] rampCache[i] = stop;
            [] changed = 1;
        }
        [i] i = i+1;
    }
    [changed] if (!changed) { [] return 1; }
    [rampCache,n] rampCache[12] = n;
    [] i = 1;
    [i,n] while (i<n) {
        [rampAt,i] var first = rampAt[i-1]*128;
        [rampAt,i,first] var span = rampAt[i]*128-first;
        [rampRGB,i] var a = rampRGB[i-1];
        [rampRGB,i] var b = rampRGB[i];
        [rampAlpha,i] var from = rampAlpha[i-1];
        [rampAlpha,i] var to = rampAlpha[i];
        [] var j = 0;
        [j,span] while (j<=span) {
            [rampTable,first,j,rampBetween,a,from,b,to,span] rampTable[first+j] = rampBetween(a,from,b,to,span,j);
            [j] j = j+1;
        }
        [i] i = i+1;
    }
    [] return 1;
}

// Clockwise angles in 131072000 units per turn. Tabulate a single octant.
// atan(t) = pi/4 - atan((1-t)/(1+t)) above tan(pi/8), so the alternating
// series always uses |t| <= 0.415. Work in Q30 until the last division.
buffer rampOctant[4097];
unverified proc rampAngles() uses [rampOctant] {
    [rampOctant] if (rampOctant[4096]) { [] return 1; }
    [] var i = 0;
    [i] while (i<=4096) {
        [i] var t = i<1697 ? i*262144 : (4096-i)*1073741824/(4096+i);
        [t] var square = t*t/1073741824;
        [t] var angle = t;
        [] var k = 3;
        [k,t] while (k<=19 && t) {
            [t,square] t = -t*square/1073741824;
            [angle,t,k] angle = angle+t/k;
            [k] k = k+2;
        }
        [angle] angle = (angle*131072000+3373259426)/6746518852;
        [rampOctant,i,angle] rampOctant[i] = i<1697 ? angle : 16384000-angle;
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc rampBearing(dot,cross) uses [rampOctant] {
    [dot] var a = dot<0 ? -dot : dot;
    [cross] var b = cross<0 ? -cross : cross;
    [a,b] if (!a && !b) { [] return 0; }
    [] var angle = 16384000;
    [a,b] if (a!=b) {
        [a,b] var slope = a>b ? b*4194304/a : a*4194304/b;
        [slope] var i = slope/1024;
        [slope] var t = slope%1024;
        [rampOctant,i,t] angle = (rampOctant[i]*(1024-t)+rampOctant[i+1]*t+512)/1024;
        [a,b] if (b>a) { [angle] angle = 32768000-angle; }
    }
    [dot] if (dot<0) { [angle] angle = 65536000-angle; }
    [cross,angle] return cross<0 ? 131072000-angle : angle;
}

// Integer square root of the squared axis length, from an upper bound.
unverified proc rampRoot(n,guess) uses [] {
    [n,guess] var next = (guess+n/guess)/2;
    [next,guess] while (next<guess) {
        [next] guess = next;
        [n,guess] next = (guess+n/guess)/2;
    }
    [guess] return guess;
}

// Distance in turns. The initial length estimate max + 54/128 * min
// bounds the hypotenuse from above. Even across both coordinate extremes
// the numerator is at most 2 * 32767^2 * 64000^2 < 2^63.
// Keep 11 more fractional bits where the squared radius has room.
// For very long runs of repeated rings, recover them from the remainder.
unverified proc rampRadius(x,y,norm,lengthQ) uses [] {
    [x,y] var total = (x*x+y*y)*4096000000;
    [total] if (!total) { [] return 0; }
    [x] if (x<0) { [x] x = -x; }
    [y] if (y<0) { [y] y = -y; }
    [x,y] var bound = x>y ? 128*x+54*y : 128*y+54*x;
    [total,norm] var n = total/norm;
    // Leave enough headroom to square the rounded upper estimate.
    [n] var far = n>=2000000000000;
    [far] if (!far) { [n,total,norm] n = n*4194304+total%norm*4194304/norm; }
    // The seed overshoots by at most 8.6%, including truncation of
    // the Q14 denominator. Each Newton step bounds the new relative
    // error by e*e/2. Three steps leave less than one unit of excess
    // even at the largest radius. Correct the last integer explicitly.
    [bound,far,lengthQ] var whole = bound*(far ? 8192000 : 16777216000)/lengthQ;
    [whole,n] whole = (whole+n/whole)/2;
    [whole,n] whole = (whole+n/whole)/2;
    [whole,n] whole = (whole+n/whole)/2;
    [whole,n] if (whole*whole>n) { [whole] whole = whole-1; }
    [far] if (!far) { [whole] return whole; }
    // The high range has whole > 1,400,000. Linearizing the residual
    // can miss the exact fraction by at most one unit. Compare squared
    // differences so no product includes the full 75-bit squared radius.
    [n,whole,total,norm] var rem = (n-whole*whole)*4194304+total%norm*4194304/norm;
    [rem,whole] var residual = rem/(4096*whole);
    [whole,residual,rem] if ((4096*whole+residual)*residual>rem) { [residual] residual = residual-1; }
    [whole,residual] return whole*2048+residual;
}

unverified proc rampPrepare(x0,y0,x1,y1) uses [rampAxis,rampValid,ramp,rampAngles,rampRoot,rampBake] {
    [rampAxis] rampAxis[4] = 0;
    [x0,y0,x1,y1,rampValid] if (x0< -16384 || x0>16383 || y0< -16384 || y0>16383 ||
        x1< -16384 || x1>16383 || y1< -16384 || y1>16383 ||
        x0==x1 && y0==y1 || !rampValid()) { [] return 0; }
    [x1,x0] var dx = x1-x0;
    [y1,y0] var dy = y1-y0;
    [dx,dy] var norm = dx*dx+dy*dy;
    [rampAxis,x0] rampAxis[0] = x0;
    [rampAxis,y0] rampAxis[1] = y0;
    [rampAxis,dx] rampAxis[2] = dx;
    [rampAxis,dy] rampAxis[3] = dy;
    [rampAxis,norm] rampAxis[4] = norm;
    [rampAxis,ramp] rampAxis[6] = ramp[2];
    [rampAxis,ramp] rampAxis[7] = ramp[3];
    [rampAxis,ramp] rampAxis[8] = ramp[4];
    [ramp] if (ramp[2]==1 || ramp[2]==5) {
        [dx,dy] var bound = (dx<0 ? -dx : dx)+(dy<0 ? -dy : dy);
        [rampAxis,rampRoot,norm,bound] rampAxis[5] = rampRoot(norm*268435456,bound*16384);
    }
    [ramp] if (ramp[2]>=4) { [rampAngles] rampAngles(); }
    [rampBake] return rampBake();
}

// Fold before rounding. A point just short of the repeat seam can
// approach the last color, while the seam itself uses the first one.
unverified proc rampFold(t,unit,spread) uses [] {
    [spread] if (!spread) {
        [t] if (t<=0) { [] return 0; }
        [t,unit] if (t>=unit) { [] return 128000; }
    } else {
        [spread] if (spread==1) {
            [t,unit] t = t%unit;
            [t] if (t<0) { [t,unit] t = t+unit; }
        } else {
            [t,unit] t = (t<0 ? -t : t)%(2*unit);
            [t,unit] if (t>unit) { [t,unit] t = 2*unit-t; }
        }
    }
    [t,unit] return (t*128000+unit/2)/unit;
}

// Pixel coordinates are document-space pixel centers. The projection
// and perpendicular are both measured relative to the dragged axis.
// Conical and spiral shapes wrap once per turn. Reflect traverses the
// color range in each direction during that same turn.
unverified proc rampPixel(x,y) uses [rampAxis,rampTable,rampRadius,rampBearing,rampFold] {
    [rampAxis] var norm = rampAxis[4];
    [norm,x,y] if (!norm || x< -16384 || x>16383 || y< -16384 || y>16383) { [] return 0; }
    [rampAxis] var mode = rampAxis[6];
    [rampAxis] var spread = rampAxis[7];
    [x,rampAxis] x = x-rampAxis[0];
    [y,rampAxis] y = y-rampAxis[1];
    [] var index = 0;
    [mode] if (mode==1) {
        [spread,x,y,norm] if (!spread && x*x+y*y>=norm) { [] index = 128000; }
        else {
            [rampFold,rampRadius,x,y,norm,rampAxis,spread] index = rampFold(rampRadius(x,y,norm,rampAxis[5]),131072000,spread);
        }
    } else {
        [x,y,rampAxis] var dot = x*rampAxis[2]+y*rampAxis[3];
        [mode] if (mode<3) {
            [rampFold,mode,dot,norm,spread] index = rampFold(mode==2 && dot<0 ? -dot : dot,norm,spread);
        } else {
            [x,y,rampAxis] var cross = y*rampAxis[2]-x*rampAxis[3];
            [mode] if (mode==3) {
                [rampFold,dot,cross,norm,spread] index = rampFold((dot<0 ? -dot : dot)+(cross<0 ? -cross : cross),norm,spread);
            } else {
                [rampBearing,dot,cross] var angle = rampBearing(dot,cross);
                [mode] if (mode==5) {
                    [rampRadius,x,y,norm,rampAxis,angle] angle = (rampRadius(x,y,norm,rampAxis[5])+131072000-angle)%131072000;
                }
                [spread] if (spread==2) {
                    [angle] angle = 2*(angle>65536000 ? 131072000-angle : angle);
                }
                [angle] index = (angle+512)/1024;
            }
        }
    }
    [rampTable,rampAxis,index] return rampTable[rampAxis[8] ? 128000-index : index];
}
