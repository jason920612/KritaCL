unverified proc testRamp() uses [cocoaInit,msg,host,classOf,graphicsInit,paintInit,controlInit,testRampMath,testRampBank,testRampPainting,testRampInput,num,put] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [testRampMath] var error = testRampMath();
    [error] if (!error) { [testRampBank] error = testRampBank(); }
    [error] if (!error) { [testRampPainting] error = testRampPainting(); }
    [error] if (!error) { [testRampInput] error = testRampInput(); }
    [msg,pool] msg(pool,"drain");
    [error] if (error) {
        [put] put("ramp failure ");
        [num,error] num(error);
        [put] put("\n");
    } else {
        [put] put("Gradient sampling, presets, favorites, painting, editing, preview and undo OK\n");
    }
    [error] return error ? 1 : 0;
}
