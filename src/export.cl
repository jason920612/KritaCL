// Export kinds 0, 1 and 2 are the composite as PNG, JPEG and 16-bit TIFF.
// Kind 5 composites all visible layers in RGBA16 over transparent black.
// Kinds 3 and 4 export the active layer, preserving the original alpha
// independent of the visibility and opacity used when compositing it.
unverified proc exportValid(kind,scale) uses [exportFits,adjustKind,layerActive,selection,docWidth,docHeight] {
    [scale] if (scale!=50 && scale!=100 && scale!=200) { [] return 0; }
    [kind,adjustKind,layerActive] if ((kind==3 || kind==4) && adjustKind(layerActive())) { [] return 0; }
    [kind] if (kind==5) { [scale] return scale==100; }
    [kind] if (kind!=4) { [kind,scale,exportFits] return kind>=0 && kind<4 && exportFits(kind,scale); }
    [selection,docWidth,docHeight,exportFits,kind,scale] return selection[0] && selection[1]>=0 && selection[2]>=0 &&
        selection[3]>=selection[1] && selection[4]>=selection[2] && selection[3]<docWidth() && selection[4]<docHeight() && exportFits(kind,scale);
}

unverified proc exportSize(kind,scale,axis) uses [selection,docWidth,docHeight] {
    [kind,axis,selection,docWidth,docHeight] var n = kind==4 ? selection[axis+3]-selection[axis+1]+1 : axis ? docHeight() : docWidth();
    [n,scale] return (n*scale+50)/100;
}

// Preserve the previous maximum export size, including 200% crops.
// A 200% full 8K TIFF would require nearly 1 GiB for a single bitmap.
unverified proc exportFits(kind,scale) uses [exportSize] {
    [kind,scale,exportSize] return exportSize(kind,scale,0)*exportSize(kind,scale,1)<=37748736;
}

// Snapshot just the selected pixels. The zero-filled destination keeps
// holes, empty rows and excluded corners transparent through resampling.
unverified proc maskedImage(pixels) uses [exportSize,memAlloc,memFree,selectionCopyRows,selection,snapshot] {
    [exportSize] var w = exportSize(4,100,0);
    [exportSize] var h = exportSize(4,100,1);
    [memAlloc,w,h] var data = memAlloc(w*h*4);
    [data] if (!data) { [] return 0; }
    [selectionCopyRows,data,pixels,selection,w,h] selectionCopyRows(data,pixels,selection[1],selection[2],w,h);
    [snapshot,data,w,h] var result = snapshot(data,w,h);
    [memFree,data] memFree(data);
    [result] return result;
}

unverified proc exportSource(kind) uses [layerRead,layerActive,state,snapshot,abiVec,symbol,vec,selection,exportSize,releaseImage,docWidth,docHeight,maskedImage,deepSnapshot,transparentPaper] {
    [kind] if (kind==2 || kind==5) { [deepSnapshot,kind,transparentPaper] return deepSnapshot(kind==2 && !transparentPaper()); }
    [kind,layerRead,layerActive,state] var pixels = kind>=3 ? layerRead(layerActive()) : state[9];
    [pixels] if (!pixels) { [] return 0; }
    [kind,selection] if (kind==4 && selection[5]) { [maskedImage,pixels] return maskedImage(pixels); }
    [snapshot,pixels,docWidth,docHeight] var image = snapshot(pixels,docWidth(),docHeight());
    [kind,image] if (kind!=4 || !image) { [image] return image; }
    // The selection is inclusive, with its origin at the top left.
    [abiVec,symbol,image,vec,selection,exportSize] var crop = abiVec(symbol("CGImageCreateWithImageInRect"),image,0,0,0,0,0,
        vec(selection[1],selection[2],exportSize(4,100,0),exportSize(4,100,1)));
    [releaseImage,image] releaseImage(image);
    [crop] return crop;
}

// Resample the high-precision composite only if requested.
unverified proc exportRender(kind,scale) uses [exportValid,exportSource,exportSize,abiCall,gfx,newBitmap,symbol,abiVec,vec,releaseImage,visibleSheet,transparentPaper,rgba,vectorToContext,qvec,docWidth,docHeight] {
    [exportValid,kind,scale] if (!exportValid(kind,scale)) { [] return 0; }
    [exportSource,kind] var image = exportSource(kind);
    [kind,visibleSheet] var sheet = (kind<3 || kind==5) && visibleSheet();
    [kind,transparentPaper] var flatten = kind==1 && transparentPaper();
    [image,scale,sheet,flatten] if (!image || (scale==100 && !sheet && !flatten)) { [image] return image; }
    [exportSize,kind,scale] var w = exportSize(kind,scale,0);
    [exportSize,kind,scale] var h = exportSize(kind,scale,1);
    // kCGBitmapByteOrder16Little | kCGImageAlphaPremultipliedLast
    [kind,abiCall,gfx,w,h,newBitmap] var ctx = kind==2 || kind==5 ? abiCall(gfx[1],0,w,h,16,w*8,gfx[0],4097) : newBitmap(0,w,h);
    [] var result = 0;
    [ctx] if (ctx) {
        // JPEG has no alpha. Apply a white matte only at this boundary.
        [flatten] if (flatten) {
            [abiVec,gfx,ctx,rgba] abiVec(gfx[5],ctx,0,0,0,0,0,rgba(16777215));
            [abiVec,gfx,ctx,vec,w,h] abiVec(gfx[6],ctx,0,0,0,0,0,vec(0,0,w,h));
        } else {
            [abiVec,symbol,ctx,vec,w,h] abiVec(symbol("CGContextClearRect"),ctx,0,0,0,0,0,vec(0,0,w,h));
        }
        // kCGInterpolationHigh for both downsampling and upsampling.
        [abiCall,symbol,ctx] abiCall(symbol("CGContextSetInterpolationQuality"),ctx,3,0,0,0,0,0);
        [abiVec,gfx,ctx,image,vec,w,h] abiVec(gfx[13],ctx,image,0,0,0,0,vec(0,0,w,h));
        [sheet] if (sheet) {
            // At 50% an odd source dimension rounds up. Carry 24 fractional
            // bits through the Q8 bridge, then cancel the extra factor of
            // 65536 with two exact power-of-two scales before any drawing.
            [abiVec,gfx,ctx,qvec,w,h,docWidth,docHeight] abiVec(gfx[14],ctx,0,0,0,0,0,
                qvec((w*16777216+docWidth()/2)/docWidth(),(h*16777216+docHeight()/2)/docHeight(),0,0));
            [abiVec,gfx,ctx,qvec] abiVec(gfx[14],ctx,0,0,0,0,0,qvec(1,1,0,0));
            [abiVec,gfx,ctx,qvec] abiVec(gfx[14],ctx,0,0,0,0,0,qvec(1,1,0,0));
            [vectorToContext,ctx] vectorToContext(ctx,-1,0,0,0,0);
        }
        [abiCall,gfx,ctx] result = abiCall(gfx[3],ctx,0,0,0,0,0,0);
        [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    }
    [releaseImage,image] releaseImage(image);
    [result] return result;
}

unverified proc exportSwap(v) uses [] {
    [v] return v%256*16777216+v/256%256*65536+v/65536%256*256+v/16777216%256;
}

// AppKit can signal sRGB using only a standard flag. Write the actual
// display-independent ICC bytes as well. iCCP and sRGB are mutually
// exclusive in PNG. Build one complete iCCP chunk with its own CRC.
unverified proc exportPngProfile(icc) uses [library,msg,abiCall,symbol,msg1,classOf,store64,store32,load64,exportSwap] {
    [library] if (!library("/usr/lib/libz.1.dylib")) { [] return 0; }
    [msg,icc] var n = msg(icc,"length");
    [abiCall,symbol,n] var cap = abiCall(symbol("compressBound"),n,0,0,0,0,0,0);
    [msg1,classOf,cap] var chunk = msg1(classOf("NSMutableData"),"dataWithLength:",cap+18);
    [msg,chunk] var p = msg(chunk,"mutableBytes");
    [p] if (!p) { [] return 0; }
    // Reuse the future chunk header for the in/out zlib length.
    [store64,p,cap] store64(p,cap);
    [abiCall,symbol,p,msg,icc,n] if (abiCall(symbol("compress2"),p+14,p,msg(icc,"bytes"),n,9,0,0)) { [] return 0; }
    [load64,p] var size = load64(p);
    [size,cap] if (size<1 || size>cap) { [] return 0; }
    [store32,p,exportSwap,size] store32(p,0,exportSwap(size+6));
    [store32,p] store32(p,4,1346585449);
    // Profile name "sRGB", NUL and compression method 0.
    [store32,p] store32(p,8,1111970419);
    [abiCall,symbol,p,size] var crc = abiCall(symbol("crc32"),0,p+4,size+10,0,0,0,0);
    [store32,p,size,exportSwap,crc] store32(p,14+size,exportSwap(crc));
    [msg1,chunk,size] msg1(chunk,"setLength:",size+18);
    [chunk] return chunk;
}

// The input to both taggers is generated in memory by NSBitmapImageRep.
// Keep all application metadata and original compressed image bytes.
unverified proc exportTagPNG(data,icc) uses [msg,msg1,msg2,classOf,load32,exportPngProfile,exportSwap] {
    [msg,data] var n = msg(data,"length");
    [msg,data] var p = msg(data,"bytes");
    [p,n,load32] if (!p || n<57 || load32(p,0)!=1196314761 || load32(p,12)!=1380206665) { [] return 0; }
    [exportPngProfile,icc] var tag = exportPngProfile(icc);
    [tag] if (!tag) { [] return 0; }
    [msg2,classOf,p] var output = msg2(classOf("NSMutableData"),"dataWithBytes:length:",p,33);
    [msg1,output,tag] msg1(output,"appendData:",tag);
    [] var i = 33;
    [i,n] while (i+12<=n) {
        [exportSwap,load32,p,i] var size = 12+exportSwap(load32(p,i));
        [load32,p,i] var type = load32(p,i+4);
        [i,size,n] if (i+size>n) { [] return 0; }
        [type] if (type!=1111970419 && type!=1346585449) {
            [msg2,output,p,i,size] msg2(output,"appendBytes:length:",p+i,size);
        }
        [i,size] i = i+size;
    }
    [i,n,output] return i==n ? output : 0;
}

// JPEG APP2. The standard sRGB profile fits in a single 16-bit segment.
// Keep JFIF and EXIF in their original positions and avoid duplicate ICC.
unverified proc exportTagJPEG(data,icc) uses [msg,msg1,msg2,classOf,load32,abiCall,symbol,utf,store32,copyMem] {
    [msg,data] var n = msg(data,"length");
    [msg,data] var p = msg(data,"bytes");
    [p,n,load32] if (!p || n<8 || load32(p,0)%65536!=55551) { [] return 0; }
    [] var i = 2;
    [i,n,load32,p] while (i+4<=n && load32(p,i)%256==255 && load32(p,i)/256%256>=224 && load32(p,i)/256%256<=239) {
        [load32,p,i] var header = load32(p,i);
        [header] var marker = header/256%256;
        [header] var size = header/65536%256*256+header/16777216;
        [size,i,n] if (size<2 || i+size+2>n) { [] return 0; }
        [marker,size,abiCall,symbol,p,i,utf] if (marker==226 && size>=16 &&
            !abiCall(symbol("memcmp"),p+i+4,utf("ICC_PROFILE"),11,0,0,0,0)) { [data] return data; }
        [i,size] i = i+2+size;
    }
    [msg,icc] var length = msg(icc,"length")+16;
    [length] if (length>65535) { [] return 0; }
    [msg1,classOf,length] var segment = msg1(classOf("NSMutableData"),"dataWithLength:",length+2);
    [msg,segment] var q = msg(segment,"mutableBytes");
    [q] if (!q) { [] return 0; }
    [store32,q,length] store32(q,0,58111+length/256*65536+length%256*16777216);
    [copyMem,q,utf] copyMem(q+4,utf("ICC_PROFILE"),11);
    [store32,q] store32(q,16,257);
    [copyMem,q,msg,icc,length] copyMem(q+18,msg(icc,"bytes"),length-16);
    [msg2,classOf,p,i] var output = msg2(classOf("NSMutableData"),"dataWithBytes:length:",p,i);
    [msg1,output,segment] msg1(output,"appendData:",segment);
    [msg2,output,p,i,n] msg2(output,"appendBytes:length:",p+i,n-i);
    [output] return output;
}

unverified proc exportImage(url,kind,scale) uses [swapVerifyLayers,exportValid,msg,exportRender,encodeBitmap,releaseImage,abiCall,symbol,gfx,exportTagJPEG,exportTagPNG,msg2] {
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [exportValid,kind,scale,url,msg] if (!exportValid(kind,scale) || !url || !msg(url,"isFileURL")) { [] return 0; }
    [exportRender,kind,scale] var image = exportRender(kind,scale);
    [image] if (!image) { [] return 0; }
    [encodeBitmap,image,kind] var data = encodeBitmap(image,kind==2 ? 0 : kind==1 ? 3 : 4);
    [releaseImage,image] releaseImage(image);
    [data] if (!data) { [] return 0; }
    // AppKit embeds the full profile in TIFF.
    [kind] if (kind!=2) {
        [abiCall,symbol,gfx] var icc = abiCall(symbol("CGColorSpaceCopyICCData"),gfx[0],0,0,0,0,0,0);
        [icc] if (!icc) { [] return 0; }
        [kind,exportTagJPEG,data,icc,exportTagPNG] data = kind==1 ? exportTagJPEG(data,icc) : exportTagPNG(data,icc);
        [abiCall,symbol,icc] abiCall(symbol("CFRelease"),icc,0,0,0,0,0,0);
    }
    [data,msg2,url] return data && msg2(data,"writeToURL:atomically:",url,1);
}

unverified proc exportPanel(kind,scale) uses [rasterRejected,reportRasterLimit,exportFits,exportValid,msg,classOf,msg1,ns,capture,put,num,exportSize,finish,exportImage,transparentPaper,visibleSheet,tr] {
    [exportValid,kind,scale] if (!exportValid(kind,scale)) {
        [kind,scale,exportFits] if (kind>=0 && kind<=4 && scale==200 && !exportFits(kind,scale)) {
            [rasterRejected] rasterRejected(7);
            [reportRasterLimit] reportRasterLimit();
            [] return 0;
        }
        [] return -1;
    }
    [msg,classOf] var panel = msg(classOf("NSSavePanel"),"savePanel");
    [panel] if (!panel) { [] return -1; }
    [kind] var ext = kind==1 ? "jpg" : kind==2 ? "tiff" : "png";
    [kind] var uti = kind==1 ? "public.jpeg" : kind==2 ? "public.tiff" : "public.png";
    [capture] capture();
    [put,kind,tr] put(kind==4 ? tr("圖層選取範圍.","Layer Selection.") : kind==3 ? tr("目前圖層.","Current Layer.") : tr("未命名.","Untitled."));
    [put,ext] put(ext);
    [msg1,panel,ns,finish] msg1(panel,"setNameFieldStringValue:",ns(finish()));
    [capture] capture();
    [put,kind,tr] put(kind==5 ? tr("可見圖層合成（透明 16 位元）","Visible layers (16-bit with transparency)") :
        kind==4 ? tr("目前圖層的選取範圍","Selection on current layer") :
        kind==3 ? tr("目前圖層（保留透明度）","Current layer with transparency") :
        tr("合成圖","Merged image"));
    [put] put("  ·  sRGB  ·  ");
    [num,exportSize,kind,scale] num(exportSize(kind,scale,0));
    [put] put(" × ");
    [num,exportSize,kind,scale] num(exportSize(kind,scale,1));
    [put,tr] put(tr(" 像素"," px"));
    [kind,transparentPaper] if ((kind==0 || kind==2) && transparentPaper()) { [put,tr] put(tr("  ·  保留透明度","  ·  Transparency preserved")); }
    [kind] if (kind==1) { [put,tr] put(tr("  ·  白底","  ·  White background")); }
    [kind,visibleSheet] if ((kind<3 || kind==5) && visibleSheet()) { [put,tr] put(tr("  ·  含向量","  ·  Includes vector artwork")); }
    [msg1,panel,ns,finish] msg1(panel,"setMessage:",ns(finish()));
    [msg1,panel,ns,tr] msg1(panel,"setPrompt:",ns(tr("輸出","Export")));
    [msg1,panel] msg1(panel,"setCanCreateDirectories:",1);
    [msg1,panel] msg1(panel,"setAllowsOtherFileTypes:",0);
    [msg1,classOf,ns,uti] var type = msg1(classOf("UTType"),"typeWithIdentifier:",ns(uti));
    [type] if (type) {
        [msg1,panel,classOf,type] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",type));
    } else {
        [msg1,panel,classOf,ns,ext] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns(ext)));
    }
    [msg,panel] var response = msg(panel,"runModal");
    [response] if (response!=1) { [response] return response==0 ? 0 : -1; }
    [exportImage,msg,panel,kind,scale] return exportImage(msg(panel,"URL"),kind,scale) ? 1 : -1;
}
