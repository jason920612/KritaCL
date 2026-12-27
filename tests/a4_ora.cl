// Exercise full-sized ORA recovery (including a 5-byte-per-pixel mask
// payload and one coverage byte per pixel) before reopening a KRA copy.
unverified proc a4OraDensity(members,x,y) uses [oraXML,msg1,ns,oraStage] {
    [oraXML,msg1,members,ns] var root = oraXML(msg1(members,"objectForKey:",ns("stack.xml")));
    [root] if (!root) { [] return 0; }
    [msg1,root,ns] var a = msg1(root,"attributeForName:",ns("xres"));
    [msg1,root,ns] var b = msg1(root,"attributeForName:",ns("yres"));
    [a,b] if (!a || !b) { [] return 0; }
    [x] if (x) { [msg1,a,ns,x] msg1(a,"setStringValue:",ns(x)); }
    [y] if (y) { [msg1,b,ns,y] msg1(b,"setStringValue:",ns(y)); }
    [oraStage,root,members] return oraStage(root,members);
}

unverified proc a4OraProof() uses [createA4,layerPointer,abiCall,symbol,docBytes,maskByte,applyMask,memAlloc,opacityCommand,opacityExit,oraArchive,oraUnpack,msg,msg1,ns,oraMaskPath,createCanvas,a4OraDensity,selectionWeight,stackInfo,layerSlot,docXRes,docYRes,load32,setResolution,oraStack,oraXML,oraAttr,oraIs,selectBox,bucket,paintUndo,paintRedo] {
    [createA4] if (createA4(0,1)!=1) { [] return 3301; }
    [docBytes] var n = docBytes()/4;
    [abiCall,symbol,layerPointer,n] abiCall(symbol("memset"),layerPointer(0),255,4*n,0,0,0,0);
    [memAlloc,n] var map = memAlloc(n+4);
    [map] if (!map) { [] return 3302; }
    [maskByte,map,n] maskByte(map,n-1,127);
    [maskByte,map] maskByte(map,0,255);
    [applyMask,map,opacityCommand] if (!applyMask(map,0) || !opacityCommand(2)) { [] return 3303; }
    [opacityExit] opacityExit();
    [oraUnpack,oraArchive] var members = oraUnpack(oraArchive());
    [msg,msg1,members,ns,oraMaskPath,n] if (!members ||
        msg(msg1(members,"objectForKey:",ns("KritaCL/selection.bin")),"length")!=n+36 ||
        msg(msg1(members,"objectForKey:",ns(oraMaskPath(0))),"length")!=5*n+28) { [] return 3304; }
    [createCanvas,selectBox,bucket] if (createCanvas(2480,3508,1)!=1 || !selectBox(1,2,3,4) ||
        !bucket(2,3,255,100)) { [] return 3305; }
    [a4OraDensity,members,selectionWeight,docXRes,docYRes,paintUndo,paintRedo] if (
        a4OraDensity(members,"0",0) || a4OraDensity(members,0,"300dpi") ||
        !selectionWeight(2,3) || selectionWeight(0,0) || docXRes()!=72000 || docYRes()!=72000 ||
        !paintUndo() || !paintRedo()) { [] return 3306; }
    [a4OraDensity,members,docXRes,docYRes,selectionWeight] if (!a4OraDensity(members,0,0) ||
        docXRes()!=300000 || docYRes()!=300000 || selectionWeight(2479,3507)!=127 ||
        selectionWeight(0,0)!=255 || selectionWeight(2,3)) { [] return 3307; }
    [stackInfo,layerSlot] var alpha = stackInfo[2468+layerSlot(0)];
    [alpha,load32,n,layerPointer] if (!alpha || load32(alpha,n-1)%256!=127 ||
        load32(layerPointer(0),4*(n-1))!=4294967295) { [] return 3308; }
    [setResolution] if (!setResolution(118110,300001)) { [] return 3309; }
    [oraXML,oraStack] var root = oraXML(oraStack(1));
    [root,oraIs,oraAttr] if (!root || !oraIs(oraAttr(root,"xres",""),"118.11") ||
        !oraIs(oraAttr(root,"yres",""),"300.001")) { [] return 3310; }
    [] return 0;
}
unverified proc testA4ORA() uses [msg,classOf,a4OraProof] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [a4OraProof] var status = a4OraProof();
    [msg,pool] msg(pool,"drain");
    [status] return status;
}
