// Import a flattened, orientation-correct image into independent storage.
// Never decode into the live canvas.
unverified proc saveJpeg(image,url) uses [saveBitmap] {
    [saveBitmap,image,url] return saveBitmap(image,url,1);
}

unverified proc saveJpegPanel(image) uses [saveBitmapPanel] {
    [saveBitmapPanel,image] return saveBitmapPanel(image,1);
}

// ImageIO can report success for a truncated JPEG after decoding just
// the available scanlines. Require a complete standalone raster file.
// The unaligned words below are little-endian on Apple Silicon.
unverified proc completeRaster(contents,bytes) uses [msg,load32] {
    [bytes] if (bytes<12) { [] return 0; }
    [msg,contents] var p = msg(contents,"bytes");
    [p] if (!p) { [] return 0; }
    // JPEG SOI (FF D8) and EOI (FF D9).
    [load32,p] if (load32(p,0)%65536==55551) {
        [load32,p,bytes] return load32(p,bytes-4)/65536==55807;
    }
    // PNG signature, followed at EOF by an empty IEND chunk and its CRC.
    [load32,p,bytes] return load32(p,0)==1196314761 && load32(p,4)==169478669 &&
        load32(p,bytes-12)==0 && load32(p,bytes-8)==1145980233 && load32(p,bytes-4)==2187346606;
}

// Check a regular file's size before reading. Bound the actual read too,
// and reject the result if the file grew or shrank under us.
unverified proc readBoundedFile(url,limit) uses [msg,msg1,msg2,classOf,load64,symbol] {
    [url,msg] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg2,manager,msg,url] var attrs = msg2(manager,"attributesOfItemAtPath:error:",msg(url,"path"),0);
    [attrs,msg,msg1,load64,symbol] if (!attrs ||
        !msg1(msg(attrs,"fileType"),"isEqualToString:",load64(symbol("NSFileTypeRegular")))) { [] return 0; }
    [msg,attrs] var bytes = msg(attrs,"fileSize");
    [bytes,limit] if (bytes<8 || bytes>limit) { [] return 0; }
    [msg2,classOf,url] var handle = msg2(classOf("NSFileHandle"),"fileHandleForReadingFromURL:error:",url,0);
    [handle] if (!handle) { [] return 0; }
    [msg2,handle,bytes] var contents = msg2(handle,"readDataUpToLength:error:",bytes+1,0);
    [msg1,handle] msg1(handle,"closeAndReturnError:",0);
    [msg,contents,bytes] return contents && msg(contents,"length")==bytes ? contents : 0;
}

unverified proc readLocalFile(url) uses [readBoundedFile] {
    [readBoundedFile,url] return readBoundedFile(url,67108864);
}
unverified proc readProjectFile(url) uses [readBoundedFile] {
    [readBoundedFile,url] return readBoundedFile(url,335544320);
}

unverified proc readRaster(url) uses [readLocalFile,msg,completeRaster] {
    [readLocalFile,url] var contents = readLocalFile(url);
    [msg,contents,completeRaster] return contents && completeRaster(contents,msg(contents,"length")) ? contents : 0;
}

// ImageIO determines the actual format. Check source dimensions before
// decode, even when requesting only a thumbnail. Reject animated images.
unverified proc rasterDimensions(source) uses [abiCall,symbol,ns,msg,msg1,load64] {
    [abiCall,symbol,source] var uti = abiCall(symbol("CGImageSourceGetType"),source,0,0,0,0,0,0);
    [msg1,uti,ns] if (!uti || (!msg1(uti,"isEqualToString:",ns("public.png")) &&
        !msg1(uti,"isEqualToString:",ns("public.jpeg")))) { [] return 0; }
    [abiCall,symbol,source] if (abiCall(symbol("CGImageSourceGetCount"),source,0,0,0,0,0,0)!=1) { [] return 0; }
    [abiCall,symbol,source] var props = abiCall(symbol("CGImageSourceCopyPropertiesAtIndex"),source,0,0,0,0,0,0);
    [props] if (!props) { [] return 0; }
    [msg,msg1,props,load64,symbol] var width = msg(msg1(props,"objectForKey:",load64(symbol("kCGImagePropertyPixelWidth"))),"integerValue");
    [msg,msg1,props,load64,symbol] var height = msg(msg1(props,"objectForKey:",load64(symbol("kCGImagePropertyPixelHeight"))),"integerValue");
    [abiCall,symbol,props] abiCall(symbol("CFRelease"),props,0,0,0,0,0,0);
    [width,height] return width>0 && height>0 && width<=16384 && height<=16384 && width*height<=48000000 ?
        width*32768+height : 0;
}

unverified proc rasterThumbnail(source) uses [rasterDimensions,scaledRaster,docWidth,docHeight] {
    [rasterDimensions,source] if (!rasterDimensions(source)) { [] return 0; }
    [scaledRaster,source,docWidth,docHeight] return scaledRaster(source,docWidth()>docHeight() ? docWidth() : docHeight());
}

unverified proc scaledRaster(source,limit) uses [msg,classOf,msg1,msg2,load64,symbol,abiCall,releaseImage] {
    [msg,classOf] var options = msg(classOf("NSMutableDictionary"),"dictionary");
    [load64,symbol] var enabled = load64(symbol("kCFBooleanTrue"));
    [msg1,classOf,limit] var longest = msg1(classOf("NSNumber"),"numberWithInteger:",limit);
    [msg2,options,enabled,load64,symbol] msg2(options,"setObject:forKey:",enabled,load64(symbol("kCGImageSourceCreateThumbnailFromImageAlways")));
    [msg2,options,enabled,load64,symbol] msg2(options,"setObject:forKey:",enabled,load64(symbol("kCGImageSourceCreateThumbnailWithTransform")));
    [msg2,options,enabled,load64,symbol] msg2(options,"setObject:forKey:",enabled,load64(symbol("kCGImageSourceShouldCacheImmediately")));
    [msg2,options,longest,load64,symbol] msg2(options,"setObject:forKey:",longest,load64(symbol("kCGImageSourceThumbnailMaxPixelSize")));
    [abiCall,symbol,source,options] var image = abiCall(symbol("CGImageSourceCreateThumbnailAtIndex"),source,0,options,0,0,0,0);
    [image,abiCall,symbol,source] if (image && abiCall(symbol("CGImageSourceGetStatusAtIndex"),source,0,0,0,0,0,0)!=0) {
        [releaseImage,image] releaseImage(image);
        [] return 0;
    }
    [image] return image;
}

// Render on white at the largest aspect-preserving scale that fits.
// Delay the single write to dst until after rendering has completed.
unverified proc fitRaster(dst,image) uses [placeRaster] {
    [placeRaster,dst,image] return placeRaster(dst,image,1);
}

unverified proc placeRaster(dst,image,white) uses [abiCall,abiVec,symbol,newBitmap,gfx,vec,rgba,copyMem,docWidth,docHeight,docBytes] {
    [abiCall,symbol,image] var w = abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0);
    [abiCall,symbol,image] var h = abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0);
    [w,h] if (w<1 || h<1 || w>4096 || h>4096) { [] return 0; }
    [w,h,docWidth,docHeight] var wideImage = w*docHeight()>=h*docWidth();
    [wideImage,w,h,docWidth,docHeight] var width = wideImage ? docWidth() : (w*docHeight()+h/2)/h;
    [wideImage,w,h,docWidth,docHeight] var height = wideImage ? (h*docWidth()+w/2)/w : docHeight();
    [width] if (!width) { [] width = 1; }
    [height] if (!height) { [] height = 1; }
    [newBitmap,docWidth,docHeight] var ctx = newBitmap(0,docWidth(),docHeight());
    [ctx] if (!ctx) { [] return 0; }
    [white] if (white) {
        [abiVec,gfx,ctx,rgba] abiVec(gfx[5],ctx,0,0,0,0,0,rgba(16777215));
        [abiVec,gfx,ctx,vec,docWidth,docHeight] abiVec(gfx[6],ctx,0,0,0,0,0,vec(0,0,docWidth(),docHeight()));
    } else {
        [abiVec,symbol,ctx,vec,docWidth,docHeight] abiVec(symbol("CGContextClearRect"),ctx,0,0,0,0,0,vec(0,0,docWidth(),docHeight()));
    }
    [abiVec,gfx,ctx,image,vec,width,height,docWidth,docHeight] abiVec(gfx[13],ctx,image,0,0,0,0,vec((docWidth()-width)/2,(docHeight()-height)/2,width,height));
    [abiCall,symbol,ctx] abiCall(symbol("CGContextFlush"),ctx,0,0,0,0,0,0);
    [abiCall,symbol,ctx] var pixels = abiCall(symbol("CGBitmapContextGetData"),ctx,0,0,0,0,0,0);
    [pixels] if (pixels) { [copyMem,dst,pixels,docBytes] copyMem(dst,pixels,docBytes()); }
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [pixels] return pixels!=0;
}

unverified proc loadURL(dst,url) uses [readRaster,abiCall,symbol,rasterThumbnail,fitRaster,releaseImage] {
    [dst] if (!dst) { [] return 0; }
    [readRaster,url] var contents = readRaster(url);
    [contents] if (!contents) { [] return 0; }
    [abiCall,symbol,contents] var source = abiCall(symbol("CGImageSourceCreateWithData"),contents,0,0,0,0,0,0);
    [source] if (!source) { [] return 0; }
    [rasterThumbnail,source] var image = rasterThumbnail(source);
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [image] if (!image) { [] return 0; }
    [fitRaster,dst,image] var ok = fitRaster(dst,image);
    [releaseImage,image] releaseImage(image);
    [ok] return ok;
}

unverified proc openPanel(dst) uses [msg,msg1,classOf,ns,loadURL,tr] {
    [dst] if (!dst) { [] return -1; }
    [msg,classOf] var panel = msg(classOf("NSOpenPanel"),"openPanel");
    [panel] if (!panel) { [] return -1; }
    [msg1,panel] msg1(panel,"setCanChooseDirectories:",0);
    [msg1,panel] msg1(panel,"setAllowsMultipleSelection:",0);
    [msg1,panel,ns,tr] msg1(panel,"setMessage:",ns(tr(
        "圖片會等比例置中於目前畫布，透明區域會填為白色。",
        "The image is scaled to fit and centered on the current canvas. Transparent areas are filled with white.")));
    [msg1,classOf,ns] var png = msg1(classOf("UTType"),"typeWithIdentifier:",ns("public.png"));
    [msg1,classOf,ns] var jpg = msg1(classOf("UTType"),"typeWithIdentifier:",ns("public.jpeg"));
    [msg,classOf] var allowed = msg(classOf("NSMutableArray"),"array");
    [png,jpg] if (png && jpg) {
        [msg1,allowed,png] msg1(allowed,"addObject:",png);
        [msg1,allowed,jpg] msg1(allowed,"addObject:",jpg);
        [msg1,panel,allowed] msg1(panel,"setAllowedContentTypes:",allowed);
    } else {
        [msg1,allowed,ns] msg1(allowed,"addObject:",ns("png"));
        [msg1,allowed,ns] msg1(allowed,"addObject:",ns("jpg"));
        [msg1,allowed,ns] msg1(allowed,"addObject:",ns("jpeg"));
        [msg1,panel,allowed] msg1(panel,"setAllowedFileTypes:",allowed);
    }
    [msg,panel] var response = msg(panel,"runModal");
    [response] if (response!=1) { [response] return response==0 ? 0 : -1; }
    [msg,panel,dst,loadURL] return loadURL(dst,msg(panel,"URL")) ? 1 : -1;
}
