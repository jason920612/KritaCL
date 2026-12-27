unverified proc testPath() uses [cocoaInit,msg,host,classOf,graphicsInit,paintInit,controlInit,pathModelTest,pathRenderTest,pathSVGTest,pathInputTest,vectorOrderTest,num,put] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [pathModelTest] var error = pathModelTest();
    [error] if (!error) { [pathRenderTest] error = pathRenderTest(); }
    [error] if (!error) { [pathSVGTest] error = pathSVGTest(); }
    [error] if (!error) { [vectorOrderTest] error = vectorOrderTest(); }
    [error] if (!error) { [pathInputTest] error = pathInputTest(); }
    [msg,pool] msg(pool,"drain");
    [error] if (error) {
        [put] put("Curve failure ");
        [num,error] num(error);
        [put] put("\n");
    } else {
        [put] put("Cubic paths, native rendering, hit tests, SVG, ORA, recovery, undo, objects and pen input OK\n");
    }
    [error] return error;
}
