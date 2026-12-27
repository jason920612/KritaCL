// Darwin ARM64. Only lower explicit raw intrinsics in opted-in projects.
// The ordinary Codelang frame has already saved FP/LR and copied arguments
// into eight-byte slots. Keep system ABI calls isolated from checked code.
unverified proc desktopABI(name,n) uses [mStream] {
    [name,n] if (name=="abiActionPtr" && n==0) {
        // adr x0,callback / b resume. An AppKit control can deliver a
        // selector and sender without reentering a live Codelang frame.
        // stp x1,x2,[x10,#24] ; return NO for close/quit until confirmed.
        [mStream] mStream("hex 40000010 06000014;addr10@ darwinIntrinsics;hex 418901a9 000080d2 c0035fd6;");
        [] return 1;
    }
    [name,n] if (name=="abiURLPtr" && n==0) {
        // application:openURLs: receives its NSArray in x3. Tail-call
        // objc_msgSend(queue, addObject:, urls) on the main thread.
        // Keep the selector/sender mailbox at [3..4] entirely separate.
        // adr x0,callback / b resume / callback: cbz x3,done / x10 = slots
        // ldp x0,x1,[x10,#40] / mov x2,x3 / ldr x16,[x10,#56] / br x16
        [mStream] mStream("hex 40000010 09000014 e30000b4;addr10@ darwinIntrinsics;hex 408542a9 e20303aa 501d40f9 00021fd6 c0035fd6;");
        [] return 1;
    }
    [name,n] if (name=="abiPressure" && n==3) {
        // NSEvent.pressure returns a float in S0. fcvtzs x0,s0,#8.
        [mStream] mStream("hex b00340f9 a00740f9 a10b40f9 00023fd6 00e0189e;");
        [] return 1;
    }
    [name,n] if (n==4 && (name=="abiScaled0" || name=="abiScaled1")) {
        // Double or NSPoint. After the call, recover the integer scale
        // from argument four. Multiply D0 or D1 before rounding to X0.
        // ldr x9,[fp,#24] / scvtf d2,x9 / fmul d0,dN,d2 / fcvtas x0,d0
        [mStream] mStream("hex b00340f9 a00740f9 a10b40f9 00023fd6 a90f40f9 2201629e;");
        [mStream,name] mStream(name=="abiScaled0" ? "hex 0008621e 0000649e;" : "hex 2008621e 0000649e;");
        [] return 1;
    }
    [name,n] if (name=="abiOpenPtr" && n==0) { [mStream] mStream("load0 krita_dlopen;"); [] return 1; }
    [name,n] if (name=="abiSymPtr" && n==0) { [mStream] mStream("load0 krita_dlsym;"); [] return 1; }
    [name,n] if (name=="utf" && n==1) { [mStream] mStream("hex a00340f9;bl ptr;"); [] return 1; }
    [name,n] if (name=="load64" && n==1) {
        [mStream] mStream("hex a00340f9 000040f9;");
        [] return 1;
    }
    [name,n] if (name=="store64" && n==2) {
        [mStream] mStream("hex a00340f9 a10740f9 010000f9;");
        [] return 1;
    }
    [name,n] if (name=="load32" && n==2) {
        // ldr w0,[x0,x1]
        [mStream] mStream("hex a00340f9 a10740f9 006861b8;");
        [] return 1;
    }
    [name,n] if (name=="store32" && n==3) {
        // str w2,[x0,x1]
        [mStream] mStream("hex a00340f9 a10740f9 a20b40f9 026821b8;");
        [] return 1;
    }
    [name,n] if (name=="abiCall" && n==8) {
        // x16 = function, x0..x6 = independent integer arguments. blr x16.
        [mStream] mStream("hex b00340f9 a00740f9 a10b40f9 a20f40f9 a31340f9 a41740f9 a51b40f9 a61f40f9 00023fd6;");
        [] return 1;
    }
    [name,n] if (name=="abiCurve" && n==8) {
        // CGContextAddCurveToPoint(ctx, cx1, cy1, cx2, cy2, x, y).
        // Load ctx into x0 and the six Q8 coordinates into x9..x14.
        // scvtf d0..d5,x9..x14,#8 passes six independent CGFloat values.
        [mStream] mStream("hex b00340f9 a00740f9 a90b40f9 aa0f40f9 ab1340f9 ac1740f9 ad1b40f9 ae1f40f9 20e1429e 41e1429e 62e1429e 83e1429e a4e1429e c5e1429e 00023fd6;");
        [] return 1;
    }
    [name,n] if (name=="abiVec" && n==8) {
        // Load x0..x5, then two pairs of Q8 coordinates from [x6].
        // scvtf d0..d3,x9..x12,#8 provides CGFloat arguments or CGRect.
        [mStream] mStream("hex b00340f9 a00740f9 a10b40f9 a20f40f9 a31340f9 a41740f9 a51b40f9 a61f40f9 c92840a9 cb3041a9 20e1429e 41e1429e 62e1429e 83e1429e 00023fd6;");
        [] return 1;
    }
    [name,n] if (n==3 && (name=="abiD0" || name=="abiD1" || name=="abiD2" || name=="abiD3")) {
        // Scalar or homogeneous aggregate result. Convert the selected lane.
        [mStream] mStream("hex b00340f9 a00740f9 a10b40f9 00023fd6;");
        [mStream,name] mStream(name=="abiD0" ? "hex 0000789e;" : name=="abiD1" ?
            "hex 2000789e;" : name=="abiD2" ? "hex 4000789e;" : "hex 6000789e;");
        [] return 1;
    }
    [] return 0;
}
