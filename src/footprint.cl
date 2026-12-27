// Darwin TASK_VM_INFO revision 1. The output count is in 32-bit words.
// Physical footprint includes the process's other allocations and can
// differ from resident bytes, e.g. when macOS compresses unused pages.
unverified proc tileProcessBytes(footprint) uses [memAlloc,store32,load32,load64,symbol,abiCall,memFree] {
    [memAlloc] var info = memAlloc(160);
    [info] if (!info) { [] return 0; }
    [store32,info] store32(info,152,38);
    [load32,symbol] var task = load32(symbol("mach_task_self_"),0);
    [abiCall,symbol,task,info,load32] if (abiCall(symbol("task_info"),task,22,info,info+152,0,0,0) ||
        load32(info,152)<38) { [memFree,info] memFree(info); [] return 0; }
    [load64,info,footprint] var bytes = load64(info+(footprint ? 144 : 16));
    [memFree,info] memFree(info);
    [bytes] return bytes;
}
