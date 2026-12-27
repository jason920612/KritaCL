// A tile is immutable from gather until retirement. Only a drawing
// window is mutable. A file-backed tile therefore works in exactly the
// same readers as a heap tile, including masks and the native compositor.
// The VM view is read-only. Never publish an address past a successful
// full write, and never recycle it until its only owner releases it.
//
// Current store, copied directory, RAM and disk limits in MiB, transfers
// in/out, last failure, staged document store, one transfer buffer.
buffer swapState[9];

unverified proc swapRamMiB() uses [swapState] { [swapState] return swapState[2] ? swapState[2] : 256; }
unverified proc swapDiskMiB() uses [swapState] { [swapState] return swapState[3]; }
unverified proc swapFolder() uses [swapState] { [swapState] return swapState[1]; }
unverified proc swapRead() uses [swapState] { [swapState] return swapState[4]; }
unverified proc swapWritten() uses [swapState] { [swapState] return swapState[5]; }
unverified proc swapError() uses [swapState] { [swapState] return swapState[6]; }
unverified proc swapTakeError() uses [swapState] {
    [swapState] var code = swapState[6];
    [swapState] swapState[6] = 0;
    [code] return code;
}
unverified proc swapReject(code) uses [swapState] {
    [swapState,code] swapState[6] = code;
    [] return 0;
}

// Byte offsets: handle, mapped base, capacity (tiles), occupied slots,
// high water, first recycled slot + 1, then checksums or free links.
// The mapping reserves address space only. The file grows on demand.
// Its unlinked descriptor and this mapping have one document lifetime.
unverified proc swapOpenStore(mib,folder) uses [memAlloc,memFree,swapReject,swapFileOpen,swapFileClose,abiCall,symbol,store64,swapState] {
    [mib] if (!mib) { [] return 0; }
    [swapState] if (!swapState[8]) { [swapState,memAlloc] swapState[8] = memAlloc(16384); }
    [swapState] if (!swapState[8]) { [swapReject] return swapReject(1); }
    [memAlloc,mib] var s = memAlloc(48+512*mib);
    [s] if (!s) { [swapReject] return swapReject(1); }
    [swapFileOpen,folder] var handle = swapFileOpen(folder);
    [handle] if (!handle) { [memFree,s] memFree(s); [swapReject] return swapReject(2); }
    [abiCall,symbol,mib,handle] var base = abiCall(symbol("mmap"),0,mib*1048576,1,1,handle-1,0,0);
    [base] if (base<=0) {
        [swapFileClose,handle] swapFileClose(handle);
        [memFree,s] memFree(s);
        [swapReject] return swapReject(2);
    }
    [store64,s,handle] store64(s,handle);
    [store64,s,base] store64(s+8,base);
    [store64,s,mib] store64(s+16,64*mib);
    [s] return s;
}

unverified proc swapCloseStore(s) uses [abiCall,symbol,load64,swapFileClose,memFree] {
    [s] if (!s) { [] return 1; }
    [abiCall,symbol,load64,s] abiCall(symbol("munmap"),load64(s+8),load64(s+16)*16384,0,0,0,0,0);
    [swapFileClose,load64,s] swapFileClose(load64(s));
    [memFree,s] memFree(s);
    [] return 1;
}

unverified proc swapDiskTiles() uses [swapState,load64] {
    [swapState,load64] return swapState[0] ? load64(swapState[0]+24) : 0;
}

unverified proc swapMapped(s,ptr) uses [load64] {
    [s,ptr] if (!s || ptr<=0) { [] return 0; }
    [ptr,load64,s] var offset = ptr-load64(s+8);
    [offset,load64,s] return offset>=0 && offset<16384*load64(s+16);
}

unverified proc swapWriteBlock(s,ptr) uses [load64,store64,swapFilePut,swapReject,swapState] {
    [s,ptr] if (!s || ptr<=0) { [swapReject] return swapReject(3); }
    [load64,s] var link = load64(s+40);
    [link,load64,s] var index = link ? link-1 : load64(s+32);
    [index,load64,s] if (index>=load64(s+16)) { [swapReject] return swapReject(3); }
    [swapFilePut,load64,s,index,ptr] var crc = swapFilePut(load64(s),index,ptr);
    [crc] if (!crc) { [swapReject] return swapReject(3); }
    [s,index] var entry = s+48+8*index;
    [link] if (link) { [store64,s,load64,entry] store64(s+40,0-load64(entry)); }
    else { [store64,s,index] store64(s+32,index+1); }
    [store64,entry,crc] store64(entry,crc);
    [store64,s,load64] store64(s+24,load64(s+24)+1);
    [swapState] swapState[5] = swapState[5]+1;
    [load64,s,index] return load64(s+8)+index*16384;
}

// Read into a private destination before promotion or a change of
// ownership. A short read, stale slot or checksum failure is an error.
unverified proc swapReadBlock(s,ptr,dst) uses [load64,swapFileGet,swapReject,swapState] {
    [ptr,load64,s] var index = (ptr-load64(s+8))/16384;
    [index,load64,s,swapFileGet,dst] if (index<0 || index>=load64(s+32) ||
        !swapFileGet(load64(s),index,dst,load64(s+48+index*8))) { [swapReject] return swapReject(4); }
    [swapState] swapState[4] = swapState[4]+1;
    [] return 1;
}

unverified proc swapDrop(s,ptr) uses [swapMapped,memFree,load64,store64,swapFileTrim] {
    [ptr] if (ptr<=0) { [] return 0; }
    [swapMapped,s,ptr] if (!swapMapped(s,ptr)) { [memFree,ptr] memFree(ptr); [] return 1; }
    [ptr,load64,s] var index = (ptr-load64(s+8))/16384;
    [s,index] var entry = s+48+index*8;
    [load64,entry] if (load64(entry)<=0) { [] return 0; }
    [store64,entry,load64,s] store64(entry,0-load64(s+40));
    [store64,s,index] store64(s+40,index+1);
    [store64,s,load64] store64(s+24,load64(s+24)-1);
    [load64,s] if (!load64(s+24)) {
        [store64,s] store64(s+40,0);
        [store64,s] store64(s+32,0);
        [swapFileTrim,load64,s] swapFileTrim(load64(s),0);
    }
    [] return 1;
}

unverified proc swapRelease(ptr) uses [swapDrop,swapState,memFree] {
    [swapState] if (!swapState[0]) { [memFree,ptr] memFree(ptr); [] return 1; }
    [swapDrop,swapState,ptr] return swapDrop(swapState[0],ptr);
}

// Only at process shutdown, after the window has stopped drawing.
unverified proc swapShutdown() uses [swapState,swapCloseStore,memFree] {
    [swapCloseStore,swapState] swapCloseStore(swapState[0]);
    [swapCloseStore,swapState] swapCloseStore(swapState[7]);
    [memFree,swapState] memFree(swapState[1]);
    [memFree,swapState] memFree(swapState[8]);
    [] var i = 0;
    [i] while (i<9) { [swapState,i] swapState[i] = 0; [i] i = i+1; }
    [] return 1;
}
