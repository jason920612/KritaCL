// Preflight the container before asking ImageIO for full-size composited
// frames. Keep exact rational delays, including unreduced APNG fractions.
// Store both uint16 fields in a private, bounded table for this open.
// The high half is the numerator in seconds, the low half the denominator.
unverified proc incomingHold(delays,index,rate) uses [load32] {
    [load32,delays,index] var delay = load32(delays,index*4);
    [delay] var denominator = delay%65536;
    [delay,rate,denominator] var hold = (delay/65536*rate+denominator/2)/denominator;
    [hold] return hold ? hold : 1;
}

// Prefer an explicit, supported APNG denominator even when every hold
// is divisible by two. GIF only stores centiseconds. Minimize absolute
// timing error over the whole sequence, choosing the lower rate on ties.
unverified proc incomingRate(delays,count) uses [load32,incomingHold] {
    [load32,delays] var exact = load32(delays,0)%65536;
    [] var best = 0;
    [] var bestError = 0;
    [] var rate = 6;
    [rate] while (rate<=24) {
        [] var error = 0;
        [] var i = 0;
        [i,count] while (i<count) {
            [load32,delays,i] var delay = load32(delays,i*4);
            [delay,exact] if (delay%65536!=exact) { [] exact = 0; }
            [incomingHold,delays,i,rate] var hold = incomingHold(delays,i,rate);
            [hold] if (hold>240) { [count] i = count; }
            else {
                [delay] var den = delay%65536;
                [delay,rate,hold,den] var drift = delay/65536*rate-hold*den;
                [error,drift,den,rate] error = error+(drift<0 ? -drift : drift)*2400000/(den*rate);
            }
            [i] i = i+1;
        }
        [i,count] if (i==count) {
            [rate,exact] if (rate==exact) { [rate] return rate; }
            [best,error,bestError] if (!best || error<bestError) {
                [rate] best = rate;
                [error] bestError = error;
            }
        }
        [rate] rate = rate*2;
    }
    [best] return best;
}

// GIF blocks always start after the 13-byte logical screen descriptor.
// Reading a byte at the *end* of a word is safe even at the trailer.
unverified proc gifByte(ptr,at) uses [load32] {
    [load32,ptr,at] return load32(ptr,at-3)/16777216;
}
unverified proc gifTableSize(flags) uses [] {
    [flags] if (flags<128) { [] return 0; }
    [] var bytes = 6;
    [flags] var bits = flags%8;
    [bits] while (bits) {
        [bytes] bytes = bytes*2;
        [bits] bits = bits-1;
    }
    [bytes] return bytes;
}

// A complete trailer and every declared image must be present. A decoder
// returning only a readable prefix of a truncated animation is not enough.
unverified proc scanGIF(p,n,w,h,delays,limit) uses [load32,gifByte,gifTableSize,store32,validExtent] {
    [n,delays,validExtent,w,h] if (n<14 || !delays || !validExtent(w,h)) { [] return -1; }
    [load32,p] var version = load32(p,4)%65536;
    [version] if (version!=24887 && version!=24889) { [] return -1; }
    [gifTableSize,gifByte,p] var at = 13+gifTableSize(gifByte(p,10));
    [] var count = 0;
    [] var delay = -1;
    [] var blocks = 0;
    [at,n] while (at<n) {
        [gifByte,p,at] var kind = gifByte(p,at);
        [kind] if (kind==59) {
            [at,n,count,delay] return at+1==n && count && delay<0 ? count : -1;
        }
        [kind] if (kind==33) {
            [at,n] if (at+3>n) { [] return -1; }
            [gifByte,p,at] var extensionType = gifByte(p,at+1);
            // Graphic control extension. Plain text blocks cannot be
            // represented as a decoded ImageIO frame.
            [extensionType] if (extensionType==1) { [] return -1; }
            [extensionType] if (extensionType==249) {
                [at,n,delay,gifByte,p] if (at+8>n || delay>=0 || gifByte(p,at+2)!=4 ||
                    gifByte(p,at+3)/4%8>3 || gifByte(p,at+7)) { [] return -1; }
                [load32,p,at] delay = load32(p,at+4)%65536;
            }
            [at] at = at+2;
        } else {
            [kind,at,n,count,limit] if (kind!=44 || at+11>n || count>=limit) { [] return -1; }
            [load32,p,at] var origin = load32(p,at+1);
            [load32,p,at] var size = load32(p,at+5);
            [origin,size,w,h] if (!size || size%65536<1 || size/65536<1 ||
                origin%65536+size%65536>w || origin/65536+size/65536>h) { [] return -1; }
            [at,gifTableSize,gifByte,p] at = at+10+gifTableSize(gifByte(p,at+9));
            [at,n,gifByte,p] if (at+2>n || gifByte(p,at)<2 || gifByte(p,at)>8 ||
                !gifByte(p,at+1)) { [] return -1; }
            [at] at = at+1;
            [store32,delays,count,delay] store32(delays,4*count,(delay<0 ? 10 : delay)*65536+100);
            [count] count = count+1;
            [] delay = -1;
        }
        [at,n,gifByte,p] while (at<n && gifByte(p,at)) {
            [blocks] blocks = blocks+1;
            [blocks] if (blocks>2097152) { [] return -1; }
            [at,gifByte,p] at = at+1+gifByte(p,at);
        }
        [at] at = at+1;
    }
    [] return -1;
}

// A CRC covers compressed bytes, not the validity of the zlib stream.
// ImageIO may recover an earlier frame even when a later stream is bad.
// Check the exact scanline count, every filter byte and the input length.
unverified proc validAnimationStream(data,row,height) uses [msg,memAlloc,store64,load64,abiCall,symbol,load32,memFree] {
    [msg,data] var size = msg(data,"length");
    [row,height] var bytes = row*height;
    // Each decoded row starts with one filter byte before the pixel data.
    [size,bytes] if (!size || bytes<1 || bytes>37748736+4096) { [] return 0; }
    [memAlloc,bytes] var tmp = memAlloc(bytes+20);
    [tmp] if (!tmp) { [] return 0; }
    [store64,tmp,bytes] store64(tmp,bytes);
    [store64,tmp,size] store64(tmp+8,size);
    [abiCall,symbol,tmp,msg,data,load64,bytes,size] var ok = !abiCall(symbol("uncompress2"),tmp+16,tmp,
        msg(data,"bytes"),tmp+8,0,0,0) && load64(tmp)==bytes && load64(tmp+8)==size;
    [] var pos = 0;
    [ok,pos,bytes] while (ok && pos<bytes) {
        [load32,tmp,pos] ok = load32(tmp,pos+16)%256<=4;
        [pos,row] pos = pos+row;
    }
    [memFree,tmp] memFree(tmp);
    [ok] return ok;
}

unverified proc animationBits(p) uses [load32] {
    [load32,p] var layout = load32(p,24);
    [layout] var depth = layout%256;
    [layout] var color = layout/256%256;
    // Only noninterlaced scanlines of up to 8 bits per sample can be
    // validated and installed without discarding source precision.
    [layout,load32,p] if (layout/65536 || load32(p,28)%256) { [] return 0; }
    [color] if (!color || color==3) {
        [depth] return depth==1 || depth==2 || depth==4 || depth==8 ? depth : 0;
    }
    [depth,color] return depth!=8 ? 0 : color==2 ? 24 : color==4 ? 16 : color==6 ? 32 : 0;
}

// For APNG require the default image to be frame zero. A separate poster
// would otherwise be silently lost. A still PNG keeps its original path.
unverified proc scanAPNG(p,n,w,h,delays,limit) uses [load32,exportSwap,abiCall,symbol,library,store32,validExtent,animationBits,msg,msg1,msg2,classOf,validAnimationStream,apngFrameLimit] {
    [] var count = 0;
    [] var frames = 0;
    [] var sequence = 0;
    [] var payload = 0;
    [] var at = 33;
    [] var crc = 0;
    [] var stream = 0;
    [] var row = 0;
    [] var rows = 0;
    [] var still = 0;
    [animationBits,p] var bits = animationBits(p);
    [at,n] while (at+12<=n) {
        [load32,p,at] var tag = load32(p,at+4);
        [exportSwap,load32,p,at] var size = exportSwap(load32(p,at));
        [at,size,n] if (at+size+12>n) { [] return -1; }
        [tag] if (tag==1280598881) {
            [count,frames,still,bits,size,validExtent,w,h,library] if (count || frames || still || !bits || size!=8 ||
                !validExtent(w,h) || !library("/usr/lib/libz.1.dylib")) { [] return -1; }
            [exportSwap,load32,p,at] count = exportSwap(load32(p,at+8));
            [count,limit,delays] if (count<1 || count>limit || !delays) { [] return -1; }
            [symbol] crc = symbol("crc32");
            [abiCall,crc,p,exportSwap,load32] if (abiCall(crc,0,p+12,17,0,0,0,0)!=exportSwap(load32(p,29))) { [] return -1; }
            [msg,classOf] stream = msg(classOf("NSMutableData"),"data");
            [stream] if (!stream) { [] return -1; }
        }
        [crc,abiCall,p,at,size,exportSwap,load32] if (crc && abiCall(crc,0,p+at+4,size+4,0,0,0,0)!=
            exportSwap(load32(p,at+8+size))) { [] return -1; }
        [tag] if (tag==1280598886) {
            [frames,count,payload,size,exportSwap,load32,p,at,sequence] if (frames>=count ||
                frames && !payload || size!=26 || exportSwap(load32(p,at+8))!=sequence) { [] return -1; }
            [frames,validAnimationStream,stream,row,rows] if (frames && !validAnimationStream(stream,row,rows)) { [] return -1; }
            [msg1,stream] msg1(stream,"setLength:",0);
            [exportSwap,load32,p,at] var width = exportSwap(load32(p,at+12));
            [exportSwap,load32,p,at] var height = exportSwap(load32(p,at+16));
            [width,height,w,h,frames,exportSwap,load32,p,at] if (width<1 || height<1 ||
                !frames && (width!=w || height!=h) || exportSwap(load32(p,at+20))+width>w ||
                exportSwap(load32(p,at+24))+height>h || load32(p,at+32)%256>2 ||
                load32(p,at+32)/256%256>1) { [] return -1; }
            [width,bits] row = 1+(width*bits+7)/8;
            [height] rows = height;
            [exportSwap,load32,p,at] var delay = exportSwap(load32(p,at+28));
            [store32,delays,frames,delay] store32(delays,4*frames,delay%65536 ? delay : delay+100);
            [frames] frames = frames+1;
            [sequence] sequence = sequence+1;
            [] payload = 0;
        }
        [tag] if (tag==1413563465) {
            [count] if (!count) { [] still = 1; }
            else {
                [frames,payload,size,apngFrameLimit] if (frames!=1 || payload+size>apngFrameLimit()) { [] return -1; }
                [msg2,stream,p,at,size] msg2(stream,"appendBytes:length:",p+at+8,size);
            }
            [payload,size] payload = payload+size;
        }
        [tag] if (tag==1413571686) {
            [frames,size,payload,apngFrameLimit,exportSwap,load32,p,at,sequence] if (frames<2 || size<4 || payload+size-4>apngFrameLimit() ||
                exportSwap(load32(p,at+8))!=sequence) { [] return -1; }
            [msg2,stream,p,at,size] msg2(stream,"appendBytes:length:",p+at+12,size-4);
            [sequence] sequence = sequence+1;
            [payload,size] payload = payload+size-4;
        }
        [tag] if (tag==1145980233) {
            [at,n,size,frames,count,payload] if (at+12!=n || size || frames!=count || !payload) { [] return -1; }
            [count,validAnimationStream,stream,row,rows] return !count || validAnimationStream(stream,row,rows) ? count : -1;
        }
        [at,size] at = at+12+size;
    }
    [] return -1;
}

// ImageIO resolves disposal, blend and sub-frame offsets. Accept only a
// complete, display-sized result. Draw into isolated zero-filled memory.
unverified proc decodeIncoming(source,index,dst,w,h) uses [abiCall,symbol,newBitmap,gfx,abiVec,vec,releaseImage] {
    [abiCall,symbol,source,index] var image = abiCall(symbol("CGImageSourceCreateImageAtIndex"),source,index,0,0,0,0,0);
    [image] if (!image) { [] return 0; }
    [abiCall,symbol,image,w,h] var full = abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0)==w &&
        abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0)==h;
    [newBitmap,dst,w,h,full] var ctx = full ? newBitmap(dst,w,h) : 0;
    [ctx] if (ctx) {
        [abiVec,gfx,ctx,image,vec,w,h] abiVec(gfx[13],ctx,image,0,0,0,0,vec(0,0,w,h));
        [abiCall,symbol,ctx] abiCall(symbol("CGContextFlush"),ctx,0,0,0,0,0,0);
        [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    }
    [releaseImage,image] releaseImage(image);
    [ctx,abiCall,symbol,source,index] return ctx && !abiCall(symbol("CGImageSourceGetStatusAtIndex"),source,index,0,0,0,0,0);
}

unverified proc stageIncoming(source,count,w,h,raw,rate,delays) uses [msg,classOf,decodeIncoming,store32,finishStroke,setExtent,replaceDocument,restoreExtent,hasTransparency,setPaperTransparent,installCelHold,incomingHold,timeline] {
    [w,h] var stride = w*h*4;
    [raw,count] var pixels = raw+count*16;
    [] var i = 0;
    [i,count] while (i<count) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [decodeIncoming,source,i,pixels,stride,w,h] var decoded = decodeIncoming(source,i,pixels+stride*i,w,h);
        [msg,pool] msg(pool,"drain");
        [decoded] if (!decoded) { [] return 0; }
        [store32,raw,i] store32(raw,i*16,1);
        [store32,raw,i] store32(raw,i*16+4,100);
        [i] i = i+1;
    }
    // Do not resize, interrupt a paint gesture or invalidate history
    // until the entire sequence has decoded successfully.
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [setExtent,w,h] var old = setExtent(w,h);
    [old] if (!old) { [] return 0; }
    [replaceDocument,count,pixels,raw] if (!replaceDocument(count,0,pixels,raw)) {
        [restoreExtent,old] restoreExtent(old);
        [] return 0;
    }
    [] var alpha = 0;
    [] i = 0;
    [i,count] while (i<count) {
        [installCelHold,i,incomingHold,delays,rate] installCelHold(i,incomingHold(delays,i,rate));
        [alpha,hasTransparency,pixels,stride,i] if (!alpha && hasTransparency(pixels+stride*i)) { [] alpha = 1; }
        [i] i = i+1;
    }
    [alpha] if (alpha) { [setPaperTransparent] setPaperTransparent(1); }
    [timeline,rate] timeline[2] = rate;
    [] return 1;
}

// 1 opened, 0 still image or unrelated format, -1 invalid animation.
unverified proc openAnimation(data) uses [msg,load32,exportSwap,scanGIF,scanAPNG,animationCapacity,memAlloc,memFree,decodeSequence] {
    [msg,data] var n = msg(data,"length");
    [n] if (n<4) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [load32,p] var magic = load32(p,0);
    [magic] if (magic!=944130375 && magic!=1196314761) { [] return 0; }
    [n] if (n<14 || n>268435456) { [] return -1; }
    [magic] var gif = magic==944130375;
    [gif,n,load32,p,exportSwap] if (!gif && (n<45 || load32(p,4)!=169478669 ||
        exportSwap(load32(p,8))!=13 || load32(p,12)!=1380206665)) { [] return -1; }
    [gif,load32,p,exportSwap] var w = gif ? load32(p,6)%65536 : exportSwap(load32(p,16));
    [gif,load32,p,exportSwap] var h = gif ? load32(p,6)/65536 : exportSwap(load32(p,20));
    // Never trust acTL or a frame count from ImageIO as an allocation
    // size. A still PNG outside the animation limits keeps its own path.
    [animationCapacity,w,h] var limit = animationCapacity(w,h);
    [limit,memAlloc] var delays = limit ? memAlloc(4*limit) : 0;
    [gif,scanGIF,scanAPNG,p,n,w,h,delays,limit] var count = gif ?
        scanGIF(p,n,w,h,delays,limit) : scanAPNG(p,n,w,h,delays,limit);
    [count,decodeSequence,data,w,h,delays] var result = count<0 ? -1 : count<2 ? 0 : decodeSequence(data,count,w,h,delays);
    [delays] if (delays) { [memFree,delays] memFree(delays); }
    [result] return result;
}

unverified proc decodeSequence(data,count,w,h,delays) uses [incomingRate,abiCall,symbol,memAlloc,memFree,stageIncoming] {
    [incomingRate,delays,count] var rate = incomingRate(delays,count);
    // A rate is accepted only when every exposure fits the editor.
    [rate] if (!rate) { [] return -1; }
    [abiCall,symbol,data] var source = abiCall(symbol("CGImageSourceCreateWithData"),data,0,0,0,0,0,0);
    [source] if (!source) { [] return -1; }
    [abiCall,symbol,source,count] var complete = !abiCall(symbol("CGImageSourceGetStatus"),source,0,0,0,0,0,0) &&
        abiCall(symbol("CGImageSourceGetCount"),source,0,0,0,0,0,0)==count;
    [complete,memAlloc,w,h,count] var raw = complete ? memAlloc((w*h*4+16)*count) : 0;
    [raw,stageIncoming,source,count,w,h,rate,delays] var opened = raw && stageIncoming(source,count,w,h,raw,rate,delays);
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [raw] if (raw) { [memFree,raw] memFree(raw); }
    [opened] return opened ? 1 : -1;
}
