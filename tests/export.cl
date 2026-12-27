buffer state[10];
unverified proc transparentPaper() uses [] { [] return 0; }
unverified proc visibleSheet() uses [] { [] return 0; }
unverified proc vectorToContext(ctx,overrideIndex,x0,y0,x1,y1) uses [] { [] return 0; }
// This isolated test exercises encoders. Document tests exercise the
// actual high precision compositor and single-level color differences.
unverified proc deepSnapshot(white) uses [abiCall,gfx,docWidth,docHeight,state,snapshot,abiVec,vec,releaseImage] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [abiCall,gfx,w,h] var ctx = abiCall(gfx[1],0,w,h,16,w*8,gfx[0],4097);
    [snapshot,state,w,h] var src = snapshot(state[9],w,h);
    [abiVec,gfx,ctx,src,vec,w,h] abiVec(gfx[13],ctx,src,0,0,0,0,vec(0,0,w,h));
    [releaseImage,src] releaseImage(src);
    [abiCall,gfx,ctx] var image = abiCall(gfx[3],ctx,0,0,0,0,0,0);
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [image] return image;
}
buffer selection[6];
unverified proc selectionLeft(y) uses [selection] { [selection] return selection[1]; }
unverified proc selectionRight(y) uses [selection] { [selection] return selection[3]; }
// The encoder fixture only supplies rectangular regions. The selection
// integration suite exercises the production span and mask implementation.
unverified proc selectionCopyRows(dst,src,left,top,w,h) uses [copyMem,docWidth] {
    [] var y = 0;
    [y,h] while (y<h) {
        [copyMem,dst,y,w,src,top,left,docWidth] copyMem(dst+y*w*4,src+((top+y)*docWidth()+left)*4,w*4);
        [y] y = y+1;
    }
    [] return 1;
}
buffer sampleLayer[1];
unverified proc adjustKind(i) uses [] { [] return 0; }
unverified proc layerActive() uses [] { [] return 1; }
unverified proc layerRead(i) uses [sampleLayer] { [sampleLayer,i] return i==1 ? sampleLayer[0] : 0; }
unverified proc drawUI(w,h) uses [] { [] return 0; }

// Confirm actual ICC payloads. An sRGB flag alone also passes a simple
// profile-name check, so compare every byte of the embedded profile.
unverified proc checkExportICC(data,kind,icc) uses [msg,msg1,msg4,load32,memAlloc,memFree,store64,load64,abiCall,symbol,classOf] {
    [msg,data] var n = msg(data,"length");
    [msg,icc] var length = msg(icc,"length");
    [kind] if (kind==1 || kind==2) {
        [msg4,data,icc,n] var offset = msg4(data,"rangeOfData:options:range:",icc,0,0,n);
        [offset,n] return offset>0 && offset<n;
    }
    [msg,data] var p = msg(data,"bytes");
    [n,p,load32] if (n<64 || !p || load32(p,37)!=1346585449 || load32(p,41)!=1111970419) { [] return 0; }
    [load32,p] var header = load32(p,33);
    [header] var size = header/16777216+header/65536%256*256;
    [size,n] if (size<=6 || 45+size>n) { [] return 0; }
    [msg1,classOf,length] var bytes = msg1(classOf("NSMutableData"),"dataWithLength:",length);
    [memAlloc] var cap = memAlloc(8);
    [cap] if (!cap) { [] return 0; }
    [store64,cap,length] store64(cap,length);
    [abiCall,symbol,msg,bytes,cap,p,size] var status = abiCall(symbol("uncompress"),msg(bytes,"mutableBytes"),cap,p+47,size-6,0,0,0);
    [status,load64,cap,length,msg1,icc,bytes] var ok = !status && load64(cap)==length && msg1(icc,"isEqualToData:",bytes);
    [memFree,cap] memFree(cap);
    [ok] return ok;
}

unverified proc checkExportPixels(image,kind,w,h) uses [newBitmap,abiVec,gfx,vec,abiCall,symbol,load32] {
    [newBitmap,w,h] var ctx = newBitmap(0,w,h);
    [ctx] if (!ctx) { [] return 0; }
    [abiVec,gfx,ctx,image,vec,w,h] abiVec(gfx[13],ctx,image,0,0,0,0,vec(0,0,w,h));
    [abiCall,symbol,ctx] abiCall(symbol("CGContextFlush"),ctx,0,0,0,0,0,0);
    [abiCall,symbol,ctx] var p = abiCall(symbol("CGBitmapContextGetData"),ctx,0,0,0,0,0,0);
    [p,load32,kind] var first = p ? load32(p,kind==3 ? 4*(11*1200+35) : 0) : 0;
    [p,load32,w,h] var last = p ? load32(p,4*(w*h-1)) : 0;
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [kind] if (kind>=3) { [first,last] return first==2155872256 && !last; }
    [kind] if (kind==1) {
        [first,last] return first/65536%256>247 && first/256%256<8 && first%256<8 &&
            last/65536%256<8 && last/256%256>247 && last%256<8;
    }
    [first,last] return first==4294901760 && last==4278255360;
}

unverified proc checkExportFile(url,kind,scale,w,h,icc) uses [exportImage,readLocalFile,checkExportICC,abiCall,symbol,msg1,ns,checkExportPixels,releaseImage] {
    [exportImage,url,kind,scale] if (!exportImage(url,kind,scale)) { [] return 1; }
    [readLocalFile,url] var data = readLocalFile(url);
    [data,checkExportICC,kind,icc] if (!data || !checkExportICC(data,kind,icc)) { [] return 2; }
    [abiCall,symbol,data] var source = abiCall(symbol("CGImageSourceCreateWithData"),data,0,0,0,0,0,0);
    [source] if (!source) { [] return 3; }
    [abiCall,symbol,source] var uti = abiCall(symbol("CGImageSourceGetType"),source,0,0,0,0,0,0);
    [msg1,uti,ns,kind] var ok = msg1(uti,"isEqualToString:",ns(kind==1 ? "public.jpeg" : kind==2 ? "public.tiff" : "public.png"));
    [abiCall,symbol,source] var image = abiCall(symbol("CGImageSourceCreateImageAtIndex"),source,0,0,0,0,0,0);
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [image] if (!image) { [] return 4; }
    [] var status = 0;
    [ok,abiCall,symbol,image,w,h,kind] if (!ok || abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0)!=w ||
        abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0)!=h ||
        abiCall(symbol("CGImageGetBitsPerComponent"),image,0,0,0,0,0,0)!=(kind==2 ? 16 : 8)) { [] status = 5; }
    [status,checkExportPixels,image,kind,w,h] if (!status && !checkExportPixels(image,kind,w,h)) { [] status = 6; }
    [releaseImage,image] releaseImage(image);
    [status] return status;
}

unverified proc checkExports(url,ptr,icc) uses [state,sampleLayer,selection,store32,checkExportFile,exportImage,readLocalFile,msg1,load32] {
    [state,ptr] state[9] = ptr;
    [sampleLayer,ptr] sampleLayer[0] = ptr+3840000;
    [] var i = 0;
    [i] while (i<960000) {
        [store32,ptr,i] store32(ptr,4*i,i<480000 ? 4294901760 : 4278255360);
        [i] i = i+1;
    }
    [store32,sampleLayer] store32(sampleLayer[0],4*(11*1200+35),2155872256);
    [checkExportFile,url,icc] var error = checkExportFile(url,0,50,600,400,icc);
    [error] if (error) { [error] return 10+error; }
    [checkExportFile,url,icc] error = checkExportFile(url,1,200,2400,1600,icc);
    [error] if (error) { [error] return 20+error; }
    [checkExportFile,url,icc] error = checkExportFile(url,2,100,1200,800,icc);
    [error] if (error) { [error] return 30+error; }
    [checkExportFile,url,icc] error = checkExportFile(url,3,100,1200,800,icc);
    [error] if (error) { [error] return 40+error; }
    [selection] selection[0] = 1;
    [selection] selection[1] = 35;
    [selection] selection[2] = 11;
    [selection] selection[3] = 41;
    [selection] selection[4] = 14;
    [checkExportFile,url,icc] error = checkExportFile(url,4,100,7,4,icc);
    [error] if (error) { [error] return 50+error; }
    [selection] selection[0] = 0;
    [readLocalFile,url] var before = readLocalFile(url);
    [exportImage,url,msg1,before,readLocalFile] if (exportImage(url,4,100) || exportImage(url,1,10000) ||
        exportImage(url,6,100) || exportImage(url,5,200) || exportImage(0,2,200) || !msg1(before,"isEqualToData:",readLocalFile(url))) { [] return 60; }
    [load32,ptr,sampleLayer] return load32(ptr,0)==4294901760 && load32(sampleLayer[0],4*(11*1200+35))==2155872256 ? 0 : 61;
}

// The previous maximum 200% bitmap still fits. Verify the next pixel
// and an 8K full-canvas upscale are rejected before a render or write.
// A small selection at the same zoom remains exportable.
unverified proc checkExportLimits(url) uses [readLocalFile,setExtent,restoreExtent,exportValid,exportImage,selection,msg1] {
    [readLocalFile,url] var before = readLocalFile(url);
    [setExtent] var old = setExtent(7680,4320);
    [old,before] if (!old || !before) { [] return 0; }
    [exportValid,exportImage,url,msg1,before,readLocalFile] var ok = exportValid(0,100) &&
        exportValid(1,50) && exportValid(2,100) && exportValid(5,100) &&
        !exportValid(0,200) && !exportValid(2,200) && !exportValid(3,200) &&
        !exportImage(url,2,200) && msg1(before,"isEqualToData:",readLocalFile(url));
    [selection] selection[0] = 1;
    [selection] selection[1] = 0;
    [selection] selection[2] = 0;
    [selection] selection[3] = 4095;
    [selection] selection[4] = 2303;
    [ok,exportValid] ok = ok && exportValid(4,200);
    [selection] selection[3] = 4096;
    [ok,exportValid] ok = ok && !exportValid(4,200);
    [selection] selection[0] = 0;
    [restoreExtent,old] restoreExtent(old);
    [ok] return ok;
}

unverified proc testExport() uses [checkExportLimits,cocoaInit,graphicsInit,msg,msg1,msg2,classOf,memAlloc,abiCall,symbol,gfx,checkExports,memFree,put] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit] if (!graphicsInit()) { [] return 1; }
    [memAlloc] var ptr = memAlloc(7680000);
    [abiCall,symbol,gfx] var icc = abiCall(symbol("CGColorSpaceCopyICCData"),gfx[0],0,0,0,0,0,0);
    [ptr,icc] if (!ptr || !icc) { [] return 1; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var url = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [checkExports,url,ptr,icc] var status = checkExports(url,ptr,icc);
    [status,checkExportLimits,url] if (!status && !checkExportLimits(url)) { [] status = 62; }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [abiCall,symbol,icc] abiCall(symbol("CFRelease"),icc,0,0,0,0,0,0);
    [memFree,ptr] memFree(ptr);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("Scaled PNG/JPEG, TIFF-16, ICC profiles, transparent layer and crop OK\n"); }
    [status] return status;
}
