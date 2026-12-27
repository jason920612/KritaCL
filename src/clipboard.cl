// Retain one exact, premultiplied copy and its document coordinates. The
// cache is valid only for unchanged pasteboard contents and canvas extent.
// [0..8] pixels, left, top, width, height, board identity, change count,
// original canvas width and height.
buffer clipLocal[9];

unverified proc clipHasPixels(src,count) uses [load32] {
    [] var i = 0;
    [i,count] while (i<count) {
        [load32,src,i] if (load32(src,i*4)/16777216) { [] return 1; }
        [i] i = i+1;
    }
    [] return 0;
}

// Encode before clearing the board. The image representation is released
// before the caller may recycle the backing allocation.
unverified proc clipEncode(raw,w,h,format) uses [snapshot,releaseImage,msg,msg1,msg2,classOf] {
    [snapshot,raw,w,h] var image = snapshot(raw,w,h);
    [image] if (!image) { [] return 0; }
    [msg1,msg,classOf,image] var rep = msg1(msg(classOf("NSBitmapImageRep"),"alloc"),"initWithCGImage:",image);
    [releaseImage,image] releaseImage(image);
    [rep] if (!rep) { [] return 0; }
    [msg2,rep,format,msg,classOf] var data = msg2(rep,"representationUsingType:properties:",format,msg(classOf("NSDictionary"),"dictionary"));
    [msg,rep] msg(rep,"release");
    [data,msg] return data && msg(data,"length") ? data : 0;
}

// Read the visible 8-bit preview even when the source is protected. A cut
// must obtain edit permission before replacing the pasteboard contents.
unverified proc clipSource(cut) uses [editablePlane,finishStroke,layerActive,layerSlot,layerVisible,layerOpacity,slotLock,mattePivot,matteList] {
    [cut] if (cut) {
        [editablePlane] var p = editablePlane();
        [p,slotLock,mattePivot,matteList] return p<0 || slotLock(p) || mattePivot(matteList(p)) ? -1 : p;
    }
    [finishStroke] if (!finishStroke()) { [] return -1; }
    [layerActive] var i = layerActive();
    [layerVisible,i,layerOpacity,layerSlot] return layerVisible(i) && layerOpacity(i) ? layerSlot(i) : -1;
}

unverified proc clipCopy(board,cut) uses [swapVerifyLayers,clipSource,selection,selectionCopyRows,tileView,memAlloc,clipHasPixels,clipEncode,memFree,msg,msg2,ns,clipLocal,clearSelected,docWidth,docHeight,mattePivot,matteList,selectionWeight,matteProjected,store32,brushMix,cloneLayerKind,cloneLayerPixel] {
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [board] if (!board) { [] return 0; }
    [clipSource,cut] var p = clipSource(cut);
    [p] if (p<0) { [] return 0; }
    [selection] var left = selection[0] ? selection[1] : 0;
    [selection] var top = selection[0] ? selection[2] : 0;
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [selection,left,width] var w = selection[0] ? selection[3]-left+1 : width;
    [selection,top,height] var h = selection[0] ? selection[4]-top+1 : height;
    [memAlloc,w,h] var raw = memAlloc(w*h*4);
    [raw] if (!raw) { [] return 0; }
    // Keep excluded pixels transparent in both the local copy and PNG.
    [mattePivot,matteList,p] var pivot = mattePivot(matteList(p));
    [pivot,cloneLayerKind,p] if (pivot || cloneLayerKind(p)) {
        // Copy the selected projection without allocating another full canvas.
        [top] var y = top;
        [y,top,h] while (y<top+h) {
            [left] var x = left;
            [x,left,w] while (x<left+w) {
                [selectionWeight,x,y] var a = selectionWeight(x,y);
                [a] if (a) {
                    [matteProjected,p,y,width,x,pivot,cloneLayerPixel] var color = pivot ? matteProjected(p,y*width+x,pivot) : cloneLayerPixel(p,4*(y*width+x));
                    [store32,raw,y,top,w,x,left,a,color,brushMix] store32(raw,4*((y-top)*w+x-left),a==255 ? color : brushMix(0,color,a));
                }
                [x] x = x+1;
            }
            [y] y = y+1;
        }
    } else {
        [selectionCopyRows,raw,tileView,p,left,top,w,h] selectionCopyRows(raw,tileView(p),left,top,w,h);
    }
    [clipHasPixels,raw,w,h,clipEncode] var data = clipHasPixels(raw,w*h) ? clipEncode(raw,w,h,4) : 0;
    [data] if (!data) { [memFree,raw] memFree(raw); [] return 0; }
    [msg,board] msg(board,"clearContents");
    [msg2,board,data,ns] if (!msg2(board,"setData:forType:",data,ns("public.png"))) {
        [memFree,raw] memFree(raw);
        [] return 0;
    }
    [clipLocal] if (clipLocal[0]) { [memFree,clipLocal] memFree(clipLocal[0]); }
    [clipLocal,raw] clipLocal[0] = raw;
    [clipLocal,left] clipLocal[1] = left;
    [clipLocal,top] clipLocal[2] = top;
    [clipLocal,w] clipLocal[3] = w;
    [clipLocal,h] clipLocal[4] = h;
    [clipLocal,board] clipLocal[5] = board;
    [clipLocal,msg,board] clipLocal[6] = msg(board,"changeCount");
    [clipLocal,width] clipLocal[7] = width;
    [clipLocal,height] clipLocal[8] = height;
    // Only a successful publication permits the destructive half of Cut.
    [cut,clearSelected] return cut ? clearSelected() : 1;
}

// Premultiplied source-over on an arbitrary transparent destination.
unverified proc clipOver(dst,src) uses [] {
    [dst,src] if (!dst || src>=4278190080) { [src] return src; }
    [src] var inv = 255-src/16777216;
    [dst,src,inv] return src+
        ((dst/16777216*inv+127)/255)*16777216+
        ((dst/65536%256*inv+127)/255)*65536+
        ((dst/256%256*inv+127)/255)*256+(dst%256*inv+127)/255;
}

// Pasting into a selection centers the source there, then clips both axes.
// A floating paste keeps its source location and drops the existing mask
// so moveLayer can translate the new plane freely across the canvas.
unverified proc clipInstall(raw,w,h,left,top,floating) uses [finishStroke,selection,selectionContains,clipHasPixels,layerInsert,editablePlane,editBegin,load32,clipOver,toolWrite,selectedWrite,deselect,editCommit,docWidth,docHeight,slotLock,planeAt,mattePivot,matteList] {
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [raw,w,h,left,top,width,height] if (!raw || w<1 || h<1 || w>width || h>height || left<0 || top<0 ||
        left>width-w || top>height-h) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [] var p = -1;
    [] var startX = 0;
    [] var startY = 0;
    [w] var endX = w;
    [h] var endY = h;
    [floating] if (floating) {
        [clipHasPixels,raw,w,h] if (!clipHasPixels(raw,w*h)) { [] return 0; }
        [layerInsert] p = layerInsert();
        [p] if (p<0) { [] return 0; }
    } else {
        [editablePlane] p = editablePlane();
        [p,slotLock,mattePivot,matteList] if (p<0 || slotLock(p) || mattePivot(matteList(p))) { [] return 0; }
        [selection] if (selection[0]) {
            [selection,w] left = selection[1]+(selection[3]-selection[1]+1-w)/2;
            [selection,h] top = selection[2]+(selection[4]-selection[2]+1-h)/2;
            [selection,left] if (left<selection[1]) { [selection,left] startX = selection[1]-left; }
            [selection,top] if (top<selection[2]) { [selection,top] startY = selection[2]-top; }
            [selection,left,w] if (left+w>selection[3]+1) { [selection,left] endX = selection[3]+1-left; }
            [selection,top,h] if (top+h>selection[4]+1) { [selection,top] endY = selection[4]+1-top; }
        }
        [editBegin,p] editBegin(p);
    }
    [p,planeAt] var dst = planeAt(p);
    [] var changed = 0;
    [startY] var y = startY;
    [y,endY] while (y<endY) {
        [startX] var x = startX;
        [x,endX] while (x<endX) {
            [load32,raw,w,x,y] var ink = load32(raw,4*(y*w+x));
            [ink,floating,selection,selectionContains,left,top,x,y] if (ink &&
                (floating || !selection[5] || selectionContains(left+x,top+y))) {
                [top,left,x,y,width] var idx = (top+y)*width+left+x;
                [load32,dst,idx] var base = load32(dst,4*idx);
                [clipOver,base,ink] var color = clipOver(base,ink);
                [color,base] if (color!=base) {
                    [floating,toolWrite,selectedWrite,p,idx,color] if (floating ?
                        toolWrite(p,idx,color) : selectedWrite(p,idx,color)) { [] changed = 1; }
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    // A failed allocation or scratch write also preserves the independent
    // selection undo/redo branch. Drop it only after the layer exists.
    [changed,editCommit] if (!changed || !editCommit(1)) { [] return 0; }
    [floating] if (floating) { [deselect] deselect(); }
    [] return 1;
}

// Accept a bounded, single-image TIFF from an external pasteboard as well
// as PNG. Validate the actual type and dimensions before decoding.
unverified proc clipTIFF(source) uses [abiCall,symbol,msg,msg1,ns,load64,msg2,classOf,releaseImage,docWidth,docHeight] {
    [abiCall,symbol,source] var format = abiCall(symbol("CGImageSourceGetType"),source,0,0,0,0,0,0);
    [format,msg1,ns,abiCall,symbol,source] if (!format || !msg1(format,"isEqualToString:",ns("public.tiff")) ||
        abiCall(symbol("CGImageSourceGetCount"),source,0,0,0,0,0,0)!=1) { [] return 0; }
    [abiCall,symbol,source] var props = abiCall(symbol("CGImageSourceCopyPropertiesAtIndex"),source,0,0,0,0,0,0);
    [props] if (!props) { [] return 0; }
    [msg,msg1,props,load64,symbol] var w = msg(msg1(props,"objectForKey:",load64(symbol("kCGImagePropertyPixelWidth"))),"integerValue");
    [msg,msg1,props,load64,symbol] var h = msg(msg1(props,"objectForKey:",load64(symbol("kCGImagePropertyPixelHeight"))),"integerValue");
    [abiCall,symbol,props] abiCall(symbol("CFRelease"),props,0,0,0,0,0,0);
    [w,h] if (w<1 || h<1 || w>16384 || h>16384 || w*h>48000000) { [] return 0; }
    [msg,classOf] var options = msg(classOf("NSMutableDictionary"),"dictionary");
    [load64,symbol] var enabled = load64(symbol("kCFBooleanTrue"));
    [docWidth,docHeight] var longest = docWidth()>docHeight() ? docWidth() : docHeight();
    [msg1,classOf,longest] var limit = msg1(classOf("NSNumber"),"numberWithInteger:",longest);
    [msg2,options,enabled,load64,symbol] msg2(options,"setObject:forKey:",enabled,load64(symbol("kCGImageSourceCreateThumbnailFromImageAlways")));
    [msg2,options,enabled,load64,symbol] msg2(options,"setObject:forKey:",enabled,load64(symbol("kCGImageSourceCreateThumbnailWithTransform")));
    [msg2,options,enabled,load64,symbol] msg2(options,"setObject:forKey:",enabled,load64(symbol("kCGImageSourceShouldCacheImmediately")));
    [msg2,options,limit,load64,symbol] msg2(options,"setObject:forKey:",limit,load64(symbol("kCGImageSourceThumbnailMaxPixelSize")));
    [abiCall,symbol,source,options] var image = abiCall(symbol("CGImageSourceCreateThumbnailAtIndex"),source,0,options,0,0,0,0);
    [image,abiCall,symbol,source] if (image && abiCall(symbol("CGImageSourceGetStatusAtIndex"),source,0,0,0,0,0,0)) {
        [releaseImage,image] releaseImage(image);
        [] return 0;
    }
    [image] return image;
}

// External data is centered without enlarging it. Preserve alpha when
// drawing it into a temporary premultiplied BGRA buffer.
unverified proc clipRender(image,floating) uses [maxCanvasSide,abiCall,symbol,memAlloc,newBitmap,memFree,abiVec,gfx,vec,clipInstall,docWidth,docHeight] {
    [abiCall,symbol,image] var w = abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0);
    [abiCall,symbol,image] var h = abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0);
    [w,h,maxCanvasSide] if (w<1 || h<1 || w>maxCanvasSide() || h>maxCanvasSide()) { [] return 0; }
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [w,h,width,height] if (w>width || h>height) {
        [w,h,width,height] if (w*height>=h*width) {
            [w,h,width] h = (h*width+w/2)/w;
            [h] if (!h) { [] h = 1; }
            [width] w = width;
        } else {
            [w,h,height] w = (w*height+h/2)/h;
            [w] if (!w) { [] w = 1; }
            [height] h = height;
        }
    }
    [memAlloc,w,h] var raw = memAlloc(4*w*h);
    [raw] if (!raw) { [] return 0; }
    [newBitmap,raw,w,h] var ctx = newBitmap(raw,w,h);
    [ctx] if (!ctx) { [memFree,raw] memFree(raw); [] return 0; }
    [abiVec,gfx,ctx,image,vec,w,h] abiVec(gfx[13],ctx,image,0,0,0,0,vec(0,0,w,h));
    [abiCall,symbol,ctx] abiCall(symbol("CGContextFlush"),ctx,0,0,0,0,0,0);
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [clipInstall,raw,w,h,floating,width,height] var ok = clipInstall(raw,w,h,(width-w)/2,(height-h)/2,floating);
    [memFree,raw] memFree(raw);
    [ok] return ok;
}

unverified proc clipPaste(board,floating) uses [rasterFileLimit,clipLocal,msg,clipInstall,msg1,ns,completeRaster,abiCall,symbol,clipTIFF,rasterThumbnail,clipRender,releaseImage,docWidth,docHeight] {
    [board] if (!board) { [] return 0; }
    [clipLocal,board,msg,docWidth,docHeight] if (clipLocal[0] && board==clipLocal[5] &&
        msg(board,"changeCount")==clipLocal[6] && docWidth()==clipLocal[7] && docHeight()==clipLocal[8]) {
        [clipInstall,clipLocal,floating] return clipInstall(clipLocal[0],clipLocal[3],clipLocal[4],clipLocal[1],clipLocal[2],floating);
    }
    [msg1,board,ns] var data = msg1(board,"dataForType:",ns("public.png"));
    [data] var tiff = !data;
    [tiff] if (tiff) { [msg1,board,ns] data = msg1(board,"dataForType:",ns("public.tiff")); }
    [data] if (!data) { [] return 0; }
    [msg,data] var bytes = msg(data,"length");
    [bytes,tiff,completeRaster,data,rasterFileLimit] if (bytes<8 || bytes>rasterFileLimit() || !tiff && !completeRaster(data,bytes)) { [] return 0; }
    [abiCall,symbol,data] var source = abiCall(symbol("CGImageSourceCreateWithData"),data,0,0,0,0,0,0);
    [source] if (!source) { [] return 0; }
    [tiff,clipTIFF,source,rasterThumbnail] var image = tiff ? clipTIFF(source) : rasterThumbnail(source);
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [image] if (!image) { [] return 0; }
    [clipRender,image,floating] var ok = clipRender(image,floating);
    [releaseImage,image] releaseImage(image);
    [ok] return ok;
}

// Inject the board explicitly for deterministic tests on an isolated board.
unverified proc clipboardOn(board,id) uses [clipCopy,clipPaste,clearSelected,selectBox,deselect,docWidth,docHeight] {
    [id] if (id==0 || id==1) { [clipCopy,board,id] return clipCopy(board,id==1); }
    [id] if (id==2 || id==3) { [clipPaste,board,id] return clipPaste(board,id==2); }
    [id] if (id==4) { [clearSelected] return clearSelected(); }
    [id] if (id==5) { [selectBox,docWidth,docHeight] return selectBox(0,0,docWidth()-1,docHeight()-1); }
    [id] if (id==6) { [deselect] return deselect(); }
    [] return 0;
}

unverified proc clipboardAction(id) uses [clipboardOn,msg,classOf] {
    [clipboardOn,id,msg,classOf] return clipboardOn(id>=0 && id<=3 ? msg(classOf("NSPasteboard"),"generalPasteboard") : 0,id);
}
