// Only the canvas renderer is needed by this headless test.
unverified proc drawUI(w,h) uses [] { [] return 0; }

unverified proc rasterFixture(raw) uses [store32] {
    // Red above green. Leave the upper right quadrant transparent.
    [] var i = 0;
    [i] while (i<10000) {
        [store32,raw,i] store32(raw,i*4,i>=5000 ? 4278255360 : i%100<50 ? 4294901760 : 0);
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc checkRasterFiles(pngURL,jpgURL,raw,dst) uses [rasterFixture,snapshot,releaseImage,savePNG,loadURL,load32,saveJpeg,readRaster,msg,msg2,classOf,copyMem,abiCall,symbol] {
    [rasterFixture,raw] rasterFixture(raw);
    [snapshot,raw] var square = snapshot(raw,100,100);
    [square,savePNG,pngURL] if (!square || !savePNG(square,pngURL)) { [] return 2; }
    [releaseImage,square] releaseImage(square);
    [loadURL,pngURL,dst] if (!loadURL(dst,pngURL)) { [] return 3; }
    // Centered 800 x 800. White left and right borders, white in place
    // of transparent pixels, no upside-down image or swapped channels.
    [load32,dst] if (load32(dst,4*(200*1200+199))!=4294967295 ||
        load32(dst,4*(200*1200+300))!=4294901760 ||
        load32(dst,4*(200*1200+900))!=4294967295 ||
        load32(dst,4*(600*1200+900))!=4278255360 ||
        load32(dst,4*(600*1200+1000))!=4294967295) { [] return 4; }
    [snapshot,dst] var full = snapshot(dst,1200,800);
    [full,saveJpeg,jpgURL] if (!full || !saveJpeg(full,jpgURL)) { [] return 5; }
    [releaseImage,full] releaseImage(full);
    [readRaster,jpgURL] var jpeg = readRaster(jpgURL);
    [jpeg,msg,load32] if (!jpeg || load32(msg(jpeg,"bytes"),0)%65536!=55551) { [] return 6; }
    [loadURL,jpgURL,dst] if (!loadURL(dst,jpgURL)) { [] return 7; }
    [load32,dst] var red = load32(dst,4*(200*1200+300));
    [red] if (red/65536%256<240 || red/256%256>15 || red%256>15) { [] return 8; }
    // A truncated image or invalid URL must leave every pixel intact.
    [copyMem,raw,dst] copyMem(raw,dst,3840000);
    // Remove just the EOI. ImageIO can otherwise report a complete decode.
    [msg2,classOf,msg,jpeg] var bad = msg2(classOf("NSData"),"dataWithBytes:length:",msg(jpeg,"bytes"),msg(jpeg,"length")-2);
    [msg2,bad,jpgURL] if (!msg2(bad,"writeToURL:atomically:",jpgURL,1)) { [] return 9; }
    [loadURL,dst,jpgURL] if (loadURL(dst,jpgURL) || loadURL(dst,0)) { [] return 10; }
    [abiCall,symbol,dst,raw] if (abiCall(symbol("memcmp"),dst,raw,3840000,0,0,0,0)) { [] return 11; }
    [] return 0;
}

// The orientation-preserving decoder and fit path must keep a long
// thin image at its native size, including its very last sample.
unverified proc importLongEdge(url,raw,dst,w,h) uses [setExtent,store32,snapshot,savePNG,releaseImage,loadURL,load32,restoreExtent] {
    [setExtent,w,h] var old = setExtent(w,h);
    [old] if (!old) { [] return 0; }
    [w,h] var end = 4*(w*h-1);
    [store32,raw] store32(raw,0,4294901760);
    [store32,raw,end] store32(raw,end,4278255360);
    [snapshot,raw,w,h] var image = snapshot(raw,w,h);
    [image,savePNG,url] var saved = image && savePNG(image,url);
    [image] if (image) { [releaseImage,image] releaseImage(image); }
    [saved,loadURL,dst,url,load32,end] var ok = saved && loadURL(dst,url) &&
        load32(dst,0)==4294901760 && load32(dst,end)==4278255360;
    [restoreExtent,old] restoreExtent(old);
    [ok] return ok;
}

unverified proc testImport() uses [importLongEdge,cocoaInit,msg,msg1,msg2,classOf,graphicsInit,memAlloc,memFree,ns,checkRasterFiles,put] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit] if (!graphicsInit()) { [] return 1; }
    [memAlloc] var raw = memAlloc(7680000);
    [raw] if (!raw) { [] return 1; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var rootURL = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,rootURL,ns] var pngURL = msg1(rootURL,"URLByAppendingPathExtension:",ns("png"));
    [msg1,rootURL,ns] var jpgURL = msg1(rootURL,"URLByAppendingPathExtension:",ns("jpg"));
    [checkRasterFiles,pngURL,jpgURL,raw] var status = checkRasterFiles(pngURL,jpgURL,raw,raw+3840000);
    [status,importLongEdge,pngURL,raw] if (!status && (!importLongEdge(pngURL,raw,raw+3840000,7680,17) ||
        !importLongEdge(pngURL,raw,raw+3840000,17,7680))) { [] status = 12; }
    [msg2,manager,pngURL] msg2(manager,"removeItemAtURL:error:",pngURL,0);
    [msg2,manager,jpgURL] msg2(manager,"removeItemAtURL:error:",jpgURL,0);
    [memFree,raw] memFree(raw);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("PNG and JPEG round trips OK\n"); }
    [status] return status;
}
