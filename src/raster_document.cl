// Preserve alpha on both paths. Opening respects the orientation-correct
// native dimensions. Adding a layer fits to the active canvas and can be
// undone as a single edit. No live plane is touched before decoding ends.
unverified proc insertRaster(pixels) uses [layerInsert,copyMem,docBytes,docTiles,editTiles,editCommit,planeAt,putSlotTag] {
    [layerInsert] var p = layerInsert();
    [p] if (p<0) { [] return 0; }
    [copyMem,p,pixels,docBytes,planeAt] copyMem(planeAt(p),pixels,docBytes());
    [] var t = 0;
    [docTiles,t] while (t<docTiles()) {
        [p,t,putSlotTag] putSlotTag(p,t,1);
        [editTiles,t] editTiles[t] = 1;
        [t] t = t+1;
    }
    [editCommit] return editCommit(1);
}

unverified proc readImage(data,asLayer) uses [rasterRejected,rasterFileLimit,completeRaster,msg,abiCall,symbol,rasterDimensions,validExtent,scaledRaster,docHeight,docWidth,releaseImage] {
    [msg,data] var size = msg(data,"length");
    [size,rasterFileLimit] if (size>rasterFileLimit()) { [rasterRejected,rasterFileLimit] return rasterRejected(rasterFileLimit()); }
    [size,data,completeRaster] if (!completeRaster(data,size)) { [] return 0; }
    [abiCall,symbol,data] var source = abiCall(symbol("CGImageSourceCreateWithData"),data,0,0,0,0,0,0);
    [source] if (!source) { [] return 0; }
    [rasterDimensions,source] var dims = rasterDimensions(source);
    [dims] var w = dims/32768;
    [dims] var h = dims%32768;
    [] var image = 0;
    [dims,asLayer,validExtent,w,h] if (dims && (asLayer || validExtent(w,h))) {
        [asLayer,docWidth,docHeight,w,h] var limit = asLayer ? (docWidth()>docHeight() ? docWidth() : docHeight()) : (w>h ? w : h);
        [scaledRaster,source,limit] image = scaledRaster(source,limit);
    } else { [dims] if (dims) { [rasterRejected] rasterRejected(1); } }
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [image,asLayer] if (image && !asLayer) {
        [abiCall,symbol,image] var width = abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0);
        [abiCall,symbol,image] var height = abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0);
        [width,height,w,h] if (!((width==w && height==h) || (width==h && height==w))) {
            [releaseImage,image] releaseImage(image);
            [] return 0;
        }
    }
    [image] return image;
}

unverified proc hasTransparency(pixels) uses [docBytes,load32] {
    [docBytes] var size = docBytes();
    [] var pos = 0;
    [pos,size] while (pos<size) {
        [load32,pixels,pos] if (load32(pixels,pos)<4278190080) { [] return 1; }
        [pos] pos = pos+4;
    }
    [] return 0;
}
unverified proc loadImageDocument(url,asLayer) uses [loadRasterData,readBoundedFile,rasterFileLimit] {
    [loadRasterData,readBoundedFile,rasterFileLimit,url,asLayer] return loadRasterData(readBoundedFile(url,rasterFileLimit()),asLayer);
}
unverified proc loadRasterData(contents,asLayer) uses [finishStroke,readImage,abiCall,symbol,setExtent,restoreExtent,memAlloc,memFree,docBytes,placeRaster,releaseImage,insertRaster,replaceDocument,store32,hasTransparency,setPaperTransparent] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [readImage,contents,asLayer] var image = readImage(contents,asLayer);
    [image] if (!image) { [] return 0; }
    [] var old = 0;
    [asLayer] if (!asLayer) {
        [abiCall,symbol,image] var w = abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0);
        [abiCall,symbol,image] var h = abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0);
        [setExtent,w,h] old = setExtent(w,h);
        [old] if (!old) { [releaseImage,image] releaseImage(image); [] return 0; }
    }
    [memAlloc,docBytes] var data = memAlloc(docBytes()+16);
    [data,placeRaster,image] var ok = data && placeRaster(data+16,image,0);
    [releaseImage,image] releaseImage(image);
    [ok] if (ok) {
        [store32,data] store32(data,0,1);
        [store32,data] store32(data,4,100);
        [asLayer,insertRaster,replaceDocument,data] ok = asLayer ? insertRaster(data+16) : replaceDocument(1,0,data+16,data);
        [ok,asLayer,hasTransparency,data] if (ok && !asLayer && hasTransparency(data+16)) {
            [setPaperTransparent] setPaperTransparent(1);
        }
    }
    [data] if (data) { [memFree,data] memFree(data); }
    [old,ok] if (old && !ok) { [restoreExtent,old] restoreExtent(old); }
    [ok] return ok;
}

unverified proc chooseDocument(asLayer) uses [msg,msg1,classOf,ns,tr] {
    [msg,classOf] var panel = msg(classOf("NSOpenPanel"),"openPanel");
    [panel] if (!panel) { [] return 0; }
    [msg1,panel] msg1(panel,"setCanChooseDirectories:",0);
    [msg1,panel] msg1(panel,"setAllowsMultipleSelection:",0);
    [msg1,panel,ns,asLayer,tr] msg1(panel,"setMessage:",ns(asLayer ?
        tr("匯入為新圖層，等比例置中並保留透明區域。",
            "Import as a new layer. The image is scaled to fit and centered, with transparency preserved.") :
        tr("開啟 ORA、KRA、PSD、KritaCL SVG、TIFF、PNG、JPEG 或逐格動畫（APNG、GIF）。",
            "Open an ORA, KRA, PSD, KritaCL SVG, TIFF, PNG, or JPEG file, or an APNG or GIF animation.")));
    [msg,classOf] var types = msg(classOf("NSMutableArray"),"array");
    [msg1,types,ns] msg1(types,"addObject:",ns("png"));
    [msg1,types,ns] msg1(types,"addObject:",ns("jpg"));
    [msg1,types,ns] msg1(types,"addObject:",ns("jpeg"));
    [asLayer] if (!asLayer) {
        [msg1,types,ns] msg1(types,"addObject:",ns("gif"));
        [msg1,types,ns] msg1(types,"addObject:",ns("apng"));
        [msg1,types,ns] msg1(types,"addObject:",ns("tiff"));
        [msg1,types,ns] msg1(types,"addObject:",ns("tif"));
        [msg1,types,ns] msg1(types,"addObject:",ns("ora"));
        [msg1,types,ns] msg1(types,"addObject:",ns("kra"));
        [msg1,types,ns] msg1(types,"addObject:",ns("psd"));
        [msg1,types,ns] msg1(types,"addObject:",ns("svg"));
    }
    [msg1,panel,types] msg1(panel,"setAllowedFileTypes:",types);
    [msg,panel] return msg(panel,"runModal")==1 ? msg(panel,"URL") : 0;
}
unverified proc addRasterPanel() uses [chooseDocument,loadImageDocument] {
    [chooseDocument] var url = chooseDocument(1);
    [url,loadImageDocument] return url ? (loadImageDocument(url,1) ? 1 : -1) : 0;
}

// SVG has its own canvas when opened via Finder or Open. The vector menu
// can instead import a same-size sheet into the current paint document.
unverified proc openVectorDocument(url) uses [svgLimit,readBoundedFile,msg,msg1,msg2,classOf,ns,openExtent,restoreExtent,svgStage,fileOperation,svgInstall,setPaperTransparent] {
    [readBoundedFile,url,svgLimit] var data = readBoundedFile(url,svgLimit());
    [data] if (!data) { [] return 0; }
    [msg,msg2,classOf,data] var text = msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",data,4);
    [text] if (!text) { [] return 0; }
    [msg,text,msg1] var header = msg(text,"length")>256 ? msg1(text,"substringToIndex:",256) : text;
    [msg1,header,ns] var fields = msg1(header,"componentsSeparatedByString:",ns("'"));
    [msg,text] msg(text,"release");
    [msg,fields] if (msg(fields,"count")<11) { [] return 0; }
    [msg,msg1,fields] var w = msg(msg1(fields,"objectAtIndex:",3),"integerValue");
    [msg,msg1,fields] var h = msg(msg1(fields,"objectAtIndex:",5),"integerValue");
    [openExtent,w,h] var old = openExtent(w,h);
    [old] if (!old) { [] return 0; }
    [svgStage,data] var stage = svgStage(data);
    [stage,fileOperation] if (!stage || fileOperation(9)!=1) {
        [restoreExtent,old] restoreExtent(old);
        [] return 0;
    }
    [setPaperTransparent] setPaperTransparent(1);
    [svgInstall,stage] return svgInstall(stage-1);
}
