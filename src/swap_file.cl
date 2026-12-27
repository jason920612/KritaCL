// A private, anonymous file per swap store. Handles are fd+1 so zero
// always means failure, even when mkostemp returns descriptor zero.
buffer swapFileFns[4];    // pwrite, pread, crc32, __error
buffer swapFileFault[2];  // one-shot write and read failures for tests

unverified proc swapFileInit() uses [swapFileFns,library,symbol] {
    [swapFileFns] if (swapFileFns[2]) { [] return 1; }
    [library] if (!library("/usr/lib/libz.1.dylib")) { [] return 0; }
    [swapFileFns,symbol] swapFileFns[0] = symbol("pwrite");
    [swapFileFns,symbol] swapFileFns[1] = symbol("pread");
    [swapFileFns,symbol] swapFileFns[3] = symbol("__error");
    [swapFileFns,symbol] swapFileFns[2] = symbol("crc32");
    [] return 1;
}

unverified proc swapFileClose(handle) uses [abiCall,symbol] {
    [handle,abiCall,symbol] return handle>0 && handle<=2147483648 &&
        !abiCall(symbol("close"),handle-1,0,0,0,0,0,0);
}

// The directory is a borrowed fileSystemRepresentation. An explicit
// directory must work as given. Never silently spill somewhere else.
unverified proc swapFileOpen(folder) uses [swapFileInit,abiCall,symbol,utf,memAlloc,copyMem,load32,memFree,swapFileClose] {
    [swapFileInit] if (!swapFileInit()) { [] return 0; }
    [folder] if (!folder) {
        [abiCall,symbol,utf] folder = abiCall(symbol("getenv"),utf("TMPDIR"),0,0,0,0,0,0);
        [folder,abiCall,symbol] if (!folder || !abiCall(symbol("strnlen"),folder,1,0,0,0,0,0)) {
            [utf] folder = utf("/tmp");
        }
    }
    [abiCall,symbol,folder] var n = abiCall(symbol("strnlen"),folder,1024,0,0,0,0,0);
    [n] if (!n || n>=1024) { [] return 0; }
    // Extra padding permits a word load at the final directory byte.
    [memAlloc] var path = memAlloc(1024+4);
    [path] if (!path) { [] return 0; }
    [copyMem,path,folder,n] copyMem(path,folder,n);
    [n,load32,path] if (load32(path,n-1)%256==47) { [n] n = n-1; }
    [abiCall,symbol,path,n,utf] var length = abiCall(symbol("strlcpy"),path+n,utf("/.KritaCL-swap.XXXXXX"),1024-n,0,0,0,0);
    [length,n] if (length>=1024-n) { [memFree,path] memFree(path); [] return 0; }
    // Darwin O_CLOEXEC is 0x01000000. The 32-bit int result -1 can
    // arrive zero-extended as 4294967295 across the ARM64 ABI.
    [abiCall,symbol,path] var fd = abiCall(symbol("mkostemp"),path,16777216,0,0,0,0,0);
    [fd] if (fd<0 || fd>2147483647) { [memFree,path] memFree(path); [] return 0; }
    [abiCall,symbol,path] var failed = abiCall(symbol("unlink"),path,0,0,0,0,0,0);
    [memFree,path] memFree(path);
    [failed] if (failed) { [swapFileClose,fd] swapFileClose(fd+1); [] return 0; }
    [fd] return fd+1;
}

unverified proc swapFileTrim(handle,slots) uses [abiCall,symbol] {
    [handle,slots,abiCall,symbol] return handle>0 && handle<=2147483648 && slots>=0 &&
        slots<=1048576 && !abiCall(symbol("ftruncate"),handle-1,slots*16384,0,0,0,0,0);
}

unverified proc swapFileFail(writeNth,readNth) uses [swapFileFault] {
    [swapFileFault,writeNth] swapFileFault[0] = writeNth>0 ? writeNth : 0;
    [swapFileFault,readNth] swapFileFault[1] = readNth>0 ? readNth : 0;
    [] return 1;
}

// Transfer only into an unpublished disk slot or RAM block. A short
// transfer may have changed part of that destination before failure.
unverified proc swapFileTransfer(handle,index,ptr,reading) uses [swapFileFault,swapFileFns,abiCall,load32] {
    [handle,index,ptr,swapFileFns] if (handle<=0 || handle>2147483648 ||
        index<0 || index>=1048576 || !ptr || !swapFileFns[2]) { [] return 0; }
    [swapFileFault,reading] if (swapFileFault[reading]) {
        [swapFileFault,reading] swapFileFault[reading] = swapFileFault[reading]-1;
        [swapFileFault,reading] if (!swapFileFault[reading]) { [] return 0; }
    }
    [] var done = 0;
    [done] while (done<16384) {
        [abiCall,swapFileFns,reading,handle,ptr,done,index] var n = abiCall(swapFileFns[reading],
            handle-1,ptr+done,16384-done,index*16384+done,0,0,0);
        [n,done] if (n>0 && n<=16384-done) { [done,n] done = done+n; }
        // Only EINTR is retryable. EOF in a supposedly full slot fails.
        else {
            [n,load32,abiCall,swapFileFns] if (n!= -1 ||
                load32(abiCall(swapFileFns[3],0,0,0,0,0,0,0),0)!=4) { [] return 0; }
        }
    }
    [abiCall,swapFileFns,ptr] return abiCall(swapFileFns[2],0,ptr,16384,0,0,0,0)+1;
}

// Every checksum, including CRC32 zero, is a nonzero 64-bit token.
unverified proc swapFilePut(handle,index,ptr) uses [swapFileTransfer] {
    [swapFileTransfer,handle,index,ptr] return swapFileTransfer(handle,index,ptr,0);
}
unverified proc swapFileGet(handle,index,ptr,check) uses [swapFileTransfer] {
    [check,swapFileTransfer,handle,index,ptr] return check>0 && check<=4294967296 &&
        swapFileTransfer(handle,index,ptr,1)==check;
}
