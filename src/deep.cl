// A document can own one immutable high precision source. It is kept
// alive even if a delete or flatten hides it, until the next document
// replaces history. Its physical slot and controls travel with undo.
// All samples here are premultiplied sRGB RGBA16, little endian.
buffer deepSource[1];

unverified proc toneRender(src,hi,lo,gain,contrast,chroma) uses [load32,store32,docBytes,toneChannel] {
    [docBytes] var size = docBytes();
    [] var i = 0;
    [i,size] while (i<size) {
        [load32,src,i] var rg = load32(src,i*2);
        [load32,src,i] var ba = load32(src,i*2+4);
        [rg] var r = rg%65536;
        [rg] var g = rg/65536;
        [ba] var b = ba%65536;
        [ba] var a = ba/65536;
        [gain,contrast,chroma] if (gain!=100 || contrast!=100 || chroma!=100) {
            [r,g,b] var y = (2126*r+7152*g+722*b+5000)/10000;
            [toneChannel,r,y,a,gain,contrast,chroma] r = toneChannel(r,y,a,gain,contrast,chroma);
            [toneChannel,g,y,a,gain,contrast,chroma] g = toneChannel(g,y,a,gain,contrast,chroma);
            [toneChannel,b,y,a,gain,contrast,chroma] b = toneChannel(b,y,a,gain,contrast,chroma);
        }
        [hi] if (hi) {
            [store32,hi,i,r,g] store32(hi,i*2,r+g*65536);
            [store32,hi,i,b,a] store32(hi,i*2+4,b+a*65536);
        }
        [lo] if (lo) {
            [store32,lo,i,r,g,b,a] store32(lo,i,(a+128)/257*16777216+(r+128)/257*65536+(g+128)/257*256+(b+128)/257);
        }
        [i] i = i+4;
    }
    [] return 1;
}

// Separable source-over in premultiplied coordinates. The blend function
// contributes only within the overlap of source and backdrop. Evaluating
// it here avoids unpremultiplication and a second rounding of low alpha.
unverified proc over16(bg,fg,ab,af,mode,alpha) uses [blendProduct] {
    [ab,fg] var u = ab*fg;
    [af,bg] var v = af*bg;
    [blendProduct,bg,fg,ab,af,mode,u,v] var overlap = blendProduct(bg,fg,ab,af,mode,u,v);
    [bg,fg,u,v,overlap] var out = bg+fg-(u+v-overlap+32767)/65535;
    [out,alpha] return out>alpha ? alpha : out;
}

// Absolute pixel base for mask stacks while compositing a folder span.
buffer deepMaskBase[1];

// Size and i use BGRA8 byte units. A raw plane or mask uses twice that
// stride and stays in RGBA16 throughout the composite. The low four
// bits of style hold the blend mode, with percent opacity above them.
unverified proc deepSpan(dst,src,raw,style,mask,rawMask,map,size) uses [load32,store32,over16,deepMaskBase,matteScale] {
    [style] var pct = style/16;
    [style] var mode = style%16;
    // Keep both coverages and opacity in one product until the final
    // channel division. The maximum numerator is 65535² * 255 * 100.
    [map] var scale = map>0 ? 6553500*255 : 6553500;
    [scale] var half = scale/2;
    [] var i = 0;
    [i,size] while (i<size) {
        [load32,raw,src,i] var ba = raw ? load32(raw,2*i+4) : load32(src,i);
        [raw,ba] var a = raw ? ba/65536 : ba/16777216*257;
        [a] if (a) {
            [raw,load32,i,ba] var rg = raw ? load32(raw,2*i) : ba;
            [raw,rg] var r = raw ? rg%65536 : rg/65536%256*257;
            [raw,rg] var g = raw ? rg/65536 : rg/256%256*257;
            [raw,ba] var b = raw ? ba%65536 : ba%256*257;
            [pct,mask,rawMask,load32,i] var f = pct*(rawMask ? load32(rawMask,i*2+4)/65536 :
                mask ? load32(mask,i)/16777216*257 : 65535);
            [map] if (map>0) { [f,load32,map,i] f = f*(load32(map,i/4)%256); }
            [map] if (map<0) {
                [deepMaskBase,i] var index = deepMaskBase[0]+i/4;
                [matteScale,r,map,index] r = matteScale(r,-map,index);
                [matteScale,g,map,index] g = matteScale(g,-map,index);
                [matteScale,b,map,index] b = matteScale(b,-map,index);
                [matteScale,a,map,index] a = matteScale(a,-map,index);
            }
            [f,scale] if (f!=scale) {
                [r,f,half,scale] r = (r*f+half)/scale;
                [g,f,half,scale] g = (g*f+half)/scale;
                [b,f,half,scale] b = (b*f+half)/scale;
                [a,f,half,scale] a = (a*f+half)/scale;
            }
            [a,mode] if (a!=65535 || mode) {
                [load32,dst,i] var lower = load32(dst,i*2);
                [load32,dst,i] var upper = load32(dst,i*2+4);
                [upper] var oldA = upper/65536;
                [oldA,a] var alpha = a+oldA-(a*oldA+32767)/65535;
                [over16,lower,r,oldA,a,mode,alpha] r = over16(lower%65536,r,oldA,a,mode,alpha);
                [over16,lower,g,oldA,a,mode,alpha] g = over16(lower/65536,g,oldA,a,mode,alpha);
                [over16,upper,b,oldA,a,mode,alpha] b = over16(upper%65536,b,oldA,a,mode,alpha);
                [alpha] a = alpha;
            }
            [store32,dst,i,r,g] store32(dst,i*2,r+65536*g);
            [store32,dst,i,b,a] store32(dst,i*2+4,b+65536*a);
        }
        [i] i = i+4;
    }
    [] return 1;
}

// A high precision mask reads the original 16-bit alpha even when
// its 8-bit screen preview has rounded down to transparent.
unverified proc adjustSpan(dst,p,pct,mask,rawMask,map,size) uses [load32,store32,adjustRGB,matteScale,deepMaskBase] {
    [] var i = 0;
    [i,size] while (i<size) {
        [load32,dst,i] var ba = load32(dst,2*i+4);
        [ba] var a = ba/65536;
        [a] if (a) {
            [load32,rawMask,i,mask] var alpha = rawMask ? load32(rawMask,i*2+4)/65536 :
                mask ? load32(mask,i)/16777216*257 : 65535;
            [map,load32,i,matteScale,deepMaskBase] var coverage = map<0 ? matteScale(255,-map,deepMaskBase[0]+i/4) : map ? load32(map,i/4)%256 : 255;
            [alpha,coverage] if (alpha && coverage) {
                [load32,dst,i] var rg = load32(dst,2*i);
                [adjustRGB,p,rg,ba,a,pct,alpha,coverage] var rgb = adjustRGB(p,rg%65536,rg/65536,ba%65536,a,
                    pct*alpha*coverage,1671142500);
                [store32,dst,i,rgb] store32(dst,i*2,rgb/4294967296+(rgb/65536%65536)*65536);
                [store32,dst,i,rgb,a] store32(dst,i*2+4,rgb%65536+a*65536);
            }
        }
        [i] i = i+4;
    }
    [] return 1;
}

unverified proc deepPlane(dst,p,raw,rawMask) uses [tileView,docBytes,deepSpan,renderMaskMap,slotLink,slotOpacity,slotMode] {
    [p,slotLink] var key = slotLink(p);
    [tileView,key] var mask = key ? tileView(key-1) : 0;
    [deepSpan,dst,tileView,p,raw,mask,rawMask,renderMaskMap,docBytes,slotOpacity,slotMode] return deepSpan(dst,tileView(p),raw,
        16*slotOpacity(p)+slotMode(p),mask,rawMask,renderMaskMap(p),docBytes());
}

// Composite in runs of up to 4096 pixels. Each folder uses a 32 KiB
// transparent scratch span regardless of document size or nesting depth.
// A deep source may be invisible yet supply the full 16-bit mask alpha.
unverified proc deepFolders(dst,source,raw) uses [folderPlan,tileView,docBytes,deepSpan,adjustSpan,memAlloc,memFree,abiCall,symbol,layerCapacity,renderOp,deepMaskBase] {
    [folderPlan] var end = folderPlan(-1);
    [end] if (!end) { [] return 1; }
    [memAlloc,layerCapacity] var scratch = memAlloc(32768*layerCapacity());
    [scratch] if (!scratch) { [] return 0; }
    [symbol] var clear = symbol("memset");
    [docBytes] var bytes = docBytes();
    [] var offset = 0;
    [offset,bytes] while (offset<bytes) {
        [offset,bytes] var size = bytes-offset<16384 ? bytes-offset : 16384;
        [abiCall,clear,scratch,layerCapacity] abiCall(clear,scratch,0,32768*layerCapacity(),0,0,0,0);
        [] var i = 0;
        [i,end] while (i<end) {
            [i,renderOp] var key = renderOp(i);
            [i,renderOp] var parent = renderOp(i+1);
            [i,renderOp] var cover = renderOp(i+4);
            [parent,scratch,dst,offset] var target = parent ? scratch+(parent-1)*32768 : dst+offset*2;
            [cover,source,raw,offset] var maskHi = cover && cover==source ? raw+offset*2 : 0;
            [cover,tileView,offset] var mask = cover ? tileView(cover-1)+offset : 0;
            [i,renderOp] var map = renderOp(i+5);
            [map] if (map>0) { [map,offset] map = map+offset/4; }
            [deepMaskBase,offset] deepMaskBase[0] = offset/4;
            [key] if (key<0) {
                [adjustSpan,target,key,i,mask,maskHi,map,size,renderOp]
                    adjustSpan(target,-key-1,renderOp(i+2),mask,maskHi,map,size);
            } else {
                [key,source,raw,offset,scratch,layerCapacity] var hi = key>layerCapacity() ? scratch+(key-layerCapacity()-1)*32768 :
                    key==source ? raw+offset*2 : 0;
                [hi,tileView,key,offset] var lo = hi ? 0 : tileView(key-1)+offset;
                [deepSpan,target,lo,hi,i,mask,maskHi,map,size,renderOp]
                    deepSpan(target,lo,hi,16*renderOp(i+2)+renderOp(i+3),mask,maskHi,map,size);
            }
            [i] i = i+6;
        }
        [offset,size] offset = offset+size;
    }
    [memFree,scratch] memFree(scratch);
    [deepMaskBase] deepMaskBase[0] = 0;
    [] return 1;
}

unverified proc deepComposite(dst,white) uses [msg,deepSource,memAlloc,memFree,stackInfo,docBytes,toneRender,deepPlane,deepFolders,abiCall,symbol,orderSlot,slotVisible,slotOpacity,slotLink] {
    [stackInfo] var source = stackInfo[2];
    [docBytes] var bytes = docBytes()*2;
    [] var tmp = 0;
    [] var src = 0;
    [source] if (source) {
        [deepSource,msg,bytes] if (msg(deepSource[0],"length")!=bytes) { [] return 0; }
        [deepSource,msg] src = msg(deepSource[0],"bytes");
        [stackInfo] if (stackInfo[3]!=100 || stackInfo[4]!=100 || stackInfo[5]!=100) {
            [memAlloc,bytes] tmp = memAlloc(bytes);
            [tmp] if (!tmp) { [] return 0; }
            [toneRender,src,tmp,stackInfo] toneRender(src,tmp,0,stackInfo[3],stackInfo[4],stackInfo[5]);
            [tmp] src = tmp;
        }
    }
    [abiCall,symbol,dst,white,bytes] abiCall(symbol("memset"),dst,white ? 255 : 0,bytes,0,0,0,0);
    [stackInfo] if (stackInfo[7] || stackInfo[8]) {
        [deepFolders,dst,source,src] var ok = deepFolders(dst,source,src);
        [tmp] if (tmp) { [memFree,tmp] memFree(tmp); }
        [ok] return ok;
    }
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [i,orderSlot] var p = orderSlot(i);
        [p,slotVisible,slotOpacity] if (slotVisible(p) && slotOpacity(p)) {
            [deepPlane,dst,p,source,src,slotLink] deepPlane(dst,p,source==p+1 ? src : 0,source==slotLink(p) ? src : 0);
        }
        [i] i = i+1;
    }
    [tmp] if (tmp) { [memFree,tmp] memFree(tmp); }
    [] return 1;
}

unverified proc deepSnapshot(white) uses [abiCall,symbol,gfx,docWidth,docHeight,deepComposite] {
    [abiCall,gfx,docWidth,docHeight] var ctx = abiCall(gfx[1],0,docWidth(),docHeight(),16,docWidth()*8,gfx[0],4097);
    [ctx] if (!ctx) { [] return 0; }
    [abiCall,symbol,ctx] var dst = abiCall(symbol("CGBitmapContextGetData"),ctx,0,0,0,0,0,0);
    [dst,deepComposite,white,abiCall,gfx,ctx] var result = dst && deepComposite(dst,white) ? abiCall(gfx[3],ctx,0,0,0,0,0,0) : 0;
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [result] return result;
}
