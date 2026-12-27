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

// Channel scratch belongs to the current composite, like deepMaskBase.
// Do not pack four lanes into a signed word or go through the BGRA8 preview.
buffer deepInk[4];

unverified proc deepMatteRange(list,index,k,end) uses [deepInk,matteRow,load64,load32,matteAt,adjustRGB] {
    [deepInk] var a = deepInk[3];
    [deepInk] var r = deepInk[0];
    [deepInk] var g = deepInk[1];
    [deepInk] var b = deepInk[2];
    [a,k,end] while (a && k<end) {
        [matteRow,list,k] var row = matteRow(list,k);
        [load64,row] if (load64(row+8)) {
            [load32,matteAt,list,k,index] var weight = load32(matteAt(list,k),index)%256;
            [load64,row] if (load64(row+128)==1) {
                [adjustRGB,row,r,g,b,a,weight,load64] var rgb = adjustRGB(-row-128,r,g,b,a,weight*load64(row+208),25500);
                [rgb] r = rgb/4294967296;
                [rgb] g = rgb/65536%65536;
                [rgb] b = rgb%65536;
            } else {
                [r,weight] r = (r*weight+127)/255;
                [g,weight] g = (g*weight+127)/255;
                [b,weight] b = (b*weight+127)/255;
                [a,weight] a = (a*weight+127)/255;
            }
        }
        [k] k = k+1;
    }
    [deepInk,r] deepInk[0] = r;
    [deepInk,g] deepInk[1] = g;
    [deepInk,b] deepInk[2] = b;
    [deepInk,a] deepInk[3] = a;
    [a] return a;
}

// A negative low-plane pointer means -(clone slot+1). Never perform
// address arithmetic on the token. Clone taps can read the original
// tone-adjusted 16-bit master during deepComposite only.
buffer cloneDeep[1];
unverified proc cloneLayerDeep(p,index) uses [docWidth,layerCount,cloneLayerKind,cloneLayerOffset,cloneLayerTarget,docHeight,stackInfo,cloneDeep,tileView,renderMaskMap,mattePivot,deepProjected,load64,deepMatteTap,slotLink,load32,tilePixel,deepInk] {
    [docWidth] var w = docWidth();
    [index,w] var x = index%w;
    [index,w] var y = index/w;
    [layerCount] var hops = layerCount();
    [] var inherit = 0;
    [hops,cloneLayerKind,p] while (hops>0 && cloneLayerKind(p)) {
        [cloneLayerOffset,p] var params = cloneLayerOffset(p);
        [x,params] x = x-(params%32768-16384);
        [y,params] y = y-(params/32768%32768-16384);
        [cloneLayerTarget,p] p = cloneLayerTarget(p);
        [p,x,y,w,docHeight] if (p<0 || x<0 || y<0 || x>=w || y>=docHeight()) { [] return 0; }
        [params] inherit = params>=1073741824;
        [inherit,cloneLayerKind,p] if (inherit && cloneLayerKind(p)) { [] return 0; }
        [hops] hops = hops-1;
    }
    [hops] if (!hops) { [] return 0; }
    [y,w,x] var i = y*w+x;
    [stackInfo,p,cloneDeep] var raw = stackInfo[2]==p+1 ? cloneDeep[0] : 0;
    [raw,tileView,p] var src = raw ? 0 : tileView(p);
    [inherit,renderMaskMap,p] var map = inherit ? renderMaskMap(p) : 0;
    [map,mattePivot] var pivot = map<0 ? mattePivot(-map) : 0;
    [pivot,deepProjected,src,raw,map,i,load64,deepMatteTap] var a = pivot ? deepProjected(src,raw,-map,pivot,i,load64(-map+40),load64(-map+48)) :
        deepMatteTap(src,raw,-map,i,i,map<0 ? load64(-map) : 0);
    [a,inherit] if (!a || !inherit) { [a] return a; }
    [slotLink,p] var key = slotLink(p);
    [key,stackInfo,load32,cloneDeep,i,tilePixel] var alpha = key && key==stackInfo[2] ? load32(cloneDeep[0],i*8+4)/65536 :
        key ? tilePixel(key-1,i*4)/16777216*257 : 65535;
    [alpha,map,load32,i] var f = alpha*(map>0 ? load32(map,i)%256 : 255);
    [f] if (f<16711425) {
        [] var c = 0;
        [c] while (c<4) { [deepInk,c,f] deepInk[c] = (deepInk[c]*f+8355712)/16711425; [c] c = c+1; }
    }
    [deepInk] return deepInk[3];
}

// A tap below the transform reads the full paint plane. Only the original
// span path (including a group's scratch plane) needs a relative offset.
unverified proc deepMatteTap(src,raw,list,index,offset,end) uses [load32,deepInk,deepMatteRange,matteTintOn,load64,matteTintBase,cloneLayerDeep] {
    [src] if (src<0) {
        [cloneLayerDeep,src,index] if (!cloneLayerDeep(-src-1,index)) { [] return 0; }
        [end,deepMatteRange,list,index,deepInk] return end ? deepMatteRange(list,index,0,end) : deepInk[3];
    }
    [raw,load32,offset,src] var ba = raw ? load32(raw,8*offset+4) : load32(src,4*offset);
    [raw,ba] var a = raw ? ba/65536 : ba/16777216*257;
    [end,matteTintOn,list] var tint = end ? matteTintOn(list) : 0;
    [a,tint] if (!a && !tint) { [] return 0; }
    [raw,load32,offset,ba] var rg = raw ? load32(raw,8*offset) : ba;
    [raw,rg] var r = raw ? rg%65536 : rg/65536%256*257;
    [raw,rg] var g = raw ? rg/65536 : rg/256%256*257;
    [raw,ba] var b = raw ? ba%65536 : ba%256*257;
    [tint] if (tint) {
        // Colorization is always first, including for a tap below a
        // transform. Subtract white at full source precision. Only the
        // generated underpaint is 8-bit. Composite each lane just once.
        [load64,tint] if (load64(tint+152)) {
            [r,g] var m = r<g ? r : g;
            [b,m] if (b<m) { [b] m = b; }
            [r,m] r = r-m;
            [g,m] g = g-m;
            [b,m] b = b-m;
            [a,m] a = a-m;
        }
        [load32,matteTintBase,tint,index] var base = load32(matteTintBase(tint),4*index);
        [a] var inv = 65535-a;
        [r,inv,base] r = r+(inv*(base/65536%256)+127)/255;
        [g,inv,base] g = g+(inv*(base/256%256)+127)/255;
        [b,inv,base] b = b+(inv*(base%256)+127)/255;
        [a,inv,base] a = a+(inv*(base/16777216)+127)/255;
    }
    [deepInk,r] deepInk[0] = r;
    [deepInk,g] deepInk[1] = g;
    [deepInk,b] deepInk[2] = b;
    [deepInk,a] deepInk[3] = a;
    [tint] var first = tint ? 1 : 0;
    [first,end,deepMatteRange,list,index,a] return first<end ? deepMatteRange(list,index,first,end) : a;
}

// Nearest taps have weight 2^32. Bilinear taps have the same total,
// including transparent samples outside the canvas. Round once, before
// applying the filters and masks above the transform in destination space.
unverified proc deepProjected(src,raw,list,pivot,index,c,s) uses [matteRow,docWidth,docHeight,matteProjectTrig,load64,deepMatteTap,deepInk,deepMatteRange] {
    [matteRow,list,pivot] var params = matteRow(list,pivot-1)+136;
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [matteProjectTrig,params,w,h,index,c,s] var uv = matteProjectTrig(params,w,h,index%w,index/w,c,s);
    [uv] if (!uv) { [] return 0; }
    [uv] var u = uv%536870912;
    [uv] var v = uv/536870912;
    [load64,params,u,v] if (!load64(params+64) || !(u%65536 || v%65536)) {
        [u] var x = (u+32768)/65536-1;
        [v] var y = (v+32768)/65536-1;
        [y,w,x] var pos = y*w+x;
        [x,y,w,h,deepMatteTap,src,raw,list,pos,pivot] if (x<0 || y<0 || x>=w || y>=h || !deepMatteTap(src,raw,list,pos,pos,pivot-1)) { [] return 0; }
    } else {
        [u] var fx = u%65536;
        [v] var fy = v%65536;
        [] var r = 0;
        [] var g = 0;
        [] var b = 0;
        [] var a = 0;
        [] var j = 0;
        [j] while (j<4) {
            [u,j] var tx = u/65536-1+j%2;
            [v,j] var ty = v/65536-1+j/2;
            [ty,w,tx] var k = ty*w+tx;
            [j,fx,fy] var weight = (j%2 ? fx : 65536-fx)*(j/2 ? fy : 65536-fy);
            [weight,tx,ty,w,h,deepMatteTap,src,raw,list,k,pivot] if (weight && tx>=0 && ty>=0 && tx<w && ty<h && deepMatteTap(src,raw,list,k,k,pivot-1)) {
                [r,deepInk,weight] r = r+deepInk[0]*weight;
                [g,deepInk,weight] g = g+deepInk[1]*weight;
                [b,deepInk,weight] b = b+deepInk[2]*weight;
                [a,deepInk,weight] a = a+deepInk[3]*weight;
            }
            [j] j = j+1;
        }
        [deepInk,r] deepInk[0] = (r+2147483648)/4294967296;
        [deepInk,g] deepInk[1] = (g+2147483648)/4294967296;
        [deepInk,b] deepInk[2] = (b+2147483648)/4294967296;
        [deepInk,a] deepInk[3] = (a+2147483648)/4294967296;
    }
    [pivot,load64,list,deepMatteRange,index,deepInk] return pivot<load64(list) ? deepMatteRange(list,index,pivot,load64(list)) : deepInk[3];
}

// Size and i use BGRA8 byte units. A raw plane or mask uses twice that
// stride and stays in RGBA16 throughout the composite. The low four
// bits of style hold the blend mode, with percent opacity above them.
unverified proc deepSpan(dst,src,raw,style,mask,rawMask,map,size) uses [load32,store32,over16,deepMaskBase,load64,mattePivot,deepProjected,deepMatteTap,deepInk] {
    [style] var pct = style/16;
    [style] var mode = style%16;
    // Keep both coverages and opacity in one product until the final
    // channel division. The maximum numerator is 65535² * 255 * 100.
    [map] var scale = map>0 ? 6553500*255 : 6553500;
    [scale] var half = scale/2;
    [map,mattePivot] var pivot = map<0 ? mattePivot(-map) : 0;
    [] var c = 0;
    [] var s = 0;
    [pivot] if (pivot) {
        // Only a paint layer can host a transform. Its input pointer was
        // advanced to the current span by deepFolders. Restore the base
        // for taps in other spans, leaving the linked mask in output space.
        [raw] if (raw) { [raw,deepMaskBase] raw = raw-deepMaskBase[0]*8; }
        else { [src] if (src>=0) { [src,deepMaskBase] src = src-deepMaskBase[0]*4; } }
        // mattePivot has already cached both Q24 rotation factors.
        [load64,map] c = load64(-map+40);
        [load64,map] s = load64(-map+48);
    }
    [] var i = 0;
    [i,size] while (i<size) {
        [] var ba = 0;
        [] var a = 0;
        [map,src] if (map<0 || src<0) {
            [deepMaskBase,i] var index = deepMaskBase[0]+i/4;
            [pivot,deepProjected,src,raw,map,index,c,s,deepMatteTap,i,load64] a = pivot ? deepProjected(src,raw,-map,pivot,index,c,s) :
                deepMatteTap(src,raw,-map,index,i/4,map<0 ? load64(-map) : 0);
        } else {
            [raw,load32,i,src] ba = raw ? load32(raw,2*i+4) : load32(src,i);
            [raw,ba] a = raw ? ba/65536 : ba/16777216*257;
        }
        [a] if (a) {
            [map,raw,load32,i,ba] var rg = map>=0 && raw ? load32(raw,2*i) : ba;
            [map,deepInk,raw,rg,src] var r = map<0 || src<0 ? deepInk[0] : raw ? rg%65536 : rg/65536%256*257;
            [map,deepInk,raw,rg,src] var g = map<0 || src<0 ? deepInk[1] : raw ? rg/65536 : rg/256%256*257;
            [map,deepInk,raw,ba,src] var b = map<0 || src<0 ? deepInk[2] : raw ? ba%65536 : ba%256*257;
            [pct,mask,rawMask,load32,i] var f = pct*(rawMask ? load32(rawMask,i*2+4)/65536 :
                mask ? load32(mask,i)/16777216*257 : 65535);
            [map] if (map>0) { [f,load32,map,i] f = f*(load32(map,i/4)%256); }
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

unverified proc deepPlane(dst,p,raw,rawMask) uses [tileView,docBytes,deepSpan,renderMaskMap,slotLink,slotOpacity,slotMode,cloneLayerCount,cloneLayerKind] {
    [p,slotLink] var key = slotLink(p);
    [tileView,key] var mask = key ? tileView(key-1) : 0;
    [deepSpan,dst,tileView,p,raw,mask,rawMask,renderMaskMap,docBytes,slotOpacity,slotMode,cloneLayerCount,cloneLayerKind] return deepSpan(dst,cloneLayerCount() && cloneLayerKind(p) ? -p-1 : tileView(p),raw,
        16*slotOpacity(p)+slotMode(p),mask,rawMask,renderMaskMap(p),docBytes());
}

// Composite in runs of up to 4096 pixels. Each folder uses a 32 KiB
// transparent scratch span regardless of document size or nesting depth.
// A deep source may be invisible yet supply the full 16-bit mask alpha.
unverified proc deepFolders(dst,source,raw) uses [folderPlan,tileView,docBytes,deepSpan,adjustSpan,memAlloc,memFree,abiCall,symbol,layerCapacity,renderOp,deepMaskBase,cloneLayerCount,cloneLayerKind] {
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
                [hi,tileView,key,offset,cloneLayerCount,cloneLayerKind] var lo = hi ? 0 : cloneLayerCount() && cloneLayerKind(key-1) ? -key : tileView(key-1)+offset;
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

unverified proc deepComposite(dst,white) uses [msg,deepSource,memAlloc,memFree,stackInfo,docBytes,toneRender,deepPlane,deepFolders,abiCall,symbol,orderSlot,slotVisible,slotOpacity,slotLink,cloneDeep] {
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
    [cloneDeep,src] cloneDeep[0] = src;
    [stackInfo] if (stackInfo[7] || stackInfo[8]) {
        [deepFolders,dst,source,src] var ok = deepFolders(dst,source,src);
        [cloneDeep] cloneDeep[0] = 0;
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
    [cloneDeep] cloneDeep[0] = 0;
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
