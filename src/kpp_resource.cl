// Keep resource reads inside the decoded bundle. A filename in a preset
// never grants access to another local file. Share one normalized mask
// across all the presets which reference the same member.
unverified proc kpMap(w,h) uses [msg1,classOf,msg,store32] {
    [w,h] if (w<1 || h<1 || w>512 || h>512) { [] return 0; }
    [msg1,classOf,w,h] var data = msg1(classOf("NSMutableData"),"dataWithLength:",w*h+11);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [store32,p,w] store32(p,0,w);
    [store32,p,h] store32(p,4,h);
    [data] return data;
}

// GBR v1/v2 and PAT v1 use big-endian words followed by a NUL-terminated
// label, then interleaved, uncompressed pixels. Gray GBR bytes are opacity.
unverified proc kpGimp(data,pattern) uses [msg,oraDimension,load32,kpMap,maskByte] {
    [msg,data] var p = msg(data,"bytes");
    [msg,data] var size = msg(data,"length");
    [p,size] if (!p || size<22 || size>33554432) { [] return 0; }
    [oraDimension,load32,p] var offset = oraDimension(load32(p,0));
    [oraDimension,load32,p] var version = oraDimension(load32(p,4));
    [oraDimension,load32,p] var w = oraDimension(load32(p,8));
    [oraDimension,load32,p] var h = oraDimension(load32(p,12));
    [oraDimension,load32,p] var ch = oraDimension(load32(p,16));
    [w,h,ch,offset,size,load32,p] if (w<1 || h<1 || w>8192 || h>8192 || ch<1 || ch>4 || offset<21 ||
        offset+w*h*ch!=size || load32(p,offset-4)/16777216) { [] return 0; }
    [pattern] if (pattern) {
        [version,offset,load32,p] if (version!=1 || offset<25 || load32(p,20)!=1413566535) { [] return 0; }
    } else {
        [ch,version,offset,load32,p] if ((ch!=1 && ch!=4) ||
            (version!=1 && (version!=2 || offset<29 || load32(p,20)!=1347242311))) { [] return 0; }
    }
    [w,h] var side = w>h ? w : h;
    [side,w] var cols = side>512 ? (w*512+side-1)/side : w;
    [side,h] var rows = side>512 ? (h*512+side-1)/side : h;
    [kpMap,cols,rows] var mask = kpMap(cols,rows);
    [msg,mask] var dst = msg(mask,"mutableBytes");
    [dst] if (!dst) { [] return 0; }
    [] var i = 0;
    [] var any = 0;
    [i,cols,rows] while (i<cols*rows) {
        [i,cols,w] var x = (i%cols*2+1)*w/(2*cols);
        [i,cols,h,rows] var y = (i/cols*2+1)*h/(2*rows);
        [offset,y,w,x,ch] var end = offset+(y*w+x+1)*ch;
        [load32,p,end] var sample = load32(p,end-4);
        [sample] var amount = sample/16777216;
        [pattern] if (pattern) {
            [ch,sample] var rgb = ch==3 ? sample/256 : sample;
            [ch,amount,sample,rgb] var intensity = ch<3 ? (ch==1 ? amount : sample/65536%256) :
                (77*(rgb%256)+150*(rgb/256%256)+29*(rgb/65536%256)+128)/256;
            [ch,intensity,amount] amount = ch==2 || ch==4 ? 255-amount+(intensity*amount+127)/255 : intensity;
        }
        [amount] if (amount) { [] any = 1; }
        [maskByte,dst,i,amount] maskByte(dst+8,i,amount);
        [i] i = i+1;
    }
    [any,mask] return any ? mask : 0;
}

unverified proc kpPngMap(image,pattern) uses [abiCall,symbol,kpMap,msg,newBitmap,abiVec,gfx,vec,load32,tipValue,maskByte] {
    [abiCall,symbol,image] var w = abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0);
    [abiCall,symbol,image] var h = abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0);
    [kpMap,w,h] var mask = kpMap(w,h);
    [msg,mask] var raw = msg(mask,"mutableBytes");
    [raw] if (!raw) { [] return 0; }
    [newBitmap,w,h] var ctx = newBitmap(0,w,h);
    [ctx] if (!ctx) { [] return 0; }
    [abiVec,gfx,ctx,image,vec,w,h] abiVec(gfx[13],ctx,image,0,0,0,0,vec(0,0,w,h));
    [abiCall,symbol,ctx] abiCall(symbol("CGContextFlush"),ctx,0,0,0,0,0,0);
    [abiCall,symbol,ctx] var pixels = abiCall(symbol("CGBitmapContextGetData"),ctx,0,0,0,0,0,0);
    [] var i = 0;
    [] var alpha = 0;
    [pixels,pattern,i,w,h,alpha] while (pixels && !pattern && i<w*h && !alpha) {
        [load32,pixels,i] alpha = load32(pixels,4*i)<4278190080;
        [i] i = i+1;
    }
    [] var any = 0;
    [] i = 0;
    // On a transparent pattern, preserve the difference between a black
    // thread and an empty hole by compositing over white.
    [pixels,i,w,h] while (pixels && i<w*h) {
        [load32,pixels,i] var pixel = load32(pixels,4*i);
        [pattern,tipValue,pixel,alpha] var n = pattern ? 255-pixel/16777216+255-tipValue(pixel,0) : tipValue(pixel,alpha);
        [maskByte,raw,i,n] maskByte(raw+8,i,n);
        [n] if (n) { [] any = 1; }
        [i] i = i+1;
    }
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [any,mask] return any ? mask : 0;
}

unverified proc kpDecodeMask(data,pattern) uses [msg,load32,kpGimp,abiCall,symbol,rasterDimensions,scaledRaster,kpPngMap,releaseImage,kppSafePNG] {
    [msg,data] var n = msg(data,"length");
    [n] if (n<12 || n>33554432) { [] return 0; }
    [load32,msg,data] if (load32(msg(data,"bytes"),0)!=1196314761) { [kpGimp,data,pattern] return kpGimp(data,pattern); }
    [kppSafePNG,data] var png = kppSafePNG(data);
    [png] if (!png) { [] return 0; }
    [abiCall,symbol,png] var source = abiCall(symbol("CGImageSourceCreateWithData"),png,0,0,0,0,0,0);
    [source] if (!source) { [] return 0; }
    [rasterDimensions,source,abiCall,symbol,scaledRaster] var image = rasterDimensions(source) && abiCall(symbol("CGImageSourceGetCount"),source,0,0,0,0,0,0)==1 ?
        scaledRaster(source,512) : 0;
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [image] if (!image) { [] return 0; }
    [kpPngMap,image,pattern] var mask = kpPngMap(image,pattern);
    [releaseImage,image] releaseImage(image);
    [mask] return mask;
}

unverified proc kpResourceKey(files,name,pattern) uses [msg,ns,msg1] {
    [files,name,msg] if (!files || !name || !msg(name,"length")) { [] return 0; }
    [ns,pattern] var prefix = ns(pattern ? "patterns/" : "brushes/");
    [msg,name] var leaf = msg(name,"lastPathComponent");
    [msg1,prefix,leaf] var full = msg1(prefix,"stringByAppendingString:",leaf);
    [msg1,files,full] if (msg1(files,"objectForKey:",full)) { [full] return full; }
    [msg,files] var keys = msg(files,"keyEnumerator");
    [msg,keys] var key = msg(keys,"nextObject");
    [] var match = 0;
    [key] while (key) {
        [msg1,key,prefix,msg,leaf] if (msg1(key,"hasPrefix:",prefix) && !msg1(msg(key,"lastPathComponent"),"caseInsensitiveCompare:",leaf)) {
            [match] if (match) { [] return 0; }
            [key] match = key;
        }
        [msg,keys] key = msg(keys,"nextObject");
    }
    [match] return match;
}

unverified proc kpResolve(record,files,cache,pattern) uses [kpText,kpData,kpResourceKey,msg1,kpDecodeMask,msg2,kpSet,ns,kpInt,msg,load32,kpNum,oraDimension] {
    [kpText,record,pattern] var name = kpText(record,pattern ? "pattern" : "tip");
    [kpData,record,pattern] var raw = kpData(record,pattern ? "patternData" : "tipData");
    [name,raw] if (!name && !raw) { [] return 0; }
    [raw,kpResourceKey,files,name,pattern] var key = raw ? 0 : kpResourceKey(files,name,pattern);
    [raw,key,msg1,files] var data = raw ? raw : key ? msg1(files,"objectForKey:",key) : 0;
    [data] if (!data) { [pattern] return pattern ? 5 : 4; }
    [key,msg1,cache] var mask = key ? msg1(cache,"objectForKey:",key) : 0;
    [mask] if (!mask) {
        [kpDecodeMask,data,pattern] mask = kpDecodeMask(data,pattern);
        [mask] if (!mask) { [] return 1; }
        [key] if (key) { [msg2,cache,mask,key] msg2(cache,"setObject:forKey:",mask,key); }
    }
    [kpSet,record,pattern,mask] kpSet(record,pattern ? "patternMask" : "tipMask",mask);
    [msg1,record,ns,pattern] msg1(record,"removeObjectForKey:",ns(pattern ? "patternData" : "tipData"));
    [pattern,kpInt,record] if (!pattern && !kpInt(record,"diameter")) {
        // Keep the nominal brush size even when the mask was reduced
        // to 512 pixels. The decoder already checked these dimensions.
        [msg,data] var p = msg(data,"bytes");
        [load32,p] var start = load32(p,0)==1196314761 ? 16 : 8;
        [oraDimension,load32,p,start] var w = oraDimension(load32(p,start));
        [oraDimension,load32,p,start] var h = oraDimension(load32(p,start+4));
        [kpInt,record] var scale = kpInt(record,"tipScale");
        [w,h,scale] var d = ((w>h ? w : h)*(scale>0 ? scale : 100)+50)/100;
        [d] if (d>200 || d<1) { [kpNum,record] kpNum(record,"approx",1); }
        [kpNum,record,d] kpNum(record,"diameter",d>200 ? 200 : d<1 ? 1 : d);
    }
    [] return 0;
}
