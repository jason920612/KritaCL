unverified proc fillSame(a,b,n) uses [abiCall,symbol] {
    [a,b,abiCall,symbol,n] return a && b && !abiCall(symbol("memcmp"),a,b,n,0,0,0,0);
}
unverified proc fillRecordTests() uses [fillNew,fillValid,fillRead,fillColor,fillBox,fillSame,fillTranslate,load32,store32,fillPrepare,fillPixel,memFree,fillTiles] {
    [fillNew] if (fillNew(0,0,0) || fillNew(4,1,2) || fillNew(3,-1,255) || fillNew(1,0,16777216)) { [] return 10; }
    [fillNew] var s = fillNew(1,16744449,0);
    [s,fillValid,fillRead] if (!s || !fillValid(s,208) || fillRead(s,207) || fillRead(s,209) || fillRead(0,208)) { [] return 11; }
    [fillColor,s,fillBox] if (!fillColor(s,0,16744449,50) || !fillBox(s,-2,-3,5,7)) { [] return 12; }
    [fillRead,s] var copy = fillRead(s,208);
    [fillSame,s,copy,fillBox,fillColor,fillTranslate] if (!fillSame(s,copy,208) || s==copy || fillBox(s,0,0,0,1) || fillBox(s,0,2,0,0) ||
        fillBox(s,0,0,7681,1) || fillBox(s,-16385,0,2,2) || fillBox(s,0,16384,2,2) ||
        fillColor(s,1,0,100) || fillColor(s,0,0,101) || fillColor(s,0,-1,100) ||
        fillTranslate(s,-16383,4) || !fillSame(s,copy,208)) { [] return 13; }
    [] var i = 0;
    [i] while (i<208) {
        [load32,copy,i] var old = load32(copy,i);
        [store32,copy,i] store32(copy,i,4294967295);
        [fillValid,copy,fillPrepare] if (fillValid(copy,208) || fillPrepare(copy)) { [] return 14; }
        [store32,copy,i,old] store32(copy,i,old);
        [i] i = i+4;
    }
    [fillPrepare,s] var job = fillPrepare(s);
    [job,fillPixel] if (!job || fillPixel(job,0,0)!=2155888641 || fillPixel(job,2,3)!=2155888641 ||
        fillPixel(job,3,3) || fillPixel(job,2,4) || fillPixel(job,-1,0) || fillPixel(job,0,-1)) { [] return 15; }
    [fillTranslate,s,fillColor,fillPixel,job,fillSame,copy] if (!fillTranslate(s,4,5) || !fillColor(s,0,42,0) || fillPixel(job,0,0)!=2155888641 || fillSame(s,copy,208)) { [] return 16; }
    [memFree,job] memFree(job);
    [fillPrepare,s] job = fillPrepare(s);
    [job,load32,s,fillPixel] if (!job || load32(s,8)!=16386 || load32(s,12)!=16386 || fillPixel(job,2,2)) { [] return 17; }
    [fillTiles,job] if (fillTiles(job)) { [] return 18; }
    [memFree,job] memFree(job);
    [memFree,s] memFree(s);
    [memFree,copy] memFree(copy);
    [] return 0;
}
// Split a non-aligned crop into six tiles. Validate the final partial
// row and column and check that undersized requests do not alter memory.
unverified proc fillTiles(job) uses [memAlloc,store32,fillRender,load32,fillSame,fillPixel,memFree] {
    [memAlloc] var whole = memAlloc(4*139*97+8);
    [memAlloc] var tile = memAlloc(4*64*64);
    [whole,tile] if (!whole || !tile) { [] return 20; }
    [store32,whole] store32(whole,0,123456);
    [store32,whole] store32(whole,4*139*97+4,321654);
    [fillRender,job,whole,tile,load32] if (fillRender(job,whole,4*139*97-1,53,37,139,97) || fillRender(job,job,272,0,0,1,1) ||
        fillRender(job,tile,16384,7680,0,1,1) || fillRender(job,tile,16384,0,7680,1,1) ||
        fillRender(job,tile,16384,-1,0,1,1) || fillRender(job,tile,16384,0,-1,1,1) ||
        !fillRender(job,whole+4,4*139*97,53,37,139,97) || load32(whole,0)!=123456 ||
        load32(whole,4*139*97+4)!=321654) { [] return 21; }
    [] var y = 0;
    [y] while (y<97) {
        [y] var h = y+64>97 ? 97-y : 64;
        [] var x = 0;
        [x] while (x<139) {
            [x] var w = x+64>139 ? 139-x : 64;
            [fillRender,job,tile,x,y,w,h] if (!fillRender(job,tile,16384,53+x,37+y,w,h)) { [] return 22; }
            [] var j = 0;
            [j,h] while (j<h) {
                [fillSame,whole,y,j,x,tile,w] if (!fillSame(whole+4+4*((y+j)*139+x),tile+4*j*w,4*w)) { [] return 23; }
                [j] j = j+1;
            }
            [x,w] x = x+w;
        }
        [y,h] y = y+h;
    }
    [] var i = 0;
    [i] while (i<139*97) {
        [load32,whole,i] var pixel = load32(whole,4+i*4);
        [pixel,fillPixel,job,i] if (pixel!=fillPixel(job,i%139+53,i/139+37)) { [] return 26; }
        [pixel] var a = pixel/16777216;
        [pixel,a] if (pixel/65536%256>a || pixel/256%256>a || pixel%256>a) { [] return 24; }
        [i] i = i+1;
    }
    [fillRender,job,tile,load32,fillPixel] if (!fillRender(job,tile,16384,7679,7679,1,1) || load32(tile,0)!=fillPixel(job,7679,7679) ||
        fillPixel(job,7680,0) || fillPixel(job,0,7680)) { [] return 25; }
    [memFree,whole] memFree(whole);
    [memFree,tile] memFree(tile);
    [] return 0;
}
unverified proc fillGradientTests() uses [fillNew,fillValid,fillAxis,rampPreset,ramp,rampWrite,fillGradient,rampPrepare,fillPrepare,fillPixel,fillPremul,rampPixel,fillTiles,memFree,fillRead,load32,fillSame,store32,fillTranslate] {
    [fillNew] var s = fillNew(2,0,16777215);
    [s,fillValid,fillAxis,rampPreset] if (!s || !fillValid(s,208) || fillAxis(s,12,12,12,12) || fillAxis(s,-16385,1,1,1) ||
        fillAxis(s,0,0,16384,7679) || !rampPreset(6,0,0)) { [] return 30; }
    [ramp] ramp[0] = 12;
    [] var i = 0;
    [i] while (i<12) {
        [rampWrite,i] rampWrite(i,i*1000/11,(1129347*i+517136)%16777216,i*100/11);
        [i] i = i+1;
    }
    [] var variant = 0;
    [variant] while (variant<36) {
        [ramp,variant] ramp[2] = variant/6;
        [ramp,variant] ramp[3] = variant/2%3;
        [ramp,variant] ramp[4] = variant%2;
        [variant] var low = variant%6==1;
        [variant] var high = variant%6==4;
        [low,high] var x0 = low || high ? -16384 : 92;
        [low,high] var y0 = low || high ? -16384 : 51;
        [low,high] var x1 = low ? -16383 : high ? 16383 : 111;
        [low,high] var y1 = low ? -16384 : high ? 16383 : 104;
        [fillAxis,s,x0,y0,x1,y1,fillGradient,rampPrepare] if (!fillAxis(s,x0,y0,x1,y1) || !fillGradient(s) || !rampPrepare(x0,y0,x1,y1)) { [] return 31; }
        [fillPrepare,s] var job = fillPrepare(s);
        [job] if (!job) { [] return 32; }
        [] i = 0;
        [i] while (i<2048) {
            [i] var x = i==0 ? 7679 : i<1024 ? i*991%7680 : i*811%255;
            [i] var y = i==0 ? 7679 : i<1024 ? i*311%7680 : i*739%193;
            [fillPixel,job,x,y,fillPremul,rampPixel] if (fillPixel(job,x,y)!=fillPremul(rampPixel(x,y))) { [] return 33; }
            [i] i = i+1;
        }
        [variant] if (variant%6==5) {
            [fillTiles,job] var rc = fillTiles(job);
            [rc] if (rc) { [rc] return rc; }
        }
        [memFree,job] memFree(job);
        [variant] variant = variant+1;
    }
    [fillRead,s] var savedFill = fillRead(s,208);
    [fillPrepare,savedFill] var locked = fillPrepare(savedFill);
    [fillPixel,locked] var pixel = fillPixel(locked,109,77);
    [rampPreset,fillGradient,s,fillValid,load32,rampPrepare,fillPixel,locked,pixel,fillSame,savedFill] if (!rampPreset(7,0,0) || !fillGradient(s) || !fillValid(s,208) || load32(s,52)!=2 ||
        !rampPrepare(0,0,3,5) || fillPixel(locked,109,77)!=pixel || fillSame(s,savedFill,208)) { [] return 34; }
    [fillPrepare,savedFill] var fresh = fillPrepare(savedFill);
    [fresh,fillSame,locked] if (!fresh || !fillSame(fresh,locked,512276)) { [] return 35; }
    [store32,s] store32(s,76,999);
    [fillPrepare,s] if (fillPrepare(s)) { [] return 36; }
    [store32,s] store32(s,76,1000);
    [fillAxis,s,fillTranslate,load32] if (!fillAxis(s,0,0,16383,0) || fillTranslate(s,1,0) || load32(s,24)!=16384) { [] return 37; }
    [memFree,fresh] memFree(fresh);
    [memFree,locked] memFree(locked);
    [memFree,savedFill] memFree(savedFill);
    [fillAxis,s] if (!fillAxis(s,0,0,0,137)) { [] return 38; }
    [store32,s] store32(s,40,0);
    [fillPrepare,s] var vertical = fillPrepare(s);
    [vertical,fillTiles] if (!vertical || fillTiles(vertical)) { [] return 39; }
    [memFree,vertical] memFree(vertical);
    [memFree,s] memFree(s);
    [] return 0;
}
unverified proc fillPatternTests() uses [fillNew,fillPattern,fillPrepare,fillPixel,memFree,fillBand,fillColor,fillTranslate,fillTiles,fillSpot] {
    [fillNew] var s = fillNew(3,16711680,255);
    [s,fillPattern] if (!s || fillPattern(s,5,0,0,4,4,0,50) || fillPattern(s,0,0,0,1,4,0,50) ||
        fillPattern(s,0,0,0,4,7681,0,50) || fillPattern(s,0,0,0,4,4,0,100) ||
        fillPattern(s,0,0,0,4,4,360,50) || !fillPattern(s,0,7,-5,4,4,0,50)) { [] return 40; }
    [fillPrepare,s] var job = fillPrepare(s);
    [job,fillPixel] if (!job || fillPixel(job,7,3)!=4294901760 || fillPixel(job,9,3)!=4278190335 ||
        fillPixel(job,0,3)!=4294901760 || fillPixel(job,0,5)!=4278190335) { [] return 41; }
    [memFree,job] memFree(job);
    [fillPattern,s] fillPattern(s,1,0,0,4,4,90,50);
    [fillPrepare,s] job = fillPrepare(s);
    [fillPixel,job] if (fillPixel(job,10,0)!=4294901760 || fillPixel(job,10,2)!=4278190335) { [] return 42; }
    [fillTiles,job] if (fillTiles(job)) { [] return 49; }
    [memFree,job] memFree(job);
    [fillSpot] if (fillSpot(0,256,512,512,253,0)!=256 || fillSpot(0,256,512,512,253,1)!=64) { [] return 51; }
    [] var phase = 0;
    [phase] while (phase<256) {
        [] var duty = 1;
        [duty] while (duty<=99) {
            [duty] var span = 7*256*duty/100;
            [phase] var q = phase;
            [] var total = 0;
            [q] while (q<7*256) {
                [fillBand,q,span] var amount = fillBand(q,7*256,span);
                [amount] if (amount<0 || amount>256) { [] return 43; }
                [total,amount] total = total+amount;
                [q] q = q+256;
            }
            [total,span] if (total!=span) { [] return 44; }
            [duty] duty = duty+1;
        }
        [phase] phase = phase+1;
    }
    [] var motif = 0;
    [motif] while (motif<5) {
        [fillPattern,s,motif,fillColor] if (!fillPattern(s,motif,-17,51,19,23,0,57) || !fillColor(s,0,13384577,72) ||
            !fillColor(s,1,262766,0)) { [] return 45; }
        [fillPrepare,s] job = fillPrepare(s);
        [] var x = 0;
        [x] while (x<153) {
            [fillPixel,job,x] if (fillPixel(job,x,x)!=fillPixel(job,x+19,x+23)) { [] return 46; }
            [x] x = x+1;
        }
        [fillTiles,job] if (fillTiles(job)) { [] return 50; }
        [memFree,job] memFree(job);
        [fillPattern,s,motif] fillPattern(s,motif,-37,16,19,23,37,57);
        [fillPrepare,s] job = fillPrepare(s);
        [fillTranslate,s] if (!fillTranslate(s,83,-32)) { [] return 47; }
        [fillPrepare,s] var moved = fillPrepare(s);
        [] x = 0;
        [x] while (x<197) {
            [fillPixel,job,x,moved] if (fillPixel(job,x,x+32)!=fillPixel(moved,x+83,x)) { [] return 48; }
            [x] x = x+1;
        }
        [fillTiles,job] var rc = fillTiles(job);
        [rc] if (rc) { [rc] return rc; }
        [memFree,moved] memFree(moved);
        [memFree,job] memFree(job);
        [motif] motif = motif+1;
    }
    [memFree,s] memFree(s);
    [] return 0;
}
unverified proc checkFillCore() uses [fillRecordTests,fillGradientTests,fillPatternTests] {
    [fillRecordTests] var rc = fillRecordTests();
    [rc] if (!rc) { [fillGradientTests] rc = fillGradientTests(); }
    [rc] if (!rc) { [fillPatternTests] rc = fillPatternTests(); }
    [rc] return rc;
}
unverified proc testFillCore() uses [nativeInit,checkFillCore,put,num] {
    [nativeInit] if (!nativeInit()) { [] return 1; }
    [checkFillCore] var rc = checkFillCore();
    [rc] if (rc) { [put] put("FAIL "); [num,rc] num(rc); [put] put("\n"); }
    else { [put] put("v1 records, gradient parity, clipped tiles, wrap, rotation, alpha, determinism OK\n"); }
    [rc] return rc;
}
