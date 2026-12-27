// The main thread owns this scratch area. System calls consume the
// coordinates synchronously. No Objective-C code is linked into the app.
buffer cocoa[5];
unverified proc cocoaInit() uses [nativeInit,library,cocoa,symbol,memAlloc] {
    [nativeInit,library] if (!nativeInit() ||
        !library("/System/Library/Frameworks/AppKit.framework/AppKit") ||
        !library("/System/Library/Frameworks/Metal.framework/Metal") ||
        !library("/System/Library/Frameworks/QuartzCore.framework/QuartzCore") ||
        !library("/System/Library/Frameworks/CoreImage.framework/CoreImage")) {
        [] return 0;
    }
    [cocoa,symbol] cocoa[0] = symbol("objc_msgSend");
    [cocoa,symbol] cocoa[1] = symbol("objc_getClass");
    [cocoa,symbol] cocoa[2] = symbol("sel_registerName");
    [cocoa,memAlloc] cocoa[3] = memAlloc(32);
    [cocoa] return cocoa[3]!=0;
}
unverified proc classOf(name) uses [abiCall,cocoa,utf] {
    [abiCall,cocoa,utf,name] return abiCall(cocoa[1],utf(name),0,0,0,0,0,0);
}
unverified proc sel(name) uses [abiCall,cocoa,utf] {
    [abiCall,cocoa,utf,name] return abiCall(cocoa[2],utf(name),0,0,0,0,0,0);
}
unverified proc msg(obj,method) uses [abiCall,cocoa,sel] {
    [abiCall,cocoa,obj,sel,method] return abiCall(cocoa[0],obj,sel(method),0,0,0,0,0);
}
unverified proc msg1(obj,method,a) uses [abiCall,cocoa,sel] {
    [abiCall,cocoa,obj,sel,method,a] return abiCall(cocoa[0],obj,sel(method),a,0,0,0,0);
}
unverified proc msg2(obj,method,a,b) uses [abiCall,cocoa,sel] {
    [abiCall,cocoa,obj,sel,method,a,b] return abiCall(cocoa[0],obj,sel(method),a,b,0,0,0);
}
unverified proc msg3(obj,method,a,b,c) uses [abiCall,cocoa,sel] {
    [abiCall,cocoa,obj,sel,method,a,b,c] return abiCall(cocoa[0],obj,sel(method),a,b,c,0,0);
}
unverified proc msg4(obj,method,a,b,c,d) uses [abiCall,cocoa,sel] {
    [abiCall,cocoa,obj,sel,method,a,b,c,d] return abiCall(cocoa[0],obj,sel(method),a,b,c,d,0);
}
unverified proc ns(text) uses [msg1,classOf,utf] {
    [msg1,classOf,utf,text] return msg1(classOf("NSString"),"stringWithUTF8String:",utf(text));
}
unverified proc qvec(x,y,w,h) uses [cocoa,store64] {
    [cocoa] var p = cocoa[3];
    [store64,p,x] store64(p,x);
    [store64,p,y] store64(p+8,y);
    [store64,p,w] store64(p+16,w);
    [store64,p,h] store64(p+24,h);
    [p] return p;
}
unverified proc vec(x,y,w,h) uses [qvec] {
    [qvec,x,y,w,h] return qvec(x*256,y*256,w*256,h*256);
}
unverified proc msgV(obj,method,a,b,c,d,v) uses [abiVec,cocoa,sel] {
    [abiVec,cocoa,obj,sel,method,a,b,c,d,v] return abiVec(cocoa[0],obj,sel(method),a,b,c,d,v);
}
unverified proc dimension(obj,method,index) uses [abiD0,abiD1,abiD2,abiD3,sel,cocoa] {
    [sel,method] var s = sel(method);
    [cocoa] var p = cocoa[0];
    [index,abiD0,p,obj,s,abiD1,abiD2,abiD3] return index==0 ? abiD0(p,obj,s) : index==1 ?
        abiD1(p,obj,s) : index==2 ? abiD2(p,obj,s) : abiD3(p,obj,s);
}
