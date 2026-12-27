// One stream per stroke, shared by the real tip and the preview. No
// wall clock, canvas pointer, event count or undo epoch enters the seed.
buffer fiberState[4]; // random state, newest point, stored points, travel (Q8)
buffer fiberPath[480]; // last 160 samples: x, y, cumulative travel
buffer fiberTuft[264]; // 24 tufts, 11 cells each

unverified proc fiberRandom() uses [fiberState] {
    [fiberState] fiberState[0] = fiberState[0]*48271%2147483647;
    [fiberState] return fiberState[0];
}

// Choose roots once in the ferrule, in units of 1/256 radius. Of a few
// random candidates keep the one furthest from existing tufts. This
// avoids empty patches without imposing rows or spokes on the imprint.
unverified proc fiberRoots(count) uses [fiberTuft,fiberRandom] {
    [] var base = 0;
    [base,count] while (base<count*11) {
        [fiberTuft,base] fiberTuft[base] = 0;
        [fiberTuft,base] fiberTuft[base+1] = 0;
        [] var best = -1;
        [] var trial = 0;
        [base,trial] while (base && trial<6) {
            [fiberRandom] var x = fiberRandom()%449-224;
            [fiberRandom] var y = fiberRandom()%449-224;
            [x,y] if (x*x+y*y<=50176) {
                [] var nearest = 200704;
                [] var j = 0;
                [j,base,nearest,best] while (j<base && nearest>best) {
                    [x,fiberTuft,j] var dx = x-fiberTuft[j];
                    [y,fiberTuft,j] var dy = y-fiberTuft[j+1];
                    [dx,dy] var d = dx*dx+dy*dy;
                    [d,nearest] if (d<nearest) { [d] nearest = d; }
                    [j] j = j+11;
                }
                [nearest,best] if (nearest>best) {
                    [nearest] best = nearest;
                    [fiberTuft,base,x] fiberTuft[base] = x;
                    [fiberTuft,base,y] fiberTuft[base+1] = y;
                }
            }
            [trial] trial = trial+1;
        }
        // Relative width, pigment load, free strand offset, flex noise.
        [fiberTuft,base,fiberRandom] fiberTuft[base+2] = 110+fiberRandom()%135;
        [fiberTuft,base,fiberRandom] fiberTuft[base+3] = 130+fiberRandom()%126;
        [fiberTuft,base,fiberRandom] fiberTuft[base+4] = fiberRandom()%145-72;
        [fiberTuft,base,fiberRandom] fiberTuft[base+5] = fiberRandom()%145-72;
        [fiberTuft,base] fiberTuft[base+6] = 0;
        [base] base = base+11;
    }
    [] return 1;
}

unverified proc fiberRound(q) uses [] { [q] return (q+(q<0 ? -128 : 128))/256; }

// Follow the tip in Q8. Each bundle retains the position of its loaded
// core and its finer, more flexible edge. Join previous points so a tight
// turn bends the bristles instead of stamping a disconnected pattern.
unverified proc fiberTrail(i,u,v,width,alpha,drag,first) uses [fiberTuft,fiberRound,artDot,artLine] {
    [first] if (first) {
        [fiberTuft,i,u] fiberTuft[i] = u;
        [fiberTuft,i,v] fiberTuft[i+1] = v;
        [artDot,fiberRound,u,v,width,alpha] return artDot(fiberRound(u),fiberRound(v),width,alpha);
    }
    [fiberTuft,i] var x = fiberTuft[i];
    [fiberTuft,i] var y = fiberTuft[i+1];
    [u,x,drag] u = u+(x-u)*drag/100;
    [v,y,drag] v = v+(y-v)*drag/100;
    [fiberTuft,i,u] fiberTuft[i] = u;
    [fiberTuft,i,v] fiberTuft[i+1] = v;
    [artLine,fiberRound,x,y,u,v,width,alpha] return artLine(fiberRound(x),fiberRound(y),fiberRound(u),fiberRound(v),width,alpha);
}

unverified proc fiberBristle(x,y,r,pressure,first) uses [artParam,artAngle,affineSin,fiberRoots,fiberTuft,fiberRandom,fiberTrail] {
    [artParam] var count = artParam(1,0);
    [artParam] var rough = artParam(1,1);
    [artParam] var drag = artParam(1,2);
    [first] if (first) { [fiberRoots,count] fiberRoots(count); }
    [artAngle] var angle = artAngle();
    [affineSin,angle] var c = affineSin(90+angle);
    [affineSin,angle] var s = affineSin(angle);
    [r,pressure] var spread = r*(768+pressure);
    [] var base = 0;
    [] var changed = 0;
    [base,count] while (base<count*11) {
        [fiberTuft,base] var a = fiberTuft[base];
        [fiberTuft,base] var b = fiberTuft[base+1];
        [fiberTuft,base] var load = fiberTuft[base+3];
        [fiberTuft,base,fiberRandom] var bend = (fiberTuft[base+6]*3+fiberRandom()%129-64)/4;
        [fiberTuft,base,bend] fiberTuft[base+6] = bend;
        [a,bend,rough] a = a+bend*rough/180;
        [b,bend,rough] b = b-bend*rough/240;
        [x,a,b,c,s,spread] var u = x*256+(a*c-b*s)*spread/17179869184;
        [y,a,b,c,s,spread] var v = y*256+(a*s+b*c)*spread/17179869184;
        [fiberTuft,base,r,count,pressure] var width = (fiberTuft[base+2]*r*(256+pressure)+count*25600)/(count*51200);
        [width] if (!width) { [] width = 1; }
        [drag,load] var lag = drag*(390-load)/400;
        [load,bend,rough] var alpha = load-(bend<0 ? -bend : bend)*rough/100;
        [fiberTrail,base,u,v,width,alpha,lag,first] if (fiberTrail(base+7,u,v,width,alpha,lag,first)) { [] changed = 1; }
        [rough,r] if (rough && r>1) {
            [fiberTuft,base] a = fiberTuft[base+4];
            [fiberTuft,base] b = fiberTuft[base+5];
            [r,rough,pressure,bend] var split = r*rough*(128+pressure+bend);
            [u,a,b,c,s,split] u = u+(a*c-b*s)*split/483183820800;
            [v,a,b,c,s,split] v = v+(a*s+b*c)*split/483183820800;
            [fiberTrail,base,u,v,width,alpha,lag,drag,first] if (fiberTrail(base+9,u,v,(width+1)/2,
                alpha*3/5,lag+drag/6,first)) { [] changed = 1; }
        } else {
            // The split closes on a one-pixel tip. On widening, the
            // loose strand starts at the core, never at an earlier dab.
            [fiberTuft,base] fiberTuft[base+9] = fiberTuft[base+7];
            [fiberTuft,base] fiberTuft[base+10] = fiberTuft[base+8];
        }
        [base] base = base+11;
    }
    [changed] return changed;
}

// Magnetize only across a bend or a return pass. The distance travelled
// must be appreciably longer than the direct connection. This excludes
// neighbouring points on a straight stroke at any sampling interval.
unverified proc fiberSketch(x,y,width,radius,rate) uses [fiberState,fiberPath,fiberRandom,artLine] {
    [rate,fiberRandom] if (!rate || fiberRandom()%100>=rate) { [] return 0; }
    [radius] var reach = radius*radius;
    [] var links = 0;
    [] var changed = 0;
    [] var age = 4;
    [fiberState,age,links] while (age<fiberState[2] && links<3) {
        [fiberState,age] var i = 3*((fiberState[1]+160-age)%160);
        [fiberPath,i,x] var dx = fiberPath[i]-x;
        [fiberPath,i,y] var dy = fiberPath[i+1]-y;
        [dx,dy] var square = dx*dx+dy*dy;
        [square,reach,width] if (square<reach && square>width*width) {
            [fiberState,fiberPath,i] var arc = (fiberState[3]-fiberPath[i+2])/256;
            [arc,square] if (arc*arc>2*square) {
                // Tether each line to its earlier point. Stagger the
                // free ends to soften the wedge where links converge.
                [fiberRandom] var offset = fiberRandom()%12;
                [reach,square,fiberRandom] var alpha = 12+(reach-square)*(80+fiberRandom()%74)/reach;
                [artLine,x,y,dx,dy,offset,width,alpha] if (artLine(x+dx*offset/100,y+dy*offset/100,
                    x+dx,y+dy,(width+1)/2,alpha)) { [] changed = 1; }
                [links] links = links+1;
                [age,fiberRandom] age = age+3+fiberRandom()%6;
            }
        }
        [age] age = age+1;
    }
    [changed] return changed;
}

// Cubic Bezier over a sliding window of the stroke. Its two internal
// control points follow the actual path at quarters of the history, making
// a fan of smooth curves on turns. Straight portions need no extra ink.
unverified proc fiberCurve(x,y,width,history,opacity) uses [fiberState,fiberPath,artLine] {
    [fiberState,history] var n = fiberState[2]<history ? fiberState[2] : history;
    [n,opacity] if (n<4 || !opacity) { [] return 0; }
    [fiberState,n] var i = 3*((fiberState[1]+160-n)%160);
    [n,i] var j = (i+3*((n+2)/4))%480;
    [n,i] var k = (i+3*(n-(n+2)/4))%480;
    [fiberPath,i] var a = fiberPath[i];
    [fiberPath,i] var b = fiberPath[i+1];
    [fiberPath,j] var c = fiberPath[j];
    [fiberPath,j] var d = fiberPath[j+1];
    [fiberPath,k] var e = fiberPath[k];
    [fiberPath,k] var f = fiberPath[k+1];
    [a,x] var dx = x-a;
    [b,y] var dy = y-b;
    [a,b,c,d,dx,dy] var p = (c-a)*dy-(d-b)*dx;
    [a,b,e,f,dx,dy] var q = (e-a)*dy-(f-b)*dx;
    [p,q,dx,dy] if (p*p+q*q<=dx*dx+dy*dy && (dx || dy)) { [] return 0; }
    [n] var steps = n>16 ? 16 : n;
    [steps] var divisor = steps*steps*steps;
    [opacity] var alpha = (opacity*255+50)/100;
    [a] var px = a;
    [b] var py = b;
    [] var t = 1;
    [] var changed = 0;
    [t,steps] while (t<=steps) {
        [steps,t] var u = steps-t;
        [u] var wa = u*u*u;
        [u,t] var wb = 3*u*u*t;
        [u,t] var wc = 3*u*t*t;
        [t] var wd = t*t*t;
        [wa,a,wb,c,wc,e,wd,x] var xx = wa*a+wb*c+wc*e+wd*x;
        [wa,b,wb,d,wc,f,wd,y] var yy = wa*b+wb*d+wc*f+wd*y;
        [xx,divisor] xx = (xx+(xx<0 ? -(divisor/2) : divisor/2))/divisor;
        [yy,divisor] yy = (yy+(yy<0 ? -(divisor/2) : divisor/2))/divisor;
        [xx,yy,px,py,artLine,width,alpha] if ((xx!=px || yy!=py) && artLine(px,py,xx,yy,width,alpha)) { [] changed = 1; }
        [xx] px = xx;
        [yy] py = yy;
        [t] t = t+1;
    }
    [changed] return changed;
}

unverified proc fiberDab(kind,x,y,r,pressure,first) uses [fiberState,fiberPath,fiberBristle,artParam,artDot,artLine,brushLength,fiberSketch,fiberCurve] {
    [first] if (first) {
        [fiberState,x,y,kind] fiberState[0] = 1+((x+16384)*65537+(y+16384)*131+kind*53)%2147483646;
        [fiberState] fiberState[1] = 0;
        [fiberState] fiberState[2] = 0;
        [fiberState] fiberState[3] = 0;
    }
    [kind] if (kind==1) { [fiberBristle,x,y,r,pressure,first] return fiberBristle(x,y,r,pressure,first); }
    [kind] if (kind!=3 && kind!=4) { [] return 0; }
    [artParam,kind] var width = artParam(kind,0);
    [fiberState] var i = 3*fiberState[1];
    [] var changed = 0;
    [fiberState] if (!fiberState[2]) {
        [artDot,x,y,width] changed = artDot(x,y,width,255);
    } else {
        [fiberPath,i] var ax = fiberPath[i];
        [fiberPath,i] var ay = fiberPath[i+1];
        [x,y,ax,ay] if (x==ax && y==ay) { [] return 0; }
        [artLine,ax,ay,x,y,width] changed = artLine(ax,ay,x,y,width,255);
        [fiberState,brushLength,x,y,ax,ay] fiberState[3] = fiberState[3]+brushLength(x-ax,y-ay);
        [fiberState] fiberState[1] = (fiberState[1]+1)%160;
        [fiberState] i = 3*fiberState[1];
    }
    [fiberPath,i,x] fiberPath[i] = x;
    [fiberPath,i,y] fiberPath[i+1] = y;
    [fiberPath,i,fiberState] fiberPath[i+2] = fiberState[3];
    [kind] if (kind==3) {
        [fiberSketch,x,y,width,artParam] if (fiberSketch(x,y,width,artParam(3,1),artParam(3,2))) { [] changed = 1; }
    } else {
        [fiberCurve,x,y,width,artParam] if (fiberCurve(x,y,width,artParam(4,1),artParam(4,2))) { [] changed = 1; }
    }
    [fiberState] if (fiberState[2]<159) { [fiberState] fiberState[2] = fiberState[2]+1; }
    [changed] return changed;
}
