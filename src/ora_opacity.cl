// Optional KritaCL transparency masks for ORA projects and KRA copies.
// One KCM1 record belongs to each masked logical paint layer. Its six
// little-endian words give the signature, width, height, layer number,
// encoding and CRC32 of the corresponding encoded PNG or paint device.
// Row-major coverage follows, then optional original BGRA pixels. The
// final CRC32 covers the complete header and payload, excluding itself.
unverified proc putOraMaskPath(i) uses [put,num] {
    [put] put("KritaCL/opacity/");
    [num,i] num(i);
    [put] return put(".bin");
}

unverified proc oraMaskPath(i) uses [capture,putOraMaskPath,finish] {
    [capture] capture();
    [putOraMaskPath,i] putOraMaskPath(i);
    [finish] return finish();
}

unverified proc oraMaskRef(node) uses [msg,msg1,ns] {
    [msg,node,msg1,ns] return msg(node,"kind")==2 ? msg1(node,"attributeForName:",ns("kritacl:opacity-mask")) : 0;
}

unverified proc oraMaskAttribute(i) uses [layerSlot,put,putOraMaskPath,slotMap] {
    [layerSlot,i] var p = layerSlot(i);
    [p,slotMap] if (p<0 || !slotMap(p)) { [] return 0; }
    [put] put(" kritacl:opacity-mask='");
    [putOraMaskPath,i] putOraMaskPath(i);
    [put] put("'");
    [] return 1;
}

unverified proc oraMaskCount(count) uses [layerSlot,slotMap] {
    [] var total = 0;
    [count] while (count>0) {
        [count] count = count-1;
        [layerSlot,count] var p = layerSlot(count);
        [p] if (p<0) { [] return -1; }
        [p,slotMap] if (slotMap(p)) { [total] total = total+1; }
    }
    [total] return total;
}

// Match the mask bake in the paint engine, with one rounding per channel.
unverified proc oraMaskPixel(color,a) uses [] {
    [a] if (!a) { [] return 0; }
    [a] if (a==255) { [color] return color; }
    [color,a] return ((color/16777216*a+127)/255)*16777216+
        ((color/65536%256*a+127)/255)*65536+((color/256%256*a+127)/255)*256+
        (color%256*a+127)/255;
}

// Bake only an enabled attachment for readers unaware of the extension.
// The per-layer autorelease pool owns this scratch plane until encoding.
unverified proc oraMaskPreview(i,src,bake) uses [layerSlot,docBytes,msg,msg1,classOf,load32,store32,oraMaskPixel,slotMap,slotDisabled] {
    [bake,src] if (!bake || !src) { [src] return src; }
    [layerSlot,i] var p = layerSlot(i);
    [p,slotMap,slotDisabled] if (p<0 || !slotMap(p) || slotDisabled(p)) { [src] return src; }
    [p,slotMap] var map = slotMap(p);
    [docBytes] var n = docBytes()/4;
    [msg,msg1,classOf,n] var dst = msg(msg1(classOf("NSMutableData"),"dataWithLength:",4*n),"mutableBytes");
    [dst] if (!dst) { [] return 0; }
    [] var j = 0;
    [j,n] while (j<n) {
        [store32,dst,j,oraMaskPixel,load32,src,map] store32(dst,4*j,oraMaskPixel(load32(src,4*j),load32(map,j)%256));
        [j] j = j+1;
    }
    [dst] return dst;
}

// Encoding 0 keeps an unbaked paint device for very large documents.
// Encoding 1 preserves a disabled mask. Encoding 2 stores the original
// paint next to the weights, since the ordinary device shows the result.
unverified proc oraMaskWrite(archive,dir,i,device,bake) uses [layerSlot,docWidth,docHeight,msg1,classOf,msg,store32,oraSelectionCRC,copyMem,layerRead,zipEntry,oraMaskPath,slotMap,slotDisabled] {
    [layerSlot,i] var p = layerSlot(i);
    [p] if (p<0) { [] return 0; }
    [p,slotMap] var map = slotMap(p);
    [map] if (!map) { [] return 1; }
    [p,bake,slotDisabled] var kind = slotDisabled(p) ? 1 : bake ? 2 : 0;
    [docWidth,docHeight] var n = docWidth()*docHeight();
    [n,kind] var size = 24+n*(kind==2 ? 5 : 1);
    [msg1,classOf,size] var data = msg1(classOf("NSMutableData"),"dataWithLength:",size+4);
    [msg,data] var q = msg(data,"mutableBytes");
    [q,device] if (!q || !device) { [] return 0; }
    [store32,q] store32(q,0,827147083);
    [store32,q,docWidth] store32(q,4,docWidth());
    [store32,q,docHeight] store32(q,8,docHeight());
    [store32,q,i] store32(q,12,i);
    [store32,q,kind] store32(q,16,kind);
    [store32,q,oraSelectionCRC,msg,device] store32(q,20,oraSelectionCRC(msg(device,"bytes"),msg(device,"length")));
    [copyMem,q,map,n] copyMem(q+24,map,n);
    [kind] if (kind==2) { [copyMem,q,n,layerRead,i] copyMem(q+24+n,layerRead(i),4*n); }
    [store32,q,size,oraSelectionCRC] store32(q,size,oraSelectionCRC(q,size));
    [zipEntry,archive,dir,oraMaskPath,i,data] return zipEntry(archive,dir,oraMaskPath(i),data);
}

unverified proc oraMembersUnder(members,prefix) uses [msg,msg1] {
    [msg,members] var keys = msg(members,"allKeys");
    [msg,keys] var i = msg(keys,"count");
    [] var count = 0;
    [i] while (i) {
        [i] i = i-1;
        [msg1,keys,i,prefix] if (msg1(msg1(keys,"objectAtIndex:",i),"hasPrefix:",prefix)) {
            [count] count = count+1;
        }
    }
    [count] return count;
}
unverified proc oraMaskMembers(members) uses [oraMembersUnder,ns] {
    [oraMembersUnder,members,ns] return oraMembersUnder(members,ns("KritaCL/opacity/"));
}

// Refuse malformed premultiplied originals or previews that have been
// edited externally. Restoring a stale hidden source would lose edits.
unverified proc oraMaskRecover(q,n,dst) uses [load32,oraMaskPixel,copyMem] {
    [q,n] var src = q+24+n;
    [] var i = 0;
    [i,n] while (i<n) {
        [load32,src,i] var c = load32(src,i*4);
        [c] var a = c/16777216;
        [c,a,load32,dst,i,oraMaskPixel,q] if (c%256>a || c/256%256>a || c/65536%256>a ||
            load32(dst,i*4)!=oraMaskPixel(c,load32(q,24+i)%256)) { [] return 0; }
        [i] i = i+1;
    }
    [copyMem,dst,src,n] copyMem(dst,src,4*n);
    [] return 1;
}

// Validate exact sizes and both checksums before reading even one
// coverage value. The final four checksum bytes pad unaligned reads.
unverified proc oraMaskRead(data,device,i,dst,slot) uses [msg,load32,docWidth,docHeight,oraSelectionCRC,oraMaskRecover,memAlloc,copyMem,store64] {
    [msg,data] var q = msg(data,"bytes");
    [msg,data] var length = msg(data,"length");
    [device,q,length,load32,docWidth,docHeight,i] if (!device || !q || length<29 ||
        load32(q,0)!=827147083 || load32(q,4)!=docWidth() ||
        load32(q,8)!=docHeight() || load32(q,12)!=i) { [] return 0; }
    [load32,q] var kind = load32(q,16);
    [docWidth,docHeight] var n = docWidth()*docHeight();
    [kind,length,n,load32,q,oraSelectionCRC,msg,device] if (kind>2 || length!=28+n*(kind==2 ? 5 : 1) ||
        load32(q,length-4)!=oraSelectionCRC(q,length-4) ||
        load32(q,20)!=oraSelectionCRC(msg(device,"bytes"),msg(device,"length"))) { [] return 0; }
    [kind,oraMaskRecover,q,n,dst] if (kind==2 && !oraMaskRecover(q,n,dst)) { [] return 0; }
    [memAlloc,n] var map = memAlloc(n+4);
    [map] if (!map) { [] return 0; }
    [copyMem,map,q,n] copyMem(map,q+24,n);
    [store64,slot,map] store64(slot,map);
    [store64,slot,kind] store64(slot+8,kind==1);
    [] return 1;
}

// Match records to the flattened bottom-up paint order, never to physical
// slots or arbitrary archive paths supplied by XML. Reject orphan files.
// -1 invalid, 0 absent, 1 decoded. ORA streams a single decoded plane
// through this procedure. The KRA compatibility reader supplies a slice.
unverified proc oraMaskOne(node,i,pixels,members,kra,slot) uses [oraMaskRef,msg,msg1,ns,oraIs,oraMaskPath,oraAttr,oraPath,oraMaskRead,oraDimension,load32,docWidth,docHeight] {
    [oraMaskRef,node] var attr = oraMaskRef(node);
    [attr] if (!attr) { [] return 0; }
    [oraIs,msg,attr,oraMaskPath,i] if (!oraIs(msg(attr,"URI"),"urn:kritacl:document:1") ||
        !oraIs(msg(attr,"stringValue"),oraMaskPath(i))) { [] return -1; }
    [kra,msg1,ns,oraAttr,node] var file = kra ?
        msg1(ns("KritaCL/layers/"),"stringByAppendingString:",oraAttr(node,"filename","")) :
        oraAttr(node,"src","");
    [kra,oraIs,file,oraPath,i,oraAttr,node] if (!kra && (!oraIs(file,oraPath(i)) ||
        !oraIs(oraAttr(node,"x","0"),"0") || !oraIs(oraAttr(node,"y","0"),"0"))) { [] return -1; }
    [msg1,members,ns,oraMaskPath,i] var data = msg1(members,"objectForKey:",ns(oraMaskPath(i)));
    [msg1,members,file] var device = msg1(members,"objectForKey:",file);
    [kra] if (!kra) {
        [msg,device] var png = msg(device,"bytes");
        [png,msg,device,oraDimension,load32,docWidth,docHeight] if (!png || msg(device,"length")<24 ||
            oraDimension(load32(png,16))!=docWidth() || oraDimension(load32(png,20))!=docHeight()) { [] return -1; }
    }
    [oraMaskRead,data,device,i,pixels,slot] return oraMaskRead(data,device,i,pixels,slot) ? 1 : -1;
}
unverified proc oraMaskStage(stack,count,pixels,members,kra,stage) uses [oraMaskOne,oraMaskMembers,msg1,docBytes] {
    [oraMaskMembers,members] var pending = oraMaskMembers(members);
    [pending,count] if (pending>count) { [] return 0; }
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,stack,count,i] var node = msg1(stack,"childAtIndex:",count-1-i);
        [oraMaskOne,node,i,pixels,docBytes,members,kra,stage] var hit =
            oraMaskOne(node,i,pixels+i*docBytes(),members,kra,stage+i*16);
        [hit] if (hit<0) { [] return 0; }
        [pending,hit] pending = pending-hit;
        [i] i = i+1;
    }
    [pending] return pending==0;
}

// Replacement has reset the ownership pool. Adopt staged masks before
// the final composite, after the paint stack has its new physical slots.
unverified proc oraMaskAdopt(stage,count) uses [load64,opacityAdopt,layerSlot,store64] {
    [] var i = 0;
    [i,count] while (i<count) {
        [load64,stage,i] var ptr = load64(stage+i*16);
        [ptr] if (ptr) {
            [opacityAdopt,layerSlot,i,ptr,load64,stage] opacityAdopt(layerSlot(i),ptr,load64(stage+i*16+8));
            [store64,stage,i] store64(stage+i*16,0);
        }
        [i] i = i+1;
    }
    [] return 1;
}

// Both file formats validate all attachments before replacing the open
// document. Release any map not transferred to the new ownership pool.
unverified proc commitMaskedStack(stack,count,active,pixels,metadata,transparent,stage,valid) uses [installStackRecords,xmlFolders,load64,memFree] {
    [valid] var ok = valid;
    [ok] if (ok) {
        [installStackRecords,stack,count,active,pixels,metadata,transparent,xmlFolders,stage] ok =
            installStackRecords(stack,count,active,pixels,metadata,transparent,xmlFolders[0],stage);
    }
    [] var i = 0;
    [i,count] while (i<count) {
        [memFree,load64,stage,i] memFree(load64(stage+16*i));
        [i] i = i+1;
    }
    [memFree,stage] memFree(stage);
    [ok] return ok;
}
