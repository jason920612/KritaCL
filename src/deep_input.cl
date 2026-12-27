// Full-resolution 16-bit PNG and 8/16-bit TIFF input. The caller receives
// autoreleased NSMutableData of top-down, little-endian, premultiplied
// RGBA16 pixels in sRGB. Publish dimensions only after all steps succeed.
// Never alter the current document, its dimensions or its history here.
buffer deepDimensions[2];

// ImageIO may report success on truncated TIFFs, e.g. when the end of
// the embedded profile is gone. Check the classic TIFF directory and all
// strip or tile ranges before allowing the decoder to read the image.
unverified proc deepTiffShort(p,n,offset,big) uses [load32] {
    [offset,n,load32,p] var v = offset+4<=n ? load32(p,offset)%65536 : load32(p,offset-2)/65536;
    [big,v] return big ? v%256*256+v/256 : v;
}
unverified proc deepTiffLong(p,offset,big) uses [load32] {
    [load32,p,offset] var v = load32(p,offset);
    [big,v] return big ? v%256*16777216+v/256%256*65536+v/65536%256*256+v/16777216 : v;
}

// The directory check below has already bounded every indirect array.
// Up to four bytes of SHORT or LONG values live in the entry itself.
unverified proc deepTiffValue(p,n,big,entry,count,i) uses [deepTiffShort,deepTiffLong] {
    [deepTiffShort,p,n,entry,big] var type = deepTiffShort(p,n,entry+2,big);
    [type] if (type!=3 && type!=4) { [] return -1; }
    [entry] var base = entry+8;
    [type,count] if (count*(type==3 ? 2 : 4)>4) { [deepTiffLong,p,base,big] base = deepTiffLong(p,base,big); }
    [type,deepTiffShort,p,n,base,i,big,deepTiffLong] return type==3 ?
        deepTiffShort(p,n,base+i*2,big) : deepTiffLong(p,base+i*4,big);
}

unverified proc deepTiffComplete(p,n,big) uses [deepTiffLong,deepTiffShort,deepTiffValue] {
    [deepTiffLong,p,big] var directory = deepTiffLong(p,4,big);
    [directory,n] if (directory<8 || directory+6>n) { [] return 0; }
    [deepTiffShort,p,n,directory,big] var entries = deepTiffShort(p,n,directory,big);
    [directory,entries] var end = directory+2+12*entries;
    [entries,end,n,deepTiffLong,p,big] if (!entries || entries>1024 || end+4>n || deepTiffLong(p,end,big)) { [] return 0; }
    [] var offsets = 0;
    [] var lengths = 0;
    [directory] var at = directory+2;
    [at,end] while (at<end) {
        [deepTiffShort,p,n,at,big] var tag = deepTiffShort(p,n,at,big);
        [deepTiffShort,p,n,at,big] var type = deepTiffShort(p,n,at+2,big);
        [type] if (type<1 || type>13) { [] return 0; }
        [type] var unit = type==1 || type==2 || type==6 || type==7 ? 1 :
            type==3 || type==8 ? 2 : type==5 || type==10 || type==12 ? 8 : 4;
        [deepTiffLong,p,at,big,unit] var size = deepTiffLong(p,at+4,big)*unit;
        [size] if (size>4) {
            [deepTiffLong,p,at,big] var address = deepTiffLong(p,at+8,big);
            [address,size,n] if (address<8 || address+size>n) { [] return 0; }
        }
        [tag] if (tag==273 || tag==324) {
            [offsets] if (offsets) { [] return 0; }
            [at] offsets = at;
        }
        [tag] if (tag==279 || tag==325) {
            [lengths] if (lengths) { [] return 0; }
            [at] lengths = at;
        }
        [at] at = at+12;
    }
    [offsets,lengths] if (!offsets || !lengths) { [] return 0; }
    [deepTiffShort,p,n,offsets,big] var tiles = deepTiffShort(p,n,offsets,big)==324;
    [deepTiffLong,p,offsets,big] var count = deepTiffLong(p,offsets+4,big);
    [count,deepTiffLong,p,lengths,big,deepTiffShort,n,tiles] if (count<1 || count>65536 ||
        deepTiffLong(p,lengths+4,big)!=count || deepTiffShort(p,n,lengths,big)!=(tiles ? 325 : 279)) { [] return 0; }
    [] var i = 0;
    [i,count] while (i<count) {
        [deepTiffValue,p,n,big,offsets,count,i] var start = deepTiffValue(p,n,big,offsets,count,i);
        [deepTiffValue,p,n,big,lengths,count,i] var bytes = deepTiffValue(p,n,big,lengths,count,i);
        [start,bytes,n] if (start<8 || bytes<1 || start+bytes>n) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

// EXIF orientations 5..8 exchange the axes. Copy packed samples without
// interpolation, preserving all 64 bits including low alpha bits.
unverified proc deepOrient(data,w,h,orientation) uses [msg,msg1,classOf,load64,store64] {
    [orientation] if (orientation==1) { [data] return data; }
    [msg1,classOf,w,h] var output = msg1(classOf("NSMutableData"),"dataWithLength:",w*h*8);
    [msg,output] var dst = msg(output,"mutableBytes");
    [msg,data] var src = msg(data,"bytes");
    [src,dst] if (!src || !dst) { [] return 0; }
    [orientation] var transpose = orientation>=5;
    [orientation] var mirrorX = orientation==2 || orientation==3 || orientation==7 || orientation==8;
    [orientation] var mirrorY = orientation==3 || orientation==4 || orientation==6 || orientation==7;
    [] var y = 0;
    [y,h] while (y<h) {
        [mirrorY,h,y] var row = mirrorY ? h-1-y : y;
        [] var x = 0;
        [x,w] while (x<w) {
            [mirrorX,w,x] var col = mirrorX ? w-1-x : x;
            [transpose,col,h,row,w] var index = transpose ? col*h+row : row*w+col;
            [store64,dst,index,load64,src,y,w,x] store64(dst+8*index,load64(src+8*(y*w+x)));
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [output] return output;
}

// Draw at the native pixel size into an integer 16 bpc context. The
// source profile is converted by Quartz into the editor's sRGB space.
unverified proc deepRGBA(image,w,h) uses [msg1,classOf,msg,abiCall,gfx,symbol,abiVec,vec] {
    [msg1,classOf,w,h] var data = msg1(classOf("NSMutableData"),"dataWithLength:",w*h*8);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return 0; }
    // kCGBitmapByteOrder16Little | kCGImageAlphaPremultipliedLast
    [abiCall,gfx,p,w,h] var ctx = abiCall(gfx[1],p,w,h,16,w*8,gfx[0],4097);
    [ctx] if (!ctx) { [] return 0; }
    [abiCall,symbol,ctx] abiCall(symbol("CGContextSetBlendMode"),ctx,17,0,0,0,0,0);
    [abiCall,symbol,ctx] abiCall(symbol("CGContextSetInterpolationQuality"),ctx,1,0,0,0,0,0);
    [abiVec,gfx,ctx,image,vec,w,h] abiVec(gfx[13],ctx,image,0,0,0,0,vec(0,0,w,h));
    [abiCall,symbol,ctx] abiCall(symbol("CGContextFlush"),ctx,0,0,0,0,0,0);
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [data] return data;
}

unverified proc deepReadImage(source,png) uses [rasterRejected,abiCall,symbol,msg,msg1,msg2,ns,load64,validExtent,classOf,deepRGBA,releaseImage,deepOrient,deepDimensions] {
    [abiCall,symbol,source] var type = abiCall(symbol("CGImageSourceGetType"),source,0,0,0,0,0,0);
    [msg1,type,ns,png,abiCall,symbol,source] if (!msg1(type,"isEqualToString:",ns(png ? "public.png" : "public.tiff")) ||
        abiCall(symbol("CGImageSourceGetCount"),source,0,0,0,0,0,0)!=1) { [] return 0; }
    [abiCall,symbol,source] var props = abiCall(symbol("CGImageSourceCopyPropertiesAtIndex"),source,0,0,0,0,0,0);
    [props] if (!props) { [] return 0; }
    [msg,msg1,props,load64,symbol] var w = msg(msg1(props,"objectForKey:",load64(symbol("kCGImagePropertyPixelWidth"))),"integerValue");
    [msg,msg1,props,load64,symbol] var h = msg(msg1(props,"objectForKey:",load64(symbol("kCGImagePropertyPixelHeight"))),"integerValue");
    [msg,msg1,props,load64,symbol] var bits = msg(msg1(props,"objectForKey:",load64(symbol("kCGImagePropertyDepth"))),"integerValue");
    [msg,msg1,props,load64,symbol] var floating = msg(msg1(props,"objectForKey:",load64(symbol("kCGImagePropertyIsFloat"))),"boolValue");
    [msg1,props,load64,symbol] var tag = msg1(props,"objectForKey:",load64(symbol("kCGImagePropertyOrientation")));
    [tag,msg] var orientation = tag ? msg(tag,"integerValue") : 1;
    [abiCall,symbol,props] abiCall(symbol("CFRelease"),props,0,0,0,0,0,0);
    [w,h,validExtent] if (w>0 && h>0 && !validExtent(w,h)) { [rasterRejected] return rasterRejected(1); }
    [w,h,floating,bits,png,orientation] if (w<1 || h<1 || floating ||
        (bits!=16 && (png || bits!=8)) || orientation<1 || orientation>8) { [] return 0; }
    [msg2,classOf,load64,symbol] var options = msg2(classOf("NSDictionary"),"dictionaryWithObject:forKey:",
        load64(symbol("kCFBooleanTrue")),load64(symbol("kCGImageSourceShouldCacheImmediately")));
    [abiCall,symbol,source,options] var image = abiCall(symbol("CGImageSourceCreateImageAtIndex"),source,0,options,0,0,0,0);
    [image] if (!image) { [] return 0; }
    [] var data = 0;
    [abiCall,symbol,image,w,h,bits,source] if (abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0)==w &&
        abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0)==h &&
        abiCall(symbol("CGImageGetBitsPerComponent"),image,0,0,0,0,0,0)==bits &&
        !abiCall(symbol("CGImageSourceGetStatusAtIndex"),source,0,0,0,0,0,0) &&
        !abiCall(symbol("CGImageSourceGetStatus"),source,0,0,0,0,0,0)) {
        [deepRGBA,image,w,h] data = deepRGBA(image,w,h);
    }
    [releaseImage,image] releaseImage(image);
    [data] if (!data) { [] return 0; }
    [deepOrient,data,w,h,orientation] var output = deepOrient(data,w,h,orientation);
    [output] if (output) {
        [deepDimensions,orientation,w,h] deepDimensions[0] = orientation>=5 ? h : w;
        [deepDimensions,orientation,w,h] deepDimensions[1] = orientation>=5 ? w : h;
    }
    [output] return output;
}

// RGBA16 at the canvas limit takes 253.125 MiB. Leave room for
// headers, color profiles and compression overhead on standalone files.
unverified proc deepFileLimit() uses [] { [] return 285212672; }

unverified proc deepInput(data) uses [msg,deepFileLimit,load32,completeRaster,deepTiffComplete,abiCall,symbol,deepReadImage] {
    [msg,data] var n = msg(data,"length");
    [n,deepFileLimit] if (n<16 || n>deepFileLimit()) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [p] if (!p) { [] return 0; }
    [load32,p] var magic = load32(p,0);
    [magic] var png = magic==1196314761;
    [png] if (png) {
        [n,completeRaster,data,load32,p] if (n<45 || !completeRaster(data,n) ||
            load32(p,12)!=1380206665 || load32(p,24)%256!=16) { [] return 0; }
    } else {
        // Classic TIFF in either byte order.
        [magic,deepTiffComplete,p,n] if ((magic!=2771273 && magic!=704662861) ||
            !deepTiffComplete(p,n,magic==704662861)) { [] return 0; }
    }
    [abiCall,symbol,data] var source = abiCall(symbol("CGImageSourceCreateWithData"),data,0,0,0,0,0,0);
    [source] if (!source) { [] return 0; }
    [deepReadImage,source,png] var output = deepReadImage(source,png);
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [output] return output;
}
