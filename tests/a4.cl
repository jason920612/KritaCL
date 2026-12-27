unverified proc testA4() uses [cocoaInit,msg,host,classOf,graphicsInit,paintInit,controlInit,testA4Res,testA4ORA,testA4KRA,testUHD,num,put] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [testA4Res] var error = testA4Res();
    [error] if (!error) { [testA4ORA] error = testA4ORA(); }
    [error] if (!error) { [testA4KRA] error = testA4KRA(); }
    [error] if (!error) { [testUHD] error = testUHD(); }
    [msg,pool] msg(pool,"drain");
    [error] if (error) {
        [put] put("a4 failure ");
        [num,error] num(error);
        [put] put("\n");
    } else {
        [put] put("A4 at 300 ppi, layered KRA, ORA, masks, rollback, 4K, A3 and 8K corners OK\n");
    }
    [error] return error ? 1 : 0;
}

// Run one canvas per process so Darwin reports a separate peak for each.
unverified proc benchLargeCanvas() uses [nargs,cocoaInit,msg,classOf,host,graphicsInit,paintInit,controlInit,arg,testLargeSize,put,num] {
    [nargs,cocoaInit] if (nargs()!=2 || !cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [arg,testLargeSize] var error = arg(1)=="--4k" ? testLargeSize(3840,2160) :
        arg(1)=="--a3" ? testLargeSize(3508,4961) :
        arg(1)=="--8k" ? testLargeSize(7680,4320) : 3;
    [msg,pool] msg(pool,"drain");
    [error] if (error) {
        [put] put("Large canvas failure ");
        [num,error] num(error);
        [put] put("\n");
        [] return 1;
    }
    [put] put("Corner pixels, transforms, ORA and PNG OK\n");
    [] return 0;
}
