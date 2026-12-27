// Rendering contracts are independent of the storage format. Methods
// 2, 3 and 4 match their destructive equivalents on premultiplied pixels.
unverified proc adjustRenderValues() uses [createCanvas,adjustAdd,adjustSet,adjustPixel,colorFilter,adjustRGB,adjustMix,putSlotMode] {
    [createCanvas,adjustAdd] if (createCanvas(1,1,1)!=1 || !adjustAdd(1,100,100,100)) { [] return 1; }
    [] var a = 0;
    [a] while (a<256) {
        [a] var pixel = a*16777216+a/2*65536+a/3*256+a;
        [adjustSet] adjustSet(1,1,100,100,100);
        [adjustPixel,pixel] if (adjustPixel(1,pixel,1,1)!=pixel) { [] return 2; }
        [] var kind = 2;
        [kind] while (kind<=4) {
            [adjustSet,kind] adjustSet(1,kind,0,0,0);
            [adjustPixel,pixel,colorFilter,kind] if (adjustPixel(1,pixel,1,1)!=colorFilter(kind-2,pixel)) { [] return 3; }
            [kind] kind = kind+1;
        }
        [a] a = a+1;
    }
    [adjustSet] adjustSet(1,1,200,100,100);
    [adjustRGB] if (adjustRGB(1,51,2,30,100,1,1)!=100*4294967296+4*65536+60) { [] return 4; }
    [adjustSet] adjustSet(1,5,200,50,400);
    [adjustRGB] if (adjustRGB(1,51,23,20,100,1,1)!=100*4294967296+12*65536+80) { [] return 5; }
    [adjustSet] adjustSet(1,6,128,0,0);
    [adjustRGB] if (adjustRGB(1,127,127,127,255,1,1) ||
        adjustRGB(1,128,128,128,255,1,1)!=255*4295032833) { [] return 6; }
    [adjustSet] adjustSet(1,6,64,0,0);
    [adjustRGB] if (adjustRGB(1,1,0,0,1,1,1)!=4295032833) { [] return 26; }
    [adjustSet] adjustSet(1,7,3,0,0);
    [adjustRGB] if (adjustRGB(1,63,64,192,255,1,1)!=128*65536+255) { [] return 7; }
    [adjustSet] adjustSet(1,8,16711680,255,0);
    [adjustRGB] if (adjustRGB(1,40,40,40,120,1,1)!=80*4294967296+40) { [] return 8; }
    // For white inputs the output is white, except for difference and
    // exclusion. Stress the largest possible 16-bit product in each mode.
    [] var mode = 0;
    [mode] while (mode<12) {
        [mode,putSlotMode] putSlotMode(1,mode);
        [mode] var expected = mode==6 || mode==7 ? 0 : 65535;
        [adjustMix,mode,expected] if (adjustMix(65535,65535,65535,mode,1671142500,1671142500)!=expected) { [] return 9; }
        [] a = 0;
        [a] while (a<256) {
            [a] var base = a*16777216+(a/3)*65536+(a/2)*256+a;
            [adjustPixel,base] var out = adjustPixel(1,base,1387,25500);
            [out,a,adjustPixel,base] if (out/16777216!=a || out/65536%256>a || out/256%256>a ||
                out%256>a || adjustPixel(1,base,0,1)!=base) { [] return 10; }
            [a] a = a+1;
        }
        [mode] mode = mode+1;
    }
    // At alpha 120 a multiply of 90 and 40 is 30. One quarter of
    // that change must bring 90 to 75 without changing alpha.
    [adjustMix] return adjustMix(90,40,120,1,1,4)==75 ? 0 : 11;
}

// No occupied tiles on either leaf. Test paper, then observe a live
// stroke on the layer underneath and another on the filter's own mask.
unverified proc adjustRenderLive() uses [createCanvas,adjustAdd,paper,load32,layerSelect,paintLineDown,paintUp,layerPointer,opacityCommand,paintUndo,paintRedo,layerSetOpacity,setPaperTransparent,deepComposite,memAlloc,memFree] {
    [createCanvas,adjustAdd,load32,paper] if (createCanvas(65,1,0)!=1 || !adjustAdd(2,0,0,0) ||
        load32(paper[0],0)!=4278190080 || load32(paper[0],256)!=4278190080) { [] return 12; }
    [layerSetOpacity,load32,paper] if (!layerSetOpacity(50) ||
        load32(paper[0],256)!=4286611584 || !layerSetOpacity(100)) { [] return 13; }
    [setPaperTransparent,load32,paper] if (!setPaperTransparent(1) || load32(paper[0],0)) { [] return 14; }
    [layerSelect,paintLineDown,load32,paper,layerPointer,paintUp] if (!layerSelect(0) ||
        !paintLineDown(64,0,2,16711680,100) || load32(paper[0],256)!=4278255615 ||
        load32(layerPointer(0),256)!=4294901760 || !paintUp()) { [] return 15; }
    [layerSelect,opacityCommand,paintLineDown,load32,paper,paintUp,paintUndo,paintRedo] if (!layerSelect(1) ||
        !opacityCommand(0) || !paintLineDown(64,0,2,0,100) || load32(paper[0],256)!=4294901760 ||
        !paintUp() || !paintUndo() || load32(paper[0],256)!=4278255615 ||
        !paintRedo() || load32(paper[0],256)!=4294901760) { [] return 16; }
    [opacityCommand,load32,paper] if (!opacityCommand(4) || load32(paper[0],256)!=4278255615) { [] return 17; }
    [memAlloc] var tmp = memAlloc(520);
    [tmp,deepComposite,load32] var ok = tmp && deepComposite(tmp,0) && !load32(tmp,4) &&
        load32(tmp,512)==4294901760 && load32(tmp,516)==4294967295 &&
        deepComposite(tmp,1) && !load32(tmp,0) && load32(tmp,4)==4294901760;
    [memFree,tmp] memFree(tmp);
    [ok] return ok ? 0 : 18;
}

// A hidden 16-bit source supplies the filter's linked alpha. Use a
// different value at every pixel and an independent byte mask so the
// 4096-pixel span boundary exercises both offsets and the final short run.
unverified proc adjustRenderMasks() uses [createCanvas,msg1,classOf,msg,memAlloc,store32,maskByte,deepBind,layerToggle,layerAdd,bucket,adjustAdd,opacityAdopt,bindMask,layerSetOpacity,deepComposite,load32,paper,memFree] {
    [createCanvas] if (createCanvas(65,65,1)!=1) { [] return 19; }
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",4225*8);
    [msg,data] var raw = msg(data,"mutableBytes");
    [memAlloc] var map = memAlloc(4229);
    [raw,map] if (!raw || !map) { [] return 20; }
    [] var i = 0;
    [i] while (i<4225) {
        [store32,raw,i] store32(raw,i*8+4,((i*37+19)%65536)*65536);
        [maskByte,map,i] maskByte(map,i,(i*71+9)%256);
        [i] i = i+1;
    }
    [deepBind,data,layerToggle,layerAdd,bucket,adjustAdd,opacityAdopt,map,bindMask,layerSetOpacity] if (
        !deepBind(data,0,100,100,100) || !layerToggle(0) || !layerAdd() || !bucket(0,0,0,100) ||
        !adjustAdd(2,0,0,0) || !opacityAdopt(2,map,0) || !bindMask(0) || !layerSetOpacity(73)) { [] return 21; }
    [memAlloc] var dst = memAlloc(4225*8);
    [dst,deepComposite] var ok = dst && deepComposite(dst,0);
    [] i = 0;
    [ok,i] while (ok && i<4225) {
        [i] var alpha = (i*37+19)%65536;
        [i] var amount = (i*71+9)%256*73;
        [alpha,amount] var hi = (alpha*amount+12750)/25500;
        [alpha,amount] var lo = ((alpha+128)/257*amount+12750)/25500;
        [load32,paper,i,lo,dst,hi] ok = load32(paper[0],i*4)==4278190080+lo*65793 &&
            load32(dst,i*8)==hi*65537 && load32(dst,i*8+4)==4294901760+hi;
        [i] i = i+1;
    }
    [memFree,dst] memFree(dst);
    [ok] return ok ? 0 : 22;
}

// Nested groups receive adjustments before their parent is composited.
// Here the blue leaf is half opaque. The inverse inside the inner group
// is half opaque yellow, not the inverse of purple over the red backdrop.
unverified proc adjustRenderGroups() uses [createCanvas,bucket,layerAdd,folderCreate,adjustAdd,load32,layerPointer,paper,folderToggle,layerToggle,deepComposite,memAlloc,memFree] {
    [createCanvas,bucket,layerAdd,folderCreate,adjustAdd] if (createCanvas(1,1,1)!=1 ||
        !bucket(0,0,16711680,100) || !layerAdd() || !bucket(0,0,255,50) ||
        !folderCreate() || !folderCreate() || !adjustAdd(2,0,0,0)) { [] return 23; }
    [load32,layerPointer] var a = load32(layerPointer(1),0)/16777216;
    [load32,paper,a] if (!a || a==255 || load32(paper[0],0)!=4294901760+256*a) { [] return 24; }
    [memAlloc] var tmp = memAlloc(8);
    [tmp,deepComposite,load32,a] var ok = tmp && deepComposite(tmp,0) &&
        load32(tmp,0)==65535+a*257*65536 && load32(tmp,4)==4294901760;
    [memFree,tmp] memFree(tmp);
    [ok,folderToggle,load32,paper,layerToggle,a] if (!ok || !folderToggle(2) ||
        load32(paper[0],0)!=4294901760 || !folderToggle(2) || !layerToggle(0) ||
        load32(paper[0],0)!=a*16843008) { [] return 25; }
    [] return 0;
}

// The original and its inverse both vanish in an 8-bit preview. Nested
// 16-bit composition must still retain all four channels at alpha 6.
unverified proc adjustRenderDim() uses [createCanvas,msg1,classOf,msg,store32,deepBind,folderCreate,adjustAdd,load32,paper,memAlloc,deepComposite,memFree] {
    [createCanvas] if (createCanvas(1,1,1)!=1) { [] return 27; }
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",8);
    [msg,data] var raw = msg(data,"mutableBytes");
    [raw] if (!raw) { [] return 28; }
    [store32,raw] store32(raw,0,1+2*65536);
    [store32,raw] store32(raw,4,5+6*65536);
    [deepBind,data,folderCreate,adjustAdd,load32,paper] if (!deepBind(data,0,100,100,100) ||
        !folderCreate() || !folderCreate() || !adjustAdd(2,0,0,0) || load32(paper[0],0)) { [] return 29; }
    [memAlloc] var dst = memAlloc(8);
    [dst,deepComposite,load32,raw] var ok = dst && deepComposite(dst,0) && load32(dst,0)==5+4*65536 &&
        load32(dst,4)==1+6*65536 && load32(raw,0)==1+2*65536 && load32(raw,4)==5+6*65536;
    [memFree,dst] memFree(dst);
    [ok] return ok ? 0 : 30;
}

unverified proc adjustRenderTests() uses [adjustRenderValues,adjustRenderLive,adjustRenderMasks,adjustRenderGroups,adjustRenderDim,put,num] {
    [adjustRenderValues] var result = adjustRenderValues();
    [result] if (!result) { [adjustRenderLive] result = adjustRenderLive(); }
    [result] if (!result) { [adjustRenderMasks] result = adjustRenderMasks(); }
    [result] if (!result) { [adjustRenderGroups] result = adjustRenderGroups(); }
    [result] if (!result) { [adjustRenderDim] result = adjustRenderDim(); }
    [result] if (result) {
        [put] put("Adjustment rendering failure ");
        [num,result] num(result);
        [put] put("\n");
    }
    [result] return !result;
}
