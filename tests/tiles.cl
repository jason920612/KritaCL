unverified proc testTiles() uses [cocoaInit,msg,host,classOf,graphicsInit,paintInit,controlInit,testTileCompare,testTileRetry,testTileReuse,testTileFailure,testMemoryReport,num,put] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [testTileCompare] var error = testTileCompare();
    [error] if (!error) { [testTileRetry] error = testTileRetry(); }
    [error] if (!error) { [testTileReuse] error = testTileReuse(); }
    [error] if (!error) { [testTileFailure] error = testTileFailure(); }
    [error] if (!error) { [testMemoryReport] error = testMemoryReport(); }
    [msg,pool] msg(pool,"drain");
    [error] if (error) {
        [put] put("tiles failure ");
        [num,error] num(error);
        [put] put("\n");
    } else {
        [put] put("Sparse layer and undo storage, v0.30 pixel parity, alias reuse, rollback and retry OK\n");
    }
    [error] return error ? 1 : 0;
}
