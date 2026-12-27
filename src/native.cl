// Codelang's raw / Darwin boundary. Stock clself leaves the two entry
// pointers zero so callers can report an unsupported compiler cleanly.
buffer darwinIntrinsics[8];
unverified proc abiActionPtr() uses [] { [] return 0; }
unverified proc abiURLPtr() uses [] { [] return 0; }
unverified proc abiPressure(fnPtr,a,b) uses [] { [] return 0; }
unverified proc abiScaled0(fnPtr,a,b,scale) uses [] { [] return 0; }
unverified proc abiScaled1(fnPtr,a,b,scale) uses [] { [] return 0; }
unverified proc abiOpenPtr() uses [] { [] return 0; }
unverified proc abiSymPtr() uses [] { [] return 0; }
unverified proc abiCall(fnPtr,a,b,c,d,e,f,g) uses [] { [] return 0; }
unverified proc abiCurve(fnPtr,ctx,cx1,cy1,cx2,cy2,x,y) uses [] { [] return 0; }
unverified proc abiVec(fnPtr,a,b,c,d,e,f,vector) uses [] { [] return 0; }
unverified proc abiD0(fnPtr,a,b) uses [] { [] return 0; }
unverified proc abiD1(fnPtr,a,b) uses [] { [] return 0; }
unverified proc abiD2(fnPtr,a,b) uses [] { [] return 0; }
unverified proc abiD3(fnPtr,a,b) uses [] { [] return 0; }
unverified proc utf(text) uses [] { [] return 0; }
unverified proc load64(p) uses [] { [] return 0; }
unverified proc store64(p,v) uses [] { [] return 0; }
unverified proc load32(p,offset) uses [] { [] return 0; }
unverified proc store32(p,offset,v) uses [] { [] return 0; }

unverified proc library(path) uses [abiCall,abiOpenPtr,utf] {
    [abiCall,abiOpenPtr,utf,path] return abiCall(abiOpenPtr(),utf(path),10,0,0,0,0,0);
}
unverified proc symbol(name) uses [abiCall,abiSymPtr,utf,failAt] {
    [abiCall,abiSymPtr,utf,name] var addr = abiCall(abiSymPtr(),-2,utf(name),0,0,0,0,0);
    [addr] if (!addr) { [failAt,name] return failAt(0,"missing native symbol",name); }
    [addr] return addr;
}
unverified proc nativeInit() uses [darwinIntrinsics,abiOpenPtr,abiSymPtr,symbol,warn] {
    [abiOpenPtr,abiSymPtr] if (!abiOpenPtr() || !abiSymPtr()) {
        [warn] warn("KritaCL needs the Codelang Darwin overlay. See README.\n");
        [] return 0;
    }
    [darwinIntrinsics,symbol] darwinIntrinsics[0] = symbol("calloc");
    [darwinIntrinsics,symbol] darwinIntrinsics[1] = symbol("memcpy");
    [darwinIntrinsics,symbol] darwinIntrinsics[2] = symbol("free");
    [] return 1;
}
unverified proc memAlloc(bytes) uses [abiCall,darwinIntrinsics] {
    [abiCall,darwinIntrinsics,bytes] return abiCall(darwinIntrinsics[0],1,bytes,0,0,0,0,0);
}
unverified proc copyMem(dst,src,bytes) uses [abiCall,darwinIntrinsics] {
    [abiCall,darwinIntrinsics,dst,src,bytes] return abiCall(darwinIntrinsics[1],dst,src,bytes,0,0,0,0);
}
unverified proc memFree(p) uses [abiCall,darwinIntrinsics] {
    [abiCall,darwinIntrinsics,p] return abiCall(darwinIntrinsics[2],p,0,0,0,0,0,0);
}
