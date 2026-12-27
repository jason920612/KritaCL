// Independent, tightly packed 16 x 16 planes. Keep a sentinel behind
// the destination, plus the required four zero bytes behind the mask.
unverified proc pixelWarpBox(x,y,w,h) uses [warp] {
    [warp] warp[0] = 1;
    [warp,x] warp[1] = x;
    [warp,y] warp[2] = y;
    [warp,w] warp[3] = w;
    [warp,h] warp[4] = h;
    [warp,x,w] warp[5] = 2*x+w;
    [warp,y,h] warp[6] = 2*y+h;
    [warp,w] warp[7] = w;
    [warp,h] warp[8] = h;
    [warp] warp[9] = 0;
    [warp] warp[10] = 0;
    [warp] warp[11] = 0;
    [warp] warp[12] = 0;
    [] return 1;
}

unverified proc pixelWarpPlane(src,dst,map) uses [warp,pixelWarpBox,store32,load32,warpRaster,abiCall,symbol] {
    [store32,src] store32(src,4*17,4294901760);
    [store32,src] store32(src,4*18,4278255360);
    [store32,src] store32(src,4*33,4278190335);
    [store32,src] store32(src,4*34,2155872256);
    [pixelWarpBox] pixelWarpBox(1,1,2,2);
    [warp] warp[5] = 12;
    [warp] warp[6] = 14;
    [warpRaster,src,dst,load32] if (!warpRaster(src,dst,0) || load32(dst,4*17) ||
        load32(dst,4*101)!=4294901760 || load32(dst,4*118)!=2155872256) { [] return 2011; }
    [warp] warp[9] = 90;
    [warpRaster,src,dst,load32] if (!warpRaster(src,dst,0) || load32(dst,4*101)!=4278190335 ||
        load32(dst,4*102)!=4294901760 || load32(dst,4*117)!=2155872256 ||
        load32(dst,4*118)!=4278255360) { [] return 2012; }
    [warp] warp[9] = 0;
    [warp] warp[11] = 1;
    [warpRaster,src,dst,load32] if (!warpRaster(src,dst,0) || load32(dst,4*101)!=4278255360 ||
        load32(dst,4*118)!=4278190335) { [] return 2013; }
    [warp] warp[11] = 0;
    [warp] warp[12] = 1;
    [warpRaster,src,dst,load32] if (!warpRaster(src,dst,0) || load32(dst,4*101)!=4278190335 ||
        load32(dst,4*118)!=4278255360) { [] return 2014; }
    [warp] warp[12] = 0;
    [warp] warp[7] = 4;
    [warp] warp[8] = 4;
    [warp] warp[5] = 14;
    [warp] warp[6] = 16;
    [warpRaster,src,dst,load32] if (!warpRaster(src,dst,0) || load32(dst,4*100) ||
        load32(dst,4*101)!=4294901760 || load32(dst,4*118)!=4294901760 ||
        load32(dst,4*103)!=4278255360 || load32(dst,4*133)!=4278190335 ||
        load32(dst,4*152)!=2155872256 || load32(dst,4*153)) { [] return 2015; }
    [warp] warp[7] = 2;
    [warp] warp[8] = 2;
    [warp] warp[5] = 13;
    [warp] warp[6] = 14;
    [warp] warp[10] = 1;
    [warpRaster,src,dst,load32] if (!warpRaster(src,dst,0) || load32(dst,4*101)!=2155872256 ||
        load32(dst,4*102)!=4286611456 || load32(dst,4*103)!=2147516416 ||
        load32(dst,4*117)!=2147483776 || load32(dst,4*118)!=3225419904) { [] return 2016; }
    // Invalid pose, output alias and a stale selection destination must
    // be rejected before overwriting the previous preview or the source.
    [warp] warp[7] = 21;
    [warpRaster,src,dst] if (warpRaster(src,dst,0)) { [] return 2017; }
    [warp] warp[7] = 2;
    [warpRaster,src,dst,map,load32] if (warpRaster(src,src,0) || warpRaster(src,dst,map) ||
        load32(dst,4*101)!=2155872256 || load32(src,4*17)!=4294901760) { [] return 2018; }
    [warp] warp[5] = -32768;
    [warp] warp[6] = 32768;
    [warp] warp[9] = -37;
    [warpRaster,src,dst,load32] if (!warpRaster(src,dst,0) || load32(dst,4*101)) { [] return 2019; }
    [abiCall,symbol,src] abiCall(symbol("memset"),src,0,1024,0,0,0,0);
    [] return 0;
}

unverified proc pixelWarpFeather(src,dst,map) uses [memAlloc,maskByte,applyMask,warp,pixelWarpBox,store32,load32,warpRaster,selectionWeight,abiCall,symbol] {
    [memAlloc] var soft = memAlloc(260);
    [soft] if (!soft) { [] return 2020; }
    [maskByte,soft] maskByte(soft,17,192);
    [maskByte,soft] maskByte(soft,18,64);
    [maskByte,soft] maskByte(soft,19,192);
    [applyMask,soft] if (!applyMask(soft,0)) { [] return 2021; }
    [store32,src] store32(src,4*17,4294901760);
    [store32,src] store32(src,4*18,4278255360);
    [store32,src] store32(src,4*19,4278190335);
    [store32,src] store32(src,4*20,4294967295);
    [pixelWarpBox] pixelWarpBox(1,1,3,1);
    [warpRaster,src,dst,soft,load32] if (warpRaster(src,dst,0) || warpRaster(src,dst,soft) ||
        load32(soft,18)%256!=64) { [] return 2022; }
    [warp] warp[5] = 7;
    // Red fills green's 64-level hole and then covers another 128.
    // Green fills only 64 of blue's 192-level hole. Blue overlaps white.
    [warpRaster,src,dst,map,load32] if (!warpRaster(src,dst,map) ||
        load32(dst,4*17)!=63*16842752 || load32(dst,4*18)!=4278190080+192*65536+63*256 ||
        load32(dst,4*19)!=127*16777216+64*256+63 || load32(dst,4*20)!=4278190080+63*65792+255 ||
        load32(map,17)%256 || load32(map,18)%256!=192 || load32(map,19)%256!=64 ||
        load32(map,20)%256!=192) { [] return 2023; }
    [warp] warp[5] = 16;
    [warp] warp[10] = 1;
    [warpRaster,src,dst,map,load32,selectionWeight] if (!warpRaster(src,dst,map) ||
        load32(dst,4*22)!=96*16842752 || load32(dst,4*23)!=128*16777216+96*65536+32*256 ||
        load32(map,18)%256 || load32(map,22)%256!=96 || load32(map,23)%256!=128 ||
        load32(map,25)%256!=96 || selectionWeight(2,1)!=64) { [] return 2024; }
    [abiCall,symbol,src] abiCall(symbol("memset"),src,0,1024,0,0,0,0);
    [] return 0;
}

// An unselected blue ellipse corner must stay in place even where it
// would have been a bilinear neighbor. A selected transparent pixel
// carries a nonzero coverage sample without covering destination paint.
unverified proc pixelWarpEllipse(src,dst,map) uses [selectEllipse,pixelWarpBox,warp,store32,warpRaster,load32] {
    [selectEllipse] if (!selectEllipse(0,0,4,4)) { [] return 2030; }
    [pixelWarpBox] pixelWarpBox(0,0,5,5);
    [store32,src] store32(src,0,4278190335);
    [store32,src] store32(src,4,4294901760);
    [store32,src] store32(src,4*11,4278255360);
    [warp] warp[5] = 22;
    [warp] warp[10] = 1;
    [warpRaster,src,dst,map,load32] if (!warpRaster(src,dst,map) || load32(dst,0)!=4278190335 ||
        load32(dst,4) || load32(dst,4*8) || load32(dst,4*9)!=2155872256 ||
        load32(dst,4*11)!=4278255360 || load32(map,8)%256 || load32(map,9)%256!=128 ||
        load32(map,11)%256!=255) { [] return 2031; }
    [] return 0;
}

unverified proc pixelWarpRamp(src,dst,map) uses [memAlloc,maskByte,store32,applyMask,pixelWarpBox,warpRaster,abiCall,symbol,warp,load32] {
    [memAlloc] var coverageRamp = memAlloc(260);
    [coverageRamp] if (!coverageRamp) { [] return 2040; }
    [] var i = 0;
    [i] while (i<256) {
        [maskByte,coverageRamp,i] maskByte(coverageRamp,i,i);
        [i] var alpha = (97*i)%256;
        [store32,src,i,alpha] store32(src,4*i,alpha*16777216+(alpha/2)*65536+(alpha/3)*256+alpha);
        [i] i = i+1;
    }
    [applyMask,coverageRamp] if (!applyMask(coverageRamp,0)) { [] return 2041; }
    [pixelWarpBox] pixelWarpBox(0,0,16,16);
    // Compare both the translation path and a full bilinear resample
    // equivalent to identity. The selection covers all 256 byte values.
    [] i = 0;
    [i] while (i<2) {
        [warp,i] warp[9] = 180*i;
        [warp,i] warp[10] = i;
        [warp,i] warp[11] = i;
        [warp,i] warp[12] = i;
        [warpRaster,src,dst,map,abiCall,symbol,coverageRamp] if (!warpRaster(src,dst,map) ||
            abiCall(symbol("memcmp"),src,dst,1024,0,0,0,0) ||
            abiCall(symbol("memcmp"),map,coverageRamp,256,0,0,0,0)) { [] return 2042; }
        [i] i = i+1;
    }
    [warp] warp[5] = 30;
    [warp] warp[6] = 13;
    [warp] warp[7] = 21;
    [warp] warp[9] = 27;
    [warpRaster,src,dst,map] if (!warpRaster(src,dst,map)) { [] return 2043; }
    [] i = 0;
    [i] while (i<256) {
        [load32,dst,i] var bgra = load32(dst,4*i);
        [bgra] var a = bgra/16777216;
        [bgra,a] if (bgra%256>a || bgra/256%256>a || bgra/65536%256>a) { [] return 2044; }
        [i] i = i+1;
    }
    [] return 0;
}

// Compare the fast overlapping row copies against a pixel-by-pixel
// cut and source-over for every horizontal and vertical displacement,
// including clipped destinations and empty ellipse corners.
unverified proc pixelWarpSlide(src,dst,map,ellipse) uses [selectMarquee,pixelWarpBox,warp,warpRaster,selectionWeight,load32,transparentOver,memAlloc,maskByte,applyMask] {
    [ellipse] if (ellipse<2) {
        [selectMarquee,ellipse] if (!selectMarquee(2,3,14,13,ellipse)) { [] return 2050; }
    } else {
        // Both four-byte mask optimizations must respect holes,
        // partially covered rows and off-canvas clipping.
        [memAlloc] var region = memAlloc(260);
        [region] if (!region) { [] return 2053; }
        [] var p = 3*16+2;
        [p] while (p<=13*16+14) {
            [p] var keep = p%16>=2 && p%16<=14 && (p/16!=8 || p%16<5 || p%16>10);
            [maskByte,region,p,keep] maskByte(region,p,keep ? 255 : 0);
            [p] p = p+1;
        }
        [applyMask,region] if (!applyMask(region,0)) { [] return 2054; }
    }
    [pixelWarpBox] pixelWarpBox(2,3,13,11);
    [] var dy = -16;
    [dy] while (dy<=16) {
        [warp,dy] warp[6] = 17+2*dy;
        [] var dx = -16;
        [dx] while (dx<=16) {
            [warp,dx] warp[5] = 17+2*dx;
            [warpRaster,src,dst,map] if (!warpRaster(src,dst,map)) { [] return 2051; }
            [] var i = 0;
            [i] while (i<256) {
                [selectionWeight,i,load32,src] var expected = selectionWeight(i%16,i/16) ? 0 : load32(src,4*i);
                [selectionWeight,i,dx,dy] var cover = selectionWeight(i%16-dx,i/16-dy);
                [cover] if (cover) {
                    [transparentOver,expected,load32,src,i,dx,dy] expected = transparentOver(expected,
                        load32(src,4*(i-dx-dy*16)),25500,0);
                }
                [load32,dst,i,expected,map,cover] if (load32(dst,4*i)!=expected ||
                    load32(map,i)%256!=cover) { [] return 2052; }
                [i] i = i+1;
            }
            [dx] dx = dx+1;
        }
        [dy] dy = dy+1;
    }
    [] return 0;
}

unverified proc testWarpPixels() uses [resetSelection,setExtent,restoreExtent,memAlloc,store32,load32,pixelWarpPlane,pixelWarpFeather,pixelWarpEllipse,pixelWarpRamp,pixelWarpSlide,warp,memFree] {
    [resetSelection] resetSelection();
    [setExtent] var old = setExtent(16,16);
    [memAlloc] var src = memAlloc(1024);
    [memAlloc] var dst = memAlloc(1028);
    [memAlloc] var map = memAlloc(260);
    [src,dst,map] var status = src && dst && map ? 0 : 2010;
    [status] if (!status) {
        [store32,dst] store32(dst,1024,138920);
        [pixelWarpPlane,src,dst,map] status = pixelWarpPlane(src,dst,map);
    }
    [status] if (!status) { [pixelWarpFeather,src,dst,map] status = pixelWarpFeather(src,dst,map); }
    [status] if (!status) { [pixelWarpEllipse,src,dst,map] status = pixelWarpEllipse(src,dst,map); }
    [status] if (!status) { [pixelWarpRamp,src,dst,map] status = pixelWarpRamp(src,dst,map); }
    [status] if (!status) { [pixelWarpSlide,src,dst,map] status = pixelWarpSlide(src,dst,map,0); }
    [status] if (!status) { [pixelWarpSlide,src,dst,map] status = pixelWarpSlide(src,dst,map,1); }
    [status] if (!status) { [pixelWarpSlide,src,dst,map] status = pixelWarpSlide(src,dst,map,2); }
    [status,load32,dst,map] if (!status && (load32(dst,1024)!=138920 || load32(map,256))) { [] status = 2045; }
    [resetSelection] resetSelection();
    [warp] warp[0] = 0;
    [restoreExtent,old] restoreExtent(old);
    [memFree,src] memFree(src);
    [memFree,dst] memFree(dst);
    [memFree,map] memFree(map);
    [status] return status;
}
