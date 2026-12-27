// Register the method before registering the delegate class. NSApp must
// have this delegate before finishLaunching to receive an initial open.
// AppKit calls it on the main thread. Each batch is retained by the queue,
// even across a nested save dialog or a drained event autorelease pool.
unverified proc initURLQueue(cls) uses [darwinIntrinsics,abiURLPtr,msg,classOf,abiCall,symbol,sel,utf,cocoa] {
    [abiURLPtr] var callback = abiURLPtr();
    [cls,callback,darwinIntrinsics,cocoa] if (!cls || !callback || darwinIntrinsics[5] || !cocoa[0]) { [] return 0; }
    [msg,classOf] var queue = msg(classOf("NSMutableArray"),"new");
    [queue] if (!queue) { [] return 0; }
    [abiCall,symbol,cls,sel,callback,utf] if (!abiCall(symbol("class_addMethod"),cls,
        sel("application:openURLs:"),callback,utf("v@:@@"),0,0,0)) {
        [msg,queue] msg(queue,"release");
        [] return 0;
    }
    // The delegate and queue live until process exit. The IMP uses only
    // these three slots. In particular, it never overwrites a menu action.
    [darwinIntrinsics,queue] darwinIntrinsics[5] = queue;
    [darwinIntrinsics,sel] darwinIntrinsics[6] = sel("addObject:");
    [darwinIntrinsics,cocoa] darwinIntrinsics[7] = cocoa[0];
    [] return 1;
}

unverified proc pendingURLs() uses [msg,darwinIntrinsics] {
    [msg,darwinIntrinsics] return msg(darwinIntrinsics[5],"count");
}

// A single-window editor cannot accept a batch by silently replacing each
// file with the next. Consume one complete request, including invalid ones.
// Return 0 for empty, -1 for rejected or an autoreleased NSURL on success.
unverified proc queuedURL() uses [pendingURLs,darwinIntrinsics,msg,msg1,classOf,ns] {
    [pendingURLs] if (!pendingURLs()) { [] return 0; }
    [darwinIntrinsics] var queue = darwinIntrinsics[5];
    [msg,queue] var batch = msg(queue,"firstObject");
    [] var result = -1;
    [msg1,batch,classOf,msg] if (msg1(batch,"isKindOfClass:",classOf("NSArray")) && msg(batch,"count")==1) {
        [msg,batch] var url = msg(batch,"firstObject");
        [msg1,url,classOf,msg] if (msg1(url,"isKindOfClass:",classOf("NSURL")) &&
            msg(url,"isFileURL") && msg(msg(url,"path"),"isAbsolutePath")) {
            [msg,url] var hostName = msg(url,"host");
            [msg,hostName,msg1,ns] if (!msg(hostName,"length") ||
                msg1(msg(hostName,"lowercaseString"),"isEqualToString:",ns("localhost"))) {
                [msg,url] result = msg(msg(url,"retain"),"autorelease");
            }
        }
    }
    [msg1,queue] msg1(queue,"removeObjectAtIndex:",0);
    [result] return result;
}
