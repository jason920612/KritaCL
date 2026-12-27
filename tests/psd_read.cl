// Independent 5 x 3 RGB8 fixture. Using literal section offsets makes
// this exercise the reader without relying on the writer's record order.
// First paint is shifted left and down, second right and up. The lower
// mask is relative, inverted and disabled. Neither box fits the canvas.
unverified proc psdReadFixture(p) uses [psdPutKey,psdPut32,psdPut16,maskByte] {
    [psdPutKey,p] psdPutKey(p,0,"8BPS");
    [psdPut16,p] psdPut16(p,4,1);
    [psdPut16,p] psdPut16(p,12,4);
    [psdPut32,p] psdPut32(p,14,3);
    [psdPut32,p] psdPut32(p,18,5);
    [psdPut16,p] psdPut16(p,22,8);
    [psdPut16,p] psdPut16(p,24,3);
    [psdPut32,p] psdPut32(p,30,14);
    [psdPutKey,p] psdPutKey(p,34,"8BIM");
    [psdPut16,p] psdPut16(p,38,1024);
    [psdPut32,p] psdPut32(p,42,2);
    [psdPut32,p] psdPut32(p,48,300);
    [psdPut32,p] psdPut32(p,52,292);
    [psdPut16,p] psdPut16(p,56,-2);
    [psdPut32,p] psdPut32(p,58,1);
    [psdPut32,p] psdPut32(p,62,-1);
    [psdPut32,p] psdPut32(p,66,4);
    [psdPut32,p] psdPut32(p,70,3);
    [psdPut16,p] psdPut16(p,74,5);
    [] var i = 0;
    [i] while (i<5) {
        [psdPut16,p,i] psdPut16(p,76+i*6,i ? i-3 : 2);
        [psdPut32,p,i] psdPut32(p,78+i*6,i==1 ? 8 : 14);
        [i] i = i+1;
    }
    [psdPutKey,p] psdPutKey(p,106,"8BIM");
    [psdPutKey,p] psdPutKey(p,110,"norm");
    [maskByte,p] maskByte(p,114,255);
    [psdPut32,p] psdPut32(p,118,32);
    [psdPut32,p] psdPut32(p,122,20);
    [psdPut32,p] psdPut32(p,126,-1);
    [psdPut32,p] psdPut32(p,130,2);
    [psdPut32,p] psdPut32(p,134,1);
    [psdPut32,p] psdPut32(p,138,5);
    [maskByte,p] maskByte(p,142,255);
    [maskByte,p] maskByte(p,143,7);
    [psdPutKey,p] psdPutKey(p,150,"xred");
    [maskByte,p] maskByte(p,150,3);

    [psdPut32,p] psdPut32(p,154,-1);
    [psdPut32,p] psdPut32(p,158,3);
    [psdPut32,p] psdPut32(p,162,2);
    [psdPut32,p] psdPut32(p,166,6);
    [psdPut16,p] psdPut16(p,170,4);
    [] i = 0;
    [i] while (i<4) {
        [psdPut16,p,i] psdPut16(p,172+i*6,i==3 ? -1 : i);
        [psdPut32,p,i] psdPut32(p,174+i*6,11);
        [i] i = i+1;
    }
    [psdPutKey,p] psdPutKey(p,196,"8BIM");
    [psdPutKey,p] psdPutKey(p,200,"mul ");
    [maskByte,p] maskByte(p,204,128);
    [maskByte,p] maskByte(p,206,3);
    [psdPut32,p] psdPut32(p,208,28);
    [psdPutKey,p] psdPutKey(p,220,"xink");
    [maskByte,p] maskByte(p,220,3);
    [psdPutKey,p] psdPutKey(p,224,"8BIM");
    [psdPutKey,p] psdPutKey(p,228,"lyid");
    [psdPut32,p] psdPut32(p,232,4);
    [psdPut32,p] psdPut32(p,236,7);

    // All channel streams use raw compression. The first descriptors
    // deliberately put blue and mask before transparency, red and green.
    [] i = 0;
    [i] while (i<15) {
        [i] if (i<12) {
            [maskByte,p,i] maskByte(p,242+i,180+i);
            [maskByte,p,i] maskByte(p,264+i,255);
            [maskByte,p,i] maskByte(p,278+i,10+i);
            [maskByte,p,i] maskByte(p,292+i,50+i);
        }
        [i] if (i<6) { [maskByte,p,i] maskByte(p,256+i,51*i); }
        [i] if (i<9) {
            [maskByte,p,i] maskByte(p,306+i,255);
            [maskByte,p,i] maskByte(p,328+i,255);
            [maskByte,p,i] maskByte(p,339+i,128+i);
        }
        [maskByte,p,i] maskByte(p,354+i,195);
        [maskByte,p,i] maskByte(p,369+i,175);
        [maskByte,p,i] maskByte(p,384+i,155);
        [maskByte,p,i] maskByte(p,399+i,100);
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc psdReadReject(data,p,i,v) uses [load32,psdPut32,psdRead,store32,put,num] {
    [load32,p,i] var old = load32(p,i);
    [psdPut32,p,i,v] psdPut32(p,i,v);
    [psdRead,data] var accepted = psdRead(data,0);
    [store32,p,i,old] store32(p,i,old);
    [accepted] if (accepted) {
        [put] put("Expected PSD rejection at byte ");
        [num,i] num(i);
        [put] put("\n");
    }
    [accepted] return !accepted;
}

unverified proc psdReadRollback(data,p) uses [createCanvas,bucket,selectBox,selectFeather,opacityCommand,selectMap,stackInfo,psdRead,msg2,classOf,psdReadReject,psdPutKey,layerCount,docWidth,docHeight,opacityEditing,load32,layerPointer,paintUndo,paintRedo] {
    [createCanvas,bucket,selectBox,selectFeather,opacityCommand] if (createCanvas(9,5,1)!=1 ||
        !bucket(0,0,255,100) || !selectBox(1,1,6,3) || !selectFeather(1) || !opacityCommand(2)) { [] return 0; }
    [stackInfo] var old = stackInfo[2468];
    [selectMap] var saved = selectMap[0];
    [] var i = 0;
    [i] while (i<414) {
        [msg2,classOf,p,i] var cut = msg2(classOf("NSData"),"dataWithBytes:length:",p,i);
        [psdRead,cut] if (psdRead(cut,0) || psdRead(cut,1)) { [] return 0; }
        [i] i = i+1;
    }
    // Unsupported version and bit depth, invalid extent, out-of-range
    // resource, section and channel lengths, impossible record count.
    [psdReadReject,data,p] if (!psdReadReject(data,p,4,131072) ||
        !psdReadReject(data,p,22,1048579) || !psdReadReject(data,p,18,4294967295) ||
        !psdReadReject(data,p,30,4294967295) || !psdReadReject(data,p,42,3) ||
        !psdReadReject(data,p,48,301) || !psdReadReject(data,p,52,300) ||
        !psdReadReject(data,p,56,38*65536) || !psdReadReject(data,p,78,4294967295)) { [] return 0; }
    // Duplicate channel, missing user mask, reversed rectangle, clipped
    // layer, nontrivial blending ranges, unsupported mask parameters.
    [psdReadReject,data,p] if (!psdReadReject(data,p,76,65536) ||
        !psdReadReject(data,p,122,0) || !psdReadReject(data,p,166,1) ||
        !psdReadReject(data,p,205,16777216) || !psdReadReject(data,p,216,8) ||
        !psdReadReject(data,p,143,268435456) || !psdReadReject(data,p,232,5)) { [] return 0; }
    [psdPutKey,p] psdPutKey(p,228,"TySh");
    [psdRead,data] if (psdRead(data,0)) { [] return 0; }
    [psdPutKey,p] psdPutKey(p,228,"curv");
    [psdRead,data] if (psdRead(data,0)) { [] return 0; }
    [psdPutKey,p] psdPutKey(p,228,"lyid");
    // The last invalid alpha stream is reached after allocating and
    // decoding the preceding layer's mask. Neither may be installed.
    [psdReadReject,data,p] if (!psdReadReject(data,p,337,4*65536) ||
        !psdReadReject(data,p,348,12) || !psdReadReject(data,p,352,65536)) { [] return 0; }
    [old,saved,layerCount,docWidth,docHeight,opacityEditing,stackInfo,selectMap,load32,layerPointer] if (
        !old || !saved || layerCount()!=1 || docWidth()!=9 || docHeight()!=5 ||
        !opacityEditing() || stackInfo[2468]!=old || selectMap[0]!=saved ||
        load32(layerPointer(0),0)!=4278190335) { [] return 0; }
    [paintUndo,stackInfo,paintRedo,old] return paintUndo() && !stackInfo[2468] && paintRedo() && stackInfo[2468]==old;
}

unverified proc psdReadCheck(data) uses [psdRead,docWidth,docHeight,layerCount,layerActive,layerMode,layerOpacity,layerVisible,layerLock,oraIs,layerName,stackInfo,layerSlot,load32,layerPointer,paper,opacityCommand,paintUndo] {
    [psdRead,data,docWidth,docHeight,layerCount,layerActive,layerMode,layerOpacity,layerVisible,layerLock,oraIs,layerName]
        if (!psdRead(data,0) || docWidth()!=5 || docHeight()!=3 || layerCount()!=2 || layerActive()!=0 ||
            layerMode(1)!=1 || layerOpacity(1)!=50 || layerVisible(1) || !layerLock(1) ||
            !oraIs(layerName(0),"red") || !oraIs(layerName(1),"ink")) { [] return 0; }
    [stackInfo,layerSlot] var map = stackInfo[2468+layerSlot(0)];
    [map,stackInfo,layerSlot] if (!map || !stackInfo[2480+layerSlot(0)]) { [] return 0; }
    [] var i = 0;
    [i] while (i<15) {
        [i] var x = i%5;
        [i] var y = i/5;
        [x,y] var lower = (y-1)*4+x+1;
        [x,y,lower] var red = y && x<3 ? 4278190080+(10+lower)*65536+(50+lower)*256+180+lower : 0;
        [x,y] var ink = y<2 && x>=3 ? (128+(y+1)*3+x-3)*16842753 : 0;
        [x,y] var mask = y<2 && x>=1 && x<=3 ? 255-51*(3*y+x-1) : 0;
        [load32,map,i,mask,layerPointer,red,ink,paper] if (load32(map,i)%256!=mask ||
            load32(layerPointer(0),4*i)!=red || load32(layerPointer(1),4*i)!=ink ||
            load32(paper[0],4*i)!=red) { [] return 0; }
        [i] i = i+1;
    }
    [opacityCommand,load32,paper,paintUndo,layerPointer] return opacityCommand(4) &&
        !load32(paper[0],20) && load32(paper[0],24)/16777216==102 &&
        paintUndo() && load32(paper[0],20)==load32(layerPointer(0),20);
}

// Add a Version Info resource with two empty Unicode names. Even though
// the last channel stream decodes, a missing real composite must never
// replace an editable stack with a compatibility placeholder.
unverified proc psdReadVersionTest(src) uses [msg1,msg,classOf,copyMem,psdPut32,psdPutKey,psdPut16,psdReadCheck,stackInfo,psdRead,layerCount,maskByte,layerActive] {
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",444);
    [msg,data] var p = msg(data,"mutableBytes");
    [p,copyMem,src] if (!p || !copyMem(p,src,48) || !copyMem(p+78,src+48,366)) { [] return 0; }
    [psdPut32,p] psdPut32(p,30,44);
    [psdPutKey,p] psdPutKey(p,48,"8BIM");
    [psdPut16,p] psdPut16(p,52,1057);
    [psdPut32,p] psdPut32(p,56,17);
    [psdPut32,p] psdPut32(p,60,1);
    [psdPut32,p] psdPut32(p,73,1);
    [psdReadCheck,data] if (!psdReadCheck(data)) { [] return 0; }
    [stackInfo] var mask = stackInfo[2468];
    [psdRead,data] if (psdRead(data,1)) { [] return 0; }
    [maskByte,p] maskByte(p,64,2);
    [psdRead,data] if (psdRead(data,0) || psdRead(data,1)) { [] return 0; }
    [maskByte,p] maskByte(p,64,0);
    [psdPut32,p] psdPut32(p,78,0);
    [copyMem,p,src] copyMem(p+82,src+352,62);
    [msg1,data] msg1(data,"setLength:",144);
    [psdRead,data,layerCount,layerActive,stackInfo,mask] if (psdRead(data,0) ||
        layerCount()!=2 || layerActive()!=0 || stackInfo[2468]!=mask) { [] return 0; }
    [maskByte,msg,data] maskByte(msg(data,"mutableBytes"),64,1);
    [psdRead,data,layerCount] return psdRead(data,1) && layerCount()==1;
}

unverified proc psdReadTests() uses [msg1,msg,classOf,psdReadFixture,psdReadRollback,psdReadCheck,psdReadVersionTest,psdPutKey,psdRead,layerCount,load32,layerPointer,stackInfo] {
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",414);
    [msg,data] var p = msg(data,"mutableBytes");
    [p,psdReadFixture,psdReadRollback,data,psdReadCheck,psdReadVersionTest] if (!p || !psdReadFixture(p) ||
        !psdReadRollback(data,p) || !psdReadVersionTest(p) || !psdReadCheck(data)) { [] return 0; }
    // A cached smart object must never pass as editable paint. Explicit
    // merged import still recovers the composite and strips its matte.
    [psdPutKey,p] psdPutKey(p,228,"SoLd");
    [psdRead,data,layerCount,stackInfo,load32,layerPointer] return !psdRead(data,0) &&
        psdRead(data,1) && layerCount()==1 && !stackInfo[2468] &&
        load32(layerPointer(0),56)==100*16777216+40*65536+20*256;
}
