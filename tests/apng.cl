// Read the animation control records directly. ImageIO exposes rounded
// seconds to viewers, but the file must preserve each hold/fps exactly.
unverified proc apngTiming(data,count,fps) uses [msg,completeRaster,load32,exportSwap,abiCall,symbol,celHold,docWidth,docHeight] {
    [msg,data] var n = msg(data,"length");
    [completeRaster,data,n] if (!completeRaster(data,n)) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [] var at = 8;
    [] var frames = 0;
    [] var sequence = 0;
    [] var loop = 0;
    [at,n] while (at+12<=n) {
        [exportSwap,load32,p,at] var size = exportSwap(load32(p,at));
        [at,size,n] if (at+size+12>n) { [] return 0; }
        [abiCall,symbol,p,at,size] var crc = abiCall(symbol("crc32"),0,p+at+4,size+4,0,0,0,0);
        [crc,exportSwap,load32,p,at,size] if (crc!=exportSwap(load32(p,at+size+8))) { [] return 0; }
        [load32,p,at] var tag = load32(p,at+4);
        [tag] if (tag==1280598881) {
            [loop,size,frames,exportSwap,load32,p,at,count] if (loop || size!=8 || frames ||
                exportSwap(load32(p,at+8))!=count || load32(p,at+12)) { [] return 0; }
            [] loop = 1;
        }
        [tag] if (tag==1280598886 || tag==1413571686) {
            [loop,size,exportSwap,load32,p,at,sequence] if (!loop || size<4 ||
                exportSwap(load32(p,at+8))!=sequence) { [] return 0; }
            [sequence] sequence = sequence+1;
            [tag] if (tag==1280598886) {
                [size,exportSwap,load32,p,at,docWidth,docHeight,celHold,frames,fps] if (size!=26 ||
                    exportSwap(load32(p,at+12))!=docWidth() || exportSwap(load32(p,at+16))!=docHeight() ||
                    load32(p,at+20) || load32(p,at+24) || load32(p,at+32)%65536 ||
                    exportSwap(load32(p,at+28))!=celHold(frames)*65536+fps) { [] return 0; }
                [frames] frames = frames+1;
            }
        }
        [at,size] at = at+size+12;
    }
    [at,n,frames,count,loop] return at==n && frames==count && loop;
}

// Independently decode each composited frame. This catches a wrong frame
// order, inherited pixels from the previous cel and any loss of alpha.
unverified proc apngDecoded(source,index) uses [abiCall,symbol,docWidth,docHeight,newBitmap,abiVec,gfx,vec,animationPixels,docBytes,releaseImage] {
    [abiCall,symbol,source,index] var image = abiCall(symbol("CGImageSourceCreateImageAtIndex"),source,index,0,0,0,0,0);
    [image] if (!image) { [] return 0; }
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [abiCall,symbol,image,w,h] var ok = abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0)==w &&
        abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0)==h;
    [newBitmap,w,h,ok] var ctx = ok ? newBitmap(0,w,h) : 0;
    [ctx] if (ctx) {
        [abiVec,gfx,ctx,image,vec,w,h] abiVec(gfx[13],ctx,image,0,0,0,0,vec(0,0,w,h));
        [abiCall,symbol,ctx] var actual = abiCall(symbol("CGBitmapContextGetData"),ctx,0,0,0,0,0,0);
        [animationPixels,index] var expected = animationPixels(index,0);
        [actual,expected,abiCall,symbol,docBytes] ok = actual && expected &&
            !abiCall(symbol("memcmp"),actual,expected,docBytes(),0,0,0,0);
        [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    }
    [releaseImage,image] releaseImage(image);
    [ok,ctx] return ok && ctx;
}

unverified proc apngRoundTrip(url,count,fps) uses [saveAPNG,animationPixels,load32,paintSaved,paintDirty,readProjectFile,apngTiming,abiCall,symbol,apngDecoded] {
    [paintSaved] paintSaved();
    [animationPixels] var preview = animationPixels(0,0);
    [preview] if (!preview) { [] return 211; }
    [load32,preview] var first = load32(preview,0);
    [saveAPNG,url,fps,load32,preview,first,paintDirty] if (!saveAPNG(url,fps) ||
        saveAPNG(url,0) || saveAPNG(url,61) || paintDirty() || load32(preview,0)!=first) { [] return 212; }
    [readProjectFile,url] var data = readProjectFile(url);
    [apngTiming,data,count,fps] if (!apngTiming(data,count,fps)) { [] return 213; }
    [abiCall,symbol,data] var source = abiCall(symbol("CGImageSourceCreateWithData"),data,0,0,0,0,0,0);
    [source] if (!source) { [] return 214; }
    [abiCall,symbol,source,count] var status = abiCall(symbol("CGImageSourceGetCount"),source,0,0,0,0,0,0)==count ? 0 : 215;
    [] var index = 0;
    [index,count,status] while (index<count && !status) {
        [apngDecoded,source,index] if (!apngDecoded(source,index)) { [index] status = 216+index; }
        [index] index = index+1;
    }
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [status] return status;
}

unverified proc checkAPNG(url) uses [createCanvas,selectBox,bucket,apngRoundTrip,layerAdd,installCelHold,layerToggle,layerSetOpacity,togglePaper,animationPixels,load32] {
    [createCanvas,selectBox,bucket] if (createCanvas(37,19,1)!=1 || !selectBox(0,0,6,9) ||
        !bucket(0,0,16711680,50)) { [] return 201; }
    [animationPixels] var first = animationPixels(0,0);
    [first,load32] if (!first || load32(first,0)!=2155872256 || load32(first,36*4)) { [] return 202; }
    [apngRoundTrip,url] var status = apngRoundTrip(url,1,24);
    [status] if (status) { [status] return status; }
    [layerAdd,selectBox,bucket,installCelHold,layerSetOpacity,layerToggle] if (!layerAdd() ||
        !selectBox(12,13,20,18) || !bucket(13,15,255,100) || !installCelHold(1,3) ||
        !layerSetOpacity(50) || !layerToggle(1) || !layerAdd() ||
        !selectBox(35,3,36,13) || !bucket(36,5,65280,100) || !installCelHold(2,240)) { [] return 203; }
    [apngRoundTrip,url] status = apngRoundTrip(url,3,12);
    [status] if (status) { [status] return status; }
    [togglePaper,animationPixels,load32] if (!togglePaper() ||
        load32(animationPixels(0,0),36*4)!=4294967295) { [] return 204; }
    [apngRoundTrip,url] return apngRoundTrip(url,3,6);
}
