unverified proc testEffects() uses [cocoaInit,msg,classOf,graphicsInit,paintInit,controlInit,checkWatercolor,checkParticle,checkCustom,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [checkWatercolor] var status = checkWatercolor();
    [status] if (!status) { [checkParticle] status = checkParticle(); }
    [status] if (!status) { [checkCustom] status = checkCustom(); }
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("Watercolor, particle dynamics, Codelang brush contracts and settings OK\n"); }
    else { [put] put("Effect test failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}
