unverified proc testSpecial() uses [cocoaInit,msg,classOf,host,graphicsInit,paintInit,controlInit,checkCloneBrush,checkNormalBrush,checkLocalBrush,checkSpecialStroke,checkSpecialPanel,put,num,checkCloneGesture,checkSpecialFence] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [checkCloneBrush] var result = checkCloneBrush();
    [result] if (!result) { [checkNormalBrush] result = checkNormalBrush(); }
    [result] if (!result) { [checkLocalBrush] result = checkLocalBrush(); }
    [result] if (!result) { [checkSpecialStroke] result = checkSpecialStroke(); }
    [result] if (!result) { [checkSpecialPanel] result = checkSpecialPanel(); }
    [result] if (!result) { [checkCloneGesture] result = checkCloneGesture(); }
    [result] if (!result) { [checkSpecialFence] result = checkSpecialFence(); }
    [msg,pool] msg(pool,"drain");
    [result] if (result) { [put] put("Special brush failure "); [num,result] num(result); [put] put("\n"); [] return 1; }
    [put] put("Clone, push, magnify, blur, tangent normals, selection, undo and brush panel OK\n");
    [] return 0;
}
