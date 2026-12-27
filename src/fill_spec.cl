// Canonical v1 record. Exactly 208 bytes, little-endian u32 on arm64.
//   0 version, 4 kind (1 solid, 2 gradient, 3 pattern)
//   8,12,16,20 clipping box. Width and height zero mean the full canvas.
//   24,28 document-space origin; 32,36 endpoint OR repeat dimensions.
//   40 shape or motif, 44 spread or rotation, 48 reverse or coverage.
//   52 count, 56,60 reserved. 64..207 twelve (position, sRGB, opacity).
// Signed document points use a bias of 16384. Never store addresses,
// transient LUTs, editor selection or hidden padding in this record.
unverified proc fillCoord(n) uses [] {
    [n] return n>= -16384 && n<=16383;
}
unverified proc fillBoxFits(x,y,w,h) uses [fillCoord,maxCanvasSide] {
    [w,h] if (w==0 && h==0) { [x,y] return x==0 && y==0; }
    [fillCoord,x,y,w,maxCanvasSide,h] return fillCoord(x) && fillCoord(y) && w>=1 && w<=maxCanvasSide() && h>=1 && h<=maxCanvasSide();
}
unverified proc fillValid(s,bytes) uses [load32,fillBoxFits,maxCanvasSide] {
    [s,bytes,load32,fillBoxFits] if (!s || bytes!=208 || load32(s,0)!=1 || load32(s,56)!=0 || load32(s,60)!=0 ||
        !fillBoxFits(load32(s,8)-16384,load32(s,12)-16384,load32(s,16),load32(s,20))) { [] return 0; }
    [load32,s] var kind = load32(s,4);
    [load32,s] var n = load32(s,52);
    [kind,n] if (kind<1 || kind>3 || (kind==1 ? n!=1 : kind==2 ? (n<2 || n>12) : n!=2)) { [] return 0; }
    [kind] if (kind==1) {
        [] var p = 24;
        [p] while (p<52) {
            [load32,s,p] if (load32(s,p)) { [] return 0; }
            [p] p = p+4;
        }
    } else {
        [load32,s] var x = load32(s,24);
        [load32,s] var y = load32(s,28);
        [load32,s] var a = load32(s,32);
        [load32,s] var b = load32(s,36);
        [x,y] if (x>32767 || y>32767) { [] return 0; }
        [kind] if (kind==2) {
            [a,b,x,y,load32,s] if (a>32767 || b>32767 || (a==x && b==y) || load32(s,40)>5 ||
                load32(s,44)>2 || load32(s,48)>1) { [] return 0; }
        } else {
            [a,b,maxCanvasSide,load32,s] if (a<2 || b<2 || a>maxCanvasSide() || b>maxCanvasSide() ||
                load32(s,40)>4 || load32(s,44)>359 || load32(s,48)<1 || load32(s,48)>99) { [] return 0; }
        }
    }
    [] var i = 0;
    [] var last = -1;
    [i] while (i<12) {
        [i] var at = 64+12*i;
        [load32,s,at] var pos = load32(s,at);
        [load32,s,at] var rgb = load32(s,at+4);
        [load32,s,at] var alpha = load32(s,at+8);
        [i,n] if (i<n) {
            [i,pos,last,rgb,alpha] if ((!i && pos!=0) || pos<=last || pos>1000 || rgb>16777215 || alpha>100) { [] return 0; }
            [pos] last = pos;
        } else {
            [pos,rgb,alpha] if (pos || rgb || alpha) { [] return 0; }
        }
        [i] i = i+1;
    }
    [n,last] return n==1 || last==1000;
}
unverified proc fillBox(s,x,y,w,h) uses [fillBoxFits,store32] {
    [s,fillBoxFits,x,y,w,h] if (!s || !fillBoxFits(x,y,w,h)) { [] return 0; }
    [store32,s,x] store32(s,8,x+16384);
    [store32,s,y] store32(s,12,y+16384);
    [store32,s,w] store32(s,16,w);
    [store32,s,h] store32(s,20,h);
    [] return 1;
}
unverified proc fillAxis(s,x,y,u,v) uses [load32,fillCoord,store32] {
    [s,load32,x,u,y,v,fillCoord] if (!s || load32(s,4)!=2 || (x==u && y==v) || !fillCoord(x) || !fillCoord(y) || !fillCoord(u) || !fillCoord(v)) { [] return 0; }
    [store32,s,x] store32(s,24,x+16384);
    [store32,s,y] store32(s,28,y+16384);
    [store32,s,u] store32(s,32,u+16384);
    [store32,s,v] store32(s,36,v+16384);
    [] return 1;
}
// Motifs: 0 checks, 1 bands, 2 spots, 3 grid, 4 diamonds.
// Repeat sizes are full periods. Duty is a percentage of motif width.
unverified proc fillPattern(s,motif,x,y,w,h,angle,duty) uses [load32,fillCoord,maxCanvasSide,store32] {
    [s,load32,motif,fillCoord,x,y,w,maxCanvasSide,h,angle,duty] if (!s || load32(s,4)!=3 || motif<0 || motif>4 || !fillCoord(x) || !fillCoord(y) ||
        w<2 || w>maxCanvasSide() || h<2 || h>maxCanvasSide() ||
        angle<0 || angle>359 || duty<1 || duty>99) { [] return 0; }
    [store32,s,x] store32(s,24,x+16384);
    [store32,s,y] store32(s,28,y+16384);
    [store32,s,w] store32(s,32,w);
    [store32,s,h] store32(s,36,h);
    [store32,s,motif] store32(s,40,motif);
    [store32,s,angle] store32(s,44,angle);
    [store32,s,duty] store32(s,48,duty);
    [] return 1;
}
// Copy the editor's active color stops. Editing the ramp afterwards
// does not alter this layer or any prepared render jobs.
unverified proc fillGradient(s) uses [load32,rampValid,store32,ramp,rampAt,rampRGB,rampAlpha] {
    [s,load32,rampValid] if (!s || load32(s,4)!=2 || !rampValid()) { [] return 0; }
    [store32,s,ramp] store32(s,40,ramp[2]);
    [store32,s,ramp] store32(s,44,ramp[3]);
    [store32,s,ramp] store32(s,48,ramp[4]);
    [store32,s,ramp] store32(s,52,ramp[0]);
    [] var i = 0;
    [i] while (i<12) {
        [i] var pos = 64+12*i;
        [store32,s,pos,i,ramp,rampAt] store32(s,pos,i<ramp[0] ? rampAt[i] : 0);
        [store32,s,pos,i,ramp,rampRGB] store32(s,pos+4,i<ramp[0] ? rampRGB[i] : 0);
        [store32,s,pos,i,ramp,rampAlpha] store32(s,pos+8,i<ramp[0] ? rampAlpha[i] : 0);
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc fillColor(s,i,rgb,pct) uses [load32,store32] {
    [s,i,load32,rgb,pct] if (!s || i<0 || i>=12 || i>=load32(s,52) || rgb<0 || rgb>16777215 || pct<0 || pct>100) { [] return 0; }
    [store32,s,i,rgb] store32(s,68+i*12,rgb);
    [store32,s,i,pct] store32(s,72+i*12,pct);
    [] return 1;
}
unverified proc fillNew(kind,fg,bg) uses [memAlloc,store32,fillBox,fillAxis,fillPattern,fillColor] {
    [kind,fg,bg] if (kind<1 || kind>3 || fg<0 || fg>16777215 || bg<0 || bg>16777215) { [] return 0; }
    [memAlloc] var s = memAlloc(208);
    [s] if (!s) { [] return 0; }
    [store32,s] store32(s,0,1);
    [store32,s,kind] store32(s,4,kind);
    [fillBox,s] fillBox(s,0,0,0,0);
    [kind] if (kind==2) { [fillAxis,s] fillAxis(s,0,0,256,0); }
    [kind] if (kind==3) { [fillPattern,s] fillPattern(s,0,0,0,32,32,0,50); }
    [store32,s,kind] store32(s,52,kind==1 ? 1 : 2);
    [fillColor,s,fg] fillColor(s,0,fg,100);
    [kind] if (kind!=1) {
        [store32,s] store32(s,76,1000);
        [fillColor,s,bg] fillColor(s,1,bg,100);
    }
    [s] return s;
}
unverified proc fillRead(data,bytes) uses [fillValid,memAlloc,copyMem] {
    [fillValid,data,bytes] if (!fillValid(data,bytes)) { [] return 0; }
    [memAlloc] var s = memAlloc(208);
    [s] if (s) { [copyMem,s,data] copyMem(s,data,208); }
    [s] return s;
}
// Atomic translation. Reject an out-of-range endpoint before changing
// the clipping box. Full-canvas solid paint has no movable anchor.
unverified proc fillTranslate(s,dx,dy) uses [fillValid,load32,fillCoord,store32] {
    [dx,dy,fillValid,s] if (dx< -32767 || dx>32767 || dy< -32767 || dy>32767 || !fillValid(s,208)) { [] return 0; }
    [load32,s] var kind = load32(s,4);
    [load32,s] var box = load32(s,16)!=0;
    [box,kind] if (!box && kind==1) { [] return 0; }
    [box] var first = box ? 8 : 24;
    [kind] var end = kind==1 ? 8 : kind==2 ? 32 : 24;
    [first] var i = first;
    [i,end] while (i<=end) {
        [i,fillCoord,load32,s,dx,dy] if (i!=16 && (!fillCoord(load32(s,i)-16384+dx) || !fillCoord(load32(s,i+4)-16384+dy))) { [] return 0; }
        [i] i = i+8;
    }
    [first] i = first;
    [i,end] while (i<=end) {
        [i] if (i!=16) {
            [store32,s,i,load32,dx] store32(s,i,load32(s,i)+dx);
            [store32,s,i,load32,dy] store32(s,i+4,load32(s,i+4)+dy);
        }
        [i] i = i+8;
    }
    [] return 1;
}
