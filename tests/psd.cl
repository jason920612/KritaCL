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


unverified proc psdStackTest(w,h,clear) uses [copyNoticeTest,psdStackFixture,psdEncode,psdRead,psdHasDisabledMask,psdU32,psdU16,msg,msg1,msg2,classOf,docBytes,state,layerCount,layerActive,folderCount,layerMode,folderMode,folderOf,layerLock,layerOpacity,layerVisible,oraIs,folderName,layerName,layerSlot,load32,transparentPaper,abiCall,symbol,folderParent,slotMap,slotDisabled] {
    [psdStackFixture,w,h,clear,psdHasDisabledMask] if (!psdStackFixture(w,h,clear) || !psdHasDisabledMask()) { [] return 2201; }
    [copyNoticeTest,clear] if (!copyNoticeTest(clear)) { [] return 2229; }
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
        [slot,slotMap] var mask = slotMap(slot);
        [mask,slot,i,slotDisabled] if (!mask || slotDisabled(slot)!=i%2) { [] return 2206; }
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

// The copy limit is independent of the workspace capacity. Reject a
// 13th raster (including a hidden vector sheet) or a 13th group before
// either direct writer can replace an existing file.
unverified proc copyRejectTest(data) uses [msg,classOf,msg1,msg2,savePSD,saveKRA,readProjectFile,layeredCopyLimit,psdEncode,kraArchivePass] {
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var url = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg2,data,url] if (!msg2(data,"writeToURL:atomically:",url,1)) { [] return 0; }
    [layeredCopyLimit,psdEncode,kraArchivePass,savePSD,url,msg1,data,readProjectFile,saveKRA] var ok =
        layeredCopyLimit() && !psdEncode() && !kraArchivePass(2) && !savePSD(url) &&
        msg1(data,"isEqualToData:",readProjectFile(url)) && !saveKRA(url) &&
        msg1(data,"isEqualToData:",readProjectFile(url));
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [ok] return ok;
}

unverified proc copyLimitTest() uses [copyLimitFor,createCanvas,layerAdd,folderCreate,folderBindMask,psdCanExport] {
    [copyLimitFor] if (copyLimitFor(12,12,0) || copyLimitFor(11,12,2) ||
        copyLimitFor(12,0,1)!=2 || copyLimitFor(12,0,2)!=2 ||
        copyLimitFor(13,0,0)!=1 || copyLimitFor(100,0,0)!=1 ||
        copyLimitFor(1,13,0)!=1) { [] return 2225; }
    [createCanvas,layerAdd] if (createCanvas(7,3,1)!=1 || !layerAdd()) { [] return 2226; }
    [folderCreate] var parent = folderCreate();
    [parent,folderCreate,folderBindMask,psdCanExport] if (!parent || !folderCreate() ||
        !folderBindMask(parent,0) || psdCanExport() ||
        !folderBindMask(parent,-1) || !psdCanExport()) { [] return 2227; }
    [] return 0;
}

// A special white sheet may come back as layer 13 after an external
// save. Both languages should retain the format-specific notice, too.
unverified proc copyNoticeTest(clear) uses [uiLanguage,copyPanelMessage,msg1,ns] {
    [uiLanguage] var saved = uiLanguage[0];
    [] var lang = 0;
    [] var ok = 1;
    [lang] while (lang<2) {
        [uiLanguage,lang] uiLanguage[0] = lang;
        [copyPanelMessage] var notice = copyPanelMessage("ORA");
        [ok,msg1,notice,ns,lang,clear] ok = ok && msg1(notice,"hasSuffix:",ns("ORA")) &&
            msg1(notice,"hasPrefix:",ns(lang ? "White paper" : "白紙"))==!clear;
        [lang] lang = lang+1;
    }
    [uiLanguage,saved] uiLanguage[0] = saved;
    [ok] return ok;
}

unverified proc psdCopyTest() uses [copyRejectTest,menuCommand,interopMaskFixture,checkInteropMasks,psdRead,psdEncode,layerSelect,bindMask,createCanvas,vectorAdd,enterVectorEdit,layerCount,layerPointer,load32,leaveVectorMode,vectorReset,layerAdd] {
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
    [copyRejectTest,data] if (!copyRejectTest(data)) { [] return 2221; }
    [leaveVectorMode] leaveVectorMode();
    [copyRejectTest,data] if (!copyRejectTest(data)) { [] return 2228; }
    [vectorReset] vectorReset();
    [psdRead,data,layerCount,load32,layerPointer] if (!psdRead(data,0) || layerCount()!=2 ||
        load32(layerPointer(1),4*(12*5+5))!=4294901760) { [] return 2222; }
    [] return 0;
}

// Build real over-capacity documents, then remove the first twelve
// groups. The remaining group keeps ID 13. It must still block PSD
// while its alpha link exists and survive both layered codecs after
// unlinking, including its title, opacity, mode and membership.
unverified proc copyLargeTest() uses [createCanvas,layerAdd,layerCount,psdEncode,copyRejectTest,folderCreate,folderCount,folderDissolve,folderOf,folderProperties,ns,folderBindMask,psdCanExport,saveKRA,loadKRA,msg,msg1,msg2,classOf,copySparseGroup,psdRead] {
    [createCanvas] if (createCanvas(9,5,1)!=1) { [] return 2230; }
    [psdEncode] var data = psdEncode();
    [data] if (!data) { [] return 2231; }
    [layerCount] while (layerCount()<100) {
        [layerAdd] if (!layerAdd()) { [] return 2232; }
        [layerCount] var n = layerCount();
        [n,copyRejectTest,data] if ((n==13 || n==32 || n==100) && !copyRejectTest(data)) { [] return 2233; }
    }
    [createCanvas,layerAdd] if (createCanvas(9,5,1)!=1 || !layerAdd()) { [] return 2234; }
    [] var id = 1;
    [id] while (id<=13) {
        [id,folderCreate] if (folderCreate()!=id) { [] return 2235; }
        [id] id = id+1;
    }
    [folderCount,copyRejectTest,data] if (folderCount()!=13 || !copyRejectTest(data)) { [] return 2236; }
    [] id = 1;
    [id] while (id<=12) {
        [id,folderDissolve] if (!folderDissolve(id)) { [] return 2237; }
        [id] id = id+1;
    }
    [folderCount,folderOf,folderProperties,ns,folderBindMask,psdCanExport] if (folderCount()!=1 || folderOf(1)!=13 ||
        !folderProperties(13,ns("Group 13"),73,2) || !folderBindMask(13,0) || psdCanExport() ||
        !folderBindMask(13,-1) || !psdCanExport()) { [] return 2238; }
    [psdEncode] var psd = psdEncode();
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var url = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [saveKRA,url,loadKRA,copySparseGroup] var ok = saveKRA(url) && loadKRA(url) && copySparseGroup();
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [ok,psdRead,psd,copySparseGroup] return ok && psdRead(psd,0) && copySparseGroup() ? 0 : 2239;
}

unverified proc copySparseGroup() uses [folderCount,folderOf,layerCount,oraIs,folderName,folderOpacity,folderMode] {
    [folderOf] var id = folderOf(1);
    [layerCount,folderCount,folderOf,id,folderName,oraIs,folderOpacity,folderMode] return layerCount()==2 &&
        folderCount()==1 && !folderOf(0) && id && oraIs(folderName(id),"Group 13") &&
        folderOpacity(id)==73 && folderMode(id)==2;
}

// Reuse one 8K canvas for both formats. The white paper record must
// round-trip without becoming an extra paint layer. Test a mask in the
// bottom-right tile, beyond both old coordinate and plane limits.
unverified proc copy8KTest() uses [createCanvas,paintLineDown,paintUp,opacityCommand,opacityExit,load32,docBytes,docWidth,docHeight,layerPointer,slotMap,layerSlot,transparentPaper,layerCount,msg,classOf,msg1,msg2,savePSD,saveKRA,loadPSD,loadKRA,layerAdd,layeredCopyLimit,copyRejectTest,psdEncode,rasterLimitIssue] {
    [createCanvas] if (createCanvas(5,5,1)!=1) { [] return 2245; }
    [psdEncode] var prior = psdEncode();
    [prior,createCanvas,paintLineDown,paintUp,opacityCommand,opacityExit] if (!prior || createCanvas(7680,4320,0)!=1 ||
        !paintLineDown(7679,4319,2,255,100) || !paintUp() || !opacityCommand(1) ||
        !paintLineDown(7679,4319,2,16777215,100) || !paintUp() || !opacityExit()) { [] return 2246; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var url = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [] var i = 0;
    [i] while (i<2) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [i,savePSD,saveKRA,url,createCanvas,loadKRA,loadPSD] var ok =
            (i ? saveKRA(url) : savePSD(url)) && createCanvas(3,2,1)==1 && (i ? loadKRA(url) : loadPSD(url,0));
        [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
        [msg,pool] msg(pool,"drain");
        [ok,docWidth,docHeight,layerCount,transparentPaper] if (!ok || docWidth()!=7680 || docHeight()!=4320 ||
            layerCount()!=1 || transparentPaper()) { [i] return 2247+i; }
        [slotMap,layerSlot] var map = slotMap(layerSlot(0));
        [map,load32,layerPointer,docBytes] if (!map || load32(layerPointer(0),docBytes()-4)!=4278190335 ||
            load32(map,0) || load32(map,docBytes()/4-1)%256!=255) { [i] return 2249+i; }
        [i] i = i+1;
    }
    // Even four sparse paint surfaces need more than 480 MiB on open.
    [rasterLimitIssue] rasterLimitIssue[0] = 0;
    [layerAdd,layeredCopyLimit,copyRejectTest,prior,rasterLimitIssue] var rejected = layerAdd() && layerAdd() && !layeredCopyLimit() &&
        layerAdd() && layeredCopyLimit()==3 && copyRejectTest(prior) && rasterLimitIssue[0]==8;
    [rasterLimitIssue] rasterLimitIssue[0] = 0;
    [rejected] return rejected ? 0 : 2251;
}

// These eleven large blank layers fit the PSD record table, but the
// worst-case channel allocation would exceed 416 MiB. Verify rejection
// before any destination is selected. A nil panel models cancellation.
unverified proc copyBudgetTest() uses [createCanvas,retainPsdCopy,presentLayeredCopy,retainKraCopy,layerCount,layerAdd,psdCanExport,layeredCopyLimit] {
    [createCanvas] if (createCanvas(33,17,1)!=1) { [] return 2240; }
    [retainPsdCopy] var psd = retainPsdCopy();
    [psd,presentLayeredCopy] if (!psd || presentLayeredCopy(0,psd,1)) { [] return 2241; }
    [retainKraCopy] var kra = retainKraCopy();
    [kra,presentLayeredCopy] if (!kra || presentLayeredCopy(0,kra,0)) { [] return 2241; }
    [createCanvas] if (createCanvas(2304,4096,1)!=1) { [] return 2242; }
    [layerCount] while (layerCount()<11) { [layerAdd] if (!layerAdd()) { [] return 2243; } }
    [psdCanExport,layeredCopyLimit,retainPsdCopy] return psdCanExport() && !layeredCopyLimit() && !retainPsdCopy() ? 0 : 2244;
}

unverified proc testPSD() uses [copy8KTest,copyBudgetTest,copyLargeTest,copyLimitTest,cocoaInit,msg,classOf,host,graphicsInit,paintInit,controlInit,psdChannelTests,psdReadTests,psdStackTest,psdPlainTest,psdProfileTest,psdCopyTest,put,num] {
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
    [result] if (!result) { [copyLimitTest] result = copyLimitTest(); }
    [result] if (!result) { [psdCopyTest] result = psdCopyTest(); }
    [result] if (!result) { [copyLargeTest] result = copyLargeTest(); }
    [result] if (!result) { [copyBudgetTest] result = copyBudgetTest(); }
    [result] if (!result) { [copy8KTest] result = copy8KTest(); }
    [msg,pool] msg(pool,"drain");
    [result] if (result) { [put] put("PSD failure "); [num,result] num(result); [put] put("\n"); }
    else { [put] put("PSD channels, rollback, RGB profiles, editable layers, masks, groups and composite OK\n"); }
    [result] return result;
}
