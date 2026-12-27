// A PSD stores records bottom first, followed by the same sequence of
// channel streams. Keep record offsets until their compressed sizes are
// known. Kinds are paper (0), paint (1..12), rasterized vectors (13),
// lower section divider (14), and folder header (14 + stable folder ID).
// Group IDs may be sparse and larger than the number of groups.
// Twelve folders need 24 records. Paper plus 12 paint/sheet records fit.
buffer psdWriteKind[37];
buffer psdWritePos[37];

unverified proc psdWriteOrder() uses [transparentPaper,psdWriteKind,layerCount,folderOf,folderCommon,folderNext,folderParent,kraSheetMode] {
    [transparentPaper] var n = !transparentPaper();
    [psdWriteKind] psdWriteKind[0] = 0;
    [layerCount] var count = layerCount();
    [] var parent = 0;
    [] var i = 0;
    [i,count] while (i<=count) {
        [i,count,folderOf] var target = i<count ? folderOf(i) : 0;
        [folderCommon,parent,target] var common = folderCommon(parent,target);
        // Walk out of the previous branch from the inside out.
        [parent,common] while (parent!=common) {
            [n] if (n>=37) { [] return 0; }
            [psdWriteKind,n,parent] psdWriteKind[n] = 14+parent;
            [n] n = n+1;
            [folderParent,parent] parent = folderParent(parent);
        }
        [parent,target] while (parent!=target) {
            [folderNext,parent,target] parent = folderNext(parent,target);
            [parent,n] if (!parent || n>=37) { [] return 0; }
            [psdWriteKind,n] psdWriteKind[n] = 14;
            [n] n = n+1;
        }
        [i,count,kraSheetMode] if (i<count || kraSheetMode()) {
            [n] if (n>=37) { [] return 0; }
            [psdWriteKind,n,i,count] psdWriteKind[n] = i<count ? i+1 : 13;
            [n] n = n+1;
        }
        [i] i = i+1;
    }
    [n] return n;
}

unverified proc psdWriteHeader(p,icc,active) uses [msg,psdPutKey,psdPut16,psdPut32,transparentPaper,docWidth,docHeight,copyMem] {
    [msg,icc] var size = msg(icc,"length");
    [psdPutKey,p] psdPutKey(p,0,"8BPS");
    [psdPut16,p] psdPut16(p,4,1);
    [psdPut16,p,transparentPaper] psdPut16(p,12,3+transparentPaper());
    [psdPut32,p,docHeight] psdPut32(p,14,docHeight());
    [psdPut32,p,docWidth] psdPut32(p,18,docWidth());
    [psdPut16,p] psdPut16(p,22,8);
    [psdPut16,p] psdPut16(p,24,3);
    // Empty color-mode data. Image resources have even-length names and
    // payloads. The layer-state index includes the folder boundary records.
    [psdPut32,p,size] psdPut32(p,30,26+size+size%2);
    [psdPutKey,p] psdPutKey(p,34,"8BIM");
    [psdPut16,p] psdPut16(p,38,1024);
    [psdPut32,p] psdPut32(p,42,2);
    [psdPut16,p,active] psdPut16(p,46,active);
    [psdPutKey,p] psdPutKey(p,48,"8BIM");
    [psdPut16,p] psdPut16(p,52,1039);
    [psdPut32,p,size] psdPut32(p,56,size);
    [copyMem,p,msg,icc,size] copyMem(p+60,msg(icc,"bytes"),size);
    [size] return 60+size+size%2;
}

unverified proc psdWriteTag(p,pos,key,size) uses [psdPutKey,psdPut32] {
    [psdPutKey,p,pos] psdPutKey(p,pos,"8BIM");
    [psdPutKey,p,pos,key] psdPutKey(p,pos+4,key);
    [psdPut32,p,pos,size] psdPut32(p,pos+8,size);
    [pos] return pos+12;
}

// The Pascal field is a fallback for older readers. The luni block
// carries all UTF-16 code units, including both halves of a surrogate
// pair. Its count excludes alignment bytes.
unverified proc psdWriteNames(p,pos,title) uses [msg,msg1,store32,psdWriteTag,psdPut16,psdPut32] {
    [msg,title] var count = msg(title,"length");
    [count] if (count<1 || count>96) { [] return 0; }
    [store32,p,pos,count] store32(p,pos,count);
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,title,i] var code = msg1(title,"characterAtIndex:",i);
        [store32,p,pos,i,code] store32(p,pos+1+i,code>=32 && code<=126 ? code : 63);
        [i] i = i+1;
    }
    [pos,count] pos = pos+(count/4+1)*4;
    [count] var size = 4+((count+1)/2)*4;
    [psdWriteTag,p,pos,size] pos = psdWriteTag(p,pos,"luni",size);
    [psdPut32,p,pos,count] psdPut32(p,pos,count);
    [] i = 0;
    [i,count] while (i<count) {
        [psdPut16,p,pos,i,msg1,title] psdPut16(p,pos+4+2*i,msg1(title,"characterAtIndex:",i));
        [i] i = i+1;
    }
    [pos,size] return pos+size;
}

unverified proc psdWriteTitle(kind) uses [layerName,folderName,tr,ns] {
    [kind] if (!kind) { [ns,tr] return ns(tr("白紙","Paper")); }
    [kind] if (kind==13) { [ns,tr] return ns(tr("向量原稿（點陣）","Vector artwork (rasterized)")); }
    [kind] if (kind==14) { [ns] return ns("</Layer group>"); }
    [kind,folderName,layerName] return kind>14 ? folderName(kind-14) : layerName(kind-1);
}

unverified proc psdWriteRecord(p,pos,row) uses [psdWriteKind,layerSlot,docWidth,docHeight,folderMode,layerMode,folderVisible,layerVisible,kraSheetMode,folderOpacity,layerOpacity,layerLock,psdMode,psdPut16,psdPut32,psdPutKey,psdWriteTitle,psdWriteNames,psdWriteTag,slotMap,slotDisabled] {
    [psdWriteKind,row] var kind = psdWriteKind[row];
    [kind] var i = kind-1;
    [kind] var paint = kind>=1 && kind<=12;
    [paint,layerSlot,i] var slot = paint ? layerSlot(i) : -1;
    [paint,slot] if (paint && slot<0) { [] return 0; }
    [paint,slot,slotMap] var mask = paint && slotMap(slot)!=0;
    [kind] var id = kind>14 ? kind-14 : 0;
    [id,folderMode,paint,layerMode,i] var mode = id ? folderMode(id) : paint ? layerMode(i) : 0;
    [id,folderOpacity,paint,layerOpacity,i] var pct = id ? folderOpacity(id) : paint ? layerOpacity(i) : 100;
    [id,folderVisible,paint,layerVisible,i,kind,kraSheetMode] var visible =
        id ? folderVisible(id) : paint ? layerVisible(i) : kind==13 ? kraSheetMode()==2 : kind!=14;
    [paint,layerLock,i] var locked = paint && layerLock(i);
    [kind,visible,locked] var flags = (kind>13 ? 24 : 8)+2*(!visible)+locked;
    [kind] if (kind<=13) {
        [psdPut32,p,pos,docHeight] psdPut32(p,pos+8,docHeight());
        [psdPut32,p,pos,docWidth] psdPut32(p,pos+12,docWidth());
    }
    // Fill the six-byte channel entries in the stream pass.
    [psdPut16,p,pos,mask] psdPut16(p,pos+16,4+mask);
    [pos,mask] pos = pos+42+6*mask;
    [psdPutKey,p,pos] psdPutKey(p,pos,"8BIM");
    [psdPutKey,p,pos,psdMode,mode] psdPutKey(p,pos+4,psdMode(mode));
    [psdPut16,p,pos,pct] psdPut16(p,pos+8,((pct*255+50)/100)*256);
    [psdPut16,p,pos,flags] psdPut16(p,pos+10,flags*256);
    [pos] var extra = pos+12;
    [extra] pos = extra+4;
    // A full, independent, editable user mask. White is also the
    // default value for new margins on canvas enlargement.
    [mask] if (mask) {
        [psdPut32,p,pos] psdPut32(p,pos,20);
        [psdPut32,p,pos,docHeight] psdPut32(p,pos+12,docHeight());
        [psdPut32,p,pos,docWidth] psdPut32(p,pos+16,docWidth());
        [psdPut16,p,pos,slot,slotDisabled] psdPut16(p,pos+20,65280+2*slotDisabled(slot));
        [pos] pos = pos+20;
    }
    // Skip the mask length and an empty blending-ranges field.
    [psdWriteNames,p,pos,psdWriteTitle,kind] pos = psdWriteNames(p,pos+8,psdWriteTitle(kind));
    [pos] if (!pos) { [] return 0; }
    [psdWriteTag,p,pos] pos = psdWriteTag(p,pos,"lyid",4);
    [psdPut32,p,pos,kind,row] psdPut32(p,pos,kind ? row+1 : 1262701648);
    [pos] pos = pos+4;
    [locked] if (locked) {
        [psdWriteTag,p,pos] pos = psdWriteTag(p,pos,"lspf",4);
        [psdPut32,p,pos] psdPut32(p,pos,1);
        [pos] pos = pos+4;
    }
    [kind] if (kind>13) {
        [psdWriteTag,p,pos,id] pos = psdWriteTag(p,pos,"lsct",id ? 12 : 4);
        [psdPut32,p,pos,id] psdPut32(p,pos,id ? 1 : 3);
        [pos] pos = pos+4;
        [id] if (id) {
            [psdPutKey,p,pos] psdPutKey(p,pos,"8BIM");
            [psdPutKey,p,pos,psdMode,mode] psdPutKey(p,pos+4,psdMode(mode));
            [pos] pos = pos+8;
        }
    }
    [psdPut32,p,extra,pos] psdPut32(p,extra,pos-extra-4);
    [pos] return pos;
}

// PSD stores individual channels as straight samples. The user mask has
// its own channel ID (-2), separate from intrinsic transparency (-1).
unverified proc psdWriteChannels(p,pos,row,limit) uses [psdWriteKind,psdWritePos,layerRead,kraSheetPixels,layerSlot,docWidth,docHeight,psdEncodeChannel,psdPut16,psdPut32,slotMap] {
    [psdWriteKind,row] var kind = psdWriteKind[row];
    [psdWritePos,row] var entry = psdWritePos[row]+18;
    [kind] var paint = kind>=1 && kind<=12;
    [paint,kind,layerRead,kraSheetPixels] var pixels = paint ? layerRead(kind-1) : kind==13 ? kraSheetPixels() : 0;
    [kind,pixels] if (kind && kind<=13 && !pixels) { [] return 0; }
    [paint,layerSlot,kind,slotMap] var mask = paint ? slotMap(layerSlot(kind-1)) : 0;
    [kind,docWidth] var w = kind<=13 ? docWidth() : 0;
    [kind,docHeight] var h = kind<=13 ? docHeight() : 0;
    [] var c = 0;
    [c,mask] while (c<(mask ? 5 : 4)) {
        [c] var id = c==4 ? -2 : c-1;
        [pos,w,h,limit] if (pos+w*h+2>limit) { [] return 0; }
        [psdEncodeChannel,id,mask,pixels,w,h,p,pos] var bytes = psdEncodeChannel(id== -2 ? mask : pixels,w,h,id,p+pos,w*h+2);
        [bytes,w,h] if (bytes<2 || bytes>w*h+2) { [] return 0; }
        [psdPut16,p,entry,id] psdPut16(p,entry,id);
        [psdPut32,p,entry,bytes] psdPut32(p,entry+2,bytes);
        [entry] entry = entry+6;
        [pos,bytes] pos = pos+bytes;
        [c] c = c+1;
    }
    [pos] return pos;
}

// The final, full-resolution compatibility image uses Adobe's white
// matte for merged transparency. Premultiplied RGB plus (255 - alpha)
// gives the matted RGB directly. The individual layer streams above
// are never matted. Write complete planes in sequence so overlapping
// byte stores only touch still-unwritten data or the final 4-byte pad.
unverified proc psdWriteComposite(p,pos,n) uses [projectPixels,state,psdPut16,transparentPaper,load32,store32,docWidth,docHeight,memAlloc,psdPackPlane,copyMem,memFree] {
    [projectPixels,state] var src = projectPixels(state[9]);
    [src] if (!src) { [] return 0; }
    [psdPut16,p,pos] psdPut16(p,pos,0);
    [pos] var start = pos;
    [pos] pos = pos+2;
    [transparentPaper] var channels = 3+transparentPaper();
    [] var c = 0;
    [c,channels] while (c<channels) {
        [c] var divisor = c==0 ? 65536 : c==1 ? 256 : 1;
        [] var i = 0;
        [i,n] while (i<n) {
            [load32,src,i] var pixel = load32(src,i*4);
            [pixel] var a = pixel/16777216;
            [store32,p,pos,i,c,a,pixel,divisor] store32(p,pos+i,c==3 ? a : pixel/divisor%256+255-a);
            [i] i = i+1;
        }
        [pos,n] pos = pos+n;
        [c] c = c+1;
    }
    // The merged stream has a single compression method and a single
    // row-length table across all channels. Keep the raw image if the
    // combined PackBits stream would not be smaller.
    [docWidth] var w = docWidth();
    [w] if (w>4) {
        [memAlloc,pos,start] var tmp = memAlloc(pos-start+4);
        [tmp] if (tmp) {
            [psdPackPlane,p,start,w,docHeight,channels,tmp] var size =
                psdPackPlane(p+start+2,w,docHeight()*channels,tmp);
            [size] if (size) {
                [copyMem,p,start,tmp,size] copyMem(p+start,tmp,size);
                [start,size] pos = start+size;
            }
            [memFree,tmp] memFree(tmp);
        }
    }
    [pos] return pos;
}

unverified proc psdWriteFile(p,icc,limit,rows,n) uses [psdWriteKind,psdWritePos,layerActive,psdWriteHeader,psdWriteRecord,psdWriteChannels,psdPut16,psdPut32,transparentPaper,psdWriteComposite,store32] {
    [layerActive] var selected = layerActive()+1;
    [] var active = 0;
    [psdWriteKind,active,rows,selected] while (active<rows && psdWriteKind[active]!=selected) { [active] active = active+1; }
    [active,rows] if (active==rows) { [] return 0; }
    [psdWriteHeader,p,icc,active] var start = psdWriteHeader(p,icc,active);
    [psdPut16,p,start,rows,transparentPaper] psdPut16(p,start+8,transparentPaper() ? -rows : rows);
    [start] var pos = start+10;
    [] var i = 0;
    [i,rows] while (i<rows) {
        [psdWritePos,i,pos] psdWritePos[i] = pos;
        [psdWriteRecord,p,pos,i] pos = psdWriteRecord(p,pos,i);
        [pos] if (!pos) { [] return 0; }
        [i] i = i+1;
    }
    [n,transparentPaper] var mergedBytes = 2+n*(3+transparentPaper());
    [] i = 0;
    [i,rows] while (i<rows) {
        [psdWriteChannels,p,pos,i,limit,mergedBytes] pos = psdWriteChannels(p,pos,i,limit-mergedBytes-5);
        [pos] if (!pos) { [] return 0; }
        [i] i = i+1;
    }
    // Only the entire layer info section needs even padding. A channel's
    // byte count never includes this pad. The global mask length is zero.
    [store32,p,pos] store32(p,pos,0);
    [pos] pos = pos+pos%2;
    [psdPut32,p,pos] psdPut32(p,pos,0);
    [psdPut32,p,start,pos] psdPut32(p,start+4,pos-start-8);
    [psdPut32,p,start,pos] psdPut32(p,start,pos-start);
    [psdWriteComposite,p,pos,n] return psdWriteComposite(p,pos+4,n);
}

// One zero-filled, bounded allocation, transferred to NSData on success.
// 64 KiB covers all fixed headers and padding, up to 37 layer records
// (< 512 bytes each including both names), and their compression words.
// Each channel is at most as large as its raw form. The vector scratch
// used by kraSheetPixels is consumed before projectPixels reuses it.
unverified proc psdEncode() uses [swapVerifyLayers,psdCanExport,psdWriteOrder,layerCount,kraSheetMode,transparentPaper,oraMaskCount,abiCall,symbol,gfx,msg,docBytes,memAlloc,psdWriteFile,msg3,classOf,memFree,psdFileLimit] {
    [psdCanExport,gfx] if (!psdCanExport() || !gfx[0]) { [] return 0; }
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [psdWriteOrder] var rows = psdWriteOrder();
    [oraMaskCount,layerCount] var masks = oraMaskCount(layerCount());
    [rows,masks] if (!rows || masks<0) { [] return 0; }
    [abiCall,symbol,gfx] var icc = abiCall(symbol("CGColorSpaceCopyICCData"),gfx[0],0,0,0,0,0,0);
    [icc] if (!icc) { [] return 0; }
    [msg,icc] var size = msg(icc,"length");
    [docBytes] var n = docBytes()/4;
    [layerCount,kraSheetMode,transparentPaper] var raster = layerCount()+(kraSheetMode() ? 1 : 0)+1-transparentPaper();
    [size,raster,masks,transparentPaper,n] var limit = 65536+size+(4*raster+masks+3+transparentPaper())*n;
    [size,limit,memAlloc,psdFileLimit] var p = size>=132 && size<=1048576 && limit<=psdFileLimit() ? memAlloc(limit+4) : 0;
    [p,psdWriteFile,icc,limit,rows,n] var used = p ? psdWriteFile(p,icc,limit,rows,n) : 0;
    [abiCall,symbol,icc] abiCall(symbol("CFRelease"),icc,0,0,0,0,0,0);
    [used,limit] if (!used || used>limit) { [memFree,p] memFree(p); [] return 0; }
    [msg3,classOf,p,used] return msg3(classOf("NSData"),"dataWithBytesNoCopy:length:freeWhenDone:",p,used,1);
}
