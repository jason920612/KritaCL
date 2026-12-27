// Read-only interoperability with Krita DOC 2.x paint layers and isolated groups.
// The Codelang decoder below is original. The wire format was checked
// against Krita's public tile-format sources (libs/image/tiles3/swap)
// and the KRA examples shipped with Krita. No external codec is required.

// Always load within the exact input span. No padding assumed. Callers
// check 0 <= i < n and n >= 4, including for a final command byte.
unverified proc kraByte(p,n,i) uses [load32] {
    [i,n,load32,p] return i<=n-4 ? load32(p,i)%256 :
        load32(p,n-4)/(i==n-3 ? 256 : i==n-2 ? 65536 : 16777216)%256;
}

// LZF commands consist of 1..32 literal bytes or a distance/length pair.
// Expand exactly one ALPHA8 or four BGRA8 planes of 4096 bytes. Copy
// repeated patterns by doubling a known prefix without overlapping it.
unverified proc kraLzfBytes(p,n,dst,limit) uses [kraByte,copyMem] {
    [p,n,dst,limit] if (!p || !dst || (limit!=4096 && limit!=16384) || n<4 || n>=limit) { [] return 0; }
    [] var i = 0;
    [] var written = 0;
    [i,n] while (i<n) {
        [kraByte,p,n,i] var cmd = kraByte(p,n,i);
        [i] i = i+1;
        [cmd] if (cmd<32) {
            [cmd] var literals = cmd+1;
            [i,literals,n,written,limit] if (i+literals>n || written+literals>limit) { [] return 0; }
            [copyMem,dst,written,p,i,literals] copyMem(dst+written,p+i,literals);
            [written,literals] written = written+literals;
            [i,literals] i = i+literals;
        } else {
            [cmd] var remaining = cmd/32+2;
            [cmd] if (cmd>=224) {
                [i,n] if (i>=n) { [] return 0; }
                [remaining,kraByte,p,n,i] remaining = remaining+kraByte(p,n,i);
                [i] i = i+1;
            }
            [i,n,written,remaining,limit] if (i>=n || written+remaining>limit) { [] return 0; }
            [cmd,kraByte,p,n,i] var span = cmd%32*256+kraByte(p,n,i)+1;
            [i] i = i+1;
            [span,written] if (span>written) { [] return 0; }
            [dst,written,span] var pattern = dst+written-span;
            [remaining] while (remaining>0) {
                [remaining,span] var take = remaining<span ? remaining : span;
                [copyMem,dst,written,pattern,take] copyMem(dst+written,pattern,take);
                [written,take] written = written+take;
                [span,take] span = span+take;
                [remaining,take] remaining = remaining-take;
            }
        }
    }
    [written,limit] return written==limit;
}

unverified proc kraLzf(p,n,dst) uses [kraLzfBytes] {
    [kraLzfBytes,p,n,dst] return kraLzfBytes(p,n,dst,16384);
}

// An uncompressed (flag 0) tile is interleaved BGRA. LZF (flag 1)
// contains complete blue, green, red and alpha planes in that order.
// Clip off-canvas samples before writing to the densely packed plane.
unverified proc kraNativeTile(p,n,tmp,dst,x,y,w,h) uses [load32,kraLzf,kraByte,store32,kraPremultiply] {
    [n] if (n<5 || n>16385) { [] return 0; }
    [load32,p] var flag = load32(p,0)%256;
    [flag,n,kraLzf,p,tmp] if ((!flag && n!=16385) || (flag && (flag!=1 || !kraLzf(p+1,n-1,tmp)))) { [] return 0; }
    [y] var row = y<0 ? 0-y : 0;
    [row,y,h] while (row<64 && y+row<h) {
        [x] var col = x<0 ? 0-x : 0;
        [col,x,w] while (col<64 && x+col<w) {
            [row,col] var i = row*64+col;
            [flag,load32,tmp,i,kraByte,p] var v = flag ?
                load32(tmp,i)%256+load32(tmp,4096+i)%256*256+
                load32(tmp,8192+i)%256*65536+kraByte(tmp,16384,12288+i)*16777216 :
                load32(p,1+i*4);
            [store32,dst,y,row,x,col,kraPremultiply,v,w] store32(dst,4*((y+row)*w+x+col),kraPremultiply(v));
            [col] col = col+1;
        }
        [row] row = row+1;
    }
    [] return 1;
}

// Reserve one grid location per aligned origin, including both extrema.
unverified proc kraGridWidth() uses [maxCanvasSide] {
    [maxCanvasSide] return 2*(maxCanvasSide()/64)+1;
}

// Tile origins are signed pixel offsets. Bias by the side limit to pack the value
// beside the next header offset, checking alignment even off canvas.
unverified proc kraTileOrigin(p,n,pos) uses [kraByte,kraDecimal,maxCanvasSide] {
    [pos,n] if (pos>=n) { [] return -1; }
    [kraByte,p,n,pos] var negative = kraByte(p,n,pos)==45;
    [kraDecimal,p,n,pos,negative] var field = kraDecimal(p,n,pos+negative,44);
    [field] var value = field%65536;
    [field,value,maxCanvasSide] if (field<0 || value>maxCanvasSide() || value%64) { [] return -1; }
    [field,negative,value,maxCanvasSide] return field/65536*65536+maxCanvasSide()+(negative ? 0-value : value);
}

// Both paint devices and pixel selections use the same v2 tile stream.
// Scratch holds one unpacked BGRA tile followed by the shared origin grid.
unverified proc kraReadTiles(data,dst,w,h,left,top,scratch,alpha) uses [msg,len,abiCall,symbol,utf,kraDecimal,kraTileOrigin,load32,store32,kraNativeTile,kraAlphaTile,kraGridWidth,maxCanvasSide,tileCapacity] {
    [alpha] var header = alpha ? "VERSION 2\nTILEWIDTH 64\nTILEHEIGHT 64\nPIXELSIZE 1\nDATA " :
        "VERSION 2\nTILEWIDTH 64\nTILEHEIGHT 64\nPIXELSIZE 4\nDATA ";
    [msg,data] var n = msg(data,"length");
    [msg,data] var p = msg(data,"bytes");
    [symbol] var compare = symbol("memcmp");
    [p,n,len,header,abiCall,compare,utf] if (!p || n<len(header)+2 ||
        abiCall(compare,p,utf(header),len(header),0,0,0,0)) { [] return 0; }
    [kraDecimal,p,n,len,header] var first = kraDecimal(p,n,len(header),10);
    [first] var count = first%65536;
    // Include cropped and offset tiles in the device limit.
    [first,count,tileCapacity] if (first<0 || count>tileCapacity()) { [] return 0; }
    [first] var pos = first/65536;
    // Tiles may be in any order. One word per possible grid position.
    [scratch] var seen = scratch+16384;
    [kraGridWidth] var grid = kraGridWidth();
    [maxCanvasSide] var bias = maxCanvasSide();
    [abiCall,symbol,seen,grid] abiCall(symbol("memset"),seen,0,grid*grid*4,0,0,0,0);
    [count] while (count>0) {
        [kraTileOrigin,p,n,pos] var fieldX = kraTileOrigin(p,n,pos);
        [fieldX] if (fieldX<0) { [] return 0; }
        [kraTileOrigin,p,n,fieldX] var fieldY = kraTileOrigin(p,n,fieldX/65536);
        [fieldY] if (fieldY<0) { [] return 0; }
        [fieldX] var x = fieldX%65536;
        [fieldY] var y = fieldY%65536;
        [x,y,grid] var key = 4*(x/64+y/64*grid);
        [load32,seen,key] if (load32(seen,key)) { [] return 0; }
        [store32,seen,key] store32(seen,key,1);
        [fieldY] pos = fieldY/65536;
        [pos,n,abiCall,compare,p,utf] if (pos+4>n || abiCall(compare,p+pos,utf("LZF,"),4,0,0,0,0)) { [] return 0; }
        [kraDecimal,p,n,pos] var size = kraDecimal(p,n,pos+4,10);
        [size] if (size<0) { [] return 0; }
        [size] pos = size/65536;
        [size] size = size%65536;
        [pos,size,n] if (pos+size>n) { [] return 0; }
        [alpha,kraAlphaTile,kraNativeTile,p,pos,size,scratch,dst,x,left,y,top,w,h,bias] var valid = alpha ?
            kraAlphaTile(p+pos,size,scratch,dst,x-bias+left,y-bias+top,w,h) :
            kraNativeTile(p+pos,size,scratch,dst,x-bias+left,y-bias+top,w,h);
        [valid] if (!valid) { [] return 0; }
        [pos,size] pos = pos+size;
        [count] count = count-1;
    }
    [pos,n] return pos==n;
}

unverified proc kraNativeDevice(data,dst,w,h,left,top,scratch) uses [kraReadTiles] {
    [kraReadTiles,data,dst,w,h,left,top,scratch] return kraReadTiles(data,dst,w,h,left,top,scratch,0);
}

// Permit the known spelling of Krita's public doctype, removing it
// before parsing. Reject internal subsets, alternate DTD references,
// embedded NULs and processing instructions. Never access the DTD URL.
unverified proc kraNativeXML(data) uses [msg,msg1,msg2,msg3,classOf,abiCall,symbol,ns,oraAttr,oraIs] {
    [msg,data] var n = msg(data,"length");
    [n] if (n<100 || n>262144) { [] return 0; }
    [msg2,msg,classOf,data] var xml = msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",data,4);
    [xml] if (!xml) { [] return 0; }
    [msg,xml] msg(xml,"autorelease");
    [abiCall,symbol,msg,xml,n] if (abiCall(symbol("strlen"),msg(xml,"UTF8String"),0,0,0,0,0,0)!=n) { [] return 0; }
    [ns] var prefix = ns("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE DOC PUBLIC '-//KDE//DTD krita 2.0//EN' 'http://www.calligra.org/DTD/krita-2.0.dtd'>\n");
    [msg1,xml,prefix] if (!msg1(xml,"hasPrefix:",prefix)) { [] return 0; }
    [msg1,xml,msg,prefix] xml = msg1(xml,"substringFromIndex:",msg(prefix,"length"));
    [msg1,xml,ns] if (msg1(xml,"containsString:",ns("<!")) || msg1(xml,"containsString:",ns("<?"))) { [] return 0; }
    [msg3,msg,classOf,xml] var doc = msg3(msg(classOf("NSXMLDocument"),"alloc"),"initWithXMLString:options:error:",xml,524288,0);
    [doc] if (!doc) { [] return 0; }
    [msg,doc] msg(doc,"autorelease");
    [msg,doc] var root = msg(doc,"rootElement");
    [oraAttr,root] var syntax = oraAttr(root,"syntaxVersion","");
    [oraIs,root,msg,oraAttr,syntax] if (!oraIs(msg(root,"name"),"DOC") || msg(root,"childCount")!=1 ||
        !oraIs(msg(root,"URI"),"http://www.calligra.org/DTD/krita") || !oraIs(oraAttr(root,"editor",""),"Krita") ||
        (!oraIs(syntax,"2") && !oraIs(syntax,"2.0"))) { [] return 0; }
    [msg1,root] var image = msg1(root,"childAtIndex:",0);
    [msg,image,oraAttr,oraIs] if (!oraIs(msg(image,"name"),"IMAGE") ||
        !oraIs(oraAttr(image,"mime",""),"application/x-kra") || !oraIs(oraAttr(image,"colorspacename",""),"RGBA")) { [] return 0; }
    [oraAttr,image] var profile = oraAttr(image,"profile","");
    [oraIs,profile] if (!oraIs(profile,"sRGB built-in") && !oraIs(profile,"sRGB IEC61966-2.1") &&
        !oraIs(profile,"sRGB-elle-V2-srgbtrc.icc") && !oraIs(profile,"sRGB-elle-V4-srgbtrc.icc")) { [] return 0; }
    [image] return image;
}

// Allow common ancillary records. Timeline preferences alone do not
// imply animation. Actual keyframed layers are rejected in the descriptor.
unverified proc kraNativeLayers(image) uses [msg,msg1,oraIs,oraAttr] {
    [msg,image] var n = msg(image,"childCount");
    [] var i = 0;
    [] var stack = 0;
    [i,n] while (i<n) {
        [msg1,image,i] var item = msg1(image,"childAtIndex:",i);
        [msg,item] var tag = msg(item,"name");
        [oraIs,tag] if (oraIs(tag,"layers")) {
            [stack] if (stack) { [] return 0; }
            [item] stack = item;
        } else {
            // Krita stores the PSD active-layer resource as an ancillary
            // annotation when a Photoshop document is saved as KRA.
            [oraIs,tag] if (oraIs(tag,"Annotations")) {
                [] var j = 0;
                [j,msg,item] while (j<msg(item,"childCount")) {
                    [msg1,item,j] var note = msg1(item,"childAtIndex:",j);
                    [oraIs,oraAttr,note,msg] if (!oraIs(msg(note,"name"),"Annotation") ||
                        !oraIs(oraAttr(note,"type",""),"PSD Resource Block: 1024") || msg(note,"childCount")) { [] return 0; }
                    [j] j = j+1;
                }
            } else {
                [oraIs,tag] if (oraIs(tag,"ProjectionBackgroundColor")) {
                    [oraIs,oraAttr,item] if (!oraIs(oraAttr(item,"ColorData",""),"AAAAAA==")) { [] return 0; }
                } else {
                    [oraIs,tag] if (!oraIs(tag,"GlobalAssistantsColor") && !oraIs(tag,"ProofingWarningColor") && !oraIs(tag,"ColorHistory") &&
                        !oraIs(tag,"Palettes") && !oraIs(tag,"resources") && !oraIs(tag,"animation") &&
                        !oraIs(tag,"compositions") && !oraIs(tag,"MirrorAxis")) { [] return 0; }
                }
            }
        }
        [i] i = i+1;
    }
    [stack] return stack;
}

unverified proc kraNativeRecord(layer,record) uses [oraMaskRef,msg,oraIs,oraAttr,kraModeID,oraNumber,store32] {
    [oraMaskRef,layer] if (oraMaskRef(layer)) { [] return -1; }
    [msg,layer,oraAttr,oraIs] if (!oraIs(msg(layer,"name"),"layer") ||
        !oraIs(oraAttr(layer,"nodetype",""),"paintlayer") || !oraIs(oraAttr(layer,"colorspacename",""),"RGBA") ||
        !oraIs(oraAttr(layer,"keyframes",""),"") || !oraIs(oraAttr(layer,"layerstyle",""),"") ||
        !oraIs(oraAttr(layer,"intimeline","0"),"0")) { [] return -1; }
    [oraAttr,layer] var channels = oraAttr(layer,"channelflags","");
    [oraAttr,layer] var locks = oraAttr(layer,"channellockflags","");
    [oraAttr,layer] var selected = oraAttr(layer,"selected","false");
    [oraAttr,layer] var op = oraAttr(layer,"compositeop","");
    [oraNumber,oraAttr,layer] var visible = oraNumber(oraAttr(layer,"visible",""),0);
    [oraNumber,oraAttr,layer] var opacity = oraNumber(oraAttr(layer,"opacity",""),0);
    [kraModeID,op] var mode = kraModeID(op);
    [mode,visible,opacity,oraIs,channels,locks,selected] if (mode<0 || visible<0 || visible>1 || opacity<0 || opacity>255 ||
        (!oraIs(channels,"") && !oraIs(channels,"1111")) ||
        (!oraIs(locks,"") && !oraIs(locks,"1111") && !oraIs(locks,"1110")) ||
        (!oraIs(selected,"true") && !oraIs(selected,"false"))) { [] return -1; }
    [store32,record,visible] store32(record,0,visible);
    [store32,record,opacity] store32(record,4,(opacity*100+127)/255);
    [store32,record,mode] store32(record,8,mode);
    [store32,record,oraIs,locks] store32(record,12,oraIs(locks,"1110"));
    [oraIs,selected] return oraIs(selected,"true");
}

// Layer translations are separate from tile coordinates. Keep them
// signed, and distinguish a parse error from a legitimate -1.
unverified proc kraNativeOffset(value) uses [msg,msg1,ns,oraNumber] {
    [msg,value] if (msg(value,"length")>5) { [] return 9999; }
    [msg1,value,ns] var negative = msg1(value,"hasPrefix:",ns("-"));
    [oraNumber,negative,msg1,value] var n = oraNumber(negative ? msg1(value,"substringFromIndex:",1) : value,0);
    [n,negative] return n<0 ? 9999 : negative ? 0-n : n;
}

// Default pixels can be opaque (e.g. a white background layer).
unverified proc kraNativeFill(dst,w,h,color) uses [kraPremultiply,copyMem,store32] {
    [kraPremultiply,color] var value = kraPremultiply(color);
    [value] if (!value) { [] return 0; }
    [] var x = 0;
    [x,w] while (x<w) {
        [store32,dst,x,value] store32(dst,x*4,value);
        [x] x = x+1;
    }
    [] var y = 1;
    [y,h] while (y<h) {
        [copyMem,dst,y,w] copyMem(dst+4*w*y,dst,4*w);
        [y] y = y+1;
    }
    [] return 1;
}

// ZIP member names stay in memory, never passed to file APIs. Reject
// duplicate layer references, and require the same RGB profile throughout.
unverified proc kraNativePaint(members,base,icc,layer,dst,scratch,seen) uses [oraAttr,msg,msg1,ns,kraNativeOffset,load32,kraNativeFill,kraNativeDevice,docWidth,docHeight] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [oraAttr,layer] var file = oraAttr(layer,"filename","");
    [msg1,file,ns,msg,seen] if (!msg1(file,"hasPrefix:",ns("layer")) || msg(file,"length")>48 ||
        msg1(file,"containsString:",ns("/")) || msg1(seen,"containsObject:",file)) { [] return 0; }
    [msg1,seen,file] msg1(seen,"addObject:",file);
    [msg1,base,file] var path = msg1(base,"stringByAppendingString:",file);
    [msg1,members,path,ns] var profile = msg1(members,"objectForKey:",msg1(path,"stringByAppendingString:",ns(".icc")));
    [msg1,members,path,ns] var fallback = msg1(members,"objectForKey:",msg1(path,"stringByAppendingString:",ns(".defaultpixel")));
    [msg1,profile,icc,msg,fallback] if (!msg1(profile,"isEqualToData:",icc) || msg(fallback,"length")!=4) { [] return 0; }
    [kraNativeOffset,oraAttr,layer] var left = kraNativeOffset(oraAttr(layer,"x","0"));
    [kraNativeOffset,oraAttr,layer] var top = kraNativeOffset(oraAttr(layer,"y","0"));
    [left,top] if (left==9999 || top==9999) { [] return 0; }
    [kraNativeFill,dst,w,h,load32,msg,fallback] kraNativeFill(dst,w,h,load32(msg(fallback,"bytes"),0));
    [msg1,members,path] var data = msg1(members,"objectForKey:",path);
    [kraNativeDevice,data,dst,w,h,left,top,scratch] return kraNativeDevice(data,dst,w,h,left,top,scratch);
}

unverified proc kraNativeInstall(members,image,stack,count,pixels) uses [oraAttr,msg,msg1,ns,load32,classOf,kraNativeRecord,kraNativePaint,kraCommitMasks,docBytes] {
    [oraAttr,image] var name = oraAttr(image,"name","");
    [msg,name,msg1,ns] if (!msg(name,"length") || msg(name,"length")>128 || msg1(name,"containsString:",ns("/"))) { [] return 0; }
    [msg1,members,name,ns] var icc = msg1(members,"objectForKey:",msg1(name,"stringByAppendingString:",ns("/annotations/icc")));
    [msg,icc,load32] if (msg(icc,"length")<128 || msg(icc,"length")>1048576 ||
        load32(msg(icc,"bytes"),36)!=1886610273 || load32(msg(icc,"bytes"),16)!=541214546) { [] return 0; }
    [msg1,name,ns] var base = msg1(name,"stringByAppendingString:",ns("/layers/"));
    [msg,classOf] var seen = msg(classOf("NSMutableSet"),"set");
    [docBytes] var stride = docBytes();
    [pixels,count,stride] var records = pixels+stride*count;
    [records,count] var scratch = records+16*count;
    [] var active = -1;
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,stack,count,i] var layer = msg1(stack,"childAtIndex:",count-1-i);
        [kraNativeRecord,layer,records,i] var selected = kraNativeRecord(layer,records+16*i);
        [selected,active] if (selected<0 || (selected && active>=0)) { [] return 0; }
        [selected] if (selected) { [i] active = i; }
        [kraNativePaint,members,base,icc,layer,pixels,i,stride,scratch,seen] if (
            !kraNativePaint(members,base,icc,layer,pixels+stride*i,scratch,seen)) { [] return 0; }
        [i] i = i+1;
    }
    [kraCommitMasks,stack,count,active,pixels,records,members,base] return kraCommitMasks(stack,count,active<0 ? count-1 : active,pixels,records,1,members,base);
}

unverified proc kraNativeOpen(members,xml) uses [kraFlatStack,kraNativeXML,oraReadNumber,oraAttr,kraNativeLayers,msg,memAlloc,kraNativeInstall,memFree,openExtent,restoreExtent,docBytes,parseResolution,setResolution,copyPlanesFit,kraGridWidth] {
    [kraNativeXML,xml] var image = kraNativeXML(xml);
    [image] if (!image) { [] return 0; }
    [oraReadNumber,oraAttr,image] var w = oraReadNumber(oraAttr(image,"width",""),0,2147483647);
    [oraReadNumber,oraAttr,image] var h = oraReadNumber(oraAttr(image,"height",""),0,2147483647);
    [parseResolution,oraAttr,image] var xr = parseResolution(oraAttr(image,"x-res","72"));
    [parseResolution,oraAttr,image] var yr = parseResolution(oraAttr(image,"y-res","72"));
    [xr,yr] if (!xr || !yr) { [] return 0; }
    [kraFlatStack,kraNativeLayers,image] var stack = kraFlatStack(kraNativeLayers(image),0);
    [msg,stack] var count = msg(stack,"childCount");
    [count,copyPlanesFit,w,h] if (count>12 || !copyPlanesFit(w,h,count)) { [] return 0; }
    [openExtent,w,h] var previous = openExtent(w,h);
    [previous] if (!previous) { [] return 0; }
    [kraGridWidth] var grid = kraGridWidth();
    [memAlloc,count,docBytes,grid] var pixels = memAlloc(count*(docBytes()+16)+16384+grid*grid*4);
    [pixels,kraNativeInstall,members,image,stack,count] var ok = pixels && kraNativeInstall(members,image,stack,count,pixels);
    [pixels] if (pixels) { [memFree,pixels] memFree(pixels); }
    [ok] if (!ok) { [restoreExtent,previous] restoreExtent(previous); }
    else { [setResolution,xr,yr] setResolution(xr,yr); }
    [ok] return ok;
}
