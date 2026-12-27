// Exercise the Darwin ABI directly. In particular, comparing a failed
// mkostemp result only against a signed negative would miss this case.
unverified proc testSwapDirectory() uses [memAlloc,memFree,abiCall,symbol,utf,swapFileOpen,swapFileClose] {
    [memAlloc] var path = memAlloc(1100);
    [path] if (!path) { [] return 0; }
    [abiCall,symbol,path,utf] abiCall(symbol("strcpy"),path,utf("/tmp/KritaCL test.XXXXXX"),0,0,0,0,0);
    [abiCall,symbol,path] if (!abiCall(symbol("mkdtemp"),path,0,0,0,0,0,0)) {
        [memFree,path] memFree(path);
        [] return 0;
    }
    [swapFileOpen,path] var file = swapFileOpen(path);
    // No directory entry should remain, even while the handle is live.
    [abiCall,symbol,path] var removed = !abiCall(symbol("rmdir"),path,0,0,0,0,0,0);
    [file,abiCall,symbol] var private = file && abiCall(symbol("fcntl"),file-1,1,0,0,0,0,0)==1;
    [swapFileClose,file] var closed = swapFileClose(file);
    [swapFileOpen,path] var missing = swapFileOpen(path);
    [abiCall,symbol,path] abiCall(symbol("memset"),path,97,1099,0,0,0,0);
    [swapFileOpen,path] var longPath = swapFileOpen(path);
    [memFree,path] memFree(path);
    [swapFileOpen,utf] var invalid = swapFileOpen(utf("/dev/null"));
    [missing] if (missing) { [swapFileClose,missing] swapFileClose(missing); }
    [longPath] if (longPath) { [swapFileClose,longPath] swapFileClose(longPath); }
    [invalid] if (invalid) { [swapFileClose,invalid] swapFileClose(invalid); }
    [removed,private,closed,missing,longPath,invalid] return removed && private && closed &&
        !missing && !longPath && !invalid;
}

unverified proc testSwapSlots(file,src,dst) uses [swapFilePut,swapFileGet,swapFileTrim,swapFileFail,store64,abiCall,symbol] {
    [file,src,dst,swapFilePut,swapFileGet,swapFileTrim] if (swapFilePut(0,0,src) ||
        swapFilePut(file,-1,src) || swapFilePut(file,1048576,src) || swapFilePut(file,1,0) ||
        swapFileGet(file,0,dst,0) || swapFileGet(file,0,dst,1) ||
        swapFileTrim(file,-1) || swapFileTrim(file,1048577)) { [] return 0; }
    [swapFilePut,file,src] var blank = swapFilePut(file,0,src);
    [store64,src] store64(src,7193892123);
    [store64,src] store64(src+16376,542467164);
    // A sparse write to the last legal slot exercises a 64-bit offset.
    [swapFilePut,file,src] var edge = swapFilePut(file,1048575,src);
    [blank,edge,swapFileGet,file,dst,abiCall,symbol,src] if (!blank || !edge || edge==blank ||
        abiCall(symbol("lseek"),file-1,0,2,0,0,0,0)!=16384*1048576 ||
        !swapFileGet(file,1048575,dst,edge) || abiCall(symbol("memcmp"),src,dst,16384,0,0,0,0) ||
        !swapFileGet(file,0,dst,blank)) { [] return 0; }
    [swapFileTrim,file,swapFileGet,dst,edge,blank] if (!swapFileTrim(file,1) ||
        swapFileGet(file,1048575,dst,edge) || !swapFileGet(file,0,dst,blank)) { [] return 0; }
    // Rewrite an existing slot, damage the middle, then truncate it.
    [swapFilePut,file,src,edge] if (swapFilePut(file,0,src)!=edge) { [] return 0; }
    [abiCall,symbol,file,src,swapFileGet,dst,edge,swapFilePut] if (
        abiCall(symbol("pwrite"),file-1,src,8,8192,0,0,0)!=8 || swapFileGet(file,0,dst,edge) ||
        swapFilePut(file,0,src)!=edge || abiCall(symbol("ftruncate"),file-1,8192,0,0,0,0,0) ||
        swapFileGet(file,0,dst,edge)) { [] return 0; }
    // The second transfer in each direction fails exactly once. The
    // first and third slots must survive both failed calls.
    [swapFileFail] swapFileFail(2,2);
    [swapFilePut,swapFileGet,file,src,dst,edge] if (
        swapFilePut(file,0,src)!=edge || swapFilePut(file,1,src) || swapFilePut(file,2,src)!=edge ||
        !swapFileGet(file,2,dst,edge) || swapFileGet(file,0,dst,edge) || !swapFileGet(file,0,dst,edge)) { [] return 0; }
    [] var i = 0;
    [i] while (i<32) {
        [store64,src,i] store64(src+8*i,i+1);
        [swapFilePut,file,src] var check = swapFilePut(file,1,src);
        [swapFileGet,file,dst,check,abiCall,symbol,src] if (!swapFileGet(file,1,dst,check) ||
            abiCall(symbol("memcmp"),src,dst,16384,0,0,0,0)) { [] return 0; }
        [i] i = i+1;
    }
    [swapFileTrim,file,swapFileGet,dst,edge] return swapFileTrim(file,0) && !swapFileGet(file,0,dst,edge);
}

// A real descriptor opened read-only forces pwrite to return an error.
unverified proc testSwapReadOnly(src) uses [abiCall,symbol,utf,swapFilePut,swapFileClose] {
    [abiCall,symbol,utf] var fd = abiCall(symbol("open"),utf("/dev/null"),0,0,0,0,0,0);
    [fd] if (fd<0 || fd>2147483647) { [] return 0; }
    [swapFilePut,fd,src] var wrote = swapFilePut(fd+1,0,src);
    [swapFileClose,fd,wrote] return swapFileClose(fd+1) && !wrote;
}

unverified proc testSwapFile() uses [testSwapDirectory,swapFileOpen,swapFileFail,memAlloc,testSwapSlots,testSwapReadOnly,memFree,swapFileClose] {
    [testSwapDirectory] if (!testSwapDirectory()) { [] return 0; }
    [swapFileOpen] var file = swapFileOpen(0);
    [file] if (!file) { [] return 0; }
    [memAlloc] var pair = memAlloc(32768);
    [swapFileFail] swapFileFail(0,0);
    [pair,testSwapSlots,file,testSwapReadOnly] var ok = pair &&
        testSwapSlots(file,pair,pair+16384) && testSwapReadOnly(pair);
    [swapFileFail] swapFileFail(0,0);
    [memFree,pair] memFree(pair);
    [swapFileClose,file,ok] return swapFileClose(file) && ok;
}
