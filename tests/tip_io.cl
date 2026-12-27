// Only the caller's temporary URL and private in-memory dictionaries are
// used. Never read or replace the user's saved brush during a test.
unverified proc tipFixture(url,raw,w,h,jpeg) uses [snapshot,saveBitmap,releaseImage] {
    [snapshot,raw,w,h] var image = snapshot(raw,w,h);
    [image] if (!image) { [] return 0; }
    [saveBitmap,image,url,jpeg] var ok = saveBitmap(image,url,jpeg);
    [releaseImage,image] releaseImage(image);
    [ok] return ok;
}

unverified proc tipIOCases(url,raw) uses [newCanvas,tipFixture,importTip,installTip,store32,brushStyle,tipInfo,prepareTip,tipStamp,paintDirty,paintDown,paintUp,paintUndo,layerPointer,load32,rasterOffset,msg,msg1,msg2,classOf,ns,tipStore,tipRestore,encodeBrushProfile,restoreBrushProfile,setBrushStyle,abiCall,symbol] {
    [newCanvas] if (newCanvas(64,48)!=1) { [] return 131; }
    // A sparse PNG spans every byte position in a packed mask word and
    // a final partial word. White with alpha should retain all its ink.
    [store32,raw] store32(raw,0,4294967295);
    [store32,raw] store32(raw,4,64*16777216);
    [store32,raw] store32(raw,8,127*16777216);
    [store32,raw] store32(raw,12,1*16777216);
    [store32,raw] store32(raw,16,200*16777216);
    [store32,raw] store32(raw,96,37*16777216);
    [tipFixture,url,raw,importTip,brushStyle,tipInfo,paintDirty] if (!tipFixture(url,raw,5,5,0) ||
        !importTip(url) || brushStyle()!=4 || tipInfo[0]!=5 || tipInfo[1]!=5 || paintDirty()) { [] return 132; }
    [prepareTip,tipStamp] if (!prepareTip(2) || tipStamp[0]!=255 || tipStamp[1]!=64 ||
        tipStamp[2]!=127 || tipStamp[3]!=1 || tipStamp[4]!=200 || tipStamp[24]!=37 ||
        tipStamp[12]) { [] return 133; }
    [paintDown,paintUp,layerPointer,load32,rasterOffset,paintUndo,paintDirty] if (!paintDown(20,18,2,255,100,0) ||
        !paintUp() || load32(layerPointer(0),rasterOffset(18,16))!=4278190335 ||
        load32(layerPointer(0),rasterOffset(22,20))!=37*16777216+37 || !paintUndo() || paintDirty()) { [] return 134; }
    [msg,classOf] var local = msg(classOf("NSMutableDictionary"),"dictionary");
    [msg,classOf] var isolated = msg(classOf("NSMutableDictionary"),"dictionary");
    [encodeBrushProfile] var saved = encodeBrushProfile();
    [tipStore,local,tipRestore,isolated,msg,msg1,ns] if (!tipStore(local) || tipRestore(isolated) ||
        msg(msg1(local,"objectForKey:",ns("KritaCL.Tip.v1")),"length")!=36) { [] return 135; }
    // Thumbnail bounds are independent of the canvas. Invalid files
    // must leave the most recent valid tip available.
    [abiCall,symbol,raw] abiCall(symbol("memset"),raw,255,524288,0,0,0,0);
    [abiCall,symbol,raw] abiCall(symbol("memset"),raw,0,262144,0,0,0,0);
    [tipFixture,url,raw,importTip,tipInfo] if (!tipFixture(url,raw,512,256,0) ||
        !importTip(url) || tipInfo[0]!=256 || tipInfo[1]!=128) { [] return 136; }
    [tipFixture,url,raw,importTip,tipInfo] if (!tipFixture(url,raw,5,5,1) ||
        importTip(url) || tipInfo[0]!=256 || tipInfo[1]!=128) { [] return 137; }
    [abiCall,symbol,raw] abiCall(symbol("memset"),raw,255,100,0,0,0,0);
    [tipFixture,url,raw,importTip,tipInfo] if (!tipFixture(url,raw,5,5,0) ||
        importTip(url) || tipInfo[0]!=256) { [] return 138; }
    // Overwrite the in-memory tip with a 1 x 1 square. Restoring the
    // private profile must recover the exact PNG, color and brush style.
    [store32,raw] store32(raw,0,4278190080);
    [installTip,raw,setBrushStyle,restoreBrushProfile,local,saved,brushStyle,encodeBrushProfile,prepareTip,tipStamp] if (!installTip(raw,1,1) ||
        !setBrushStyle(0) || !restoreBrushProfile(local,saved) || brushStyle()!=4 ||
        encodeBrushProfile()!=saved || !prepareTip(2) || tipStamp[0]!=255 ||
        tipStamp[1]!=64 || tipStamp[2]!=127 || tipStamp[3]!=1 || tipStamp[4]!=200 ||
        tipStamp[12] || tipStamp[24]!=37) { [] return 139; }
    [msg2,isolated,msg1,classOf,ns] msg2(isolated,"setObject:forKey:",msg1(classOf("NSMutableData"),"dataWithLength:",12),ns("KritaCL.Tip.v1"));
    [tipRestore,isolated,tipInfo,tipStamp] if (tipRestore(isolated) || tipInfo[0]!=5 || tipStamp[24]!=37) { [] return 140; }
    [setBrushStyle] setBrushStyle(0);
    [] return 0;
}

unverified proc checkTipIO(url) uses [memAlloc,tipIOCases,memFree] {
    [memAlloc] var raw = memAlloc(524288);
    [raw] if (!raw) { [] return 130; }
    [tipIOCases,url,raw] var result = tipIOCases(url,raw);
    [memFree,raw] memFree(raw);
    [result] return result;
}

// Optional independent entry point using the document test manifest.
unverified proc testTipIO() uses [cocoaInit,msg,classOf,graphicsInit,controlInit,paintInit,msg1,ns,checkTipIO,msg2,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit] if (!graphicsInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("png"));
    [checkTipIO,url] var status = checkTipIO(url);
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [msg,pool] msg(pool,"drain");
    [status] if (status) {
        [put] put("tip IO test failed ");
        [num,status] num(status);
        [put] put("\n");
    } else { [put] put("PNG tip and isolated preferences tests passed\n"); }
    [status] return status;
}
