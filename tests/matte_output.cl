// Use the public edit commands to build an invert restricted to two input
// pixels, followed by a translation across both tiles and composite spans.
unverified proc outputMatteShift(p) uses [msg,msg1,classOf,selectBox,store64,matteEffectCommit,ns,deselect] {
    [msg,msg1,classOf] var spec = msg(msg1(classOf("NSMutableData"),"dataWithLength:",96),"mutableBytes");
    [spec,selectBox] if (!spec || !selectBox(5,5,6,5)) { [] return 0; }
    [store64,spec] store64(spec,1);
    [store64,spec] store64(spec+8,2);
    [store64,spec] store64(spec+80,100);
    [matteEffectCommit,p,spec,ns,deselect] if (!matteEffectCommit(p,-1,spec,ns("Invert two pixels"),1) || !deselect()) { [] return 0; }
    [store64,spec] store64(spec,2);
    [store64,spec] store64(spec+8,98);
    [store64,spec] store64(spec+16,45);
    [store64,spec] store64(spec+24,100);
    [store64,spec] store64(spec+32,100);
    [store64,spec] store64(spec+80,0);
    [matteEffectCommit,p,spec,ns] return matteEffectCommit(p,0,spec,ns("Translate"),1);
}

unverified proc outputMatteDepth() uses [createCanvas,msg1,classOf,docBytes,msg,store32,layerSlot,deepBind,outputMatteShift,matteFixture,ns,deepComposite,load32,folderCreate,matteAction,layerSetOpacity,layerToggle,layerAdd,bucket,bindMask] {
    [createCanvas] if (createCanvas(160,64,1)!=1) { [] return 4401; }
    [msg1,classOf,docBytes] var data = msg1(classOf("NSMutableData"),"dataWithLength:",2*docBytes());
    [msg,data] var raw = msg(data,"mutableBytes");
    [msg,msg1,classOf,docBytes] var dst = msg(msg1(classOf("NSMutableData"),"dataWithLength:",2*docBytes()),"mutableBytes");
    [raw,dst] if (!raw || !dst) { [] return 4402; }
    [] var src = 8*(5*160+5);
    [] var pos = 8*(50*160+103);
    [store32,raw,src] store32(raw,src,12345+23456*65536);
    [store32,raw,src] store32(raw,src+4,34567+45678*65536);
    // This second pixel is transparent in the 8-bit preview.
    [store32,raw,src] store32(raw,src+8,1+5*65536);
    [store32,raw,src] store32(raw,src+12,8+17*65536);
    [layerSlot] var p = layerSlot(0);
    [deepBind,data,p,outputMatteShift,matteFixture,ns,deepComposite,dst,load32,src,pos] if (!deepBind(data,p,100,100,100) || !outputMatteShift(p) || !matteFixture(p,-1,ns("Destination ramp")) ||
        !deepComposite(dst,0) || load32(dst,src+4) || load32(dst,pos)!=13464+8976*65536 ||
        load32(dst,pos+4)!=4488+18450*65536 || load32(dst,pos+8)!=7+5*65536 ||
        load32(dst,pos+12)!=4+7*65536) { [] return 4403; }
    [folderCreate,deepComposite,dst,load32,pos] if (folderCreate()!=1 || folderCreate()!=2 || !deepComposite(dst,0) ||
        load32(dst,pos)!=13464+8976*65536 || load32(dst,pos+12)!=4+7*65536) { [] return 4404; }
    // Moving the invert above the transform now tests the empty output
    // part of its selection. Neither edit should mutate the original.
    [matteAction,p,deepComposite,dst,load32,pos,raw,src] if (!matteAction(p,0,6,0) || !deepComposite(dst,0) ||
        load32(dst,pos)!=4986+9474*65536 || load32(dst,pos+4)!=13962+18450*65536 ||
        load32(raw,src)!=12345+23456*65536 || load32(raw,pos+4)) { [] return 4405; }
    // With both effects disabled the ramp and opacity round together.
    // Rounding the ramp first would give red 106 instead of 107.
    [matteAction,p,layerSetOpacity,deepComposite,dst,load32,src,pos] if (!matteAction(p,0,4,0) || !matteAction(p,1,4,0) || !layerSetOpacity(44) ||
        !deepComposite(dst,0) || load32(dst,src)%65536!=107 || load32(dst,pos+4)) { [] return 4406; }
    // Hidden transform sources still supply their unshifted native alpha
    // when another layer links to them.
    [matteAction,p,layerToggle,layerAdd,bucket,bindMask,deepComposite,dst,load32,src,pos] if (!matteAction(p,0,4,0) || !layerToggle(0) || !layerAdd() ||
        !bucket(0,0,16777215,100) || !bindMask(0) || !deepComposite(dst,0) ||
        load32(dst,src)!=45678*65537 || load32(dst,src+12)!=17*65537 ||
        load32(dst,pos+4)) { [] return 4407; }
    [] return 0;
}

// At 75% on a four-pixel axis both ends are half a pixel outside.
// Bilinear sampling keeps one quarter of each corner. Nearest includes
// the left/top tie and excludes the right/bottom tie.
unverified proc outputMatteEdges() uses [createCanvas,msg1,classOf,msg,store32,store64,layerSlot,deepBind,matteEffectCommit,ns,deepComposite,load32] {
    [createCanvas] if (createCanvas(4,4,1)!=1) { [] return 4410; }
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",128);
    [msg,data] var raw = msg(data,"mutableBytes");
    [msg,msg1,classOf] var dst = msg(msg1(classOf("NSMutableData"),"dataWithLength:",128),"mutableBytes");
    [msg,msg1,classOf] var spec = msg(msg1(classOf("NSMutableData"),"dataWithLength:",96),"mutableBytes");
    [spec,raw,dst] if (!spec || !raw || !dst) { [] return 4411; }
    [store32,raw] store32(raw,0,1+6*65536);
    [store32,raw] store32(raw,4,30001+65535*65536);
    [store32,raw] store32(raw,8,11000+33000*65536);
    [store32,raw] store32(raw,12,41111+50123*65536);
    [store32,raw] store32(raw,32,271+45000*65536);
    [store32,raw] store32(raw,36,5678+60000*65536);
    [store32,raw] store32(raw,40,3+4*65536);
    [store32,raw] store32(raw,44,5+11*65536);
    [store32,raw] store32(raw,120,11+256*65536);
    [store32,raw] store32(raw,124,127+33001*65536);
    [store64,spec] store64(spec,2);
    [store64,spec] store64(spec+24,75);
    [store64,spec] store64(spec+32,75);
    [store64,spec] store64(spec+72,1);
    [layerSlot] var p = layerSlot(0);
    [deepBind,data,p,matteEffectCommit,spec,ns,deepComposite,dst,load32] if (!deepBind(data,p,100,100,100) || !matteEffectCommit(p,-1,spec,ns("Shrink"),1) ||
        !deepComposite(dst,0) || load32(dst,0)!=2*65536 || load32(dst,4)!=7500+16384*65536 ||
        load32(dst,120)!=3+64*65536 || load32(dst,124)!=32+8250*65536) { [] return 4412; }
    [store64,spec] store64(spec+72,0);
    [matteEffectCommit,p,spec,deepComposite,dst,load32] if (!matteEffectCommit(p,0,spec,0,0) || !deepComposite(dst,0) ||
        load32(dst,0)!=1+6*65536 || load32(dst,4)!=30001+65535*65536 || load32(dst,124)) { [] return 4413; }
    // At 200% output (0,0) samples source (0.75,0.75). All four
    // premultiplied taps contribute with weights 1, 3, 3 and 9 over 16.
    [store64,spec] store64(spec+24,200);
    [store64,spec] store64(spec+32,200);
    [store64,spec] store64(spec+72,1);
    [matteEffectCommit,p,spec,deepComposite,dst,load32] if (!matteEffectCommit(p,0,spec,0,0) || !deepComposite(dst,0) ||
        load32(dst,0)!=2115+14628*65536 || load32(dst,4)!=10651+24750*65536) { [] return 4414; }
    [] return 0;
}

// Verify the actual encoded first frame with each format's paper choice.
unverified proc outputMatteAnimation(gif,dst,src,pos) uses [encodeGIF,encodeAPNG,abiCall,symbol,decodeIncoming,load32] {
    [gif,encodeGIF,encodeAPNG] var data = gif ? encodeGIF(12) : encodeAPNG(12);
    [data] if (!data) { [] return 0; }
    [abiCall,symbol,data] var source = abiCall(symbol("CGImageSourceCreateWithData"),data,0,0,0,0,0,0);
    [source] if (!source) { [] return 0; }
    [abiCall,symbol,source,decodeIncoming,dst,load32,src,gif,pos] var ok = abiCall(symbol("CGImageSourceGetCount"),source,0,0,0,0,0,0)==2 &&
        decodeIncoming(source,0,dst,160,64) && load32(dst,src)==(gif ? 4294967295 : 0) &&
        load32(dst,pos)==(gif ? 4278190080+127*65793 : 128*16777216);
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [ok] return ok;
}

unverified proc outputMatteCels() uses [createCanvas,setBrushStyle,paintDown,paintUp,layerSlot,outputMatteShift,folderCreate,animationFrame,msg,msg1,classOf,docBytes,load32,deepComposite,layerRead,matteFixture,ns,adjustAdd,folderExit,folderOf,layerAdd,paper,animationPixels,matteAction,outputMatteAnimation] {
    [createCanvas,setBrushStyle,paintDown,paintUp] if (createCanvas(160,64,1)!=1 || !setBrushStyle(0) || !paintDown(5,5,3,127*65793,100,0) || !paintUp()) { [] return 4420; }
    [layerSlot] var p = layerSlot(0);
    [] var src = 4*(5*160+5);
    [] var pos = 4*(50*160+103);
    [outputMatteShift,p,folderCreate] if (!outputMatteShift(p) || folderCreate()!=1 || folderCreate()!=2) { [] return 4421; }
    [animationFrame] var frame = animationFrame(0);
    [msg,msg1,classOf,docBytes] var dst = msg(msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2),"mutableBytes");
    [frame,dst,load32,src,pos,deepComposite,layerRead] if (!frame || !dst || load32(frame,src) || load32(frame,pos)!=4278190080+128*65793 ||
        !deepComposite(dst,0) || load32(dst,2*src+4) || load32(dst,2*pos)!=128*257*65537 ||
        load32(layerRead(0),src)!=4278190080+127*65793 || load32(layerRead(0),pos)) { [] return 4422; }
    // A child mask rounds 128/255 to 64/128. The outer threshold sees
    // a value below 128 and must produce black.
    [matteFixture,ns,adjustAdd,folderExit,folderOf,layerAdd] if (!matteFixture(-2,128,ns("Inner coverage")) || !adjustAdd(6,128,0,0) || !folderExit() ||
        folderOf(1)!=1 || !layerAdd()) { [] return 4423; }
    [animationFrame] frame = animationFrame(0);
    [frame,load32,pos,src,paper] if (!frame || load32(frame,pos)!=128*16777216 || load32(frame,src) ||
        load32(frame,pos)!=load32(paper[0],pos)) { [] return 4424; }
    [outputMatteAnimation,dst,src,pos] if (!outputMatteAnimation(0,dst,src,pos) || !outputMatteAnimation(1,dst,src,pos)) { [] return 4428; }
    [animationPixels] var ghost = animationPixels(2,1);
    [ghost,load32,src,pos] if (!ghost || load32(ghost,src) || load32(ghost,pos)/16777216<43 || load32(ghost,pos)/16777216>46) { [] return 4425; }
    [matteAction,p] if (!matteAction(p,1,4,0)) { [] return 4426; }
    [animationPixels] ghost = animationPixels(2,1);
    [ghost,load32,pos,src] if (!ghost || load32(ghost,pos) || !load32(ghost,src)) { [] return 4427; }
    [] return 0;
}

unverified proc checkMatteOutput() uses [outputMatteDepth,outputMatteEdges,outputMatteCels,put] {
    [outputMatteDepth] var error = outputMatteDepth();
    [error] if (!error) { [outputMatteEdges] error = outputMatteEdges(); }
    [error] if (!error) { [outputMatteCels] error = outputMatteCels(); }
    [error] if (!error) { [put] put("RGBA16 mask order, cross-span projection, edge sampling, cels and onion skin OK\n"); }
    [error] return error;
}
