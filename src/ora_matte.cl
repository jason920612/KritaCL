// ORA stores each advanced mask in its own member. Layers come
// first in bottom-up order, followed by groups in XML preorder, then the
// document selection library. Slot numbers never persist. The ordinary
// layer PNG retains the original pixels. The merged PNG and thumbnail
// show the full result, including group masks. Plain single attachments
// still use KCM1. Older readers reject unmatched opacity members.
//
// Little-endian words: signature, width, height, owner rank, index within
// the list, list size, active index, enabled, UTF-8 length, stack.xml CRC
// and original layer PNG CRC (zero for non-layer owners). The title and
// row-major 8-bit coverage follow. Only effect rows use KCM3 and append
// twelve little-endian signed 64-bit words after the coverage. Both formats
// end with a CRC over all prior bytes. Mixed lists keep KCM2 for plain masks.
// Kind 3 adds HINT and BASE sidecars bound to this record in ora_hint.cl.
unverified proc oraMattePath(index) uses [capture,put,num,finish] {
    [capture] capture();
    [put] put("KritaCL/opacity/v2/");
    [num,index] num(index);
    [put] put(".bin");
    [finish] return finish();
}

unverified proc oraMatteTotal(total) uses [matteAdvanced,matteCount,matteList,layerSlot,layerCapacity,folderExists,projectFileLimit,docWidth,docHeight,rasterRejected] {
    [matteAdvanced] if (!matteAdvanced()) { [] return 0; }
    [matteCount] var n = matteCount(-1000000);
    [layerCapacity] var id = layerCapacity();
    [id] while (id>0) {
        [matteList,id,folderExists] if (folderExists(id) && matteList(-id)) { [n,matteCount,id] n = n+matteCount(-id); }
        [id] id = id-1;
    }
    [total] while (total>0) {
        [total] total = total-1;
        [layerSlot,total] var p = layerSlot(total);
        [p] if (p<0) { [] return -1; }
        [matteList,p] if (matteList(p)) { [n,matteCount,p] n = n+matteCount(p); }
    }
    // Duplicates can share storage in memory. Each has an independent
    // plane on disk. Reject impossible expanded sizes before compression.
    [n,projectFileLimit,docWidth,docHeight] if (n>projectFileLimit()/(49+docWidth()*docHeight())) {
        [rasterRejected] rasterRejected(4);
        [] return -1;
    }
    [n] return n>0 && n<65535 ? n : -1;
}

// Transform and colorize masks apply to the whole layer. Check disabled rows
// so a partial coverage map can never be silently ignored. One white
// byte and equality with a one-byte shift prove all n samples are white.
unverified proc oraMatteEffectValid(effect,coverage) uses [matteEffectValid,load64,docWidth,docHeight,load32,abiCall,symbol] {
    [matteEffectValid,effect] if (!matteEffectValid(effect)) { [] return 0; }
    [load64,effect] if (load64(effect)==1) { [] return 1; }
    [docWidth,docHeight] var n = docWidth()*docHeight();
    [coverage,n,load32,abiCall,symbol] return coverage && n>0 && load32(coverage,0)%256==255 &&
        (n==1 || !abiCall(symbol("memcmp"),coverage,coverage+1,n-1,0,0,0,0));
}

unverified proc oraMatteRecord(owner,rank,i,xmlCRC,deviceCRC,effect) uses [matteTitle,msg1,mattePixels,matteEnabled,msg,abiCall,symbol,docWidth,docHeight,classOf,store32,matteCount,matteActive,copyMem,oraSelectionCRC] {
    [matteTitle,owner,i] var title = matteTitle(owner,i);
    [msg1,title] var titleBytes = msg1(title,"lengthOfBytesUsingEncoding:",4);
    [mattePixels,owner,i] var src = mattePixels(owner,i);
    [matteEnabled,owner,i] var on = matteEnabled(owner,i);
    [src,on,titleBytes] if (!src || on<0 || on>1 || titleBytes<1 || titleBytes>96) { [] return 0; }
    [msg,title] var text = msg(title,"UTF8String");
    [text,abiCall,symbol,titleBytes] if (!text || abiCall(symbol("strlen"),text,0,0,0,0,0,0)!=titleBytes) { [] return 0; }
    [docWidth,docHeight] var n = docWidth()*docHeight();
    [titleBytes,n,effect] var size = 44+titleBytes+n+(effect ? 96 : 0);
    [msg1,classOf,size] var data = msg1(classOf("NSMutableData"),"dataWithLength:",size+4);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [store32,p,effect] store32(p,0,effect ? 860701515 : 843924299);
    [store32,p,docWidth] store32(p,4,docWidth());
    [store32,p,docHeight] store32(p,8,docHeight());
    [store32,p,rank] store32(p,12,rank);
    [store32,p,i] store32(p,16,i);
    [store32,p,matteCount,owner] store32(p,20,matteCount(owner));
    [store32,p,matteActive,owner] store32(p,24,matteActive(owner));
    [store32,p,on] store32(p,28,on);
    [store32,p,titleBytes] store32(p,32,titleBytes);
    [store32,p,xmlCRC] store32(p,36,xmlCRC);
    [store32,p,deviceCRC] store32(p,40,deviceCRC);
    [copyMem,p,text,titleBytes] copyMem(p+44,text,titleBytes);
    [copyMem,p,titleBytes,src,n] copyMem(p+44+titleBytes,src,n);
    [effect] if (effect) { [copyMem,p,size,effect] copyMem(p+size-96,effect,96); }
    [oraSelectionCRC,p,size] var crc = oraSelectionCRC(p,size);
    [crc] if (crc<0) { [] return 0; }
    [store32,p,size,crc] store32(p,size,crc);
    [data] return data;
}

// Drain each coverage plane before allocating the next one, even for
// very compressible masks. Return the next archive ordinal, or -1.
unverified proc oraMatteWrite(archive,directory,owner,rank,next,xmlCRC,device) uses [matteCount,matteActive,oraSelectionCRC,msg,classOf,oraMatteRecord,zipEntry,oraMattePath,matteList,matteRow,load64,slotFilter,oraMatteEffectValid,mattePixels,matteSpatialValid,load32,oraHintWrite] {
    [matteCount,owner] var count = matteCount(owner);
    [matteActive,owner] var active = matteActive(owner);
    [device,oraSelectionCRC,msg] var crc = device ? oraSelectionCRC(msg(device,"bytes"),msg(device,"length")) : 0;
    [count,active,crc,xmlCRC] if (count<1 || count>256 || active<0 || active>=count || crc<0 || xmlCRC<0) { [] return -1; }
    [matteList,owner] var list = matteList(owner);
    [list,matteSpatialValid] if (!list || !matteSpatialValid(list)) { [] return -1; }
    [] var i = 0;
    [i,count] while (i<count) {
        [matteRow,list,i] var effect = matteRow(list,i)+128;
        [load64,effect] var kind = load64(effect);
        [kind,owner,slotFilter,oraMatteEffectValid,effect,mattePixels,i] if (kind && (owner<0 || slotFilter(owner) || (kind==3 && i) ||
            !oraMatteEffectValid(effect,mattePixels(owner,i)))) { [] return -1; }
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [oraMatteRecord,owner,rank,i,xmlCRC,crc,kind,effect] var data = oraMatteRecord(owner,rank,i,xmlCRC,crc,kind ? effect : 0);
        [data,zipEntry,archive,directory,oraMattePath,next,i] var ok = data && zipEntry(archive,directory,oraMattePath(next+i),data);
        [ok,kind,load32,msg,data] var binding = ok && kind==3 ? load32(msg(data,"bytes"),msg(data,"length")-4) : 0;
        [msg,pool] msg(pool,"drain");
        [ok] if (!ok) { [] return -1; }
        [kind,oraHintWrite,archive,directory,next,i,matteRow,list,binding] if (kind==3 &&
            !oraHintWrite(archive,directory,next+i,matteRow(list,i),binding)) { [] return -1; }
        [i] i = i+1;
    }
    [next,count] return next+count;
}

// Repeat oraTransition's traversal. After a group move the live IDs
// need not be the IDs assigned by folderStageAdd when the file reopens.
unverified proc oraMatteTail(archive,directory,total,next,xmlCRC) uses [folderOf,folderCommon,folderNext,matteList,oraMatteWrite,folderCount] {
    [] var parent = 0;
    [total] var rank = total;
    [total] var i = total;
    [i] while (i>0) {
        [i] i = i-1;
        [folderOf,i] var target = folderOf(i);
        [folderCommon,parent,target] parent = folderCommon(parent,target);
        [parent,target] while (parent!=target) {
            [folderNext,parent,target] parent = folderNext(parent,target);
            [parent] if (!parent) { [] return -1; }
            [matteList,parent] if (matteList(-parent)) {
                [oraMatteWrite,archive,directory,parent,rank,next,xmlCRC] next = oraMatteWrite(archive,directory,-parent,rank,next,xmlCRC,0);
                [next] if (next<0) { [] return -1; }
            }
            [rank] rank = rank+1;
        }
    }
    [rank,total,folderCount] if (rank!=total+folderCount()) { [] return -1; }
    [matteList] if (matteList(-1000000)) {
        [oraMatteWrite,archive,directory,rank,next,xmlCRC] next = oraMatteWrite(archive,directory,-1000000,rank,next,xmlCRC,0);
    }
    [next] return next;
}

unverified proc oraMatteDeclared(root) uses [msg1,ns,oraLayerIndex,oraAdjustText] {
    [msg1,root,ns] var attr = msg1(root,"attributeForName:",ns("kritacl:matte-planes"));
    [attr] if (!attr) { [] return 0; }
    [oraLayerIndex,oraAdjustText,attr] var total = oraLayerIndex(oraAdjustText(attr));
    [total] return total>0 ? total : -1;
}

// Bind every paint owner to exactly one unmodified, full-canvas device.
// An advanced list and a KCM1 record on the same layer are ambiguous.
unverified proc oraMatteDevice(stack,members,count,rank) uses [msg1,oraMaskRef,oraLayerCRC] {
    [rank,count] if (rank>=count) { [] return 0; }
    [msg1,stack,count,rank] var node = msg1(stack,"childAtIndex:",count-1-rank);
    [oraMaskRef,node,oraLayerCRC,members,rank] return oraMaskRef(node) ? -1 : oraLayerCRC(node,members,rank);
}
unverified proc oraLayerCRC(node,members,rank) uses [oraAttr,oraIs,oraPath,msg1,msg,oraDimension,load32,docWidth,docHeight,oraSelectionCRC] {
    [oraAttr,node] var path = oraAttr(node,"src","");
    [oraIs,path,oraPath,rank,oraAttr,node] if (!oraIs(path,oraPath(rank)) ||
        !oraIs(oraAttr(node,"x","0"),"0") || !oraIs(oraAttr(node,"y","0"),"0")) { [] return -1; }
    [msg1,members,path] var data = msg1(members,"objectForKey:",path);
    [msg,data] var p = msg(data,"bytes");
    [msg,data] var n = msg(data,"length");
    [p,n,oraDimension,load32,docWidth,docHeight] if (!p || n<24 || oraDimension(load32(p,16))!=docWidth() ||
        oraDimension(load32(p,20))!=docHeight()) { [] return -1; }
    [oraSelectionCRC,p,n] return oraSelectionCRC(p,n);
}

unverified proc oraMatteFill(list,i,p,titleBytes) uses [msg,msg3,classOf,abiCall,symbol,docWidth,docHeight,memAlloc,copyMem,matteFill,load32,memFree] {
    [msg,msg3,classOf,p,titleBytes] var title = msg(msg3(msg(classOf("NSString"),"alloc"),"initWithBytes:length:encoding:",p+44,titleBytes,4),"autorelease");
    [msg,title] var text = msg(title,"UTF8String");
    [text,abiCall,symbol,titleBytes,p] if (!text || abiCall(symbol("strlen"),text,0,0,0,0,0,0)!=titleBytes ||
        abiCall(symbol("memcmp"),text,p+44,titleBytes,0,0,0,0)) { [] return 0; }
    [docWidth,docHeight] var n = docWidth()*docHeight();
    [memAlloc,n] var plane = memAlloc(n+4);
    [plane] if (!plane) { [] return 0; }
    [copyMem,plane,p,titleBytes,n] copyMem(plane,p+44+titleBytes,n);
    [matteFill,list,i,title,load32,p,plane] if (matteFill(list,i,title,load32(p,28),plane)) { [] return 1; }
    [memFree,plane] memFree(plane);
    [] return 0;
}

// Read only generated member paths. Strictly increasing ranks and
// contiguous zero-based indices exclude duplicate, sparse or split lists.
// Ownership remains with the staging table until the whole stack commits.
unverified proc oraMatteRead(stack,count,members,table,total) uses [msg1,ns,msg,oraSelectionCRC,oraMattePath,load32,docWidth,docHeight,xmlFolders,oraMatteDevice,matteMake,store64,oraMatteFill,oraAdjustRef,matteRow,copyMem,oraMatteEffectValid,matteSpatialValid,oraHintMembers,oraHintFits,rasterRejected,load64,oraHintRead] {
    [oraHintMembers,members] var pending = oraHintMembers(members);
    [total] if (!total) { [pending] return !pending; }
    [pending,count,total] if (pending%2 || pending>2*count || pending>2*total) { [] return 0; }
    [pending,oraHintFits,total,docWidth,docHeight] if (pending && !oraHintFits(pending/2,total,docWidth(),docHeight())) {
        [rasterRejected] return rasterRejected(4);
    }
    [msg1,members,ns] var xml = msg1(members,"objectForKey:",ns("stack.xml"));
    [xml,total,msg,members] if (!xml || total>msg(members,"count")) { [] return 0; }
    [oraSelectionCRC,msg,xml] var xmlCRC = oraSelectionCRC(msg(xml,"bytes"),msg(xml,"length"));
    [] var prev = -1;
    [] var deviceCRC = 0;
    [] var list = 0;
    [] var length = 0;
    [] var active = 0;
    [] var i = 0;
    [] var next = 0;
    [next,total] while (next<total) {
        [msg1,members,ns,oraMattePath,next] var data = msg1(members,"objectForKey:",ns(oraMattePath(next)));
        [msg,data] var p = msg(data,"bytes");
        [msg,data] var size = msg(data,"length");
        [p,size,load32,docWidth,docHeight] if (!p || size<50 || (load32(p,0)!=843924299 && load32(p,0)!=860701515) ||
            load32(p,4)!=docWidth() || load32(p,8)!=docHeight()) { [] return 0; }
        [load32,p] var extra = load32(p,0)==860701515 ? 96 : 0;
        [load32,p] var rank = load32(p,12);
        [load32,p] var titleBytes = load32(p,32);
        [rank,count,xmlFolders,titleBytes,size,docWidth,docHeight,load32,p,xmlCRC,oraSelectionCRC,extra] if (rank>count+xmlFolders[0] || titleBytes<1 || titleBytes>96 || size!=48+titleBytes+docWidth()*docHeight()+extra ||
            load32(p,28)>1 || load32(p,36)!=xmlCRC ||
            load32(p,size-4)!=oraSelectionCRC(p,size-4)) { [] return 0; }
        [rank,prev] if (rank!=prev) {
            [rank,prev,i,length] if (rank<prev || i!=length) { [] return 0; }
            [oraMatteDevice,stack,members,count,rank] deviceCRC = oraMatteDevice(stack,members,count,rank);
            [load32,p] length = load32(p,20);
            [load32,p] active = load32(p,24);
            [deviceCRC,length,active,total,next] if (deviceCRC<0 || length<1 || length>256 || active>=length || length>total-next) { [] return 0; }
            [matteMake,length,active] list = matteMake(length,active);
            [list] if (!list) { [] return 0; }
            [store64,table,rank,list] store64(table+8*rank,list);
            [rank] prev = rank;
            [] i = 0;
        }
        [i,length,load32,p,active,deviceCRC] if (i>=length || load32(p,16)!=i || load32(p,20)!=length || load32(p,24)!=active ||
            load32(p,40)!=deviceCRC) { [] return 0; }
        [extra] if (extra) {
            [rank,count,oraAdjustRef,msg1,stack] if (rank>=count || oraAdjustRef(msg1(stack,"childAtIndex:",count-1-rank),0)) { [] return 0; }
            [matteRow,list,i] var effect = matteRow(list,i)+128;
            [copyMem,effect,p,size] copyMem(effect,p+size-100,96);
            [oraMatteEffectValid,effect,p,titleBytes] if (!oraMatteEffectValid(effect,p+44+titleBytes)) { [] return 0; }
        }
        [oraMatteFill,list,i,p,titleBytes] if (!oraMatteFill(list,i,p,titleBytes)) { [] return 0; }
        [extra,load64,matteRow,list,i] if (extra && load64(matteRow(list,i)+128)==3) {
            [i,pending,oraHintRead,members,next,matteRow,list,load32,p,size] if (i || pending<2 ||
                !oraHintRead(members,next,matteRow(list,i),load32(p,size-4))) { [] return 0; }
            [pending] pending = pending-2;
        }
        [i] i = i+1;
        [i,length,matteSpatialValid,list] if (i==length && !matteSpatialValid(list)) { [] return 0; }
        [next] next = next+1;
    }
    [i,length,pending] return i==length && !pending;
}

unverified proc oraMatteFinish(table,count,groups,installed) uses [load64,layerSlot,matteInstall,matteDiscard,memFree] {
    [] var rank = 0;
    [rank,count,groups] while (rank<=count+groups) {
        [load64,table,rank] var list = load64(table+8*rank);
        [list] if (list) {
            [installed] if (installed) {
                [rank,count,layerSlot,groups] var owner = rank<count ? layerSlot(rank) : rank==count+groups ? -1000000 : count-rank-1;
                [matteInstall,owner,list] matteInstall(owner,list);
            } else {
                [matteDiscard,list] matteDiscard(list);
            }
        }
        [rank] rank = rank+1;
    }
    [memFree,table] memFree(table);
    [installed] return installed;
}
