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
        [put] put("A4 at 300 ppi, layered KRA, ORA, masks, rollback and UHD corners OK\n");
    }
    [error] return error ? 1 : 0;
}
