unverified proc testHistory() uses [cocoaInit,msg,host,classOf,graphicsInit,paintInit,controlInit,testHistoryMixed,testHistoryBudget,testHistoryPanel,num,put] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [testHistoryMixed] var error = testHistoryMixed();
    [error] if (!error) { [testHistoryBudget] error = testHistoryBudget(); }
    [error] if (!error) { [testHistoryPanel] error = testHistoryPanel(); }
    [msg,pool] msg(pool,"drain");
    [error] if (error) {
        [put] put("history failure ");
        [num,error] num(error);
        [put] put("\n");
    } else {
        [put] put("Configurable history, mixed edits, wraparound, budget, shared masks, branches and preferences OK\n");
    }
    [error] return error ? 1 : 0;
}
