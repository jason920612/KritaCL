// Independent of the live document and its history. Each source, result
// and round-trip buffer has a separate 64 KiB span in a test allocation.
unverified proc checkPlaneBounds(src,dst) uses [store32,load32,canvasPlane] {
    [store32,src] store32(src,0,4294967295);
    [store32,dst] store32(dst,0,2155872256);
    [canvasPlane,src,dst] if (canvasPlane(0,dst,1,1,1,1,1,0) || canvasPlane(src,0,1,1,1,1,1,0) ||
        canvasPlane(src,dst,0,1,1,1,1,0) || canvasPlane(src,dst,1,1,1,4097,9,0) ||
        canvasPlane(src,dst,4096,1025,1,1,1,0) || canvasPlane(src,dst,1,1,2048,2049,10,0) ||
        canvasPlane(src,dst,1,1,1,1,-1,0) || canvasPlane(src,dst,1,1,1,1,16,0)) { [] return 1; }
    [canvasPlane,src,dst] if (canvasPlane(src,dst,2,3,2,3,3,0) || canvasPlane(src,dst,2,3,3,2,13,0) ||
        canvasPlane(src,dst,2,3,2,3,0,-1) || canvasPlane(src,dst,2,3,2,3,8,268435456) ||
        canvasPlane(src,src,2,3,3,2,4,0) || canvasPlane(src,src+8,2,3,3,2,11,0) ||
        canvasPlane(src+4,src,2,3,3,2,3,0)) { [] return 2; }
    [load32,src,dst] return load32(src,0)==4294967295 && load32(dst,0)==2155872256 ? 0 : 3;
}

// Digits correspond to the source grid 1 2 3 / 4 5 6. The deep version
// has an independent blue sample in the upper 32 bits of every pixel.
unverified proc planeDigits(ptr,bytes,count,expected) uses [load32] {
    [count] while (count>0) {
        [count] count = count-1;
        [expected] var digit = expected%10;
        [load32,ptr,count,bytes,digit] if (load32(ptr,count*bytes)!=(digit ? 4278190080+digit : 0) ||
            bytes==8 && load32(ptr,count*bytes+4)!=(digit ? 4294957760+digit : 0)) { [] return 0; }
        [expected] expected = expected/10;
    }
    [expected] return !expected;
}

unverified proc checkPlaneOrder(src,dst,depth) uses [store32,load32,canvasPlane,planeDigits,abiCall,symbol] {
    [depth] var bytes = depth ? 8 : 4;
    [] var i = 0;
    [i] while (i<6) {
        [store32,src,i,bytes] store32(src,bytes*i,4278190081+i);
        [depth] if (depth) { [store32,src,i] store32(src,8*i+4,4294957761+i); }
        [i] i = i+1;
    }
    [store32,dst,bytes] store32(dst,6*bytes,12345);
    [canvasPlane,src,dst,depth,planeDigits,bytes,load32] if (
        !canvasPlane(src,dst,3,2,2,3,depth+3,0) || !planeDigits(dst,bytes,6,415263) ||
        !canvasPlane(src,dst,3,2,2,3,depth+4,0) || !planeDigits(dst,bytes,6,362514) ||
        !canvasPlane(src,dst,3,2,3,2,depth+5,0) || !planeDigits(dst,bytes,6,654321) ||
        !canvasPlane(src,dst,3,2,3,2,depth+6,0) || !planeDigits(dst,bytes,6,321654) ||
        !canvasPlane(src,dst,3,2,3,2,depth+7,0) || !planeDigits(dst,bytes,6,456123) ||
        load32(dst,6*bytes)!=12345) { [depth] return 10+depth; }
    [canvasPlane,src,dst,depth,planeDigits,bytes] if (
        !canvasPlane(src,dst,3,2,2,3,depth+1,0) || !planeDigits(dst,bytes,6,134646) ||
        !canvasPlane(src,dst,3,2,1,1,depth+1,0) || !planeDigits(dst,bytes,1,5) ||
        !canvasPlane(src,dst,3,2,3,2,depth+2,0) || !planeDigits(dst,bytes,6,123456)) { [depth] return 11+depth; }
    [abiCall,symbol,dst] abiCall(symbol("memset"),dst,0,128,0,0,0,0);
    [canvasPlane,src,dst,depth,planeDigits,bytes] if (
        !canvasPlane(src,dst,3,2,4,3,depth,8193*16384+8193) || !planeDigits(dst,bytes,12,1230456) ||
        !canvasPlane(src,dst,3,2,2,1,depth,8191*16384+8191) || !planeDigits(dst,bytes,2,56)) { [depth] return 12+depth; }
    [abiCall,symbol,dst] abiCall(symbol("memset"),dst,0,128,0,0,0,0);
    [canvasPlane,src,dst,depth,planeDigits,bytes] if (
        !canvasPlane(src,dst,3,2,3,3,depth,0) || !planeDigits(dst,bytes,9,0) ||
        !canvasPlane(src,dst,3,2,3,3,depth,8192*16384+8193) || !planeDigits(dst,bytes,9,123456) ||
        !planeDigits(src,bytes,6,123456)) { [depth] return 13+depth; }
    [] return 0;
}

unverified proc checkPlaneLinear(src,dst) uses [store32,load32,canvasPlane] {
    // Transparent, opaque red, half-green, opaque blue. Halfway between
    // red and clear, the red channel must still equal the pixel alpha.
    [store32,src] store32(src,0,0);
    [store32,src] store32(src,4,4294901760);
    [store32,src] store32(src,8,2147516416);
    [store32,src] store32(src,12,4278190335);
    [canvasPlane,src,dst,load32] if (!canvasPlane(src,dst,2,2,3,3,2,0) || load32(dst,0) ||
        load32(dst,4)!=2155872256 || load32(dst,8)!=4294901760 || load32(dst,16)!=2688557120 ||
        load32(dst,24)!=2147516416 || load32(dst,32)!=4278190335 ||
        !canvasPlane(src,dst,2,2,1,1,2,0) || load32(dst,0)!=2688557120) { [] return 30; }
    [canvasPlane,src,dst,load32] if (!canvasPlane(src,dst,2,2,5,7,2,0) ||
        load32(dst,11*4)!=840177925 || load32(dst,12*4)!=2372144667 ||
        load32(dst,23*4)!=4029745844) { [] return 31; }
    // Adjacent 16-bit levels must survive without going through an
    // 8-bit preview. The two 32-bit words hold RG and BA respectively.
    [store32,src] store32(src,0,1+2*65536);
    [store32,src] store32(src,4,3+513*65536);
    [store32,src] store32(src,8,65533+65534*65536);
    [store32,src] store32(src,12,4294967295);
    [store32,src] store32(src,16,12345+12346*65536);
    [store32,src] store32(src,20,12347+20001*65536);
    [store32,src] store32(src,24,0);
    [store32,src] store32(src,28,0);
    [canvasPlane,src,dst,load32] if (!canvasPlane(src,dst,2,2,3,3,10,0) ||
        load32(dst,0)!=load32(src,0) || load32(dst,4)!=load32(src,4) ||
        load32(dst,8)!=2147516415 || load32(dst,12)!=2164293633 ||
        load32(dst,32)!=1276070926 || load32(dst,36)!=1409829903 ||
        load32(dst,64) || load32(dst,68)) { [] return 32; }
    [canvasPlane,src,dst,load32] if (!canvasPlane(src,dst,2,2,5,7,10,0) ||
        load32(dst,11*8)!=493624683 || load32(dst,11*8+4)!=614014317 ||
        load32(dst,12*8)!=1774021052 || load32(dst,12*8+4)!=1840933310 ||
        load32(dst,23*8)!=891893032 || load32(dst,23*8+4)!=932001065) { [] return 33; }
    [canvasPlane,src,dst,load32] if (!canvasPlane(src,dst,1,2,4096,1,10,0) ||
        load32(dst,0)!=2147516415 || load32(dst,4095*8+4)!=2164293633 ||
        !canvasPlane(src,dst,2,1,1,4096,10,0) || load32(dst,0)!=2147516415 ||
        load32(dst,4095*8+4)!=2164293633) { [] return 34; }
    [] return 0;
}

unverified proc checkPlaneStrips(src,dst,back) uses [store32,canvasPlane,abiCall,symbol] {
    // Both directions span several non-aligned strips. Distinct samples
    // at every position make skipped or repeated strips observable.
    [] var i = 0;
    [i] while (i<67*93) {
        [store32,src,i] store32(src,8*i,4278190080+i);
        [store32,src,i] store32(src,8*i+4,4294967295-i);
        [i] i = i+1;
    }
    [] var depth = 0;
    [depth] while (depth<=8) {
        [canvasPlane,src,dst,back,depth,abiCall,symbol] if (
            !canvasPlane(src,dst,67,93,93,67,depth+3,0) ||
            !canvasPlane(dst,back,93,67,67,93,depth+4,0) ||
            abiCall(symbol("memcmp"),src,back,67*93*(depth ? 8 : 4),0,0,0,0)) { [] return 35; }
        [depth] depth = depth+8;
    }
    [] return 0;
}

unverified proc checkCanvasPixels() uses [memAlloc,memFree,checkPlaneBounds,checkPlaneOrder,checkPlaneLinear,checkPlaneStrips] {
    [memAlloc] var src = memAlloc(196608);
    [src] if (!src) { [] return 36; }
    [src] var dst = src+65536;
    [checkPlaneBounds,src,dst] var failed = checkPlaneBounds(src,dst);
    [failed] if (!failed) { [checkPlaneOrder,src,dst] failed = checkPlaneOrder(src,dst,0); }
    [failed] if (!failed) { [checkPlaneOrder,src,dst] failed = checkPlaneOrder(src,dst,8); }
    [failed] if (!failed) { [checkPlaneLinear,src,dst] failed = checkPlaneLinear(src,dst); }
    [failed] if (!failed) { [checkPlaneStrips,src,dst] failed = checkPlaneStrips(src,dst,src+131072); }
    [memFree,src] memFree(src);
    [failed] return failed;
}
