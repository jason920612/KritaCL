// PSD v1. The on-disk integers are big endian. All positions are byte
// offsets into bounded buffers. Callers validate the logical field size
// and reserve four spare bytes at the end for unaligned Darwin word I/O.
// https://www.adobe.com/devnet-apps/photoshop/fileformatashtml/
// A white-paper 8K copy with one paint layer and a user mask
// requires twelve channels including the merged RGB image (~380 MiB).
unverified proc psdFileLimit() uses [] { [] return 436207616; }

unverified proc psdU16(p,i) uses [load32] {
    [load32,p,i] var v = load32(p,i);
    [v] return v%256*256+v/256%256;
}
unverified proc psdU32(p,i) uses [exportSwap,load32] {
    [exportSwap,load32,p,i] return exportSwap(load32(p,i));
}
unverified proc psdS32(p,i) uses [psdU32] {
    [psdU32,p,i] var v = psdU32(p,i);
    [v] return v<2147483648 ? v : v-4294967296;
}
unverified proc psdPut16(p,i,v) uses [store32,load32] {
    [v] if (v<0) { [v] v = v+65536; }
    [store32,load32,p,i,v] return store32(p,i,load32(p,i)/65536*65536+v%256*256+v/256%256);
}
unverified proc psdPut32(p,i,v) uses [store32,exportSwap] {
    [store32,p,i,exportSwap,v] return store32(p,i,exportSwap(v<0 ? v+4294967296 : v));
}
unverified proc psdKey(p,i,text) uses [load32,utf] {
    [load32,p,i,utf,text] return load32(p,i)==load32(utf(text),0);
}
unverified proc psdPutKey(p,i,text) uses [store32,load32,utf] {
    [store32,p,i,load32,utf,text] return store32(p,i,load32(utf(text),0));
}
unverified proc psdMode(mode) uses [] {
    [mode] return mode==0 ? "norm" : mode==1 ? "mul " : mode==2 ? "scrn" :
        mode==3 ? "over" : mode==4 ? "dark" : mode==5 ? "lite" :
        mode==6 ? "diff" : mode==7 ? "smud" : mode==8 ? "hLit" :
        mode==9 ? "div " : mode==10 ? "idiv" : mode==11 ? "sLit" : "    ";
}
unverified proc psdModeID(p,i) uses [psdMode,psdKey] {
    [] var mode = 0;
    [mode] while (mode<12) {
        [psdKey,p,i,psdMode,mode] if (psdKey(p,i,psdMode(mode))) { [mode] return mode; }
        [mode] mode = mode+1;
    }
    [] return -1;
}

// An editable KritaCL alpha source can refer to an arbitrary layer.
// Photoshop clipping groups cannot generally express that relationship.
unverified proc psdCanExport() uses [stackInfo,layerCount,layerMask,folderMask,folderOf,folderParent,layeredCopyLimit,state,matteAdvanced] {
    // Never serialize a live filter as an ordinary empty raster.
    [stackInfo,state,layeredCopyLimit,matteAdvanced] if (stackInfo[8] || !state[9] || layeredCopyLimit() || matteAdvanced()) { [] return 0; }
    [layerCount] var count = layerCount();
    [] var i = 0;
    [i,count] while (i<count) {
        [i,layerMask] if (layerMask(i)) { [] return 0; }
        // An old group may still have a high ID after others were
        // removed. Each nonempty group lies on a leaf's parent path.
        [folderOf,i] var id = folderOf(i);
        [id] while (id) {
            [id,folderMask] if (folderMask(id)) { [] return 0; }
            [id,folderParent] id = folderParent(id);
        }
        [i] i = i+1;
    }
    [] return 1;
}

// A profile belongs to one synchronous decode. Keep the autoreleased
// NSData alive only for this call, never alongside the installed document.
buffer psdProfile[1];
unverified proc psdResetICC() uses [psdProfile] {
    [psdProfile] psdProfile[0] = 0;
    [] return 1;
}
unverified proc psdCheckICC(p,size) uses [psdProfile,psdU32,psdKey,msg2,classOf] {
    [psdProfile,p,size,psdU32,psdKey] if (psdProfile[0] || !p || size<132 || size>1048576 ||
        psdU32(p,0)!=size || !psdKey(p,36,"acsp") || !psdKey(p,16,"RGB ")) { [] return 0; }
    [psdU32,p] var tags = psdU32(p,128);
    [tags,size] if (!tags || tags>(size-132)/12) { [] return 0; }
    [] var i = 0;
    [i,tags] while (i<tags) {
        [psdU32,p,i] var offset = psdU32(p,136+12*i);
        [psdU32,p,i] var length = psdU32(p,140+12*i);
        [offset,tags,length,size] if (offset<132+12*tags || length<8 || offset+length>size) { [] return 0; }
        [i] i = i+1;
    }
    [psdProfile,msg2,classOf,p,size] psdProfile[0] = msg2(classOf("NSData"),"dataWithBytes:length:",p,size);
    [psdProfile] return psdProfile[0]!=0;
}

// Convert a staged layer in isolation. Quartz snapshots may share their
// source pixels. Render to separate storage and only copy back on success.
unverified proc psdConvertLayer(src,space,tmp) uses [docWidth,docHeight,abiCall,gfx,newBitmap,symbol,abiVec,vec,releaseImage,copyMem] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [abiCall,gfx,src,w,h,space] var context = abiCall(gfx[1],src,w,h,8,w*4,space,8194);
    [context] if (!context) { [] return 0; }
    [abiCall,gfx,context] var image = abiCall(gfx[3],context,0,0,0,0,0,0);
    [abiCall,gfx,context] abiCall(gfx[2],context,0,0,0,0,0,0);
    [image] if (!image) { [] return 0; }
    [newBitmap,tmp,w,h] var dst = newBitmap(tmp,w,h);
    [dst] if (dst) {
        [abiCall,symbol,dst] abiCall(symbol("CGContextSetBlendMode"),dst,17,0,0,0,0,0);
        [abiVec,gfx,dst,image,vec,w,h] abiVec(gfx[13],dst,image,0,0,0,0,vec(0,0,w,h));
        [abiCall,gfx,dst] abiCall(gfx[2],dst,0,0,0,0,0,0);
    }
    [releaseImage,image] releaseImage(image);
    [dst,copyMem,src,tmp,w,h] return dst && copyMem(src,tmp,w*h*4);
}
unverified proc psdConvert(pixels,count) uses [psdProfile,psdResetICC,abiCall,symbol,gfx,memAlloc,docBytes,psdConvertLayer,memFree] {
    [psdProfile] var profile = psdProfile[0];
    [psdResetICC] psdResetICC();
    [count,pixels] if (count<1 || count>13 || !pixels) { [] return 0; }
    [profile] if (!profile) { [] return 1; }
    [abiCall,symbol,profile] var space = abiCall(symbol("CGColorSpaceCreateWithICCData"),profile,0,0,0,0,0,0);
    [space] if (!space) { [] return 0; }
    [abiCall,symbol,space] var ok = abiCall(symbol("CGColorSpaceGetModel"),space,0,0,0,0,0,0)==1;
    [ok,abiCall,symbol,space,gfx] if (ok && !abiCall(symbol("CFEqual"),space,gfx[0],0,0,0,0,0)) {
        [docBytes] var bytes = docBytes();
        [memAlloc,bytes] var tmp = memAlloc(bytes);
        [tmp] ok = tmp!=0;
        [ok,count] while (ok && count) {
            [count] count = count-1;
            [psdConvertLayer,pixels,bytes,count,space,tmp] ok = psdConvertLayer(pixels+bytes*count,space,tmp);
        }
        [memFree,tmp] memFree(tmp);
    }
    [abiCall,symbol,space] abiCall(symbol("CGColorSpaceRelease"),space,0,0,0,0,0,0);
    [ok] return ok;
}
