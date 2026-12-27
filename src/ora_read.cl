// Only ZIP32 archives are supported. Do not extract paths to disk.
// Keep both input and expansion bounded before passing bytes to ImageIO.
buffer oraLibrary[1];

// Bound the number and sizes of the central records themselves before
// asking a seekable ZIP reader to allocate an index for them.
unverified proc oraCentral(p,start,end,count,kra,fileSize) uses [rasterRejected,load32,abiCall,symbol,utf,maxPlaneBytes,zipMaskLimit,zipKraMaskLimit,projectFileLimit] {
    [start,end] if (start<54 || start>end) { [] return 0; }
    [start] var i = start;
    [count] var entries = count;
    [] var masks = 0;
    [] var selections = 0;
    [] var defaults = 0;
    [] var maskBytes = 0;
    [] var ordinary = 0;
    [] var total = 0;
    [symbol] var compare = symbol("memcmp");
    [count] while (count>0) {
        [i,end,load32,p] if (i+46>end || load32(p,i)!=33639248) { [] return 0; }
        [p,i,load32] var settings = load32(p,i+8);
        [settings] if (settings%2 || (settings/65536!=0 && settings/65536!=8)) { [] return 0; }
        [p,i,load32] var size = load32(p,i+24);
        [p,i,load32] var localOffset = load32(p,i+42);
        [size,kra,maxPlaneBytes] if (kra!=1 && size>2*maxPlaneBytes()) { [rasterRejected] return rasterRejected(5); }
        [localOffset,start,load32,p] if (localOffset+30>start || load32(p,localOffset)!=67324752) { [] return 0; }
        [total,size] total = total+size;
        [p,i,load32] var lengths = load32(p,i+28);
        [lengths] var length = lengths%65536;
        [length,i,end] if (length<1 || length>255 || i+46+length>end) { [] return 0; }
        // Only attached transparency masks can draw on the additional
        // 64 MiB. All other members share a 576 MiB budget.
        [p,i,length] var tail = p+i+46+length;
        [length,abiCall,compare,p,i,utf] var legacy = length>=16 &&
            !abiCall(compare,p+i+46,utf("KritaCL/opacity/"),16,0,0,0,0);
        [kra,length,abiCall,compare,tail,utf] var nativeMask = kra && length>15 &&
            !abiCall(compare,tail-15,utf(".pixelselection"),15,0,0,0,0);
        [kra,length,abiCall,compare,tail,utf] if (kra==2 && length>28 &&
            !abiCall(compare,tail-28,utf(".pixelselection.defaultpixel"),28,0,0,0,0)) {
            [defaults] defaults = defaults+1;
            [defaults,size] if (defaults>256 || size!=1) { [] return 0; }
        }
        [legacy,nativeMask,kra,size,zipKraMaskLimit] if (legacy || (nativeMask && (kra==2 || size<=zipKraMaskLimit()))) {
            [legacy] if (legacy) {
                [masks] masks = masks+1;
                [size,zipMaskLimit] if (size>zipMaskLimit()) { [rasterRejected] return rasterRejected(5); }
                [kra,masks,size] if ((kra && masks>12) || size<29) { [] return 0; }
            } else {
                [selections] selections = selections+1;
                [kra,size,zipKraMaskLimit] if (kra==2 && size>zipKraMaskLimit()) { [rasterRejected] return rasterRejected(5); }
                [kra,selections,size] if (kra==2 && (selections>256 || size<1)) { [] return 0; }
            }
            [load32,p,localOffset] var local = load32(p,localOffset+26);
            [load32,p,i] var packed = load32(p,i+20);
            [local,length,localOffset,packed,start,abiCall,compare,p,i] if (local%65536!=length ||
                localOffset+30+length+local/65536+packed>start ||
                abiCall(compare,p+localOffset+30,p+i+46,length,0,0,0,0)) { [] return 0; }
            [maskBytes,packed] maskBytes = maskBytes+packed;
        } else { [ordinary,size] ordinary = ordinary+size; }
        [kra,total,ordinary,projectFileLimit] if (kra!=1 && (total>projectFileLimit() || ordinary>projectFileLimit()-67108864)) {
            [rasterRejected] return rasterRejected(4);
        }
        [i,lengths,p,load32] i = i+46+lengths%65536+lengths/65536+load32(p,i+32)%65536;
        [count] count = count-1;
    }
    [fileSize,maskBytes,projectFileLimit] if (fileSize-maskBytes>projectFileLimit()-67108864) { [rasterRejected] return rasterRejected(4); }
    [i,end,kra,masks,entries,selections,defaults] return i==end &&
        (kra!=2 || (masks+selections<=256 && defaults<=selections && entries<=48+masks+selections+defaults));
}

// Mode 0 is ORA. Mode 1 selects just the KRA composite. Mode 2 reads
// the bounded KritaCL native subset, including its tile data.
unverified proc oraZipLayout(data,kra) uses [msg,load32,oraCentral,projectFileLimit] {
    [msg,data] var n = msg(data,"length");
    [n,projectFileLimit] if (n<76 || n>projectFileLimit()) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    // Require STORE for ORA mimetype. Find EOCD in a bounded tail, accounting
    // for an optional archive comment. Reject multi-disk archives and ZIP64.
    [p,load32,kra] if (!p || load32(p,0)!=67324752 || (!kra && load32(p,8)%65536)) { [] return 0; }
    [n] var i = n-22;
    [i,n,load32,p] while (i>=54 && n-i<=65557 && load32(p,i)!=101010256) { [i] i = i-1; }
    [i,n,p,load32] if (i<54 || n-i>65557 || load32(p,i+4) || load32(p,i+18)/65536!=n-i-22) { [] return 0; }
    [load32,p,i] var count = load32(p,i+8)%65536;
    // ORA can use the whole ZIP32 directory below the ZIP64 sentinel.
    // The narrower KRA readers retain their format-specific limits.
    [count,p,load32,i,oraCentral,kra,n] return count>=3 && count<=(kra==1 ? 1024 : kra==2 ? 560 : 65534) && load32(p,i+8)==count*65537 &&
        load32(p,i+12)+load32(p,i+16)==i && oraCentral(p,load32(p,i+16),i,count,kra,n) ? count : 0;
}

unverified proc oraZipMember(reader,entry,members,total,kra) uses [rasterRejected,rasterZipLimit,projectFileLimit,rasterFileLimit,abiCall,symbol,msg1,classOf,msg,ns,msg2] {
    [abiCall,symbol,entry] if (abiCall(symbol("archive_entry_is_encrypted"),entry,0,0,0,0,0,0)) { [] return -1; }
    [abiCall,symbol,entry] var kind = abiCall(symbol("archive_entry_filetype"),entry,0,0,0,0,0,0);
    [kind] if (kind==16384) { [total] return total; }
    [kind] if (kind!=32768) { [] return -1; }
    [abiCall,symbol,entry] var path = abiCall(symbol("archive_entry_pathname"),entry,0,0,0,0,0,0);
    [path] if (!path) { [] return -1; }
    [msg1,classOf,path] var key = msg1(classOf("NSString"),"stringWithUTF8String:",path);
    [key,msg,msg1,ns,members] if (!key || !msg(key,"length") || msg(key,"length")>255 ||
        msg1(key,"hasPrefix:",ns("/")) || msg1(key,"containsString:",ns("..")) ||
        msg1(key,"containsString:",ns("\\")) || msg1(members,"objectForKey:",key)) { [] return -1; }
    // KRA merged-image import skips the (potentially huge) layer payloads.
    // The seekable ZIP reader can advance without inflating skipped entries.
    [kra,msg1,key,ns] if (kra==1 && !msg1(key,"isEqualToString:",ns("mimetype")) &&
        !msg1(key,"isEqualToString:",ns("mergedimage.png")) &&
        !msg1(key,"isEqualToString:",ns("maindoc.xml"))) { [total] return total; }
    [abiCall,symbol,entry] var bytes = abiCall(symbol("archive_entry_size"),entry,0,0,0,0,0,0);
    // Some shipped Krita templates have an empty MIME or preview entry.
    // Only mode 2 can verify them independently using the native DOC.
    [kra,msg1,key,ns] var optional = kra==2 && (msg1(key,"isEqualToString:",ns("mimetype")) ||
        msg1(key,"isEqualToString:",ns("preview.png")));
    [rasterZipLimit,key,kra] var limit = rasterZipLimit(key,kra);
    [bytes,limit] if (bytes>limit) {
        [rasterRejected,msg1,key,ns] rasterRejected(msg1(key,"isEqualToString:",ns("stack.xml")) ? 6 : 5);
        [] return -1;
    }
    [bytes,total,kra,optional,rasterFileLimit,projectFileLimit] if (bytes<(optional ? 0 : 1) ||
        total+bytes>(kra==1 ? rasterFileLimit()+8388608 : projectFileLimit())) { [] return -1; }
    [kra,bytes,msg1,key,ns] if (!kra && bytes<36 &&
        (msg1(key,"isEqualToString:",ns("KritaCL/selection.bin")) ||
        msg1(key,"hasPrefix:",ns("KritaCL/generated/")))) { [] return -1; }
    // A colorize record contains five framing words and at least one
    // pixel. Reject impossible lengths before allocating an inflate buffer.
    [kra,bytes,msg1,key,ns] if (!kra && (bytes<24 || bytes%4) &&
        msg1(key,"hasPrefix:",ns("KritaCL/colorize/"))) { [] return -1; }
    // Read one byte beyond the reported length to detect size mismatches
    // and give libarchive the chance to report a failed CRC.
    [msg1,classOf,bytes] var data = msg1(classOf("NSMutableData"),"dataWithLength:",bytes+1);
    [msg,data] var p = msg(data,"mutableBytes");
    [p,abiCall,symbol,reader,bytes] if (!p || abiCall(symbol("archive_read_data"),reader,p,bytes+1,0,0,0,0)!=bytes) { [] return -1; }
    [msg1,data,bytes] msg1(data,"setLength:",bytes);
    [msg2,members,data,key] msg2(members,"setObject:forKey:",data,key);
    [total,bytes] return total+bytes;
}

unverified proc oraReadMembers(reader,data,count,cell,kra) uses [abiCall,symbol,msg,msg1,ns,classOf,oraZipMember,load64] {
    [abiCall,symbol,reader] if (abiCall(symbol("archive_read_support_format_zip_seekable"),reader,0,0,0,0,0,0)) { [] return 0; }
    [abiCall,symbol,reader,msg,data] if (abiCall(symbol("archive_read_open_memory"),reader,msg(data,"bytes"),msg(data,"length"),0,0,0,0)) { [] return 0; }
    [msg,classOf] var members = msg(classOf("NSMutableDictionary"),"dictionary");
    [] var total = 0;
    [] var i = 0;
    [i,count] while (i<count) {
        [abiCall,symbol,reader,cell] if (abiCall(symbol("archive_read_next_header"),reader,cell,0,0,0,0,0)) { [] return 0; }
        [oraZipMember,reader,load64,cell,members,total,kra] total = oraZipMember(reader,load64(cell),members,total,kra);
        [total] if (total<0) { [] return 0; }
        [i,kra] if (!i && !kra) {
            [msg1,members,ns] var mime = msg1(members,"objectForKey:",ns("mimetype"));
            [msg1,mime,ns] if (!msg1(mime,"isEqualToData:",msg1(ns("image/openraster"),"dataUsingEncoding:",4))) { [] return 0; }
        }
        [i] i = i+1;
    }
    [abiCall,symbol,reader,cell,members] return abiCall(symbol("archive_read_next_header"),reader,cell,0,0,0,0,0)==1 ? members : 0;
}

unverified proc unpackRasterZip(data,kra) uses [oraZipLayout,oraLibrary,library,abiCall,symbol,memAlloc,memFree,oraReadMembers] {
    [oraZipLayout,data,kra] var count = oraZipLayout(data,kra);
    [count] if (!count) { [] return 0; }
    [oraLibrary] if (!oraLibrary[0]) {
        [oraLibrary,library] oraLibrary[0] = library("/usr/lib/libarchive.2.dylib");
        [oraLibrary] if (!oraLibrary[0]) { [] return 0; }
    }
    [memAlloc] var cell = memAlloc(8);
    [cell] if (!cell) { [] return 0; }
    [abiCall,symbol] var reader = abiCall(symbol("archive_read_new"),0,0,0,0,0,0,0);
    [reader,oraReadMembers,data,count,cell,kra] var members = reader ? oraReadMembers(reader,data,count,cell,kra) : 0;
    [reader] if (reader) { [abiCall,symbol,reader] abiCall(symbol("archive_read_free"),reader,0,0,0,0,0,0); }
    [memFree,cell] memFree(cell);
    [members] return members;
}

unverified proc oraUnpack(data) uses [unpackRasterZip] {
    [unpackRasterZip,data] return unpackRasterZip(data,0);
}

unverified proc oraAttr(node,key,fallback) uses [msg,msg1,ns] {
    [node,msg] if (msg(node,"kind")!=2) { [ns,fallback] return ns(fallback); }
    [msg,msg1,node,ns,key] var value = msg(msg1(node,"attributeForName:",ns(key)),"stringValue");
    [value,ns,fallback] return value ? value : ns(fallback);
}
unverified proc oraIs(s,text) uses [msg1,ns] {
    [msg1,s,ns,text] return msg1(s,"isEqualToString:",ns(text));
}

// Decode UTF-8 ourselves, remove the XML declaration, reject declarations,
// processing instructions and NULs before invoking the XML parser. Also
// disable all external entities (NSXMLNodeLoadExternalEntitiesNever).
unverified proc oraXML(data) uses [oraStackLimit,msg,msg1,msg2,msg3,classOf,ns,abiCall,symbol,oraIs] {
    [msg,data] var bytes = msg(data,"length");
    [bytes,oraStackLimit] if (bytes<1 || bytes>oraStackLimit()) { [] return 0; }
    [msg2,msg,classOf,data] var text = msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",data,4);
    [text] if (!text) { [] return 0; }
    [msg,text] msg(text,"autorelease");
    [abiCall,symbol,msg,text,bytes] if (abiCall(symbol("strlen"),msg(text,"UTF8String"),0,0,0,0,0,0)!=bytes) { [] return 0; }
    [msg1,text,ns] if (msg1(text,"containsString:",ns("<!"))) { [] return 0; }
    [msg1,text,ns] if (msg1(text,"hasPrefix:",ns("<?xml "))) {
        [msg1,text,ns] var parts = msg1(text,"componentsSeparatedByString:",ns("?>"));
        [msg,parts] if (msg(parts,"count")!=2) { [] return 0; }
        [msg,parts] text = msg(parts,"lastObject");
    }
    [msg1,text,ns] if (msg1(text,"containsString:",ns("<?"))) { [] return 0; }
    [msg3,msg,classOf,text] var doc = msg3(msg(classOf("NSXMLDocument"),"alloc"),"initWithXMLString:options:error:",text,524288,0);
    [doc] if (!doc) { [] return 0; }
    [msg,doc] msg(doc,"autorelease");
    [msg,doc] var root = msg(doc,"rootElement");
    [oraIs,msg,root] if (!oraIs(msg(root,"name"),"image") || msg(root,"childCount")!=1) { [] return 0; }
    [root] return root;
}

// Parse nonnegative decimal attributes exactly. For opacity accept extra
// trailing zeroes, but refuse precision that cannot round-trip in percent.
unverified proc oraNumber(text,opacity) uses [oraReadNumber,maxCanvasSide] {
    [oraReadNumber,text,opacity,maxCanvasSide] return oraReadNumber(text,opacity,maxCanvasSide());
}
// File references are one-based logical layer indices. Their bound is
// independent of pixel dimensions and the KRA numeric grammar.
unverified proc oraLayerIndex(text) uses [oraReadNumber] {
    [oraReadNumber,text] return oraReadNumber(text,0,65534);
}
unverified proc oraReadNumber(text,opacity,limit) uses [msg,msg1] {
    [msg,text] var n = msg(text,"length");
    [n] if (n<1 || n>18) { [] return -1; }
    [] var i = 0;
    [] var v = 0;
    [] var fraction = 0;
    [i,n] while (i<n) {
        [msg1,text,i] var c = msg1(text,"characterAtIndex:",i);
        [c,opacity,fraction,i] if (c==46 && opacity && !fraction && i>0) {
            [] fraction = 1;
        } else {
            [c] if (c<48 || c>57) { [] return -1; }
            [fraction] if (fraction<3) { [v,c] v = v*10+c-48; }
            else { [c] if (c!=48) { [] return -1; } }
            [v,limit] if (v>limit) { [] return -1; }
            [fraction] if (fraction) { [fraction] fraction = fraction+1; }
        }
        [i] i = i+1;
    }
    [opacity,v,fraction] return !opacity ? v : fraction<2 ? v*100 : fraction==2 ? v*10 : v;
}

// Krita writes an 8-bit alpha as a decimal with six significant
// digits. Accept a value rounded from an actual byte, e.g. 0.447059
// for 114/255. Keep exact checks for the root and synthetic paper.
// Keep partially visible inputs inside the editable 1..99 range.
unverified proc oraOpacity(node) uses [oraAttr,oraNumber,msg,msg1] {
    [oraAttr,node] var text = oraAttr(node,"opacity","1");
    [oraNumber,text] var exact = oraNumber(text,1);
    [exact] if (exact>=0) { [exact] return exact; }
    [msg,text] var n = msg(text,"length");
    [n,msg1,text] if (n<7 || n>11 || msg1(text,"characterAtIndex:",0)!=48 ||
        msg1(text,"characterAtIndex:",1)!=46) { [] return -1; }
    [] var value = 0;
    [] var scale = 1;
    [] var i = 2;
    [i,n] while (i<n) {
        [msg1,text,i] var c = msg1(text,"characterAtIndex:",i);
        [c] if (c<48 || c>57) { [] return -1; }
        [value,c] value = 10*value+c-48;
        [scale] scale = scale*10;
        [i] i = i+1;
    }
    [value,scale] var alpha = (value*255+scale/2)/scale;
    [value,scale,alpha] var error = value*255-alpha*scale;
    [alpha,error] if (alpha<1 || alpha>254 || error< -127 || error>127) { [] return -1; }
    [alpha] return alpha==1 ? 1 : alpha==254 ? 99 : (alpha*100+127)/255;
}

unverified proc oraMode(node) uses [oraAttr,oraIs,oraOperation] {
    [oraAttr,node] var op = oraAttr(node,"composite-op","svg:src-over");
    // Some non-baseline writers use the SVG spelling for Exclusion.
    [oraIs,op] if (oraIs(op,"svg:exclusion")) { [] return 7; }
    [] var i = 0;
    [i] while (i<12) {
        [oraIs,op,oraOperation,i] if (oraIs(op,oraOperation(i))) { [i] return i; }
        [i] i = i+1;
    }
    [] return -1;
}

// PNG's IHDR stores unsigned dimensions in network byte order.
unverified proc oraDimension(v) uses [] {
    [v] return v%65536 ? -1 : v/65536%256*256+v/16777216;
}

unverified proc oraDecodePNG(data) uses [msg,completeRaster,load32,oraDimension,abiCall,symbol,msg2,classOf,load64,releaseImage,docWidth,docHeight] {
    [msg,data] var n = msg(data,"length");
    [n,completeRaster,data] if (n<45 || !completeRaster(data,n)) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [load32,p] if (load32(p,0)!=1196314761 || load32(p,8)!=218103808 || load32(p,12)!=1380206665) { [] return 0; }
    // Layer planes are BGRA8. Reject higher precision before ImageIO
    // can silently round it. Our own 16-bit source uses a separate member.
    [load32,p] if (load32(p,24)%256>8) { [] return 0; }
    [oraDimension,load32,p] var w = oraDimension(load32(p,16));
    [oraDimension,load32,p] var h = oraDimension(load32(p,20));
    [w,h,docWidth,docHeight] if (w<1 || w>docWidth() || h<1 || h>docHeight()) { [] return 0; }
    [abiCall,symbol,data] var source = abiCall(symbol("CGImageSourceCreateWithData"),data,0,0,0,0,0,0);
    [source] if (!source) { [] return 0; }
    [msg2,classOf,load64,symbol] var options = msg2(classOf("NSDictionary"),"dictionaryWithObject:forKey:",
        load64(symbol("kCFBooleanTrue")),load64(symbol("kCGImageSourceShouldCacheImmediately")));
    [] var image = 0;
    [abiCall,symbol,source] if (abiCall(symbol("CGImageSourceGetCount"),source,0,0,0,0,0,0)==1) {
        [abiCall,symbol,source,options] image = abiCall(symbol("CGImageSourceCreateImageAtIndex"),source,0,options,0,0,0,0);
        [image,abiCall,symbol,source,w,h] if (image && (abiCall(symbol("CGImageSourceGetStatusAtIndex"),source,0,0,0,0,0,0)!=0 ||
            abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0)!=w || abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0)!=h)) {
            [releaseImage,image] releaseImage(image);
            [] image = 0;
        }
    }
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [image] return image;
}

unverified proc oraDrawLayer(image,dst,x,y) uses [abiCall,symbol,newBitmap,abiVec,gfx,vec,docWidth,docHeight] {
    [abiCall,symbol,image] var w = abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0);
    [abiCall,symbol,image] var h = abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0);
    [x,y,w,h,docWidth,docHeight] if (x<0 || y<0 || x+w>docWidth() || y+h>docHeight()) { [] return 0; }
    [newBitmap,dst,docWidth,docHeight] var ctx = newBitmap(dst,docWidth(),docHeight());
    [ctx] if (!ctx) { [] return 0; }
    [abiVec,gfx,ctx,image,vec,x,y,w,h,docHeight] abiVec(gfx[13],ctx,image,0,0,0,0,vec(x,docHeight()-y-h,w,h));
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [] return 1;
}

// Return -1 for unsupported data or a Boolean selected flag on success.
unverified proc oraLayerFields(node,record) uses [oraOpacity,oraIs,msg,oraAttr,oraMode,oraNumber,oraLayerIndex,store32] {
    [oraIs,msg,node] if (!oraIs(msg(node,"name"),"layer") || msg(node,"childCount")) { [] return -1; }
    [oraAttr,node] var visible = oraAttr(node,"visibility","visible");
    [oraAttr,node] var selected = oraAttr(node,"selected","false");
    [oraAttr,node] var locked = oraAttr(node,"kritacl:alpha-locked","false");
    [oraLayerIndex,oraAttr,node] var mask = oraLayerIndex(oraAttr(node,"kritacl:mask","0"));
    [oraNumber,oraAttr,node] var group = oraNumber(oraAttr(node,"kritacl:group","0"),0);
    [mask,group] if (mask<0 || group<0 || group>3) { [] return -1; }
    [oraMode,node] var mode = oraMode(node);
    [oraOpacity,node] var opacity = oraOpacity(node);
    [mode,opacity,oraIs,visible,selected,locked,oraAttr,node] if (mode<0 || opacity<0 || opacity>100 ||
        (!oraIs(visible,"visible") && !oraIs(visible,"hidden")) ||
        (!oraIs(locked,"false") && !oraIs(locked,"true")) ||
        (!oraIs(selected,"false") && !oraIs(selected,"true")) ||
        !oraIs(oraAttr(node,"edit-locked","false"),"false")) { [] return -1; }
    [store32,record,oraIs,visible] store32(record,0,oraIs(visible,"visible"));
    [store32,record,opacity] store32(record,4,opacity);
    [store32,record,mode] store32(record,8,mode);
    [store32,record,oraIs,locked,mask,group] store32(record,12,oraIs(locked,"true")+group*2+mask*8);
    [oraIs,selected] return oraIs(selected,"true");
}

// The same cleared plane is reused for every PNG, including partial
// layers. An offset image must never inherit pixels from the last one.
unverified proc oraLayerPixels(node,members,dst) uses [oraAttr,oraNumber,oraDecodePNG,msg1,abiCall,symbol,docBytes,oraDrawLayer,releaseImage] {
    [oraAttr,node] var source = oraAttr(node,"src","");
    [oraNumber,oraAttr,node] var x = oraNumber(oraAttr(node,"x","0"),0);
    [oraNumber,oraAttr,node] var y = oraNumber(oraAttr(node,"y","0"),0);
    [oraDecodePNG,msg1,members,source] var image = oraDecodePNG(msg1(members,"objectForKey:",source));
    [image] if (!image) { [] return 0; }
    [abiCall,symbol,dst,docBytes] abiCall(symbol("memset"),dst,0,docBytes(),0,0,0,0);
    [oraDrawLayer,image,dst,x,y] var ok = oraDrawLayer(image,dst,x,y);
    [releaseImage,image] releaseImage(image);
    [ok] return ok;
}

// Check both metadata and pixel content before removing a white sheet.
unverified proc oraIsPaper(node,members,pixels,metadata,hidden) uses [oraAdjustRef,oraMaskRef,oraIs,oraAttr,oraLayerFields,oraLayerPixels,load32,abiCall,symbol,docBytes,oraNumber,oraSourceRef] {
    [oraMaskRef,node,oraAdjustRef,oraSourceRef] if (oraMaskRef(node) || oraAdjustRef(node,0) || oraAdjustRef(node,1) || oraSourceRef(node,0) || oraSourceRef(node,1)) { [] return 0; }
    [oraIs,oraAttr,node,oraNumber] if (!oraIs(oraAttr(node,"src",""),"data/paper.png") ||
        oraNumber(oraAttr(node,"opacity","1"),1)!=100 || oraNumber(oraAttr(node,"kritacl:hold","1"),0)!=1) { [] return 0; }
    [oraLayerFields,node,metadata,oraLayerPixels,members,pixels] if (oraLayerFields(node,metadata)!=0 ||
        !oraLayerPixels(node,members,pixels)) { [] return 0; }
    [load32,metadata,hidden] if (load32(metadata,0)!=1-hidden || load32(metadata,4)!=100 ||
        load32(metadata,8) || load32(metadata,12)) { [] return 0; }
    // Adjacent words must all equal the first one.
    [load32,pixels,abiCall,symbol,docBytes] return load32(pixels,0)==4294967295 &&
        !abiCall(symbol("memcmp"),pixels,pixels+4,docBytes()-4,0,0,0,0);
}

// The first KritaCL writer had no namespace marker. Recognize its exact
// path order and generated names before checking its white paper contents.
unverified proc oraLegacyStack(stack,count) uses [msg1,oraIs,oraAttr,ns,oraPath] {
    [count] if (count<2 || count>5) { [] return 0; }
    [msg1,stack,count] var bottom = msg1(stack,"childAtIndex:",count-1);
    [oraIs,oraAttr,bottom] if (!oraIs(oraAttr(bottom,"name",""),"白紙") ||
        !oraIs(oraAttr(bottom,"src",""),"data/paper.png")) { [] return 0; }
    [] var i = 0;
    [i,count] while (i<count-1) {
        [msg1,stack,i] var node = msg1(stack,"childAtIndex:",i);
        [oraIs,oraAttr,node,oraPath,count,i,msg1,ns] if (!oraIs(oraAttr(node,"src",""),oraPath(count-2-i)) ||
            !msg1(oraAttr(node,"name",""),"hasPrefix:",ns("圖層 "))) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

// Both external formats list layers from top to bottom. Apply their
// names only after the complete staged stack has replaced the document.
// A verified synthetic paper node, if any, follows the count real layers.
unverified proc installStackRecords(stack,count,active,pixels,metadata,transparent,grouped,stage) uses [oraMaskAdopt,msg1,oraAttr,installLayerName,folderStageCommit,setPaperTransparent,replaceGrouped] {
    [count,active,pixels,metadata,replaceGrouped,grouped] if (!replaceGrouped(count,active,pixels,metadata,grouped)) { [] return 0; }
    [grouped] if (grouped) { [folderStageCommit,count] folderStageCommit(count); }
    [stage] if (stage) { [oraMaskAdopt,stage,count] oraMaskAdopt(stage,count); }
    [setPaperTransparent,transparent] setPaperTransparent(transparent);
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,stack,count,i] var layer = msg1(stack,"childAtIndex:",count-1-i);
        [installLayerName,i,oraAttr,layer] installLayerName(i,oraAttr(layer,"name",""));
        [i] i = i+1;
    }
    [] return 1;
}

// Validate each visible preview, restore the original masked pixels and
// pack immediately. No full-size plane survives the next iteration.
unverified proc oraPackLayers(stack,count,members,pixels,metadata,dirs,masks,deep) uses [rasterRejected,tileDirBytes,oraMaskMembers,oraTileBudget,docTiles,msg,msg1,classOf,oraLayerPixels,oraMaskOne,load32,oraAdjustBlank,memAlloc,docBytes,deepPreviewMatches,memFree,tilePackPlane,docWidth,docHeight,tileTally,oraMatteDeclared,oraIs,oraAttr] {
    // KCM2 paths are counted only after oraMatteRead has verified every one.
    [oraMaskMembers,members,oraMatteDeclared,msg,stack] var pending = oraMaskMembers(members)-oraMatteDeclared(msg(stack,"parent"));
    [pending,count] if (pending<0 || pending>count) { [] return 0; }
    [oraTileBudget,count] var budget = oraTileBudget(count);
    [docTiles] var tiles = docTiles();
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,stack,count,i] var node = msg1(stack,"childAtIndex:",count-1-i);
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [oraLayerPixels,node,members,pixels,oraMaskOne,i,masks] var hit =
            oraLayerPixels(node,members,pixels) ? oraMaskOne(node,i,pixels,members,0,masks+16*i) : -1;
        [msg,pool] msg(pool,"drain");
        [hit] if (hit<0) { [] return 0; }
        [pending,hit] pending = pending-hit;
        [load32,metadata,count,i,oraAdjustBlank,pixels] if (load32(metadata,16*(count+i)) &&
            !oraAdjustBlank(pixels)) { [] return 0; }
        [deep,i] if (deep==i+1) {
            [memAlloc,docBytes] var scratch = memAlloc(docBytes());
            [scratch,deepPreviewMatches,stack,count,pixels] var ok = scratch && deepPreviewMatches(stack,count,pixels,scratch);
            [memFree,scratch] memFree(scratch);
            [ok] if (!ok) { [] return 0; }
        }
        [dirs,i,tileDirBytes] var dir = dirs+tileDirBytes()*i;
        [oraIs,oraAttr,node] var clone = oraIs(oraAttr(node,"kritacl:generated",""),"clone");
        // The preview passed CRC and PNG checks. Live clones use no tiles.
        [clone,tilePackPlane,dir,pixels,docWidth,docHeight] if (!clone && !tilePackPlane(dir,pixels,docWidth(),docHeight())) { [] return 0; }
        [budget,count,i,tiles] if (budget<(count-i)*tiles) {
            [budget,tileTally,dir,tiles] budget = budget-tileTally(dir,tiles);
            [budget] if (budget<0) { [rasterRejected] return rasterRejected(3); }
        }
        [i] i = i+1;
    }
    [pending] return pending==0;
}

// A negative pixel argument transfers packed directories. tileDocument
// clears every moved entry. On failure any remaining tiles still belong
// to this staging allocation. The mask commit owns the mask array.
unverified proc installMaskedStack(stack,count,active,pixels,metadata,transparent,members,deep) uses [tileDirBytes,memAlloc,memFree,oraPackLayers,commitMaskedStack,tileFreePlane] {
    [memAlloc,count,tileDirBytes] var dirs = memAlloc(count*tileDirBytes());
    [dirs,memAlloc,count] var masks = dirs ? memAlloc(count*16) : 0;
    [masks] if (!masks) { [memFree,dirs] memFree(dirs); [] return 0; }
    [oraPackLayers,stack,count,members,pixels,metadata,dirs,masks,deep] var valid =
        oraPackLayers(stack,count,members,pixels,metadata,dirs,masks,deep);
    [commitMaskedStack,stack,count,active,dirs,metadata,transparent,masks,valid] var ok =
        commitMaskedStack(stack,count,active,-dirs,metadata,transparent,masks,valid);
    [ok] if (!ok) {
        [count] while (count>0) {
            [count] count = count-1;
            [tileFreePlane,dirs,count,tileDirBytes] tileFreePlane(dirs+tileDirBytes()*count);
        }
    }
    [memFree,dirs] memFree(dirs);
    [ok] return ok;
}

unverified proc oraInstall(root,members,pixels,metadata) uses [rasterRejected,oraAdjustStage,oraAdjustInstall,folderStageCheck,xmlFolders,msg1,msg,oraIs,oraAttr,oraMode,oraNumber,oraIsPaper,oraLegacyStack,oraLayerFields,installMaskedStack,oraTileBudget,oraLayerIndex,store32,load32,installCelHold,oraMatteDeclared,memAlloc,oraMatteRead,oraMatteFinish,setPaperTransparent,oraSourceRef,oraAdjustNumber,oraAdjustText,oraMembersUnder,ns,oraSourceRead,oraSourceFinish] {
    [msg1,root] var stack = msg1(root,"childAtIndex:",0);
    [oraIs,msg,stack,oraMode,oraNumber,oraAttr] if (!oraIs(msg(stack,"name"),"stack") || oraMode(stack)!=0 ||
        !oraIs(oraAttr(stack,"visibility","visible"),"visible") ||
        oraNumber(oraAttr(stack,"opacity","1"),1)!=100 ||
        !oraIs(oraAttr(stack,"x","0"),"0") || !oraIs(oraAttr(stack,"y","0"),"0")) { [] return 0; }
    [msg,stack] var count = msg(stack,"childCount");
    [count] if (count<1) { [] return 0; }
    [oraAttr,root] var marker = oraAttr(root,"kritacl:paper","");
    [oraIs,marker] var hidden = oraIs(marker,"transparent");
    [oraIs,marker,hidden] var declared = hidden || oraIs(marker,"white");
    // An external stack has no implicit backdrop. A declared synthetic
    // plane must match the marker before interpreting bottom-up indices.
    [] var transparent = 1;
    [] var paperFlag = 0;
    [declared,xmlFolders,oraIs,marker,oraLegacyStack,stack,count] if (declared || (!xmlFolders[0] && oraIs(marker,"") && oraLegacyStack(stack,count))) {
        [oraIsPaper,msg1,stack,count,members,pixels,metadata,hidden] var verified =
            oraIsPaper(msg1(stack,"childAtIndex:",count-1),members,pixels,metadata,hidden);
        [declared,verified] if (declared && !verified) { [] return 0; }
        [verified] if (verified) {
            [] paperFlag = 1;
            [hidden] transparent = hidden;
            [count] count = count-1;
        }
    }
    [folderStageCheck,count,paperFlag] if (!folderStageCheck(count,paperFlag)) { [] return 0; }
    [oraTileBudget,count] if (oraTileBudget(count)<0) { [rasterRejected] return rasterRejected(3); }
    // One 16-byte descriptor and four filter words per layer, then holds.
    [metadata,count] var holds = metadata+32*count;
    [] var active = -1;
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,stack,count,i] var node = msg1(stack,"childAtIndex:",count-1-i);
        [oraNumber,oraAttr,node] var duration = oraNumber(oraAttr(node,"kritacl:hold","1"),0);
        [duration] if (duration<1 || duration>240) { [] return 0; }
        [store32,holds,i,duration] store32(holds,4*i,duration);
        [oraLayerFields,node,i,metadata] var selected = oraLayerFields(node,metadata+i*16);
        [load32,metadata,i] var link = load32(metadata,i*16+12)/8;
        [selected,active,link,count,i] if (selected<0 || (selected && active>=0) || link>count || link==i+1) { [] return 0; }
        [selected] if (selected) { [i] active = i; }
        [i] i = i+1;
    }
    [oraAdjustStage,root,stack,count,members,metadata] if (!oraAdjustStage(root,stack,count,members,metadata)) { [] return 0; }
    [oraLayerIndex,oraAttr,root] var deep = oraLayerIndex(oraAttr(root,"kritacl:rgba16","0"));
    [oraMatteDeclared,root] var planes = oraMatteDeclared(root);
    [deep,count,planes] if (deep<0 || deep>count || planes<0) { [] return 0; }
    [xmlFolders] var groups = xmlFolders[0];
    [oraSourceRef,root] var sourceMarker = oraSourceRef(root,1);
    [sourceMarker,oraAdjustNumber,oraAdjustText] var records = sourceMarker ? oraAdjustNumber(oraAdjustText(sourceMarker)) : 0;
    [sourceMarker,records,count,declared,oraMembersUnder,members,ns] if ((sourceMarker && (records<1 || records>count || !declared)) ||
        records!=oraMembersUnder(members,ns("KritaCL/generated/"))) { [] return 0; }
    [records,memAlloc,count] var sources = records ? memAlloc(32*count) : 0;
    [planes,memAlloc,count,groups] var table = planes ? memAlloc(8*(count+groups+1)) : 0;
    [planes,table,oraMatteRead,stack,count,members,installMaskedStack,active,pixels,metadata,transparent,deep,records,sources,oraSourceRead] var ok = (!planes || table) && (!records || sources) &&
        oraSourceRead(stack,count,members,metadata,deep,sources,records) &&
        oraMatteRead(stack,count,members,table,planes) &&
        installMaskedStack(stack,count,active<0 ? count-1 : active,pixels,metadata,transparent,members,deep);
    [sources] if (sources) { [oraSourceFinish,sources,count,ok] oraSourceFinish(sources,count,ok); }
    [table] if (table) { [oraMatteFinish,table,count,groups,ok] oraMatteFinish(table,count,groups,ok); }
    [ok] if (!ok) { [] return 0; }
    [planes,records] if (planes || records) { [setPaperTransparent,transparent] setPaperTransparent(transparent); }
    [oraAdjustInstall,count,transparent,metadata] oraAdjustInstall(count,transparent,metadata+16*count);
    [] i = 0;
    [i,count] while (i<count) {
        [installCelHold,i,load32,holds] installCelHold(i,load32(holds,4*i));
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc oraStageFlat(root,members) uses [parseResolution,oraAttr,setResolution,memAlloc,oraInstall,memFree,projectStage,projectInstall,docBytes,oraSelectionStage,oraSelectionFinish,xmlLeaves] {
    [parseResolution,oraAttr,root] var dx = parseResolution(oraAttr(root,"xres","72"));
    [parseResolution,oraAttr,root] var dy = parseResolution(oraAttr(root,"yres","72"));
    [dx,dy] if (!dx || !dy) { [] return 0; }
    [projectStage,root,members] var pending = projectStage(root,members);
    [pending] if (!pending) { [] return 0; }
    [memAlloc,xmlLeaves] var stage = memAlloc(16+36*xmlLeaves[0]);
    [stage] if (!stage) { [] return 0; }
    [oraSelectionStage,root,members,stage,memAlloc,docBytes] var pixels =
        oraSelectionStage(root,members,stage) ? memAlloc(docBytes()) : 0;
    [pixels,oraInstall,root,members,stage] var ok = pixels && oraInstall(root,members,pixels,stage+16);
    [memFree,pixels] memFree(pixels);
    [ok] if (ok) {
        [projectInstall,pending] projectInstall(pending);
        [setResolution,dx,dy] setResolution(dx,dy);
    }
    [oraSelectionFinish,stage,ok] oraSelectionFinish(stage,ok);
    [memFree,stage] memFree(stage);
    [ok] return ok;
}
unverified proc oraStage(root,members) uses [oraFlatRoot,oraStageFlat,folderStageReset] {
    [oraFlatRoot,root] var flat = oraFlatRoot(root);
    [flat,oraStageFlat,members] var ok = flat && oraStageFlat(flat,members);
    [folderStageReset] folderStageReset();
    [ok] return ok;
}

// SVG staging and raster validation must agree on the new dimensions.
// Only a complete install commits them to the live document.
unverified proc loadORA(url) uses [msg,classOf,readProjectFile,oraUnpack,loadOraMembers,draftRelinquish] {
    // Release the compressed file before allocating decoded planes.
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,oraUnpack,readProjectFile,url] var members = msg(oraUnpack(readProjectFile(url)),"retain");
    [msg,pool] msg(pool,"drain");
    [members,loadOraMembers] var ok = members && loadOraMembers(members);
    [msg,members] msg(members,"release");
    [ok] if (ok) { [draftRelinquish,url] draftRelinquish(url); }
    [ok] return ok;
}

unverified proc loadOraMembers(members) uses [rasterRejected,validExtent,oraXML,msg1,ns,oraReadNumber,oraAttr,openExtent,oraStage,restoreExtent] {
    [oraXML,msg1,members,ns] var root = oraXML(msg1(members,"objectForKey:",ns("stack.xml")));
    [root] if (!root) { [] return 0; }
    [oraReadNumber,oraAttr,root] var w = oraReadNumber(oraAttr(root,"w",""),0,2147483647);
    [oraReadNumber,oraAttr,root] var h = oraReadNumber(oraAttr(root,"h",""),0,2147483647);
    [w,h,validExtent] if (w>0 && h>0 && !validExtent(w,h)) { [rasterRejected] return rasterRejected(1); }
    [openExtent,w,h] var previous = openExtent(w,h);
    [previous] if (!previous) { [] return 0; }
    [oraStage,root,members] var ok = oraStage(root,members);
    [ok] if (!ok) { [restoreExtent,previous] restoreExtent(previous); }
    [ok] return ok;
}

unverified proc openOraPanel() uses [classOf,msg,msg1,ns,loadORA,tr] {
    [classOf,msg] var panel = msg(classOf("NSOpenPanel"),"openPanel");
    [panel] if (!panel) { [] return -1; }
    [msg1,panel] msg1(panel,"setCanChooseDirectories:",0);
    [msg1,panel] msg1(panel,"setAllowsMultipleSelection:",0);
    [msg1,panel,ns,tr] msg1(panel,"setMessage:",ns(tr(
        "開啟 OpenRaster 檔案。每邊上限 7680 像素，總像素上限 33,177,600。檔案及解壓後資料各上限 640 MiB，圖塊與目錄合計上限 1 GiB。",
        "Open an OpenRaster file up to 7,680 px per side and 33,177,600 pixels total. The file and expanded data can each use up to 640 MiB. Decoded tiles and directories share 1 GiB.")));
    [msg1,classOf,ns] var ora = msg1(classOf("UTType"),"typeWithFilenameExtension:",ns("ora"));
    [ora] if (ora) {
        [msg1,panel,classOf,ora] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ora));
    } else {
        [msg1,panel,classOf,ns] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("ora")));
    }
    [msg,panel] var response = msg(panel,"runModal");
    [response] if (response!=1) { [response] return response==0 ? 0 : -1; }
    [msg,panel,loadORA] return loadORA(msg(panel,"URL")) ? 1 : -1;
}
