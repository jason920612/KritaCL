// APNG reuses each losslessly encoded PNG's compressed scanlines. The
// first cel remains readable as a normal PNG. Full-size SOURCE frames
// replace every pixel, including transparent holes left by a moving cel.
// Chunk integers are big endian except the four literal ASCII tag bytes.
unverified proc apngChunk(output,name,size) uses [msg,msg1,store32,exportSwap,copyMem,utf] {
    [msg,output] var start = msg(output,"length");
    [size,start] if (size<0 || start+size+12>268435456) { [] return 0; }
    // Newly appended bytes are zero, including offsets, disposal and blend.
    [msg1,output,size] msg1(output,"increaseLengthBy:",size+12);
    [msg,output] var ptr = msg(output,"mutableBytes");
    [ptr] if (!ptr) { [] return 0; }
    [ptr,start] var chunk = ptr+start;
    [store32,chunk,exportSwap,size] store32(chunk,0,exportSwap(size));
    [copyMem,chunk,utf,name] copyMem(chunk+4,utf(name),4);
    [chunk] return chunk;
}

// Finish the chunk before any further append can move mutableBytes.
unverified proc apngFinish(chunk,size) uses [abiCall,symbol,store32,exportSwap] {
    [abiCall,symbol,chunk,size] var crc = abiCall(symbol("crc32"),0,chunk+4,size+4,0,0,0,0);
    [store32,chunk,size,exportSwap,crc] store32(chunk,size+8,exportSwap(crc));
    [] return 1;
}

unverified proc apngControl(output,index,sequence,fps) uses [apngChunk,store32,exportSwap,celCount,apngFinish,celHold,celLayer,docWidth,docHeight] {
    [index] if (!index) {
        [apngChunk,output] var loop = apngChunk(output,"acTL",8);
        [loop] if (!loop) { [] return 0; }
        // Zero plays means repeat forever.
        [store32,loop,exportSwap,celCount] store32(loop,8,exportSwap(celCount()));
        [apngFinish,loop] apngFinish(loop,8);
    }
    [celHold,celLayer,index] var hold = celHold(celLayer(index));
    [hold] if (hold<1 || hold>240) { [] return 0; }
    [apngChunk,output] var frame = apngChunk(output,"fcTL",26);
    [frame] if (!frame) { [] return 0; }
    [store32,frame,exportSwap,sequence] store32(frame,8,exportSwap(sequence));
    [store32,frame,exportSwap,docWidth] store32(frame,12,exportSwap(docWidth()));
    [store32,frame,exportSwap,docHeight] store32(frame,16,exportSwap(docHeight()));
    // The numerator and denominator are two network-order uint16 fields.
    [store32,frame,exportSwap,hold,fps] store32(frame,28,exportSwap(hold*65536+fps));
    [apngFinish,frame] return apngFinish(frame,26);
}

// The largest RGBA8 cel occupies 126.5625 MiB before scanline filters,
// compression and framing. Keep the full animation limit at 256 MiB.
unverified proc apngFrameLimit() uses [] { [] return 150994944; }

// Return the next sequence number or zero on failure. fcTL and every
// fdAT share a sequence. IDAT is the only frame payload without a number.
unverified proc apngFrame(output,index,sequence,fps) uses [animationPixels,celLayer,snapshot,docWidth,docHeight,encodeBitmap,releaseImage,msg,apngFrameLimit,completeRaster,load32,exportSwap,msg2,apngControl,apngChunk,store32,copyMem,apngFinish] {
    [animationPixels,celLayer,index] var pixels = animationPixels(celLayer(index),0);
    [pixels] if (!pixels) { [] return 0; }
    [snapshot,pixels,docWidth,docHeight] var image = snapshot(pixels,docWidth(),docHeight());
    [image] if (!image) { [] return 0; }
    [encodeBitmap,image] var data = encodeBitmap(image,4);
    [releaseImage,image] releaseImage(image);
    [msg,data] var length = msg(data,"length");
    [length,apngFrameLimit,completeRaster,data] if (length<57 || length>apngFrameLimit() || !completeRaster(data,length)) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    // Each cel must use the same noninterlaced 8-bit RGBA layout.
    [load32,p,exportSwap,docWidth,docHeight] if (exportSwap(load32(p,8))!=13 ||
        load32(p,12)!=1380206665 || exportSwap(load32(p,16))!=docWidth() ||
        exportSwap(load32(p,20))!=docHeight() || load32(p,24)!=1544 || load32(p,28)%256) { [] return 0; }
    [] var at = 33;
    [] var started = 0;
    [at,length] while (at+12<=length-12) {
        [exportSwap,load32,p,at] var size = exportSwap(load32(p,at));
        [at,size,length] if (at+size+12>length-12) { [] return 0; }
        [load32,p,at] if (load32(p,at+4)==1413563465) {
            [started] if (!started) {
                // Retain the first PNG's signature, IHDR and color profile.
                [index] if (!index) { [msg2,output,p,at] msg2(output,"appendBytes:length:",p,at); }
                [apngControl,output,index,sequence,fps] if (!apngControl(output,index,sequence,fps)) { [] return 0; }
                [sequence] sequence = sequence+1;
                [] started = 1;
            }
            [index] if (!index) {
                [msg2,output,p,at,size] msg2(output,"appendBytes:length:",p+at,size+12);
            } else {
                [apngChunk,output,size] var chunk = apngChunk(output,"fdAT",size+4);
                [chunk] if (!chunk) { [] return 0; }
                [store32,chunk,exportSwap,sequence] store32(chunk,8,exportSwap(sequence));
                [copyMem,chunk,p,at,size] copyMem(chunk+12,p+at+8,size);
                [apngFinish,chunk,size] apngFinish(chunk,size+4);
                [sequence] sequence = sequence+1;
            }
        }
        [at,size] at = at+size+12;
    }
    [at,length,started,sequence] return at==length-12 && started ? sequence : 0;
}

unverified proc encodeAPNG(fps) uses [swapVerifyLayers,msg,celCount,celCapacity,library,classOf,animationPreview,memAlloc,docBytes,apngFrame,memFree,apngChunk,apngFinish] {
    [celCount] var count = celCount();
    [fps,count,celCapacity] if (fps<1 || fps>60 || count<1 || count>celCapacity()) { [] return 0; }
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [library] if (!library("/usr/lib/libz.1.dylib")) { [] return 0; }
    [msg,classOf] var output = msg(classOf("NSMutableData"),"data");
    [output] if (!output) { [] return 0; }
    // Use the very same frame renderer without disturbing its live preview.
    [animationPreview] var live = animationPreview[0];
    [memAlloc,docBytes] var scratch = memAlloc(docBytes());
    [scratch] if (!scratch) { [] return 0; }
    [animationPreview,scratch] animationPreview[0] = scratch;
    [] var sequence = 0;
    [] var i = 0;
    [i,count] while (i<count) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [apngFrame,output,i,sequence,fps] sequence = apngFrame(output,i,sequence,fps);
        [msg,pool] msg(pool,"drain");
        [sequence] if (!sequence) { [count] i = count; }
        [i] i = i+1;
    }
    [animationPreview,live] animationPreview[0] = live;
    [memFree,scratch] memFree(scratch);
    [sequence] if (!sequence) { [] return 0; }
    [apngChunk,output] var end = apngChunk(output,"IEND",0);
    [end,apngFinish,output] return end && apngFinish(end,0) ? output : 0;
}

unverified proc saveAPNG(url,fps) uses [msg,encodeAPNG,msg2] {
    [url,msg] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [encodeAPNG,fps] var data = encodeAPNG(fps);
    [data,msg2,url] return data && msg2(data,"writeToURL:atomically:",url,1) ? 1 : 0;
}

unverified proc saveAPNGPanel(fps) uses [celCount,animationLimitAlert,classOf,msg,msg1,ns,encodeAPNG,presentAnimationCopy,tr] {
    [fps,celCount] if (fps<1 || fps>60 || !celCount()) { [] return -1; }
    [animationLimitAlert] if (animationLimitAlert()) { [] return 0; }
    [classOf,msg] var panel = msg(classOf("NSSavePanel"),"savePanel");
    [panel] if (!panel) { [] return -1; }
    [msg1,panel,ns,tr] msg1(panel,"setMessage:",ns(tr(
        "由下往上循環播放繪圖層，包含隱藏層。保留停留時間與底色，套用遮罩與可見濾鏡圖層，略過繪圖層混合模式與群組效果。檔案上限 256 MiB。",
        "Loop through paint layers including hidden ones, bottom to top, with frame timing, canvas background, masks and visible filter layers. Paint blend modes and group effects are skipped. File limit 256 MiB.")));
    [msg1,panel,ns,tr] msg1(panel,"setNameFieldStringValue:",ns(tr("未命名.png","Untitled.png")));
    [msg1,panel,ns,tr] msg1(panel,"setPrompt:",ns(tr("輸出 APNG","Export APNG")));
    [msg1,panel] msg1(panel,"setCanCreateDirectories:",1);
    [msg1,panel] msg1(panel,"setAllowsOtherFileTypes:",0);
    [msg1,classOf,ns] var type = msg1(classOf("UTType"),"typeWithIdentifier:",ns("public.png"));
    [type] if (type) {
        [msg1,panel,classOf,type] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",type));
    } else {
        [msg1,panel,classOf,ns] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("png")));
    }
    [presentAnimationCopy,panel,encodeAPNG,fps] return presentAnimationCopy(panel,encodeAPNG(fps));
}
