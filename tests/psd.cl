// Round-trip the maximum stack, including white paper, enabled and
// disabled masks, all blend modes, a hidden layer and surrogate pairs.
unverified proc psdStackFixture(dim,h,clear) uses [createCanvas,layerToggle,layerAdd,folderInit,folderConnect,folderSetTitle,ns,installLayerName,memAlloc,maskByte,opacityAdopt,layerSlot,layerSetMode,layerToggleLock,layerSetOpacity,layerPointer,store32,layerTile,docTiles,layerSelect] {
    [createCanvas,dim,h,clear] if (createCanvas(dim,h,clear)!=1) { [] return 0; }
    [] var i = 0;
    [i] while (i<12) {
        [i,layerAdd] if (i && !layerAdd()) { [] return 0; }
        [layerSetMode,i] layerSetMode(i);
        [layerSetOpacity,i] layerSetOpacity(i*9);
        [i] if (i%2) { [layerToggleLock,i] layerToggleLock(i); }
        [memAlloc,dim,h] var map = memAlloc(dim*h+4);
        [map] if (!map) { [] return 0; }
        [layerPointer,i] var pixels = layerPointer(i);
        [] var j = 0;
        [j,dim,h] while (j<dim*h) {
            [maskByte,map,j,i] maskByte(map,j,(j*257+i*711)%256);
            [store32,pixels,j,i] store32(pixels,4*j,((17*j+i)%256)*16843009);
            [j] j = j+1;
        }
        [opacityAdopt,layerSlot,i,map] if (!opacityAdopt(layerSlot(i),map,i%2)) { [] return 0; }
        [installLayerName,i,ns] if (!installLayerName(i,ns("星雲與行星 🌘 1234567890123456789012345678901234567890123456789012345678901234567890"))) { [] return 0; }
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<12) {
        [folderInit,i,folderConnect,folderSetTitle,ns] if (!folderInit(i+1,i,i*9,i,1,0) || !folderConnect(i,i+1) ||
            !folderSetTitle(i+1,ns("前景 🌒"))) { [] return 0; }
        [i] i = i+1;
    }
    [] i = 0;
    [i,docTiles] while (i<docTiles()) { [layerTile,i] layerTile(i); [i] i = i+1; }
    [layerToggle] layerToggle(2);
    [layerSelect] layerSelect(7);
    [] return 1;
}


unverified proc psdStackTest(w,h,clear) uses [psdStackFixture,psdEncode,psdRead,psdHasDisabledMask,psdU32,psdU16,msg,msg1,msg2,classOf,docBytes,state,layerCount,layerActive,folderCount,layerMode,folderMode,folderOf,layerLock,layerOpacity,layerVisible,oraIs,folderName,layerName,stackInfo,layerSlot,load32,transparentPaper,abiCall,symbol,folderParent] {
    [psdStackFixture,w,h,clear,psdHasDisabledMask] if (!psdStackFixture(w,h,clear) || !psdHasDisabledMask()) { [] return 2201; }
    [psdEncode] var data = psdEncode();
    [msg,data] var p = msg(data,"bytes");
    [p,psdU32,psdU16,clear] if (!p || psdU32(p,0)!=943870035 || psdU16(p,4)!=1 || psdU16(p,12)!=3+clear) { [] return 2202; }
    [psdU32,p] var section = 34+psdU32(p,30);
    [psdU16,p,section,clear] if (psdU16(p,section+8)!=(clear ? 65536-36 : 37)) { [] return 2203; }
    [docBytes] var n = docBytes();
    [msg2,classOf,state,n] var snapshotData = msg2(classOf("NSData"),"dataWithBytes:length:",state[9],n);
    [psdRead,data,layerCount,layerActive,folderCount,transparentPaper,clear,psdHasDisabledMask] if (
        !psdRead(data,0) || layerCount()!=12 || layerActive()!=7 || folderCount()!=12 ||
        transparentPaper()!=clear || !psdHasDisabledMask()) { [] return 2204; }
    [] var i = 0;
    [] var parent = 0;
    [i] while (i<12) {
        [folderOf,i] var id = folderOf(i);
        [id,i,folderParent,parent,folderMode,layerMode,layerLock,layerOpacity,layerVisible,oraIs,folderName,layerName,msg,msg1] if (
            !id || folderParent(id)!=parent || folderMode(id)!=i || layerMode(i)!=i || layerLock(i)!=i%2 ||
            layerOpacity(i)!=i*9 || layerVisible(i)!=(i!=2) || !oraIs(folderName(id),"前景 🌒") ||
            !msg1(layerName(i),"isEqualToString:",layerName(0)) || msg(layerName(i),"length")<70) { [] return 2205; }
        [layerSlot,i] var slot = layerSlot(i);
        [stackInfo,slot] var mask = stackInfo[2468+slot];
        [mask,stackInfo,slot,i] if (!mask || stackInfo[2480+slot]!=i%2) { [] return 2206; }
        [] var j = 0;
        [j,w,h] while (j<w*h) {
            [load32,mask,j,i] if (load32(mask,j)%256!=(j*257+i*711)%256) { [] return 2207; }
            [j] j = j+1;
        }
        [id] parent = id;
        [i] i = i+1;
    }
    [abiCall,symbol,snapshotData,msg,state,n,msg1,psdEncode,data] if (
        abiCall(symbol("memcmp"),msg(snapshotData,"bytes"),state[9],n,0,0,0,0) ||
        !msg1(psdEncode(),"isEqualToData:",data)) { [] return 2208; }
    [psdRead,data,layerCount,folderCount,abiCall,symbol,msg,snapshotData,state,n] if (
        !psdRead(data,1) || layerCount()!=1 || folderCount() ||
        abiCall(symbol("memcmp"),msg(snapshotData,"bytes"),state[9],n,0,0,0,0)) { [] return 2209; }
    [] return 0;
}

// No layers, image resources or extra channels. Planar RGB and a
// non-square extent make channel transpositions immediately visible.
unverified proc psdPlainTest() uses [msg1,classOf,msg,psdPutKey,psdPut16,psdPut32,store32,psdRead,docWidth,docHeight,layerCount,layerPointer,load32] {
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",50);
    [msg,data] var p = msg(data,"mutableBytes");
    [psdPutKey,p] psdPutKey(p,0,"8BPS");
    [psdPut16,p] psdPut16(p,4,1);
    [psdPut16,p] psdPut16(p,12,3);
    [psdPut32,p] psdPut32(p,14,1);
    [psdPut32,p] psdPut32(p,18,2);
    [psdPut16,p] psdPut16(p,22,8);
    [psdPut16,p] psdPut16(p,24,3);
    [store32,p] store32(p,40,255);
    [store32,p] store32(p,44,65280);
    [msg1,data] msg1(data,"setLength:",46);
    [psdRead,data,docWidth,docHeight,layerCount,load32,layerPointer] if (!psdRead(data,0) ||
        docWidth()!=2 || docHeight()!=1 || layerCount()!=1 || load32(layerPointer(0),0)!=4294901760 ||
        load32(layerPointer(0),4)!=4278190335) { [] return 2210; }
    [] return 0;
}

unverified proc psdProfileTest() uses [createCanvas,abiCall,symbol,load64,psdCheckICC,msg,layerPointer,store32,psdConvert,load32,psdProfile,psdEncode,psdRead,psdPut32] {
    [createCanvas] if (createCanvas(2,1,1)!=1) { [] return 2211; }
    [abiCall,symbol,load64] var space = abiCall(symbol("CGColorSpaceCreateWithName"),load64(symbol("kCGColorSpaceDisplayP3")),0,0,0,0,0,0);
    [space] if (!space) { [] return 2212; }
    [abiCall,symbol,space] var profile = abiCall(symbol("CGColorSpaceCopyICCData"),space,0,0,0,0,0,0);
    [abiCall,symbol,space] abiCall(symbol("CGColorSpaceRelease"),space,0,0,0,0,0,0);
    [profile] if (!profile) { [] return 2213; }
    [msg,profile] var p = msg(profile,"bytes");
    [msg,profile] var size = msg(profile,"length");
    [psdCheckICC,p,size] var ok = psdCheckICC(p,size) && !psdCheckICC(p,size);
    [abiCall,symbol,profile] abiCall(symbol("CFRelease"),profile,0,0,0,0,0,0);
    [layerPointer] var pixels = layerPointer(0);
    [store32,pixels] store32(pixels,0,4290533958);
    [ok,psdConvert,pixels,load32,psdProfile] if (!ok || !psdConvert(pixels,1) || load32(pixels,0)==4290533958 ||
        load32(pixels,0)/16777216!=255 || load32(pixels,4) || psdProfile[0]) { [] return 2214; }
    [load32,pixels] var saved = load32(pixels,0);
    [msg,psdEncode] var broken = msg(psdEncode(),"mutableCopy");
    [psdPut32,msg,broken] psdPut32(msg(broken,"mutableBytes"),60,0);
    [psdRead,broken] var accepted = psdRead(broken,0);
    [msg,broken] msg(broken,"release");
    [accepted,psdProfile,layerPointer,load32,saved] if (accepted || psdProfile[0] || load32(layerPointer(0),0)!=saved) { [] return 2215; }
    [] return 0;
}

unverified proc psdCopyTest() uses [menuCommand,interopMaskFixture,checkInteropMasks,psdRead,psdEncode,layerSelect,bindMask,createCanvas,vectorAdd,enterVectorEdit,layerCount,layerPointer,load32,leaveVectorMode,vectorReset,layerAdd] {
    [menuCommand] if (menuCommand(430,900,580)!=45 || menuCommand(431,900,580)!=46 || menuCommand(432,900,580)!=47) { [] return 2216; }
    [interopMaskFixture,checkInteropMasks,psdRead,psdEncode] if (!interopMaskFixture() || !checkInteropMasks(0,1) ||
        !psdRead(psdEncode(),0) || !checkInteropMasks(0,1)) { [] return 2217; }
    [layerSelect] layerSelect(1);
    [bindMask,psdEncode] if (!bindMask(0) || psdEncode() || !bindMask(-1)) { [] return 2218; }
    [createCanvas,vectorAdd] if (createCanvas(12,12,1)!=1 || !vectorAdd(8,1,2,9,10,0,16711680,100)) { [] return 2219; }
    [enterVectorEdit] enterVectorEdit();
    [psdEncode] var data = psdEncode();
    [layerCount] while (layerCount()<12) {
        [layerAdd] if (!layerAdd()) { [] return 2220; }
    }
    [psdEncode] if (psdEncode()) { [] return 2221; }
    [leaveVectorMode] leaveVectorMode();
    [vectorReset] vectorReset();
    [psdRead,data,layerCount,load32,layerPointer] if (!psdRead(data,0) || layerCount()!=2 ||
        load32(layerPointer(1),4*(12*5+5))!=4294901760) { [] return 2222; }
    [] return 0;
}

unverified proc testPSD() uses [cocoaInit,msg,classOf,host,graphicsInit,paintInit,controlInit,psdChannelTests,psdReadTests,psdStackTest,psdPlainTest,psdProfileTest,psdCopyTest,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [psdChannelTests,psdReadTests] var result = !psdChannelTests() ? 2223 : !psdReadTests() ? 2224 : 0;
    [result] if (!result) { [psdPlainTest] result = psdPlainTest(); }
    [result] if (!result) { [psdStackTest] result = psdStackTest(37,17,0); }
    [result] if (!result) { [psdStackTest] result = psdStackTest(1,1,1); }
    [result] if (!result) { [psdStackTest] result = psdStackTest(4096,1,0); }
    [result] if (!result) { [psdStackTest] result = psdStackTest(1,4096,1); }
    [result] if (!result) { [psdProfileTest] result = psdProfileTest(); }
    [result] if (!result) { [psdCopyTest] result = psdCopyTest(); }
    [msg,pool] msg(pool,"drain");
    [result] if (result) { [put] put("PSD failure "); [num,result] num(result); [put] put("\n"); }
    else { [put] put("PSD channels, rollback, RGB profiles, editable layers, masks, groups and composite OK\n"); }
    [result] return result;
}
