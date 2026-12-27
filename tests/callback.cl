// Invoke a compiler-generated IMP through the same native calling
// convention as a control, checking both saved lanes and the return.
unverified proc main() uses [abiActionPtr,abiCall,darwinIntrinsics,abiPressure,cocoaInit,msg,msgV,vec,classOf,sel,cocoa,put] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [abiCall,abiActionPtr] var response = abiCall(abiActionPtr(),1,22,33,0,0,0,0);
    [response,darwinIntrinsics] if (response || darwinIntrinsics[3]!=22 || darwinIntrinsics[4]!=33) { [] return 2; }
    [msgV,classOf,vec] var value = msgV(classOf("NSNumber"),"numberWithDouble:",0,0,0,0,vec(1,0,0,0));
    [abiPressure,cocoa,value,sel] if (abiPressure(cocoa[0],value,sel("floatValue"))!=256) { [] return 3; }
    [msg,pool] msg(pool,"drain");
    [put] put("Callback and float ABI OK\n");
    [] return 0;
}
