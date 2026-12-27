// No window or panel. Export only to a private temporary file.
unverified proc drawUI(w,h) uses [] { [] return 0; }

unverified proc celFixture() uses [selectBox,bucket,layerAdd,layerToggle,layerSetOpacity,layerSetMode,layerToggleLock,paintSaved] {
    [] var i = 0;
    [i] while (i<12) {
        [i,layerAdd] if (i && !layerAdd()) { [] return 0; }
        [i] var x = 25+i*80;
        [selectBox,x] selectBox(x,40,x+30,100);
        [bucket,x,i] if (!bucket(x,40,i==1 || i==2 ? 255 : 16711680,i==2 ? 50 : 100)) { [] return 0; }
        [i] if (i==1) {
            [layerSetOpacity] layerSetOpacity(50);
            [layerToggle] layerToggle(1);
        }
        [i] if (i==3) { [layerSetOpacity] layerSetOpacity(0); }
        [i] if (i==5) {
            [layerSetMode] layerSetMode(2);
            [layerToggleLock] layerToggleLock(5);
        }
        [i] i = i+1;
    }
    [paintSaved] return paintSaved();
}

// Check orientation, white background, frame isolation, pre-multiplied
// color and opacity. Tolerate the 8-bit rounding of GIF and Core Graphics.
unverified proc validCel(p,index) uses [load32] {
    [p,load32] if (!p || load32(p,4*(740*1200+40))!=4294967295) { [] return 0; }
    [] var i = 0;
    [i] while (i<12) {
        [load32,p,i] var pixel = load32(p,4*(60*1200+40+i*80));
        [i,index] if (i!=index || index==3) {
            [pixel] if (pixel!=4294967295) { [] return 0; }
        } else {
            [index] if (index==1 || index==2) {
                [pixel] if (pixel/16777216!=255 || pixel%256!=255 ||
                    pixel/256%256<126 || pixel/256%256>129 ||
                    pixel/65536%256<126 || pixel/65536%256>129) { [] return 0; }
            } else {
                [pixel] if (pixel!=4294901760) { [] return 0; }
            }
        }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc previewCases() uses [animationFrame,paintDirty,layerActive,layerVisible,layerPointer,validCel,layerShift,paintUndo,paper,selection,load32] {
    [animationFrame] if (animationFrame(-1) || animationFrame(12)) { [] return 11; }
    [animationFrame] var ptr = animationFrame(0);
    [ptr,paper,layerPointer] if (!ptr || ptr==paper[0] || ptr==layerPointer(0)) { [] return 12; }
    [] var i = 0;
    [i] while (i<12) {
        [animationFrame,i,ptr,validCel] if (animationFrame(i)!=ptr || !validCel(ptr,i)) { [i] return 13+i; }
        [i] i = i+1;
    }
    // An order change must apply immediately and remain undoable.
    [layerShift,validCel,animationFrame,paintUndo] if (!layerShift(-1) || !validCel(animationFrame(10),11) ||
        !paintUndo() || !validCel(animationFrame(10),10)) { [] return 25; }
    [paintDirty,layerActive,layerVisible,selection,load32,paper] if (paintDirty() || layerActive()!=11 ||
        layerVisible(1) || !selection[0] || selection[1]!=905 ||
        load32(paper[0],4*(60*1200+40))!=4294901760 ||
        load32(paper[0],4*(60*1200+120))!=4294967295) { [] return 26; }
    [] return 0;
}

unverified proc gifMetadata(src,index) uses [abiCall,symbol,msg1,load64,msg,classOf] {
    [index,abiCall,symbol,src] var props = index<0 ?
        abiCall(symbol("CGImageSourceCopyProperties"),src,0,0,0,0,0,0) :
        abiCall(symbol("CGImageSourceCopyPropertiesAtIndex"),src,index,0,0,0,0,0);
    [props] if (!props) { [] return -1; }
    [msg1,props,load64,symbol] var gif = msg1(props,"objectForKey:",load64(symbol("kCGImagePropertyGIFDictionary")));
    [index,msg1,gif,load64,symbol] var value = msg1(gif,"objectForKey:",load64(symbol(index<0 ?
        "kCGImagePropertyGIFLoopCount" : "kCGImagePropertyGIFUnclampedDelayTime")));
    [] var ticks = -1;
    [value] if (value) {
        [index] if (index<0) {
            [msg,value] ticks = msg(value,"integerValue");
        } else {
            [msg1,classOf,msg,value] var seconds = msg1(classOf("NSDecimalNumber"),"decimalNumberWithString:",msg(value,"stringValue"));
            [msg,msg1,seconds] ticks = msg(msg1(seconds,"decimalNumberByMultiplyingByPowerOf10:",2),"integerValue");
        }
    }
    [abiCall,symbol,props] abiCall(symbol("CFRelease"),props,0,0,0,0,0,0);
    [ticks] return ticks;
}

unverified proc gifDecode(src,index) uses [abiCall,symbol,newBitmap,abiVec,gfx,vec,releaseImage,validCel] {
    [abiCall,symbol,src,index] var frame = abiCall(symbol("CGImageSourceCreateImageAtIndex"),src,index,0,0,0,0,0);
    [frame] if (!frame) { [] return 0; }
    [abiCall,symbol,frame] var full = abiCall(symbol("CGImageGetWidth"),frame,0,0,0,0,0,0)==1200 &&
        abiCall(symbol("CGImageGetHeight"),frame,0,0,0,0,0,0)==800;
    [newBitmap] var ctx = newBitmap(0,1200,800);
    [] var ok = 0;
    [ctx] if (ctx) {
        [abiVec,gfx,ctx,frame,vec] abiVec(gfx[13],ctx,frame,0,0,0,0,vec(0,0,1200,800));
        [abiCall,symbol,ctx] var dst = abiCall(symbol("CGBitmapContextGetData"),ctx,0,0,0,0,0,0);
        [full,validCel,dst,index] ok = full && validCel(dst,index);
        [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    }
    [releaseImage,frame] releaseImage(frame);
    [ok] return ok;
}

unverified proc gifCheck(src,fps) uses [abiCall,symbol,msg1,ns,gifMetadata,gifDecode] {
    [abiCall,symbol,src] var type = abiCall(symbol("CGImageSourceGetType"),src,0,0,0,0,0,0);
    [msg1,type,ns,abiCall,symbol,src,gifMetadata] if (!msg1(type,"isEqualToString:",ns("com.compuserve.gif")) ||
        abiCall(symbol("CGImageSourceGetCount"),src,0,0,0,0,0,0)!=12 || gifMetadata(src,-1)!=0) { [] return 41; }
    [] var i = 0;
    [] var total = 0;
    [i] while (i<12) {
        [gifMetadata,src,i] var delay = gifMetadata(src,i);
        [fps,i] var expected = fps==6 ? (i%3==1 ? 16 : 17) :
            fps==12 ? (i%3==1 ? 9 : 8) : (i%6==2 ? 5 : 4);
        [delay,expected] if (delay!=expected) { [i] return 42+i; }
        [total,delay] total = total+delay;
        [fps,gifDecode,src,i] if (fps==12 && !gifDecode(src,i)) { [i] return 54+i; }
        [i] i = i+1;
    }
    [total,fps] return total*fps==1200 ? 0 : 66;
}

unverified proc gifRoundTrip(url,fps) uses [saveGIF,abiCall,symbol,gifCheck] {
    // Bad parameters cannot overwrite a previous successful export.
    [saveGIF,url,fps] if (!saveGIF(url,fps) || saveGIF(url,0) || saveGIF(url,61)) { [] return 32; }
    [abiCall,symbol,url] var src = abiCall(symbol("CGImageSourceCreateWithURL"),url,0,0,0,0,0,0);
    [src] if (!src) { [] return 34; }
    [gifCheck,src,fps] var result = gifCheck(src,fps);
    [abiCall,symbol,src] abiCall(symbol("CFRelease"),src,0,0,0,0,0,0);
    [result] return result;
}

unverified proc gifCases(url) uses [gifTicks,saveGIF,animationFrame,validCel,paintDirty,gifRoundTrip,paintRedo,layerActive] {
    [gifTicks,saveGIF] if (gifTicks(0,1)!=100 || gifTicks(1,60)!=2 || gifTicks(0,25)!=4 || saveGIF(0,12)) { [] return 31; }
    [animationFrame] var live = animationFrame(2);
    [gifRoundTrip,url] var result = gifRoundTrip(url,12);
    [result] if (!result) { [gifRoundTrip,url] result = gifRoundTrip(url,6); }
    [result] if (!result) { [gifRoundTrip,url] result = gifRoundTrip(url,24); }
    [validCel,live,paintDirty] if (!validCel(live,2) || paintDirty()) { [] return 33; }
    [paintRedo,layerActive] if (!paintRedo() || layerActive()!=10) { [] return 35; }
    [result] return result;
}

unverified proc main() uses [cocoaInit,msg,msg1,msg2,ns,classOf,graphicsInit,paintInit,celFixture,previewCases,gifCases,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit,celFixture] if (!graphicsInit() || !paintInit() || !celFixture()) { [] return 2; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("gif"));
    [previewCases] var failed = previewCases();
    [failed] if (!failed) { [gifCases,url] failed = gifCases(url); }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [msg,pool] msg(pool,"drain");
    [failed] if (failed) {
        [put] put("animation test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("preview and animated GIF tests passed\n");
    [] return 0;
}
