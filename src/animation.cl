// Bottom layer first. Each frame is a single unblended cel over white.
// Ignore stack visibility so the artist can isolate a cel for editing.
// Export has its own scratch buffer and never overwrites the live preview.
buffer animationPreview[1];

unverified proc composeFrame(index,dst) uses [layerPointer,layerOpacity,copyMem,blankPlanes,snapshot,newBitmap,abiVec,abiCall,qvec,vec,gfx,releaseImage,docBytes,docWidth,docHeight] {
    [layerPointer,index] var src = layerPointer(index);
    [src,dst] if (!src || !dst) { [] return 0; }
    [copyMem,dst,blankPlanes,docBytes] copyMem(dst,blankPlanes[1],docBytes());
    [layerOpacity,index] var opacity = layerOpacity(index);
    [opacity] if (!opacity) { [dst] return dst; }
    [snapshot,src,docWidth,docHeight] var image = snapshot(src,docWidth(),docHeight());
    [image] if (!image) { [] return 0; }
    [newBitmap,dst,docWidth,docHeight] var context = newBitmap(dst,docWidth(),docHeight());
    [context] if (context) {
        [abiVec,gfx,context,qvec,opacity] abiVec(gfx[21],context,0,0,0,0,0,qvec((opacity*256+50)/100,0,0,0));
        [abiVec,gfx,context,image,vec,docWidth,docHeight] abiVec(gfx[13],context,image,0,0,0,0,vec(0,0,docWidth(),docHeight()));
        [abiCall,gfx,context] abiCall(gfx[2],context,0,0,0,0,0,0);
    }
    [releaseImage,image] releaseImage(image);
    [context,dst] return context ? dst : 0;
}

// Stable pointer, owned by this module, valid until the next frame.
unverified proc animationFrame(index) uses [layerCount,animationPreview,memAlloc,composeFrame] {
    [index,layerCount] if (index<0 || index>=layerCount()) { [] return 0; }
    [animationPreview] if (!animationPreview[0]) {
        [animationPreview,memAlloc] animationPreview[0] = memAlloc(16777216);
    }
    [composeFrame,index,animationPreview] return composeFrame(index,animationPreview[0]);
}

// GIF delays are whole centiseconds. Round cumulative timestamps so a
// 12 fps loop of 12 cels lasts one second. Some viewers stretch a delay
// below 2 cs to 100 ms, so the exported rate tops out at 50 fps.
unverified proc gifTicks(i,fps) uses [] {
    [fps,i] if (fps<1 || fps>60 || i<0 || i>=12) { [] return 0; }
    [fps] if (fps>=50) { [] return 2; }
    [i,fps] return ((i+1)*100+fps/2)/fps-(i*100+fps/2)/fps;
}

unverified proc gifProperties(key,value) uses [msg2,classOf,load64,symbol] {
    [msg2,classOf,value,key] var gif = msg2(classOf("NSDictionary"),"dictionaryWithObject:forKey:",value,key);
    [msg2,classOf,gif,load64,symbol] return msg2(classOf("NSDictionary"),"dictionaryWithObject:forKey:",gif,load64(symbol("kCGImagePropertyGIFDictionary")));
}

unverified proc gifAdd(destination,scratch,index,fps) uses [composeFrame,snapshot,msg3,classOf,gifTicks,gifProperties,load64,symbol,abiCall,releaseImage,docWidth,docHeight] {
    [composeFrame,index,scratch] if (!composeFrame(index,scratch)) { [] return 0; }
    [snapshot,scratch,docWidth,docHeight] var frame = snapshot(scratch,docWidth(),docHeight());
    [frame] if (!frame) { [] return 0; }
    [msg3,classOf,gifTicks,index,fps] var delay = msg3(classOf("NSDecimalNumber"),"decimalNumberWithMantissa:exponent:isNegative:",gifTicks(index,fps),-2,0);
    [gifProperties,load64,symbol,delay] var options = gifProperties(load64(symbol("kCGImagePropertyGIFDelayTime")),delay);
    [abiCall,symbol,destination,frame,options] abiCall(symbol("CGImageDestinationAddImage"),destination,frame,options,0,0,0,0);
    [releaseImage,frame] releaseImage(frame);
    [] return 1;
}

unverified proc saveGIF(url,fps) uses [layerCount,msg,classOf,gifTicks,abiCall,symbol,ns,msg1,gifProperties,load64,memAlloc,gifAdd,memFree,msg2,docBytes] {
    [layerCount] var count = layerCount();
    [url,msg,count,gifTicks,fps] if (!url || !msg(url,"isFileURL") || !gifTicks(count-1,fps)) { [] return 0; }
    // ImageIO completes encoding in memory before the atomic file replace.
    [msg,classOf] var data = msg(classOf("NSMutableData"),"data");
    [data] if (!data) { [] return 0; }
    [abiCall,symbol,data,ns,count] var destination = abiCall(symbol("CGImageDestinationCreateWithData"),data,ns("com.compuserve.gif"),count,0,0,0,0);
    [destination] if (!destination) { [] return 0; }
    [msg1,classOf] var repeat = msg1(classOf("NSNumber"),"numberWithInteger:",0);
    [gifProperties,load64,symbol,repeat] var options = gifProperties(load64(symbol("kCGImagePropertyGIFLoopCount")),repeat);
    [abiCall,symbol,destination,options] abiCall(symbol("CGImageDestinationSetProperties"),destination,options,0,0,0,0,0);
    [memAlloc,docBytes] var scratch = memAlloc(docBytes());
    [] var i = 0;
    [i,count,gifAdd,destination,scratch,fps] while (i<count && gifAdd(destination,scratch,i,fps)) {
        [i] i = i+1;
    }
    [i,count,abiCall,symbol,destination] var ok = i==count && abiCall(symbol("CGImageDestinationFinalize"),destination,0,0,0,0,0,0);
    [abiCall,symbol,destination] abiCall(symbol("CFRelease"),destination,0,0,0,0,0,0);
    [memFree,scratch] memFree(scratch);
    [ok,msg,data,msg2,url] return ok && msg(data,"length") && msg2(data,"writeToURL:atomically:",url,1) ? 1 : 0;
}

// Match the other export panels: 1 saved, 0 cancelled, -1 error.
unverified proc saveGIFPanel(fps) uses [gifTicks,classOf,msg,msg1,ns,saveGIF] {
    [gifTicks,fps] if (!gifTicks(0,fps)) { [] return -1; }
    [classOf,msg] var panel = msg(classOf("NSSavePanel"),"savePanel");
    [panel] if (!panel) { [] return -1; }
    [msg1,panel,ns] msg1(panel,"setMessage:",ns("由下往上將每個圖層輸出為一格，包括隱藏的圖層。忽略混合模式和遮罩。"));
    [msg1,panel,ns] msg1(panel,"setNameFieldStringValue:",ns("未命名.gif"));
    [msg1,panel,ns] msg1(panel,"setPrompt:",ns("輸出動畫"));
    [msg1,panel] msg1(panel,"setCanCreateDirectories:",1);
    [msg1,panel] msg1(panel,"setAllowsOtherFileTypes:",0);
    [msg1,classOf,ns] var type = msg1(classOf("UTType"),"typeWithIdentifier:",ns("com.compuserve.gif"));
    [type] if (type) {
        [msg1,panel,classOf,type] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",type));
    } else {
        [msg1,panel,classOf,ns] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("gif")));
    }
    [msg,panel] var response = msg(panel,"runModal");
    [response] if (response!=1) { [response] return response==0 ? 0 : -1; }
    [saveGIF,msg,panel,fps] return saveGIF(msg(panel,"URL"),fps) ? 1 : -1;
}
