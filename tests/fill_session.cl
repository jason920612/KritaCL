unverified proc testFillPanel() uses [cocoaInit,graphicsInit,msg,classOf,host,checkFillPanel,put,num] {
    [cocoaInit,graphicsInit] if (!cocoaInit() || !graphicsInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [checkFillPanel] var result = checkFillPanel();
    [put] put("fill panel "); [num,result] num(result); [put] put("\n");
    [msg,pool] msg(pool,"drain");
    [result] return result;
}
