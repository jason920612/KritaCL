// A document can own one immutable high precision source. It is kept
// alive even if a delete or flatten hides it, until the next document
// replaces history. Its physical slot and controls travel with undo.
// All samples here are premultiplied sRGB RGBA16, little endian.
buffer deepSource[1];

unverified proc toneChannel(c,y,a,gain,contrast,chroma) uses [] {
    // Saturate about the luma, apply gain, contrast about 50%, then clip.
    // The identity transform leaves every bit (including dim colors) intact.
    [c,y,chroma] var sat = y*100+(c-y)*chroma;
    [sat,gain,contrast,a] var value = sat*gain*contrast+a*(100-contrast)*5000;
    [value,a] return value<=0 ? 0 : value>=a*1000000 ? a : (value+500000)/1000000;
}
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
unverified proc over16(bg,fg,ab,af,mode,alpha) uses [] {
    [ab,fg] var u = ab*fg;
    [af,bg] var v = af*bg;
    [mode,u,v,fg,bg,ab,af] var overlap = mode==0 ? u : mode==1 ? bg*fg :
        mode==2 ? u+v-bg*fg : mode==3 ? (bg*2<=ab ? 2*bg*fg : ab*af-2*(ab-bg)*(af-fg)) :
        mode==4 ? (u<v ? u : v) : (u>v ? u : v);
    [bg,fg,u,v,overlap] var out = bg+fg-(u+v-overlap+32767)/65535;
    [out,alpha] return out>alpha ? alpha : out;
}

unverified proc deepPlane(dst,p,raw,rawMask) uses [stackInfo,planes,docBytes,load32,store32,over16] {
    [stackInfo,p] var pct = stackInfo[26+p];
    [stackInfo,p] var mode = stackInfo[3002+p];
    [stackInfo,p] var key = stackInfo[3026+p];
    [planes,key] var mask = key ? planes[key-1] : 0;
    [planes,p] var src = planes[p];
    [docBytes] var size = docBytes();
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
            [f] if (f!=6553500) {
                [r,f] r = (r*f+3276750)/6553500;
                [g,f] g = (g*f+3276750)/6553500;
                [b,f] b = (b*f+3276750)/6553500;
                [a,f] a = (a*f+3276750)/6553500;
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

unverified proc deepComposite(dst,white) uses [msg,deepSource,memAlloc,memFree,stackInfo,docBytes,toneRender,deepPlane,abiCall,symbol] {
    [stackInfo] var source = stackInfo[1202];
    [docBytes] var bytes = docBytes()*2;
    [] var tmp = 0;
    [] var src = 0;
    [source] if (source) {
        [deepSource,msg,bytes] if (msg(deepSource[0],"length")!=bytes) { [] return 0; }
        [deepSource,msg] src = msg(deepSource[0],"bytes");
        [stackInfo] if (stackInfo[1203]!=100 || stackInfo[1204]!=100 || stackInfo[1205]!=100) {
            [memAlloc,bytes] tmp = memAlloc(bytes);
            [tmp] if (!tmp) { [] return 0; }
            [toneRender,src,tmp,stackInfo] toneRender(src,tmp,0,stackInfo[1203],stackInfo[1204],stackInfo[1205]);
            [tmp] src = tmp;
        }
    }
    [abiCall,symbol,dst,white,bytes] abiCall(symbol("memset"),dst,white ? 255 : 0,bytes,0,0,0,0);
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [i,stackInfo] var p = stackInfo[2+i];
        [stackInfo,p] if (stackInfo[14+p] && stackInfo[26+p]) {
            [deepPlane,dst,p,source,src,stackInfo] deepPlane(dst,p,source==p+1 ? src : 0,source==stackInfo[3026+p] ? src : 0);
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
