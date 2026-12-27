// File and fill layers store pixels in the normal tile directory. Keep
// only immutable source descriptors in this pool. Word 221 holds the node
// for kinds 2/3 and a slot number for kind 1, never a shared pointer.
buffer sourcePool[2];

unverified proc linkedDrop(ref) uses [msg,load64,memFree] {
    [ref] if (ref<=0) { [] return 0; }
    [msg,load64,ref] msg(load64(ref),"release");
    [load64,ref] if (load64(ref+8)) { [memFree,load64,ref] memFree(load64(ref+8)); }
    [memFree,ref] memFree(ref);
    [] return 1;
}
unverified proc linkedPixels(ref) uses [load64] {
    [ref,load64] return ref>0 ? load64(ref+8) : 0;
}

unverified proc sourceNew(kind,spec) uses [memAlloc,store64,linkedPixels] {
    [kind,spec,linkedPixels] if ((kind!=2 && kind!=3) || spec<=0 || (kind==2 && linkedPixels(spec))) { [] return 0; }
    [memAlloc] var node = memAlloc(48);
    [node] if (!node) { [] return 0; }
    [store64,node] store64(node,0);
    [store64,node] store64(node+8,0);
    [store64,node,kind] store64(node+16,kind);
    [store64,node,spec] store64(node+24,spec);
    [store64,node] store64(node+32,0);
    [store64,node] store64(node+40,0);
    [node] return node;
}
unverified proc sourceDrop(node) uses [load64,memFree,linkedDrop] {
    [node] if (!node) { [] return 0; }
    [load64,node] var spec = load64(node+24);
    [load64,node] if (load64(node+16)==2) { [linkedDrop,spec] linkedDrop(spec); }
    else { [memFree,spec] memFree(spec); }
    [load64,node] if (load64(node+40)) { [memFree,load64,node] memFree(load64(node+40)); }
    [memFree,node] memFree(node);
    [] return 1;
}
unverified proc sourceRegister(node) uses [store64,sourcePool] {
    [store64,node,sourcePool] store64(node,sourcePool[0]);
    [sourcePool,node] sourcePool[0] = node;
    [sourcePool] sourcePool[1] = sourcePool[1]+1;
    [] return 1;
}
unverified proc sourceSpec(p,kind) uses [layerCapacity,recordWord,load64] {
    [p,layerCapacity,kind,recordWord] if (p<0 || p>=layerCapacity() || (kind!=2 && kind!=3) || recordWord(224*p+220)!=kind) { [] return 0; }
    [recordWord,p] var node = recordWord(224*p+221);
    [node,load64,kind] return node && load64(node+16)==kind ? load64(node+24) : 0;
}
// The live document is visited first. Charge each shared descriptor once,
// including an upper bound on UTF-16 storage for local file names.
unverified proc sourceCost(record) uses [load64,historyEpoch,store64] {
    [load64,record] var kind = load64(record+1760);
    [kind] if (kind!=2 && kind!=3) { [] return 0; }
    [load64,record] var node = load64(record+1768);
    [node,load64,historyEpoch] if (!node || load64(node+8)==historyEpoch[0]) { [] return 0; }
    [store64,node,historyEpoch] store64(node+8,historyEpoch[0]);
    [kind,load64,node] return (kind==3 ? 256 : 2192)+load64(node+32);
}
unverified proc sourceSweep(reset) uses [sourcePool,load64,historyEpoch,sourceRegister,sourceDrop] {
    [sourcePool] var node = sourcePool[0];
    [sourcePool] sourcePool[0] = 0;
    [sourcePool] sourcePool[1] = 0;
    [node] while (node) {
        [load64,node] var next = load64(node);
        [reset,load64,node,historyEpoch] if (!reset && load64(node+8)==historyEpoch[0]) { [sourceRegister,node] sourceRegister(node); }
        else { [sourceDrop,node] sourceDrop(node); }
        [next] node = next;
    }
    [] return 1;
}

// A source may need several exact raster operations after a refresh.
// The immutable node owns a byte count at +32 and a pointer at +40.
// Data layout: original width and height, then (width, height, op, param)
// per operation. All fields are little-endian u32. Zero bytes denotes
// the unmodified document grid. No file name or pointer is serialized.
unverified proc sourceGeoBytes(node) uses [load64] {
    [node,load64] return node ? load64(node+32) : 0;
}
unverified proc sourceGeoData(node) uses [load64] {
    [node,load64] return node ? load64(node+40) : 0;
}
unverified proc sourceGeoValid(data,bytes,w,h) uses [validExtent,load32] {
    [validExtent,w,h] if (!validExtent(w,h)) { [] return 0; }
    [bytes] if (!bytes) { [] return 1; }
    [data,bytes] if (!data || bytes<24 || bytes>4104 || bytes%16!=8) { [] return 0; }
    [load32,data] var pw = load32(data,0);
    [load32,data] var ph = load32(data,4);
    [validExtent,pw,ph] if (!validExtent(pw,ph)) { [] return 0; }
    [] var at = 8;
    [at,bytes] while (at<bytes) {
        [load32,data,at] var nw = load32(data,at);
        [load32,data,at] var nh = load32(data,at+4);
        [load32,data,at] var op = load32(data,at+8);
        [load32,data,at] var param = load32(data,at+12);
        [validExtent,nw,nh,op,param] if (!validExtent(nw,nh) || op>7 || (op && param)) { [] return 0; }
        [op] if (!op) {
            [param] var dx = param/16384-8192;
            [param] var dy = param%16384-8192;
            [param,dx,pw,nw,dy,ph,nh] if (param>=268435456 || dx<= -pw || dx>=nw || dy<= -ph || dy>=nh ||
                (!dx && !dy && pw==nw && ph==nh)) { [] return 0; }
        }
        [op,pw,nw,ph,nh] if ((op==1 || op==2) && pw==nw && ph==nh) { [] return 0; }
        [op,pw,nh,ph,nw] if ((op==3 || op==4) && (pw!=nh || ph!=nw)) { [] return 0; }
        [op,pw,nw,ph,nh] if (op>=5 && (pw!=nw || ph!=nh)) { [] return 0; }
        [nw] pw = nw;
        [nh] ph = nh;
        [at] at = at+16;
    }
    [pw,w,ph,h] return pw==w && ph==h;
}
// Install only on a fresh, unpublished node. The caller owns data.
unverified proc sourceGeoSet(node,data,bytes,w,h) uses [sourceGeoBytes,sourceGeoData,sourceGeoValid,memAlloc,copyMem,store64] {
    [node,sourceGeoBytes,sourceGeoData,sourceGeoValid,data,bytes,w,h] if (!node || sourceGeoBytes(node) || sourceGeoData(node) || !sourceGeoValid(data,bytes,w,h)) { [] return 0; }
    [bytes] if (!bytes) { [] return 1; }
    [memAlloc,bytes] var copy = memAlloc(bytes);
    [copy] if (!copy) { [] return 0; }
    [copyMem,copy,data,bytes] copyMem(copy,data,bytes);
    [store64,node,bytes] store64(node+32,bytes);
    [store64,node,copy] store64(node+40,copy);
    [] return 1;
}
unverified proc sourceNodeAt(p) uses [layerCapacity,recordWord] {
    [p,layerCapacity] if (p<0 || p>=layerCapacity()) { [] return 0; }
    [recordWord,p] var kind = recordWord(224*p+220);
    [kind,recordWord,p] return kind==2 || kind==3 ? recordWord(224*p+221) : 0;
}
unverified proc sourceOriginalWidth(p) uses [sourceGeoData,sourceNodeAt,load32,docWidth] {
    [sourceGeoData,sourceNodeAt,p] var data = sourceGeoData(sourceNodeAt(p));
    [data,load32,docWidth] return data ? load32(data,0) : docWidth();
}
unverified proc sourceOriginalHeight(p) uses [sourceGeoData,sourceNodeAt,load32,docHeight] {
    [sourceGeoData,sourceNodeAt,p] var data = sourceGeoData(sourceNodeAt(p));
    [data,load32,docHeight] return data ? load32(data,4) : docHeight();
}
