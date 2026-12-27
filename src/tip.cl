// ImageIO validates the original type, dimensions and single-frame count.
// Decode to at most 256 x 256, independent of the current canvas size.
unverified proc tipImage(image) uses [abiCall,symbol,newBitmap,abiVec,gfx,vec,installTip] {
    [abiCall,symbol,image] var w = abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0);
    [abiCall,symbol,image] var h = abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0);
    [w,h] if (w<1 || h<1 || w>256 || h>256) { [] return 0; }
    [newBitmap,w,h] var ctx = newBitmap(0,w,h);
    [ctx] if (!ctx) { [] return 0; }
    [abiVec,gfx,ctx,image,vec,w,h] abiVec(gfx[13],ctx,image,0,0,0,0,vec(0,0,w,h));
    [abiCall,symbol,ctx] abiCall(symbol("CGContextFlush"),ctx,0,0,0,0,0,0);
    [abiCall,symbol,ctx] var pixels = abiCall(symbol("CGBitmapContextGetData"),ctx,0,0,0,0,0,0);
    [installTip,pixels,w,h] var ok = installTip(pixels,w,h);
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [ok] return ok;
}

unverified proc importTip(url) uses [readRaster,abiCall,symbol,msg1,ns,rasterDimensions,scaledRaster,tipImage,releaseImage] {
    [readRaster,url] var data = readRaster(url);
    [data] if (!data) { [] return 0; }
    [abiCall,symbol,data] var source = abiCall(symbol("CGImageSourceCreateWithData"),data,0,0,0,0,0,0);
    [source] if (!source) { [] return 0; }
    [abiCall,symbol,source] var type = abiCall(symbol("CGImageSourceGetType"),source,0,0,0,0,0,0);
    [type,msg1,ns,rasterDimensions,source,scaledRaster] var image = type &&
        msg1(type,"isEqualToString:",ns("public.png")) && rasterDimensions(source) ? scaledRaster(source,256) : 0;
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [image] if (!image) { [] return 0; }
    [tipImage,image] var ok = tipImage(image);
    [releaseImage,image] releaseImage(image);
    [ok] return ok;
}

// Store only a compact opacity mask. No file path, original image pixels
// or metadata are retained. Two dimensions plus four alpha bytes per word.
unverified proc tipStore(defaults) uses [tipReady,tipInfo,msg1,msg2,classOf,msg,store32,tipIntegral,ns] {
    [defaults,tipReady] if (!defaults || !tipReady()) { [] return 0; }
    [tipInfo] var w = tipInfo[0];
    [tipInfo] var h = tipInfo[1];
    [msg1,classOf,w,h] var data = msg1(classOf("NSMutableData"),"dataWithLength:",8+4*((w*h+3)/4));
    [msg,data] var bytes = msg(data,"mutableBytes");
    [bytes] if (!bytes) { [] return 0; }
    [store32,bytes,w] store32(bytes,0,w);
    [store32,bytes,h] store32(bytes,4,h);
    [] var packed = 0;
    [] var place = 1;
    [] var i = 0;
    [i,w,h] while (i<w*h) {
        [i,w] var k = i/w*257+i%w;
        [tipIntegral,k] var alpha = tipIntegral[k+258]-tipIntegral[k+257]-tipIntegral[k+1]+tipIntegral[k];
        [packed,alpha,place] packed = packed+alpha*place;
        [i,w,h] if (i%4==3 || i+1==w*h) {
            [store32,bytes,i,packed] store32(bytes,8+4*(i/4),packed);
            [] packed = 0;
            [] place = 1;
        } else { [place] place = place*256; }
        [i] i = i+1;
    }
    [msg2,defaults,data,ns] msg2(defaults,"setObject:forKey:",data,ns("KritaCL.Tip.v1"));
    [] return 1;
}

unverified proc tipRestore(defaults) uses [msg1,ns,classOf,msg,load32,memAlloc,store32,installTip,memFree] {
    [msg1,defaults,ns] var data = msg1(defaults,"objectForKey:",ns("KritaCL.Tip.v1"));
    [data,msg1,classOf,msg] if (!data || !msg1(data,"isKindOfClass:",classOf("NSData")) ||
        msg(data,"length")<12 || msg(data,"length")>65544) { [] return 0; }
    [msg,data] var bytes = msg(data,"bytes");
    [bytes] if (!bytes) { [] return 0; }
    [load32,bytes] var w = load32(bytes,0);
    [load32,bytes] var h = load32(bytes,4);
    [w,h,msg,data] if (w<1 || h<1 || w>256 || h>256 || msg(data,"length")!=8+4*((w*h+3)/4)) { [] return 0; }
    [memAlloc,w,h] var raw = memAlloc(4*w*h);
    [raw] if (!raw) { [] return 0; }
    [] var i = 0;
    [] var packed = 0;
    [i,w,h] while (i<w*h) {
        [i] if (!(i%4)) { [load32,bytes,i] packed = load32(bytes,8+i); }
        [store32,raw,i,packed] store32(raw,4*i,(packed%256)*16777216);
        [packed] packed = packed/256;
        [i] i = i+1;
    }
    [installTip,raw,w,h] var ok = installTip(raw,w,h);
    [memFree,raw] memFree(raw);
    [ok] return ok;
}

// 1 imported, 0 cancelled, -1 unavailable, invalid or empty tip.
unverified proc importTipPanel() uses [msg,classOf,msg1,ns,importTip,tipStore,tr] {
    [msg,classOf] var panel = msg(classOf("NSOpenPanel"),"openPanel");
    [panel] if (!panel) { [] return -1; }
    [msg1,panel] msg1(panel,"setCanChooseDirectories:",0);
    [msg1,panel] msg1(panel,"setAllowsMultipleSelection:",0);
    [msg1,panel,ns,tr] msg1(panel,"setPrompt:",ns(tr("匯入筆尖","Import Brush Tip")));
    [msg1,panel,ns,tr] msg1(panel,"setMessage:",ns(tr(
        "請選擇透明背景或白底黑圖的 PNG。最長邊會縮至 256 像素以內。",
        "Choose a PNG with a transparent background or black artwork on white. If needed, the longest side will be scaled down to 256 px.")));
    [msg1,classOf,ns] var type = msg1(classOf("UTType"),"typeWithIdentifier:",ns("public.png"));
    [type] if (type) {
        [msg1,panel,classOf,type] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",type));
    } else {
        [msg1,panel,classOf,ns] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("png")));
    }
    [msg,panel] var response = msg(panel,"runModal");
    [response] if (response!=1) { [response] return response==0 ? 0 : -1; }
    [importTip,msg,panel] if (!importTip(msg(panel,"URL"))) { [] return -1; }
    [tipStore,msg,classOf] tipStore(msg(classOf("NSUserDefaults"),"standardUserDefaults"));
    [] return 1;
}
