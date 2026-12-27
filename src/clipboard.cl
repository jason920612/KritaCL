// Retain one exact, premultiplied copy and its document coordinates. The
// cache is valid only while the same pasteboard has the same change count.
// [0..6] pixels, left, top, width, height, board identity, change count.
buffer clipLocal[7];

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

unverified proc clipCopy(board,cut) uses [editablePlane,stackInfo,selection,planes,memAlloc,copyMem,clipHasPixels,clipEncode,memFree,msg,msg2,ns,clipLocal,clearSelected] {
    [board] if (!board) { [] return 0; }
    [editablePlane] var p = editablePlane();
    [p,cut,stackInfo] if (p<0 || cut && stackInfo[1006+p]) { [] return 0; }
    [selection] var left = selection[0] ? selection[1] : 0;
    [selection] var top = selection[0] ? selection[2] : 0;
    [selection,left] var w = selection[0] ? selection[3]-left+1 : 1200;
    [selection,top] var h = selection[0] ? selection[4]-top+1 : 800;
    [memAlloc,w,h] var raw = memAlloc(w*h*4);
    [raw] if (!raw) { [] return 0; }
    [planes,p,top,left] var src = planes[p]+(top*1200+left)*4;
    [] var y = 0;
    [y,h] while (y<h) {
        [copyMem,raw,y,w,src] copyMem(raw+y*w*4,src+y*4800,w*4);
        [y] y = y+1;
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

// Reserve an unused transparent slot and insert it above the current layer.
// The insertion and pixel transfer share ONE history record. Undo removes
// the entire floating layer and restores the original active layer.
unverified proc clipFloat() uses [stackInfo,editBegin] {
    [stackInfo] var n = stackInfo[0];
    [n] if (n<1 || n>=4) { [] return -1; }
    [stackInfo,n] var p = stackInfo[2+n];
    [editBegin,p] editBegin(p);
    [stackInfo] var at = stackInfo[1]+1;
    [n] var i = n;
    [i,at] while (i>at) {
        [stackInfo,i] stackInfo[2+i] = stackInfo[1+i];
        [i] i = i-1;
    }
    [stackInfo,at,p] stackInfo[2+at] = p;
    [stackInfo,n] stackInfo[0] = n+1;
    [stackInfo,at] stackInfo[1] = at;
    [stackInfo,p] stackInfo[6+p] = 1;
    [stackInfo,p] stackInfo[10+p] = 100;
    [stackInfo,p] stackInfo[1002+p] = 0;
    [stackInfo,p] stackInfo[1006+p] = 0;
    [p] return p;
}

// Pasting into a selection centers the source there, then clips both axes.
// A floating paste keeps its source location and drops the existing mask
// so moveLayer can translate the new plane freely across the canvas.
unverified proc clipInstall(raw,w,h,left,top,floating) uses [paintUp,selection,clipHasPixels,clipFloat,editablePlane,stackInfo,editBegin,planes,load32,clipOver,toolWrite,deselect,editCommit] {
    [raw,w,h,left,top] if (!raw || w<1 || h<1 || w>1200 || h>800 || left<0 || top<0 ||
        left>1200-w || top>800-h) { [] return 0; }
    [paintUp] paintUp();
    [] var p = -1;
    [] var startX = 0;
    [] var startY = 0;
    [w] var endX = w;
    [h] var endY = h;
    [floating] if (floating) {
        [clipHasPixels,raw,w,h] if (!clipHasPixels(raw,w*h)) { [] return 0; }
        [clipFloat] p = clipFloat();
        [p] if (p<0) { [] return 0; }
    } else {
        [editablePlane] p = editablePlane();
        [p,stackInfo] if (p<0 || stackInfo[1006+p]) { [] return 0; }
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
    [planes,p] var dst = planes[p];
    [] var changed = 0;
    [startY] var y = startY;
    [y,endY] while (y<endY) {
        [startX] var x = startX;
        [x,endX] while (x<endX) {
            [load32,raw,w,x,y] var ink = load32(raw,4*(y*w+x));
            [ink] if (ink) {
                [top,left,x,y] var idx = (top+y)*1200+left+x;
                [load32,dst,idx] var base = load32(dst,4*idx);
                [clipOver,base,ink] var color = clipOver(base,ink);
                [color,base] if (color!=base) {
                    [toolWrite,p,idx,color] toolWrite(p,idx,color);
                    [] changed = 1;
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [floating] if (floating) { [deselect] deselect(); }
    [changed,editCommit] return changed ? editCommit(1) : 0;
}

// Accept a bounded, single-image TIFF from an external pasteboard as well
// as PNG. Validate the actual type and dimensions before decoding.
unverified proc clipTIFF(source) uses [abiCall,symbol,msg,msg1,ns,load64,msg2,classOf,releaseImage] {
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
    [msg1,classOf] var limit = msg1(classOf("NSNumber"),"numberWithInteger:",1200);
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
unverified proc clipRender(image,floating) uses [abiCall,symbol,memAlloc,newBitmap,memFree,abiVec,gfx,vec,clipInstall] {
    [abiCall,symbol,image] var w = abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0);
    [abiCall,symbol,image] var h = abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0);
    [w,h] if (w<1 || h<1 || w>1200 || h>1200) { [] return 0; }
    [h] if (h>800) {
        [w,h] w = (w*800+h/2)/h;
        [w] if (!w) { [] w = 1; }
        [] h = 800;
    }
    [memAlloc,w,h] var raw = memAlloc(4*w*h);
    [raw] if (!raw) { [] return 0; }
    [newBitmap,raw,w,h] var ctx = newBitmap(raw,w,h);
    [ctx] if (!ctx) { [memFree,raw] memFree(raw); [] return 0; }
    [abiVec,gfx,ctx,image,vec,w,h] abiVec(gfx[13],ctx,image,0,0,0,0,vec(0,0,w,h));
    [abiCall,symbol,ctx] abiCall(symbol("CGContextFlush"),ctx,0,0,0,0,0,0);
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [clipInstall,raw,w,h,floating] var ok = clipInstall(raw,w,h,(1200-w)/2,(800-h)/2,floating);
    [memFree,raw] memFree(raw);
    [ok] return ok;
}

unverified proc clipPaste(board,floating) uses [clipLocal,msg,clipInstall,msg1,ns,completeRaster,abiCall,symbol,clipTIFF,rasterThumbnail,clipRender,releaseImage] {
    [board] if (!board) { [] return 0; }
    [clipLocal,board,msg] if (clipLocal[0] && board==clipLocal[5] && msg(board,"changeCount")==clipLocal[6]) {
        [clipInstall,clipLocal,floating] return clipInstall(clipLocal[0],clipLocal[3],clipLocal[4],clipLocal[1],clipLocal[2],floating);
    }
    [msg1,board,ns] var data = msg1(board,"dataForType:",ns("public.png"));
    [data] var tiff = !data;
    [tiff] if (tiff) { [msg1,board,ns] data = msg1(board,"dataForType:",ns("public.tiff")); }
    [data] if (!data) { [] return 0; }
    [msg,data] var bytes = msg(data,"length");
    [bytes,tiff,completeRaster,data] if (bytes<8 || bytes>67108864 || !tiff && !completeRaster(data,bytes)) { [] return 0; }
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
unverified proc clipboardOn(board,id) uses [clipCopy,clipPaste,clearSelected,selectBox,deselect] {
    [id] if (id==0 || id==1) { [clipCopy,board,id] return clipCopy(board,id==1); }
    [id] if (id==2 || id==3) { [clipPaste,board,id] return clipPaste(board,id==2); }
    [id] if (id==4) { [clearSelected] return clearSelected(); }
    [id] if (id==5) { [selectBox] return selectBox(0,0,1199,799); }
    [id] if (id==6) { [deselect] return deselect(); }
    [] return 0;
}

unverified proc clipboardAction(id) uses [clipboardOn,msg,classOf] {
    [clipboardOn,id,msg,classOf] return clipboardOn(id>=0 && id<=3 ? msg(classOf("NSPasteboard"),"generalPasteboard") : 0,id);
}
