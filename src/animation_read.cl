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

// ImageIO can report a complete GIF and its correct frame count yet
// fail to decode any frame on a large canvas. Decode the index stream
// into a bounded patch. The dictionary stores ranges of earlier output
// instead of recursively following prefix links. The caller reserves
// four bytes after the indices, then 4096 pairs of 32-bit offsets/lengths.
unverified proc gifIndices(p,at,end,indices,size) uses [gifByte,load32,store32,maskByte,copyMem] {
    [p,at,end,indices,size] if (!p || !indices || size<1 || at<3 || at>=end) { [] return 0; }
    [p,at,gifByte] var bits = gifByte(p,at);
    [bits] if (bits<2 || bits>8) { [] return 0; }
    [indices,size] var table = indices+size+4;
    [] var clear = 1;
    [bits] while (bits) { [clear] clear = clear*2; [bits] bits = bits-1; }
    [clear] var edge = clear*2;
    [clear] var next = clear+2;
    [] var start = -1;
    [] var out = 0;
    [] var value = 0;
    [] var factor = 1;
    [] var left = 0;
    [at] at = at+1;
    [at,end,factor,edge] while (at<end || factor>=edge) {
        // Sub-block boundaries need not coincide with code boundaries.
        [factor,edge] while (factor<edge) {
            [at,end] if (at>=end) { [] return 0; }
            [left] if (!left) {
                [p,at,gifByte] left = gifByte(p,at);
                [at] at = at+1;
                [left,at,end] if (!left || at+left>end) { [] return 0; }
            }
            [value,p,at,gifByte,factor] value = value+gifByte(p,at)*factor;
            [factor] factor = factor*256;
            [left] left = left-1;
            [at] at = at+1;
        }
        [value,edge] var code = value%edge;
        [value,edge] value = value/edge;
        [factor,edge] factor = factor/edge;
        [code,clear] if (code==clear+1) {
            [out,size,at,end,left] return out==size && at==end && !left;
        }
        [code,clear] if (code==clear) {
            [clear] next = clear+2;
            [clear] edge = clear*2;
            [] start = -1;
        } else {
            [code,next,out,size] if (code>next || out>=size) { [] return 0; }
            [out] var here = out;
            [code,clear] if (code<clear) {
                [maskByte,indices,out,code] maskByte(indices,out,code);
                [out] out = out+1;
            } else {
                [start] if (start<0) { [] return 0; }
                // The next, as-yet undefined entry is the previous
                // string followed by its own first byte (KwKwK).
                [code,next] var repeat = code==next;
                [repeat,start,load32,table,code] var from = repeat ? start : load32(table,code*8);
                [repeat,out,start,load32,table,code] var length = repeat ? out-start : load32(table,code*8+4);
                [length,from,out,repeat,size] if (!length || from+length>out || out+length+repeat>size) { [] return 0; }
                [copyMem,indices,out,from,length] copyMem(indices+out,indices+from,length);
                [out,length] out = out+length;
                [repeat] if (repeat) {
                    [maskByte,indices,out,load32,from] maskByte(indices,out,load32(indices,from)%256);
                    [out] out = out+1;
                }
            }
            [start,next] if (start>=0 && next<4096) {
                [store32,table,next,start] store32(table,8*next,start);
                [store32,table,next,here,start] store32(table,8*next+4,here-start+1);
                [next] next = next+1;
                [next,edge] if (next==edge && edge<4096) { [edge] edge = edge*2; }
            }
            [here] start = here;
        }
    }
    [] return 0;
}

// GIF tables are RGB triples. The first color follows the 13-byte
// screen descriptor, so reading the preceding byte is always safe.
unverified proc gifColor(p,at) uses [load32] {
    [p,at,load32] var c = load32(p,at-1)/256;
    [c] return 4278190080+c%256*65536+c/256%256*256+c/65536;
}

unverified proc gifFill(dst,width,w,h,color) uses [store32,copyMem] {
    [] var x = 0;
    [x,w] while (x<w) {
        [store32,dst,x,color] store32(dst,x*4,color);
        [x] x = x+1;
    }
    [] var y = 1;
    [y,h] while (y<h) {
        [copyMem,dst,y,width,w] copyMem(dst+4*y*width,dst,4*w);
        [y] y = y+1;
    }
    [] return 1;
}

// Each completed frame is also the starting point for its successor.
// Restore-previous copies the untouched canvas first. Restore-background
// clears only the patch, and only after the displayed image is complete.
unverified proc gifPatch(p,desc,end,control,dst,width,height,more) uses [load32,gifByte,gifTableSize,memAlloc,memFree,gifIndices,gifColor,store32,copyMem,gifFill] {
    [load32,p,desc] var origin = load32(p,desc+1);
    [load32,p,desc] var dims = load32(p,desc+5);
    [dims] var w = dims%65536;
    [dims] var h = dims/65536;
    [gifByte,p,desc] var flags = gifByte(p,desc+9);
    [gifTableSize,flags] var local = gifTableSize(flags);
    [gifTableSize,gifByte,p] var global = gifTableSize(gifByte(p,10));
    [local,global] var colors = (local ? local : global)/3;
    [colors] if (!colors) { [] return 0; }
    [control,p,gifByte] var options = control ? gifByte(p,control+3) : 0;
    [options] var disposal = options/4%8;
    [options,gifByte,p,control] var transparent = options%2 ? gifByte(p,control+6) : -1;
    [transparent,colors] if (transparent>=colors) { [] return 0; }
    [w,h,memAlloc] var indices = memAlloc(w*h+4+32768);
    [indices] if (!indices) { [] return 0; }
    [gifIndices,p,desc,local,end,indices,w,h] if (!gifIndices(p,desc+10+local,end,indices,w*h)) {
        [memFree,indices] memFree(indices);
        [] return 0;
    }
    // The palette now reuses the first 1024 bytes of dictionary space.
    [indices,w,h] var palette = indices+w*h+4;
    [local,desc] var at = local ? desc+10 : 13;
    [] var i = 0;
    [i,colors] while (i<colors) {
        [store32,palette,i,gifColor,p,at] store32(palette,4*i,gifColor(p,at+i*3));
        [i] i = i+1;
    }
    [width,height] var stride = width*height*4;
    [more,disposal] if (more && disposal==3) { [copyMem,dst,stride] copyMem(dst+stride,dst,stride); }
    [dst,origin,width] var base = dst+4*(origin%65536+width*(origin/65536));
    [] var y = 0;
    [] var pass = 0;
    [flags] var step = flags/64%2 ? 8 : 1;
    [] i = 0;
    [i,w,h] while (i<w*h) {
        [base,width,y] var row = base+4*y*width;
        [] var x = 0;
        [x,w] while (x<w) {
            [load32,indices,i,x] var index = load32(indices,i+x)%256;
            [index,colors] if (index>=colors) { [memFree,indices] memFree(indices); [] return 0; }
            [index,transparent] if (index!=transparent) {
                [store32,row,x,load32,palette,index] store32(row,4*x,load32(palette,4*index));
            }
            [x] x = x+1;
        }
        [i,w] i = i+w;
        [y,step] y = y+step;
        [y,h,step,pass] while (step>1 && y>=h && pass<3) {
            [pass] pass = pass+1;
            [pass] y = pass==1 ? 4 : pass==2 ? 2 : 1;
            [y] step = y*2;
        }
    }
    [indices,memFree] memFree(indices);
    [more,disposal] if (more && disposal!=3) {
        [copyMem,dst,stride] copyMem(dst+stride,dst,stride);
        [disposal] if (disposal==2) {
            [gifByte,p] var bg = gifByte(p,11);
            [transparent,bg,global,gifColor,p] var color = transparent<0 && bg<global/3 ? gifColor(p,13+3*bg) : 0;
            [gifFill,base,stride,width,w,h,color] gifFill(base+stride,width,w,h,color);
        }
    }
    [] return 1;
}

// Validate the full container before allocating the frame bank. On a
// second pass, decompress only within the checked sub-block bounds.
unverified proc scanGIF(p,n,w,h,delays,limit,pixels) uses [load32,gifByte,gifTableSize,store32,validExtent,gifPatch,gifColor,gifFill,rasterRejected] {
    [validExtent,w,h] if (!validExtent(w,h)) { [rasterRejected] rasterRejected(1); [] return -1; }
    [n,delays] if (n<14 || !delays) { [] return -1; }
    [load32,p] var version = load32(p,4)%65536;
    [version] if (version!=24887 && version!=24889) { [] return -1; }
    [gifTableSize,gifByte,p] var at = 13+gifTableSize(gifByte(p,10));
    [at,n] if (at>n) { [] return -1; }
    [] var control = 0;
    [] var count = 0;
    [] var delay = -1;
    [] var blocks = 0;
    [at,n] while (at<n) {
        [at] var desc = at;
        [gifByte,p,at] var kind = gifByte(p,at);
        [kind] if (kind==59) {
            [at,n,count,delay] return at+1==n && count && delay<0 ? count : -1;
        }
        [kind] if (kind==33) {
            [at,n] if (at+3>n) { [] return -1; }
            [gifByte,p,at] var extensionType = gifByte(p,at+1);
            // Graphic control extension. Plain text blocks cannot be
            // represented as a decoded paint layer.
            [extensionType] if (extensionType==1) { [] return -1; }
            [extensionType] if (extensionType==249) {
                [at,n,delay,gifByte,p] if (at+8>n || delay>=0 || gifByte(p,at+2)!=4 ||
                    gifByte(p,at+3)/4%8>3 || gifByte(p,at+7)) { [] return -1; }
                [load32,p,at] delay = load32(p,at+4)%65536;
                [at] control = at;
            }
            [at] at = at+2;
        } else {
            [kind,at,n] if (kind!=44 || at+11>n) { [] return -1; }
            [count,limit] if (count>=limit) { [rasterRejected] rasterRejected(9); [] return -1; }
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
        [at,n] if (at>=n) { [] return -1; }
        [kind] if (kind==44) {
            [pixels] if (pixels) {
                [count,control,gifByte,p] if (count==1 && (!control || !(gifByte(p,control+3)%2))) {
                    [gifByte,p] var bg = gifByte(p,11);
                    [bg,gifTableSize,gifByte,p] if (bg<gifTableSize(gifByte(p,10))/3) {
                        [gifFill,pixels,w,h,gifColor,p,bg] gifFill(pixels,w,w,h,gifColor(p,13+3*bg));
                    }
                }
                [gifPatch,p,desc,at,control,pixels,w,h,count,limit] if (!gifPatch(p,desc,at,control,
                    pixels+4*w*h*(count-1),w,h,count<limit)) { [] return -1; }
            }
            [] control = 0;
        }
        [at] at = at+1;
    }
    [] return -1;
}

// A CRC covers compressed bytes, not the validity of the zlib stream.
// ImageIO may recover an earlier frame even when a later stream is bad.
// Check the exact scanline count, every filter byte and the input length.
unverified proc validAnimationStream(data,row,height) uses [msg,memAlloc,store64,load64,abiCall,symbol,load32,memFree,maxPlaneBytes,maxCanvasSide] {
    [msg,data] var size = msg(data,"length");
    [row,height] var bytes = row*height;
    // Each decoded row starts with one filter byte before the pixel data.
    [size,bytes,maxPlaneBytes,maxCanvasSide] if (!size || bytes<1 || bytes>maxPlaneBytes()+maxCanvasSide()) { [] return 0; }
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
unverified proc scanAPNG(p,n,w,h,delays,limit) uses [load32,exportSwap,abiCall,symbol,library,store32,validExtent,animationBits,msg,msg1,msg2,classOf,validAnimationStream,apngFrameLimit,rasterRejected] {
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
            [n] if (n>268435456) { [rasterRejected] rasterRejected(268435456); [] return -1; }
            [validExtent,w,h] if (!validExtent(w,h)) { [rasterRejected] rasterRejected(1); [] return -1; }
            [count,frames,still,bits,size,library] if (count || frames || still || !bits || size!=8 ||
                !library("/usr/lib/libz.1.dylib")) { [] return -1; }
            [exportSwap,load32,p,at] count = exportSwap(load32(p,at+8));
            [count,limit] if (count>limit) { [rasterRejected] rasterRejected(9); [] return -1; }
            [count,delays] if (count<1 || !delays) { [] return -1; }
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
                [frames] if (frames!=1) { [] return -1; }
                [payload,size,apngFrameLimit] if (payload+size>apngFrameLimit()) { [rasterRejected] rasterRejected(11); [] return -1; }
                [msg2,stream,p,at,size] msg2(stream,"appendBytes:length:",p+at+8,size);
            }
            [payload,size] payload = payload+size;
        }
        [tag] if (tag==1413571686) {
            [frames,size,exportSwap,load32,p,at,sequence] if (frames<2 || size<4 ||
                exportSwap(load32(p,at+8))!=sequence) { [] return -1; }
            [payload,size,apngFrameLimit] if (payload+size-4>apngFrameLimit()) { [rasterRejected] rasterRejected(11); [] return -1; }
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

// For APNG, ImageIO resolves disposal, blend and sub-frame offsets. Accept only a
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
        [decodeIncoming,source,i,pixels,stride,w,h] var decoded = !source || decodeIncoming(source,i,pixels+stride*i,w,h);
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
unverified proc openAnimation(data) uses [msg,load32,exportSwap,scanGIF,scanAPNG,animationCapacity,memAlloc,memFree,decodeSequence,deepFileLimit,rasterRejected] {
    [msg,data] var n = msg(data,"length");
    [n] if (n<4) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [load32,p] var magic = load32(p,0);
    [magic] if (magic!=944130375 && magic!=1196314761) { [] return 0; }
    [magic] var gif = magic==944130375;
    // A static 16-bit PNG has its own, slightly larger input budget.
    // Enforce the animation limit as soon as acTL identifies an APNG.
    [gif,deepFileLimit] var fileLimit = gif ? 268435456 : deepFileLimit();
    [n,fileLimit] if (n>fileLimit) { [rasterRejected,fileLimit] rasterRejected(fileLimit); [] return -1; }
    [n] if (n<14) { [] return -1; }
    [gif,n,load32,p,exportSwap] if (!gif && (n<45 || load32(p,4)!=169478669 ||
        exportSwap(load32(p,8))!=13 || load32(p,12)!=1380206665)) { [] return -1; }
    [gif,load32,p,exportSwap] var w = gif ? load32(p,6)%65536 : exportSwap(load32(p,16));
    [gif,load32,p,exportSwap] var h = gif ? load32(p,6)/65536 : exportSwap(load32(p,20));
    // Never trust acTL or a frame count from ImageIO as an allocation
    // size. A still PNG outside the animation limits keeps its own path.
    [animationCapacity,w,h] var limit = animationCapacity(w,h);
    [limit,memAlloc] var delays = limit ? memAlloc(4*limit) : 0;
    [gif,scanGIF,scanAPNG,p,n,w,h,delays,limit] var count = gif ?
        scanGIF(p,n,w,h,delays,limit,0) : scanAPNG(p,n,w,h,delays,limit);
    [count,decodeSequence,data,w,h,delays,gif] var result = count<0 ? -1 :
        !gif && count<2 ? 0 : decodeSequence(data,count,w,h,delays,gif);
    [delays] if (delays) { [memFree,delays] memFree(delays); }
    [result] return result;
}

unverified proc decodeSequence(data,count,w,h,delays,gif) uses [incomingRate,abiCall,symbol,memAlloc,memFree,stageIncoming,scanGIF,msg] {
    [incomingRate,delays,count] var rate = incomingRate(delays,count);
    // A rate is accepted only when every exposure fits the editor.
    [rate] if (!rate) { [] return -1; }
    [gif] if (gif) {
        [memAlloc,w,h,count] var bank = memAlloc((w*h*4+16)*count);
        [bank] if (!bank) { [] return -1; }
        [scanGIF,msg,data,w,h,delays,count,bank,stageIncoming,rate] var ok =
            scanGIF(msg(data,"bytes"),msg(data,"length"),w,h,delays,count,bank+count*16)==count &&
            stageIncoming(0,count,w,h,bank,rate,delays);
        [memFree,bank] memFree(bank);
        [ok] return ok ? 1 : -1;
    }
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
