// Independent rational projection onto the segment. This slower reference
// checks every pixel and stays within i64 on these small synthetic inputs.
unverified proc hintReference(px,py,x,y,u,v,r) uses [] {
    [u,x] var dx = u-x;
    [v,y] var dy = v-y;
    [dx,dy] var length = dx*dx+dy*dy;
    [length] if (!length) { [] length = 1; }
    [px,x,dx,py,y,dy] var k = (4*px-x)*dx+(4*py-y)*dy;
    [k] if (k<0) { [] k = 0; }
    [k,length] if (k>length) { [length] k = length; }
    [px,x,length,dx,k] var rx = (4*px-x)*length-dx*k;
    [py,y,length,dy,k] var ry = (4*py-y)*length-dy*k;
    [rx,ry,r,length] return rx*rx+ry*ry<=16*r*r*length*length;
}
unverified proc hintStrokeCases(hints) uses [colorizeQuarter,abiCall,symbol,store32,colorizeStroke,hintReference,load32,put,num] {
    [] var k = 0;
    [] var rng = 3571;
    [k] while (k<512) {
        [k] var w = k%53+1;
        [k] var h = k%37+1;
        [w,h] var bytes = 4*w*h;
        [rng] rng = rng*16807%2147483647;
        [rng] var x = rng%332-60;
        [rng] rng = rng*16807%2147483647;
        [rng] var y = rng%268-60;
        [rng] rng = rng*16807%2147483647;
        [k,rng,x] var u = k%7 ? rng%332-60 : x;
        [rng] rng = rng*16807%2147483647;
        [k,rng,y] var v = k%7 ? rng%268-60 : y;
        [k] var radius = k%13 ? k%9+1 : 128;
        [k] var color = k%5 ? 4278190080+k : 1;
        [colorizeQuarter,x,y] var first = colorizeQuarter(x,y);
        [colorizeQuarter,u,v] var last = colorizeQuarter(u,v);
        [abiCall,symbol,hints,bytes] abiCall(symbol("memset"),hints,0,bytes,0,0,0,0);
        [store32,hints] store32(hints,-4,1234);
        [store32,hints,bytes] store32(hints,bytes,5678);
        [colorizeStroke,hints,w,h,first,last,radius,color] var drawn = colorizeStroke(hints,w,h,first,last,radius,color);
        [drawn,colorizeStroke,hints,w,h,last,first,radius,color] if (drawn<0 || colorizeStroke(hints,w,h,last,first,radius,color)) { [] return 11; }
        [] var i = 0;
        [] var expected = 0;
        [i,w,h] while (i<w*h) {
            [hintReference,i,w,x,y,u,v,radius] var inside = hintReference(i%w,i/w,x,y,u,v,radius);
            [load32,hints,i,inside,color] if (load32(hints,4*i)!=(inside ? color : 0)) { [put] put("case "); [num,k] num(k); [] return 12; }
            [expected,inside] expected = expected+inside;
            [i] i = i+1;
        }
        [drawn,expected,colorizeStroke,hints,w,h,last,first,radius,load32,bytes] if (drawn!=expected || colorizeStroke(hints,w,h,last,first,radius,0)!=expected ||
            load32(hints,-4)!=1234 || load32(hints,bytes)!=5678) { [] return 13; }
        [k] k = k+1;
    }
    [] return 0;
}
unverified proc hintTravel(p) uses [abiCall,symbol,colorizePoint,colorizeStroke,load32,colorizeQuarter] {
    [abiCall,symbol,p] abiCall(symbol("memset"),p,0,100000,0,0,0,0);
    [colorizePoint] var a = colorizePoint(-262144,1);
    [colorizePoint] var b = colorizePoint(262143,1);
    [colorizeStroke,p,a,b] if (colorizeStroke(p,7680,3,a,b,1,4294967295)!=23040 ||
        colorizeStroke(p,7680,3,a,b,1,0)!=23040) { [] return 21; }
    [colorizePoint] a = colorizePoint(-1,-200000);
    [colorizePoint] b = colorizePoint(-1,200000);
    [colorizeStroke,p,a,b,load32] if (colorizeStroke(p,3,7680,a,b,1,1)!=7680 || load32(p,0)!=1 || load32(p,4) ||
        colorizeStroke(p,3,7680,a,b,1,0)!=7680) { [] return 22; }
    [colorizePoint] a = colorizePoint(-10,3);
    [colorizePoint] b = colorizePoint(10,13);
    [colorizeStroke,p,a,b,load32] if (colorizeStroke(p,20,20,a,b,1,1)<=0 || load32(p,4*20*3) ||
        load32(p,4*20*8)!=1 || load32(p,4*(20*13+10))!=1) { [] return 23; }
    // Two events and a single long jump must paint the same capsule.
    [colorizePoint] var mid = colorizePoint(0,8);
    [p] var q = p+2000;
    [colorizeStroke,q,a,mid] colorizeStroke(q,20,20,a,mid,1,1);
    [colorizeStroke,q,mid,b] colorizeStroke(q,20,20,mid,b,1,1);
    [abiCall,symbol,p,q] if (abiCall(symbol("memcmp"),p,q,1600,0,0,0,0)) { [] return 24; }
    [colorizeQuarter] a = colorizeQuarter(-1048576,-1048576);
    [colorizeQuarter] b = colorizeQuarter(1048575,1048575);
    [a,b,colorizeStroke,p] if (a!=1 || b!=4398046511104 ||
        colorizeStroke(p,20,20,a,b,128,4278190080)!=400 ||
        colorizeStroke(p,20,20,a,b,1,0)!=58) { [] return 25; }
    [colorizePoint] var point = colorizePoint(3,3);
    [colorizeStroke,p,point,colorizePoint] if (colorizeStroke(p,1,1,point,point,1,1) ||
        colorizeStroke(p,1,1,colorizePoint(0,0),colorizePoint(0,0),1,1)!=1) { [] return 26; }
    [] return 0;
}
unverified proc hintComponents(p) uses [abiCall,symbol,colorizePoint,colorizeStroke,store32,colorizeReplace,load32] {
    [p] var q = p+16384;
    [abiCall,symbol,p] abiCall(symbol("memset"),p,0,16384,0,0,0,0);
    [] var red = 4294901760;
    [colorizePoint] var a = colorizePoint(10,10);
    [colorizePoint] var b = colorizePoint(30,10);
    [colorizeStroke,p,a,b,red] var n = colorizeStroke(p,64,64,a,b,1,red);
    [n] if (n!=65) { [] return 31; }
    // An identical diagonal neighbor, an adjacent off-by-one color and
    // a separate copy must all remain unchanged after a component edit.
    [store32,p,red] store32(p,4*(8*64+9),red);
    [store32,p,red] store32(p,4*(12*64+23),red+1);
    [colorizeStroke,p,colorizePoint,red] colorizeStroke(p,64,64,colorizePoint(12,18),colorizePoint(38,18),2,red);
    [colorizeReplace,p,q,n,load32,red] if (colorizeReplace(p,64,64,20,10,1,q)!=n || load32(p,4*(10*64+30))!=1 ||
        load32(p,4*(8*64+9))!=red || load32(p,4*(12*64+23))!=red+1 ||
        load32(p,4*(18*64+23))!=red) { [] return 32; }
    [colorizeReplace,p,red,n,load32] if (colorizeReplace(p,64,64,20,10,1,0) || colorizeReplace(p,64,64,0,0,red,0) ||
        colorizeReplace(p,64,64,9,10,0,0)!=n || load32(p,4*(10*64+30))) { [] return 33; }
    [colorizeStroke,p,a] colorizeStroke(p,64,64,a,a,128,4294967295);
    [store32,q] store32(q,16384,2468);
    [colorizeReplace,p,q,load32] if (colorizeReplace(p,64,64,45,36,1,q)!=4096 || load32(q,16384)!=2468 ||
        colorizeReplace(p,64,64,0,0,0,q)!=4096) { [] return 34; }
    [] return 0;
}
unverified proc hintSafety(p) uses [colorizePoint,store32,colorizeQuarter,colorizeStroke,colorizeReplace,load32] {
    [colorizePoint] var a = colorizePoint(1,1);
    [store32,p] store32(p,0,1);
    [colorizePoint,colorizeQuarter,colorizeStroke,p,a] if (colorizePoint(9223372036854775807,0) || colorizePoint(0,-9223372036854775808) ||
        colorizeQuarter(1048576,0) || colorizeQuarter(0,-1048577) ||
        colorizeStroke(p,2,2,0,a,2,0)!= -1 || colorizeStroke(p,2,2,a,4398046511105,2,0)!= -1 ||
        colorizeStroke(p,2,2,a,a,1,2)!= -1 || colorizeStroke(p,2,2,a,a,1,4294967296)!= -1 ||
        colorizeStroke(p,2,2,a,a,0,0)!= -1 || colorizeStroke(p,2,2,a,a,129,0)!= -1 ||
        colorizeStroke(p,0,2,a,a,1,0)!= -1 || colorizeStroke(0,2,2,a,a,1,0)!= -1) { [] return 41; }
    [colorizeReplace,p,load32] if (colorizeReplace(p,2,2,2,1,0,0)!= -1 || colorizeReplace(p,2,2,-1,1,0,0)!= -1 ||
        colorizeReplace(p,2,2,0,0,0,p+4)!= -1 || colorizeReplace(p,2,2,0,0,0,p-4)!= -1 ||
        colorizeReplace(p,2,2,0,0,2,0)!= -1 || load32(p,0)!=1) { [] return 42; }
    [] return 0;
}
unverified proc hintPreview(p) uses [abiCall,symbol,store32,copyMem,colorizePoint,colorizeStroke,colorizeWithQueue,colorizePreviewAt,colorizePreviewPixel] {
    [p] var base = p+1024;
    [p] var src = p+2048;
    [p] var prior = p+3072;
    [p] var q = p+4096;
    [abiCall,symbol,p] abiCall(symbol("memset"),p,0,4096,0,0,0,0);
    [] var i = 0;
    [i] while (i<16) {
        [store32,src,i] store32(src,4*(i*16+7),4278190080);
        [i] i = i+1;
    }
    [store32,src] store32(src,0,128*16777216);
    [copyMem,prior,src] copyMem(prior,src,1024);
    [colorizePoint] var a = colorizePoint(3,4);
    [colorizePoint] var b = colorizePoint(11,3);
    [colorizeStroke,p,a,b,colorizeWithQueue,src,base,q,colorizePreviewAt,abiCall,symbol,prior] if (colorizeStroke(p,16,16,a,a,1,4294901760)!=5 || colorizeStroke(p,16,16,b,b,1,1)!=5 ||
        !colorizeWithQueue(src,p,base,16,16,96,0,q) ||
        colorizePreviewAt(src,base,16,16,0,0,0)!=4278190080+127*65536 ||
        colorizePreviewAt(src,base,16,16,7,3,0)!=4278190080 ||
        colorizePreviewAt(src,base,16,16,8,3,0) || colorizePreviewAt(src,base,16,16,16,3,0) ||
        abiCall(symbol("memcmp"),src,prior,1024,0,0,0,0)) { [] return 51; }
    [colorizePreviewPixel] if (colorizePreviewPixel(4294967295,4294901760,1)!=4294901760 ||
        colorizePreviewPixel(4294967295,4294901760,0)!=4294967295 ||
        colorizePreviewPixel(4278190080+127*65793,0,1)!=128*16777216 ||
        colorizePreviewPixel(4278190080+127*65793,4294901760,1)!=4278190080+127*65536) { [] return 52; }
    [] i = 0;
    [i] while (i<4096) {
        [i] var alpha = i%256;
        [alpha,i] var pixel = alpha*16777216+(i*7%(alpha+1))*65536+(i*11%(alpha+1))*256+i*31%(alpha+1);
        [colorizePreviewPixel,pixel] if (colorizePreviewPixel(pixel,4294967295,1)!=colorizePreviewPixel(pixel,4294967295,0)) { [] return 53; }
        [i] i = i+1;
    }
    [] return 0;
}
unverified proc testColorizeBrush() uses [memAlloc,hintStrokeCases,hintTravel,hintComponents,hintSafety,hintPreview,memFree,put,num] {
    [memAlloc] var block = memAlloc(110000);
    [block] if (!block) { [] return 2; }
    [block] var p = block+4;
    [hintStrokeCases,p] var status = hintStrokeCases(p);
    [status] if (!status) { [hintTravel,p] status = hintTravel(p); }
    [status] if (!status) { [hintComponents,p] status = hintComponents(p); }
    [status] if (!status) { [hintSafety,p] status = hintSafety(p); }
    [status] if (!status) { [hintPreview,p] status = hintPreview(p); }
    [memFree,block] memFree(block);
    [status] if (status) { [put] put("Hint brush failure "); [num,status] num(status); [put] put("\n"); }
    else { [put] put("512 independent capsule checks, 8K drags, connected replacement, alpha and white-paper previews OK\n"); }
    [status] return status;
}
