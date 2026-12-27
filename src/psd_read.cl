// PSD v1, RGB8. The input copy and channel buffers have four extra bytes
// because Darwin load32 is our smallest native read. All offsets are
// checked against the containing section, excluding that padding.
// The record table holds up to 12 paints, 12 pairs of group markers and
// one verified white paper. Scratch pointers and autoreleased names live
// only for the duration of psdRead. No records alias document state.
//
//  0..3  paint x, y, w, h           4..7  mask x, y, w, h
//  8     mask header               9     flags
// 10..13 opacity %, mode, visibility, alpha lock
// 14..16 section type, name, layer ID
// 17..18 channel count, channel descriptors
// 19     logical layer index       20..24 R, G, B, alpha and mask pointers
// 25..29 matching channel lengths
buffer psdRecords[1184];

unverified proc psdReadResources(p,n,requireMerged) uses [psdKey,psdU16,psdU32,load32,psdCheckICC] {
    [] var active = 0;
    [] var profile = 0;
    [] var versionInfo = 0;
    [] var pos = 0;
    [] var blocks = 0;
    [pos,n] while (pos<n) {
        [blocks,pos,n,psdKey,p] if (blocks>=4096 || pos+12>n || !psdKey(p,pos,"8BIM")) { [] return -1; }
        [psdU16,p,pos] var id = psdU16(p,pos+4);
        [pos,load32,p] pos = pos+6+((load32(p,pos+6)%256+2)/2)*2;
        [pos,n] if (pos+4>n) { [] return -1; }
        [psdU32,p,pos] var bytes = psdU32(p,pos);
        [pos] pos = pos+4;
        [pos,bytes,n] if (pos+bytes+bytes%2>n) { [] return -1; }
        [id] if (id==1024) {
            [active,bytes] if (active || bytes!=2) { [] return -1; }
            [psdU16,p,pos] active = 1+psdU16(p,pos);
        }
        [id] if (id==1039) {
            [profile,psdCheckICC,p,pos,bytes] if (profile || !psdCheckICC(p+pos,bytes)) { [] return -1; }
            [] profile = 1;
        }
        // A document saved without compatibility data can carry a valid
        // image stream containing only a placeholder. The Version Info
        // flag distinguishes that case from a real merged image.
        [id] if (id==1057) {
            [versionInfo,bytes] if (versionInfo || bytes<17) { [] return -1; }
            [load32,p,pos] var merged = load32(p,pos+4)%256;
            [merged,requireMerged] if (merged>1 || (requireMerged && !merged)) { [] return -1; }
            [] versionInfo = 1;
        }
        [pos,bytes] pos = pos+bytes+bytes%2;
        [blocks] blocks = blocks+1;
    }
    [active] return active;
}

// Do not let an unsupported adjustment, layer style, smart object, type
// layer or vector mask silently turn into its cached raster. Recognize
// only metadata that doesn't change how a paint layer is composited.
unverified proc psdReadTag(k,p,n,slot) uses [psdKey,psdU32,psdRecords,psdModeID,msg,msg3,classOf,load32] {
    [psdKey,k] if (psdKey(k,0,"luni")) {
        [n] if (n<4) { [] return 0; }
        [psdU32,p] var units = psdU32(p,0);
        [units,n] if (units>4096 || 4+units*2>n || n>8+units*2) { [] return 0; }
        [msg,msg3,classOf,p,units] var title = msg(msg3(msg(classOf("NSString"),"alloc"),
            "initWithBytes:length:encoding:",p+4,units*2,2415919360),"autorelease");
        [title] if (!title) { [] return 0; }
        [psdRecords,slot,title] psdRecords[slot+15] = title;
        [] return 1;
    }
    [psdKey,k] if (psdKey(k,0,"lyid")) {
        [n] if (n!=4) { [] return 0; }
        [psdRecords,slot,psdU32,p] psdRecords[slot+16] = psdU32(p,0);
        [] return 1;
    }
    [psdKey,k] if (psdKey(k,0,"lsct") || psdKey(k,0,"lsdk")) {
        [psdRecords,slot,n] if (psdRecords[slot+14] || (n!=4 && n!=12 && n!=16)) { [] return 0; }
        [psdU32,p] var kind = psdU32(p,0);
        [kind,n,psdU32,p] if (kind>3 || (n==16 && psdU32(p,12))) { [] return 0; }
        [psdRecords,slot,kind] psdRecords[slot+14] = kind;
        [n] if (n>=12) {
            [psdKey,p] if (!psdKey(p,4,"8BIM")) { [] return 0; }
            [kind] if (kind==1 || kind==2) {
                [psdRecords,slot,psdModeID,p] psdRecords[slot+11] = psdModeID(p,8);
            }
        }
        [] return 1;
    }
    [psdKey,k] if (psdKey(k,0,"lspf")) {
        [n] if (n!=4) { [] return 0; }
        [psdU32,p] if (psdU32(p,0)%2) { [psdRecords,slot] psdRecords[slot+13] = 1; }
        [] return 1;
    }
    [psdKey,k] if (psdKey(k,0,"iOpa")) { [n,p,load32] return n>0 && load32(p,0)%256==255; }
    [psdKey,k] if (psdKey(k,0,"knko")) { [n,p,load32] return n>0 && load32(p,0)%256==0; }
    [psdKey,k] if (psdKey(k,0,"tsly")) { [n,p,load32] return n>0 && load32(p,0)%256==1; }
    [psdKey,k] return psdKey(k,0,"lclr") || psdKey(k,0,"lyvr") || psdKey(k,0,"lnsr") ||
        psdKey(k,0,"fxrp") || psdKey(k,0,"shmd") || psdKey(k,0,"clbl") ||
        psdKey(k,0,"infx") || psdKey(k,0,"LMsk");
}

unverified proc psdReadRect(p,slot) uses [psdS32,psdRecords,maxPlaneBytes] {
    [psdS32,p] var x = psdS32(p,4);
    [psdS32,p] var y = psdS32(p,0);
    [psdS32,p,x] var w = psdS32(p,12)-x;
    [psdS32,p,y] var h = psdS32(p,8)-y;
    [w,h,maxPlaneBytes] if (w<0 || h<0 || w>30000 || h>30000 || w*h>maxPlaneBytes()/4) { [] return 0; }
    [psdRecords,slot,x] psdRecords[slot] = x;
    [psdRecords,slot,y] psdRecords[slot+1] = y;
    [psdRecords,slot,w] psdRecords[slot+2] = w;
    [psdRecords,slot,h] psdRecords[slot+3] = h;
    [] return 1;
}

unverified proc psdReadExtras(p,n,slot) uses [psdU32,psdReadRect,psdRecords,load32,msg,msg3,classOf,psdKey,psdReadTag] {
    [n] if (n<12 || n>1048576) { [] return 0; }
    [psdU32,p] var mask = psdU32(p,0);
    [mask] if (mask) {
        // The simple 20-byte mask contains one rectangle and flags.
        // Reject feather, density and real/vector mask variants.
        [mask,n,psdReadRect,p,slot] if (mask!=20 || n<32 || !psdReadRect(p+4,slot+4)) { [] return 0; }
        [load32,p] var bg = load32(p,20)%256;
        [load32,p] var flags = load32(p,21)%256;
        [bg,flags] if ((bg && bg!=255) || flags>7) { [] return 0; }
        [psdRecords,slot,p] psdRecords[slot+8] = p+4;
        [flags] if (flags%2) {
            [psdRecords,slot] psdRecords[slot+4] = psdRecords[slot+4]+psdRecords[slot];
            [psdRecords,slot] psdRecords[slot+5] = psdRecords[slot+5]+psdRecords[slot+1];
        }
    }
    [mask] var pos = 8+mask;
    [psdU32,p,pos] var ranges = psdU32(p,pos-4);
    [ranges,pos,n] if (ranges%8 || ranges>48 || pos+ranges+4>n) { [] return 0; }
    [ranges] while (ranges>0) {
        [psdU32,p,pos] if (psdU32(p,pos)!=65535) { [] return 0; }
        [ranges] ranges = ranges-4;
        [pos] pos = pos+4;
    }
    [load32,p,pos] var lenName = load32(p,pos)%256;
    [pos,lenName] var next = pos+(lenName+4)/4*4;
    [next,n] if (next>n) { [] return 0; }
    // The legacy Pascal title uses Mac Roman. A subsequent luni tag
    // takes precedence and preserves non-Latin names in UTF-16BE.
    [psdRecords,slot,msg,msg3,classOf,p,pos,lenName] psdRecords[slot+15] =
        msg(msg3(msg(classOf("NSString"),"alloc"),"initWithBytes:length:encoding:",p+pos+1,lenName,30),"autorelease");
    [next] pos = next;
    [] var blocks = 0;
    [pos,n] while (pos+12<=n) {
        [psdKey,p,pos,blocks] if (blocks>=128 || !psdKey(p,pos,"8BIM")) { [] return 0; }
        [psdU32,p,pos] var size = psdU32(p,pos+8);
        [pos,size,n,psdReadTag,p,slot] if (pos+12+size+size%2>n ||
            !psdReadTag(p+pos+4,p+pos+12,size,slot)) { [] return 0; }
        [pos,size] pos = pos+12+size+size%2;
        [blocks] blocks = blocks+1;
    }
    [pos,n] if (n-pos>3) { [] return 0; }
    [pos,n] while (pos<n) {
        [load32,p,pos] if (load32(p,pos)%256) { [] return 0; }
        [pos] pos = pos+1;
    }
    [psdRecords,slot] return psdRecords[slot+15]!=0;
}

// Return the length of this record (channel payloads follow *all* records).
unverified proc psdReadRecord(p,n,slot) uses [psdReadRect,psdU16,psdKey,load32,psdU32,psdRecords,psdModeID,psdReadExtras] {
    [n,psdReadRect,p,slot] if (n<34 || !psdReadRect(p,slot)) { [] return 0; }
    [psdU16,p] var count = psdU16(p,16);
    [count] var pos = 18+count*6;
    [count,pos,n,psdKey,p,load32] if (count>5 || pos+16>n || !psdKey(p,pos,"8BIM") ||
        load32(p,pos+9)%256 || load32(p,pos+11)%256) { [] return 0; }
    [psdU32,p,pos] var extra = psdU32(p,pos+12);
    [pos,extra,n] if (pos+16+extra>n) { [] return 0; }
    [load32,p,pos] var flags = load32(p,pos+10)%256;
    [psdRecords,slot,flags] psdRecords[slot+9] = flags;
    [psdRecords,slot,load32,p,pos] psdRecords[slot+10] = (load32(p,pos+8)%256*100+127)/255;
    [psdRecords,slot,psdModeID,p,pos] psdRecords[slot+11] = psdModeID(p,pos+4);
    [psdRecords,slot,flags] psdRecords[slot+12] = 1-flags/2%2;
    [psdRecords,slot,flags] psdRecords[slot+13] = flags%2;
    [psdRecords,slot,count] psdRecords[slot+17] = count;
    [psdRecords,slot,p] psdRecords[slot+18] = p+18;
    [psdReadExtras,p,pos,extra,slot] if (!psdReadExtras(p+pos+16,extra,slot)) { [] return 0; }
    [psdRecords,slot] var kind = psdRecords[slot+14];
    [kind,psdRecords,slot] if (kind!=3 && psdRecords[slot+11]<0) { [] return 0; }
    [kind] if (kind) {
        [psdRecords,slot] if (psdRecords[slot+8] || psdRecords[slot+2]*psdRecords[slot+3]) { [] return 0; }
    } else {
        [count,flags] if (count<3 || flags/8%4==3) { [] return 0; }
    }
    [pos,extra] return pos+16+extra;
}

// Normalize variable channel order to R, G, B, transparency and layer
// mask. Reject duplicates, missing colors, and masks without dimensions.
unverified proc psdReadSizes(p,n,slot) uses [psdRecords,psdU16,psdU32] {
    [psdRecords,slot] var record = psdRecords[slot+18];
    [] var pos = 0;
    [] var i = 0;
    [i,psdRecords,slot] while (i<psdRecords[slot+17]) {
        [psdU16,record,i] var id = psdU16(record,i*6);
        [id] if (id>2 && id<65534) { [] return -1; }
        [id] id = id==65535 ? 3 : id==65534 ? 4 : id;
        [psdU32,record,i] var bytes = psdU32(record,i*6+2);
        [bytes,pos,n,psdRecords,slot,id] if (bytes<2 || bytes+pos>n || psdRecords[slot+20+id]) { [] return -1; }
        [psdRecords,slot,id,p,pos] psdRecords[slot+20+id] = p+pos;
        [psdRecords,slot,id,bytes] psdRecords[slot+25+id] = bytes;
        [pos,bytes] pos = pos+bytes;
        [i] i = i+1;
    }
    [psdRecords,slot] if ((!psdRecords[slot+8])!=(!psdRecords[slot+24])) { [] return -1; }
    [psdRecords,slot] if (!psdRecords[slot+14] && (!psdRecords[slot+20] ||
        !psdRecords[slot+21] || !psdRecords[slot+22])) { [] return -1; }
    [pos] return pos;
}

// Read bottom-up descriptors, then walk them backward to reuse the
// validated preorder tree installer used by ORA and KRA.
unverified proc psdReadStack(p,n,layers) uses [psdRecords,psdReadRecord,psdReadSizes,load32,folderStageReset,folderStageAdd,folderStageLeaf,xmlFolders,psdFileLimit,rasterRejected] {
    [] var pos = 0;
    [] var slot = 0;
    [psdFileLimit] var budget = psdFileLimit();
    [] var paintCount = 0;
    [slot,layers] while (slot<layers*32) {
        [] var i = 0;
        [i] while (i<32) {
            [psdRecords,slot,i] psdRecords[slot+i] = 0;
            [i] i = i+1;
        }
        [psdReadRecord,p,pos,n,slot] var bytes = psdReadRecord(p+pos,n-pos,slot);
        [bytes] if (!bytes) { [] return 0; }
        [pos,bytes] pos = pos+bytes;
        [psdRecords,slot] if (!psdRecords[slot+14]) {
            [psdRecords,slot,paintCount] psdRecords[slot+19] = paintCount;
            [paintCount] paintCount = paintCount+1;
            [psdRecords,slot,budget] budget = budget-4*psdRecords[slot+2]*psdRecords[slot+3]-
                psdRecords[slot+6]*psdRecords[slot+7];
            [budget] if (budget<0) { [rasterRejected] return rasterRejected(10); }
            [paintCount] if (paintCount>13) { [] return 0; }
        }
        [slot] slot = slot+32;
    }
    [] slot = 0;
    [slot,layers] while (slot<layers*32) {
        [psdReadSizes,p,pos,n,slot] var taken = psdReadSizes(p+pos,n-pos,slot);
        [taken] if (taken<0) { [] return 0; }
        [pos,taken] pos = pos+taken;
        [slot] slot = slot+32;
    }
    [n,pos] if (n-pos>3) { [] return 0; }
    [pos,n] while (pos<n) {
        [load32,p,pos] if (load32(p,pos)%256) { [] return 0; }
        [pos] pos = pos+1;
    }
    [folderStageReset] folderStageReset();
    [] var parent = 0;
    [slot] while (slot>0) {
        [slot] slot = slot-32;
        [psdRecords,slot] var kind = psdRecords[slot+14];
        [kind] if (!kind) {
            [folderStageLeaf,parent] if (!folderStageLeaf(parent)) { [] return 0; }
        } else {
            [kind] if (kind==3) {
                [parent] if (!parent) { [] return 0; }
                [xmlFolders,parent] parent = xmlFolders[6*parent];
            } else {
                [folderStageAdd,parent,psdRecords,slot] parent = folderStageAdd(parent,psdRecords[slot+10],
                    psdRecords[slot+11],psdRecords[slot+12],0,psdRecords[slot+15]);
                [parent] if (!parent) { [] return 0; }
            }
        }
    }
    [parent,paintCount] return parent ? 0 : paintCount;
}

// PSD layer channels are straight RGB. In the merged image only, a
// negative layer count marks transparency with a white matte. Subtract
// the uncovered white from each component to recover premultiplied RGB.
unverified proc psdReadPixels(dst,raw,x,y,w,h,alpha) uses [docWidth,docHeight,load32,store32,kraPremultiply] {
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [w,h] var n = w*h;
    [x] var start = x<0 ? 0-x : 0;
    [w,x,width] var end = x+w>width ? width-x : w;
    [y] var row = y<0 ? 0-y : 0;
    [row,h,y,height] while (row<h && y+row<height) {
        [row,w,start] var from = row*w+start;
        [width,y,row,x,start] var to = 4*(width*(y+row)+x+start);
        [row,w,end] var limit = row*w+end;
        [from,limit] while (from<limit) {
            [load32,raw,from] var r = load32(raw,from)%256;
            [load32,raw,n,from] var g = load32(raw,n+from)%256;
            [load32,raw,n,from] var b = load32(raw,2*n+from)%256;
            [alpha,load32,raw,n,from] var a = alpha ? load32(raw,3*n+from)%256 : 255;
            [alpha] if (alpha==2) {
                [a] var white = 255-a;
                [r,white] r = r>=white ? r-white : 0;
                [g,white] g = g>=white ? g-white : 0;
                [b,white] b = b>=white ? b-white : 0;
            }
            [a,r,g,b] var pixel = a*16777216+r*65536+g*256+b;
            [store32,dst,to,alpha,kraPremultiply,pixel] store32(dst,to,alpha==1 ? kraPremultiply(pixel) : pixel);
            [from] from = from+1;
            [to] to = to+4;
        }
        [row] row = row+1;
    }
    [] return 1;
}

// A mask can extend outside its layer, or cover only part of the canvas.
// Its default fill belongs to the unloaded area, including empty masks.
unverified proc psdReadMask(slot,pair) uses [psdRecords,load32,docWidth,docHeight,memAlloc,memFree,psdDecodePlanes,abiCall,symbol,store32,copyMem,store64] {
    [psdRecords,slot] var header = psdRecords[slot+8];
    [header] if (!header) { [] return 1; }
    [load32,header] var bg = load32(header,16)%256;
    [load32,header] var flags = load32(header,17)%256;
    [psdRecords,slot] var x = psdRecords[slot+4];
    [psdRecords,slot] var y = psdRecords[slot+5];
    [psdRecords,slot] var w = psdRecords[slot+6];
    [psdRecords,slot] var h = psdRecords[slot+7];
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [memAlloc,w,h] var raw = memAlloc(w*h+4);
    [memAlloc,width,height] var dst = memAlloc(width*height+4);
    [raw,dst,psdDecodePlanes,psdRecords,slot,w,h] if (!raw || !dst ||
        !psdDecodePlanes(psdRecords[slot+24],psdRecords[slot+29],w,h,1,raw)) {
        [memFree,raw] memFree(raw);
        [memFree,dst] memFree(dst);
        [] return 0;
    }
    [flags] if (flags/4%2) { [bg] bg = 255-bg; }
    [bg] if (bg) { [abiCall,symbol,dst,width,height] abiCall(symbol("memset"),dst,255,width*height,0,0,0,0); }
    [x] var start = x<0 ? 0-x : 0;
    [w,x,width] var end = x+w>width ? width-x : w;
    [y] var row = y<0 ? 0-y : 0;
    [start,end,row,h,y,height] while (start<end && row<h && y+row<height) {
        [row,w,start] var from = row*w+start;
        [flags] if (flags/4%2) {
            [from] var i = from;
            [i,row,w,end] while (i<row*w+end) {
                [load32,raw,i] var word = load32(raw,i);
                [store32,raw,i,word] store32(raw,i,word/256*256+255-word%256);
                [i] i = i+1;
            }
        }
        [copyMem,dst,y,row,width,x,start,raw,from,end] copyMem(dst+(y+row)*width+x+start,raw+from,end-start);
        [row] row = row+1;
    }
    [memFree,raw] memFree(raw);
    [store64,pair,dst] store64(pair,dst);
    [store64,pair,flags] store64(pair+8,flags/2%2);
    [] return 1;
}

unverified proc psdReadLeaf(slot,dst,meta,pair) uses [psdRecords,memAlloc,memFree,psdDecodePlanes,psdReadPixels,store32,psdReadMask] {
    [psdRecords,slot] var w = psdRecords[slot+2];
    [psdRecords,slot] var h = psdRecords[slot+3];
    [memAlloc,w,h] var raw = memAlloc(4*w*h+4);
    [raw] if (!raw) { [] return 0; }
    [] var id = 0;
    [id] while (id<4) {
        [psdRecords,slot,id] var src = psdRecords[slot+20+id];
        [src,psdDecodePlanes,psdRecords,slot,id,w,h,raw] if (src &&
            !psdDecodePlanes(src,psdRecords[slot+25+id],w,h,1,raw+w*h*id)) {
            [memFree,raw] memFree(raw);
            [] return 0;
        }
        [id] id = id+1;
    }
    [psdRecords,slot] if (!psdRecords[slot+14]) {
        [psdReadPixels,dst,raw,psdRecords,slot,w,h] psdReadPixels(dst,raw,psdRecords[slot],psdRecords[slot+1],
            w,h,psdRecords[slot+23]!=0);
        [store32,meta,psdRecords,slot] store32(meta,0,psdRecords[slot+12]);
        [store32,meta,psdRecords,slot] store32(meta,4,psdRecords[slot+10]);
        [store32,meta,psdRecords,slot] store32(meta,8,psdRecords[slot+11]);
        [store32,meta,psdRecords,slot] store32(meta,12,psdRecords[slot+13]);
    }
    [memFree,raw] memFree(raw);
    [psdReadMask,slot,pair] return psdReadMask(slot,pair);
}

// Never discard a modified background based on a name or ID alone.
// Keep any edited, hidden, locked or grouped paper as ordinary paint.
unverified proc psdReadPaper(pixels,count) uses [psdRecords,xmlLeaves,docWidth,docHeight,oraIs,docBytes,load32] {
    [count,psdRecords,xmlLeaves] if (count<2 || psdRecords[14] || psdRecords[16]!=1262701648 ||
        psdRecords[8] || psdRecords[10]!=100 || psdRecords[11] || !psdRecords[12] ||
        psdRecords[13] || xmlLeaves[count]) { [] return 0; }
    [psdRecords,docWidth,docHeight,oraIs] if (psdRecords[0] || psdRecords[1] ||
        psdRecords[2]!=docWidth() || psdRecords[3]!=docHeight() ||
        (!oraIs(psdRecords[15],"白紙") && !oraIs(psdRecords[15],"Paper"))) { [] return 0; }
    [docBytes] var n = docBytes();
    [] var i = 0;
    [i,n] while (i<n) {
        [load32,pixels,i] if (load32(pixels,i)!=4294967295) { [] return 0; }
        [i] i = i+4;
    }
    [] return 1;
}

unverified proc psdReadInstall(pixels,count,layers,target) uses [docBytes,psdRecords,psdReadLeaf,psdReadPaper,folderStageCheck,psdConvert,replaceDocument,folderStageCommit,oraMaskAdopt,installLayerName,setPaperTransparent] {
    [docBytes] var stride = docBytes();
    [pixels,stride,count] var meta = pixels+stride*count;
    [meta,count] var masks = meta+16*count;
    [count] var active = count-1;
    [] var slot = 0;
    [slot,layers] while (slot<layers*32) {
        [psdRecords,slot] var i = psdRecords[slot+19];
        [psdReadLeaf,slot,pixels,i,stride,meta,masks] if (
            !psdReadLeaf(slot,pixels+i*stride,meta+16*i,masks+16*i)) { [] return 0; }
        [psdRecords,slot,target] if (!psdRecords[slot+14] && slot/32+1==target) { [i] active = i; }
        [slot] slot = slot+32;
    }
    [psdReadPaper,pixels,count] var white = psdReadPaper(pixels,count);
    [count,white] count = count-white;
    [folderStageCheck,count,white] if (!folderStageCheck(count,white)) { [] return 0; }
    [pixels,stride,white] pixels = pixels+stride*white;
    [active,white,count] active = active<white ? count-1 : active-white;
    [psdConvert,pixels,count,replaceDocument,active,meta,white] if (!psdConvert(pixels,count) ||
        !replaceDocument(count,active,pixels,meta+white*16)) { [] return 0; }
    [folderStageCommit,count] folderStageCommit(count);
    [oraMaskAdopt,masks,white,count] oraMaskAdopt(masks+16*white,count);
    [] slot = 0;
    [slot,layers] while (slot<layers*32) {
        [psdRecords,slot,white] if (!psdRecords[slot+14] && psdRecords[slot+19]>=white) {
            [installLayerName,psdRecords,slot,white] installLayerName(psdRecords[slot+19]-white,psdRecords[slot+15]);
        }
        [slot] slot = slot+32;
    }
    [setPaperTransparent,white] setPaperTransparent(1-white);
    [] return 1;
}

unverified proc psdReadLayers(p,n,layers,target) uses [psdReadStack,docBytes,memAlloc,psdReadInstall,memFree,load64,copyPlanesFit,docWidth,docHeight] {
    [layers] if (layers<1 || layers>37) { [] return 0; }
    [psdReadStack,p,n,layers] var count = psdReadStack(p,n,layers);
    // A tiny off-canvas rectangle still occupies one full plane
    // during import. Count paper too until its pixels are verified.
    [copyPlanesFit,docWidth,docHeight,count] if (!copyPlanesFit(docWidth(),docHeight(),count)) { [] return 0; }
    [docBytes,count] var size = (docBytes()+16)*count;
    [memAlloc,size,count] var pixels = memAlloc(size+16*count);
    [pixels] if (!pixels) { [] return 0; }
    [psdReadInstall,pixels,count,layers,target] var ok = psdReadInstall(pixels,count,layers,target);
    // Only masks transferred to the document have been nulled by adopt.
    [count] while (count) {
        [count] count = count-1;
        [memFree,load64,pixels,size,count] memFree(load64(pixels+size+count*16));
    }
    [memFree,pixels] memFree(pixels);
    [ok] return ok;
}

// Skip optional global metadata, never a second authoritative layer set.
// Permit a zero-length global mask, omitted by some PSD writers.
unverified proc psdReadGlobal(p,n) uses [psdU32,psdKey,load32] {
    [n] if (!n) { [] return 1; }
    [n] if (n<4) { [] return 0; }
    [psdU32,p] var pos = 4+psdU32(p,0);
    [pos,n] if (pos>n) { [] return 0; }
    [] var blocks = 0;
    [pos,n] while (pos+12<=n) {
        [psdKey,p,pos,blocks] if (blocks>=1024 || !psdKey(p,pos,"8BIM") ||
            psdKey(p,pos+4,"Layr") || psdKey(p,pos+4,"Lr16") || psdKey(p,pos+4,"Lr32")) { [] return 0; }
        [psdU32,p,pos] var size = psdU32(p,pos+8);
        [pos,size] pos = pos+12+(size+3)/4*4;
        [blocks] blocks = blocks+1;
    }
    [pos,n] if (pos>n || n-pos>3) { [] return 0; }
    [pos,n] while (pos<n) {
        [load32,p,pos] if (load32(p,pos)%256) { [] return 0; }
        [pos] pos = pos+1;
    }
    [] return 1;
}

// Validate the merged payload on editable opens too. A malformed final
// RLE row must not leave a partially installed document. Only an explicit
// composite import (or a file without layers) installs these pixels.
unverified proc psdReadMerged(p,n,channels,alpha,install) uses [docWidth,docHeight,memAlloc,psdDecodePlanes,psdReadPixels,store32,psdConvert,replaceDocument,setPaperTransparent,memFree] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [w,h] var bytes = w*h*4;
    [bytes,memAlloc,install] var raw = memAlloc(bytes+4+(install ? bytes+16 : 0));
    [raw] if (!raw) { [] return 0; }
    [psdDecodePlanes,p,n,w,h,channels,raw] var ok = psdDecodePlanes(p,n,w,h,channels,raw);
    [ok,install] if (ok && install) {
        [raw,bytes] var pixels = raw+bytes+4;
        [psdReadPixels,pixels,raw,w,h,alpha] psdReadPixels(pixels,raw,0,0,w,h,alpha);
        [store32,pixels,bytes] store32(pixels,bytes,1);
        [store32,pixels,bytes] store32(pixels,bytes+4,100);
        [psdConvert,pixels,replaceDocument,bytes] ok = psdConvert(pixels,1) && replaceDocument(1,0,pixels,pixels+bytes);
        [ok] if (ok) { [setPaperTransparent] setPaperTransparent(1); }
    }
    [memFree,raw] memFree(raw);
    [ok] return ok;
}

unverified proc psdReadBody(p,n,channels,mergedOnly) uses [psdU32,psdReadResources,psdU16,psdReadGlobal,psdReadMerged,psdReadLayers] {
    [psdU32,p] var size = psdU32(p,30);
    [size,n] if (size+40>n) { [] return 0; }
    [size] var pos = 38+size;
    [psdU32,p,pos] var section = psdU32(p,pos-4);
    [pos,section,n] if (pos+section+2>n || (section && section<4)) { [] return 0; }
    [section,psdU32,p,pos] var info = section ? psdU32(p,pos) : 0;
    [section,info] if ((section && info+4>section) || info==1) { [] return 0; }
    [info,psdU16,p,pos] var signedCount = info ? psdU16(p,pos+4) : 0;
    [signedCount] var layers = signedCount>=32768 ? 65536-signedCount : signedCount;
    [channels,signedCount] if (channels<4 && signedCount>=32768) { [] return 0; }
    [mergedOnly,section] if (!mergedOnly && section) {
        [layers,info,psdReadGlobal,p,pos,section] if ((!layers && info>2) ||
            !psdReadGlobal(p+pos+4+info,section-4-info)) { [] return 0; }
    }
    // In a layered file, a positive count does not mark the first
    // additional channel as transparency. Plain RGBA without layer info
    // is treated as straight alpha.
    [channels,signedCount] var alpha = channels<4 ? 0 : signedCount>=32768 ? 2 : signedCount ? 0 : 1;
    [mergedOnly,layers] var flat = mergedOnly || !layers;
    [psdReadResources,p,size,flat] var target = psdReadResources(p+34,size,flat);
    [target] if (target<0) { [] return 0; }
    [psdReadMerged,p,pos,section,n,channels,alpha,flat] if (
        !psdReadMerged(p+pos+section,n-pos-section,channels,alpha,flat)) { [] return 0; }
    [flat,psdReadLayers,p,pos,info,layers,target] return flat ||
        psdReadLayers(p+pos+6,info-2,layers,target);
}

unverified proc psdRead(data,mergedOnly) uses [psdResetICC,msg,psdKey,psdU16,psdU32,openExtent,memAlloc,copyMem,psdReadBody,memFree,restoreExtent,psdFileLimit,validExtent,rasterRejected] {
    [psdResetICC] psdResetICC();
    [msg,data] var n = msg(data,"length");
    [n,psdFileLimit] if (n>psdFileLimit()) { [rasterRejected,psdFileLimit] return rasterRejected(psdFileLimit()); }
    [n] if (n<40) { [] return 0; }
    [msg,data] var src = msg(data,"bytes");
    [src,psdKey,psdU16,psdU32] if (!src || !psdKey(src,0,"8BPS") ||
        psdU16(src,4)!=1 || psdU32(src,6) || psdU16(src,10) ||
        psdU16(src,22)!=8 || psdU16(src,24)!=3 || psdU32(src,26)) { [] return 0; }
    [psdU16,src] var channels = psdU16(src,12);
    [channels] if (channels!=3 && channels!=4) { [] return 0; }
    [psdU32,src] var w = psdU32(src,18);
    [psdU32,src] var h = psdU32(src,14);
    [w,h,validExtent] if (w && h && !validExtent(w,h)) { [rasterRejected] return rasterRejected(1); }
    [openExtent,w,h] var previous = openExtent(w,h);
    [previous] if (!previous) { [] return 0; }
    [memAlloc,n] var p = memAlloc(n+4);
    [p,copyMem,src,n,psdReadBody,channels,mergedOnly] var ok = p && copyMem(p,src,n) && psdReadBody(p,n,channels,mergedOnly);
    [memFree,p] memFree(p);
    [psdResetICC] psdResetICC();
    [ok] if (!ok) { [restoreExtent,previous] restoreExtent(previous); }
    [ok] return ok;
}
