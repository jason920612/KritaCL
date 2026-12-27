unverified proc probe() uses [nativeInit,memAlloc,copyMem,store32,load32,store64,load64,memFree,put] {
    [nativeInit] if (!nativeInit()) { [] return 1; }
    [memAlloc] var m = memAlloc(32);
    [m] if (!m) { [] return 2; }
    [store32,m] store32(m,4,4294967295);
    [copyMem,m] copyMem(m+8,m,8);
    [store64,m] store64(m+16,9876543210);
    [load32,load64,m] if (load32(m,12)!=4294967295 || load32(m,8)!=0 || load64(m+16)!=9876543210) { [] return 3; }
    [memFree,m] memFree(m);
    [put] put("Darwin ABI OK\n");
    [] return 0;
}
