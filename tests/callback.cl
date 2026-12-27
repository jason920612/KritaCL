// An isolated NSObject stands in for the delegate. This sends Objective-C
// messages locally, without launching NSApp, registering a bundle, or
// reading the synthetic paths on disk.
unverified proc testOpenURLs() uses [abiCall,symbol,classOf,utf,initURLQueue,pendingURLs,queuedURL,msg,msg1,msg2,ns,darwinIntrinsics,abiActionPtr] {
    [abiCall,symbol,classOf,utf] var cls = abiCall(symbol("objc_allocateClassPair"),
        classOf("NSObject"),utf("KritaCLURLProbe"),0,0,0,0,0);
    [initURLQueue,cls,pendingURLs,queuedURL] if (!initURLQueue(cls) || initURLQueue(cls) ||
        pendingURLs() || queuedURL()) { [] return 4; }
    [abiCall,symbol,cls] abiCall(symbol("objc_registerClassPair"),cls,0,0,0,0,0,0);
    [msg,cls] var delegate = msg(cls,"new");
    [msg,classOf] var nested = msg(classOf("NSAutoreleasePool"),"new");
    [classOf] var array = classOf("NSArray");
    [msg1,classOf,ns] var first = msg1(classOf("NSURL"),"fileURLWithPath:",ns("/synthetic/繪圖 1.ora"));
    [msg1,classOf,ns] var last = msg1(classOf("NSURL"),"fileURLWithPath:",ns("/synthetic/2.kra"));
    [msg1,classOf,ns] var remote = msg1(classOf("NSURL"),"URLWithString:",ns("https://example.invalid/file.svg"));
    [msg1,classOf,ns] var share = msg1(classOf("NSURL"),"URLWithString:",ns("file://example.invalid/file.svg"));
    [msg,classOf] var many = msg(classOf("NSMutableArray"),"array");
    [msg1,many,first] msg1(many,"addObject:",first);
    [msg1,many,last] msg1(many,"addObject:",last);
    [] var method = "application:openURLs:";
    [msg2,delegate,method] msg2(delegate,method,delegate,0);
    [msg2,delegate,method,msg1,array,first] msg2(delegate,method,delegate,msg1(array,"arrayWithObject:",first));
    [darwinIntrinsics,pendingURLs] if (darwinIntrinsics[3]!=22 || darwinIntrinsics[4]!=33 || pendingURLs()!=1) { [] return 5; }
    [abiCall,abiActionPtr] abiCall(abiActionPtr(),1,44,55,0,0,0,0);
    [msg2,delegate,method,many] msg2(delegate,method,delegate,many);
    [msg2,delegate,method,msg1,array,remote] msg2(delegate,method,delegate,msg1(array,"arrayWithObject:",remote));
    [msg2,delegate,method,msg1,array,share] msg2(delegate,method,delegate,msg1(array,"arrayWithObject:",share));
    [msg2,delegate,method,msg,array] msg2(delegate,method,delegate,msg(array,"array"));
    [msg2,delegate,method,msg1,array,ns] msg2(delegate,method,delegate,msg1(array,"arrayWithObject:",ns("not a URL")));
    [msg2,delegate,method,msg1,array,last] msg2(delegate,method,delegate,msg1(array,"arrayWithObject:",last));
    [msg,nested] msg(nested,"drain");
    [darwinIntrinsics,pendingURLs] if (darwinIntrinsics[3]!=44 || darwinIntrinsics[4]!=55 || pendingURLs()!=7) { [] return 6; }
    [queuedURL] var a = queuedURL();
    [a,msg1,msg,ns] if (a<=0 || !msg1(msg(a,"path"),"isEqualToString:",ns("/synthetic/繪圖 1.ora"))) { [] return 7; }
    [] var i = 0;
    [i] while (i<5) {
        [queuedURL] if (queuedURL()!= -1) { [i] return 8+i; }
        [i] i = i+1;
    }
    [queuedURL] var b = queuedURL();
    [b,msg1,msg,ns,pendingURLs,queuedURL] if (b<=0 || !msg1(msg(b,"path"),"isEqualToString:",ns("/synthetic/2.kra")) ||
        pendingURLs() || queuedURL()) { [] return 13; }
    [msg,delegate] msg(delegate,"release");
    [] return 0;
}

// Invoke a compiler-generated IMP through the same native calling
// convention as a control, checking both saved lanes and the return.
unverified proc main() uses [abiActionPtr,abiCall,darwinIntrinsics,abiPressure,cocoaInit,msg,msgV,vec,classOf,sel,cocoa,put,testOpenURLs] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [abiCall,abiActionPtr] var response = abiCall(abiActionPtr(),1,22,33,0,0,0,0);
    [response,darwinIntrinsics] if (response || darwinIntrinsics[3]!=22 || darwinIntrinsics[4]!=33) { [] return 2; }
    [msgV,classOf,vec] var value = msgV(classOf("NSNumber"),"numberWithDouble:",0,0,0,0,vec(1,0,0,0));
    [abiPressure,cocoa,value,sel] if (abiPressure(cocoa[0],value,sel("floatValue"))!=256) { [] return 3; }
    [testOpenURLs] var result = testOpenURLs();
    [msg,pool] msg(pool,"drain");
    [result] if (result) { [result] return result; }
    [put] put("Action mailbox, native URL queue and float ABI OK\n");
    [] return 0;
}
