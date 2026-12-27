unverified proc layerGroup(i) uses [] { [] return 0; }
unverified proc layerMask(i) uses [] { [] return 0; }
// Two reordered planes. Lower left as sparse 50% red on transparent.
// Upper is hidden and selected. Never bake its 5% opacity into its PNG.
buffer state[10];
buffer sampleLayers[2];
buffer nameChecks[2];
buffer installs[2];
buffer oraPaperState[1];
unverified proc transparentPaper() uses [oraPaperState] { [oraPaperState] return oraPaperState[0]; }
unverified proc setPaperTransparent(flag) uses [oraPaperState] { [oraPaperState,flag] oraPaperState[0] = flag; [] return 1; }
buffer fixtureHolds[2];
buffer fixtureMode[1]; // optional top-layer override, stored as ID + 1
unverified proc celHold(i) uses [fixtureHolds] { [fixtureHolds,i] return fixtureHolds[i] ? fixtureHolds[i] : 1; }
unverified proc installCelHold(i,duration) uses [fixtureHolds] { [fixtureHolds,i,duration] fixtureHolds[i] = duration; [] return 1; }
unverified proc drawUI(w,h) uses [] { [] return 0; }
unverified proc layerCount() uses [] { [] return 2; }
unverified proc layerActive() uses [] { [] return 1; }
unverified proc layerId(i) uses [] { [i] return 2-i; }
unverified proc layerOpacity(i) uses [] { [i] return i ? 5 : 100; }
unverified proc layerVisible(i) uses [] { [i] return !i; }
unverified proc layerMode(i) uses [fixtureMode] { [i,fixtureMode] return i && fixtureMode[0] ? fixtureMode[0]-1 : i; }
unverified proc layerLock(i) uses [] { [i] return i; }
unverified proc layerRead(i) uses [sampleLayers] { [sampleLayers,i] return sampleLayers[i]; }

unverified proc layerName(i) uses [capture,put,num,layerId,ns,finish] {
    [i] if (!i) { [ns] return ns("星河 '雲' & <月> \"青\" 🌙"); }
    [capture] capture();
    [put] put("圖層 ");
    [num,layerId,i] num(layerId(i));
    [ns,finish] return ns(finish());
}

unverified proc installLayerName(i,text) uses [nameChecks,installs,msg1,layerName,ns] {
    [installs,ns,layerName,i] var expected = installs[1]==1 ? ns(installs[0]==2 ? "" : "圖層 1") : layerName(i);
    [msg1,text,expected] if (!msg1(text,"isEqualToString:",expected)) { [nameChecks] nameChecks[1] = 1; }
    [nameChecks] nameChecks[0] = nameChecks[0]+1;
    [] return 1;
}

unverified proc oraAttribute(node,key,value) uses [msg,msg1,ns] {
    [msg,msg1,node,ns,key] var s = msg(msg1(node,"attributeForName:",ns(key)),"stringValue");
    [msg1,s,ns,value] return msg1(s,"isEqualToString:",ns(value));
}

unverified proc checkStack(data) uses [msg,msg1,msg3,classOf,ns,oraAttribute,transparentPaper] {
    [msg3,msg,classOf,data] var doc = msg3(msg(classOf("NSXMLDocument"),"alloc"),"initWithData:options:error:",data,0,0);
    [doc] if (!doc) { [] return 0; }
    [msg,doc] msg(doc,"autorelease");
    [msg,doc] var root = msg(doc,"rootElement");
    [oraAttribute,root] if (!oraAttribute(root,"w","1200") || !oraAttribute(root,"h","800")) { [] return 0; }
    [msg1,root,ns] var stacks = msg1(root,"elementsForName:",ns("stack"));
    [msg,stacks] if (msg(stacks,"count")!=1) { [] return 0; }
    [msg1,msg,stacks,ns] var children = msg1(msg(stacks,"firstObject"),"elementsForName:",ns("layer"));
    [msg,children] if (msg(children,"count")!=3) { [] return 0; }
    [msg1,children] var top = msg1(children,"objectAtIndex:",0);
    [msg1,children] var bottom = msg1(children,"objectAtIndex:",1);
    [msg1,children] var paper = msg1(children,"objectAtIndex:",2);
    [oraAttribute,root,transparentPaper,paper] if (!oraAttribute(root,"kritacl:paper",transparentPaper() ? "transparent" : "white") ||
        !oraAttribute(paper,"visibility",transparentPaper() ? "hidden" : "visible")) { [] return 0; }
    [oraAttribute,top,msg1,bottom,ns] if (!oraAttribute(top,"kritacl:hold","240") ||
        msg1(bottom,"attributeForName:",ns("kritacl:hold"))) { [] return 0; }
    [oraAttribute,top,bottom,paper] return oraAttribute(top,"name","圖層 1") &&
        oraAttribute(top,"src","data/layer1.png") && oraAttribute(top,"opacity","0.05") &&
        oraAttribute(top,"composite-op","svg:multiply") && oraAttribute(top,"kritacl:alpha-locked","true") &&
        oraAttribute(top,"visibility","hidden") && oraAttribute(top,"selected","true") &&
        oraAttribute(bottom,"name","星河 '雲' & <月> \"青\" 🌙") &&
        oraAttribute(bottom,"src","data/layer0.png") && oraAttribute(bottom,"opacity","1.00") &&
        oraAttribute(bottom,"visibility","visible") && oraAttribute(paper,"src","data/paper.png");
}

unverified proc checkOraImage(data,index) uses [msg,msg1,classOf,newBitmap,abiVec,abiCall,gfx,vec,symbol,load32] {
    [msg1,classOf,data] var bitmap = msg1(classOf("NSBitmapImageRep"),"imageRepWithData:",data);
    [index] var w = index==3 ? 240 : 1200;
    [index] var h = index==3 ? 160 : 800;
    [msg,bitmap,w,h] if (!bitmap || msg(bitmap,"pixelsWide")!=w || msg(bitmap,"pixelsHigh")!=h) { [] return 0; }
    [newBitmap,w,h] var ctx = newBitmap(0,w,h);
    [ctx] if (!ctx) { [] return 0; }
    [abiVec,gfx,ctx,msg,bitmap,vec,w,h] abiVec(gfx[13],ctx,msg(bitmap,"CGImage"),0,0,0,0,vec(0,0,w,h));
    [abiCall,symbol,ctx] var ptr = abiCall(symbol("CGBitmapContextGetData"),ctx,0,0,0,0,0,0);
    [load32,ptr] var a = load32(ptr,0);
    [load32,ptr] var b = load32(ptr,12);
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [index,a,b] return index==4 ? a==2155872256 && !b :
        index==5 ? !a && b==4278255360 :
        index==2 ? a==4294934399 && b==4294967295 :
        index==6 ? a==4294967295 && b==4294967295 : b==4294967295;
}

// The app writes ZIP directly. Verify its members using an independent
// system reader without extracting files or interpreting paths on disk.
unverified proc verifyMembers(reader,data,cell) uses [abiCall,symbol,msg,msg1,classOf,load64,ns,checkStack,checkOraImage] {
    [abiCall,symbol,reader] if (abiCall(symbol("archive_read_support_format_zip"),reader,0,0,0,0,0,0)) { [] return 2; }
    [abiCall,symbol,reader,msg,data] if (abiCall(symbol("archive_read_open_memory"),reader,msg(data,"bytes"),msg(data,"length"),0,0,0,0)) { [] return 3; }
    [] var i = 0;
    [i] while (i<7) {
        [abiCall,symbol,reader,cell] if (abiCall(symbol("archive_read_next_header"),reader,cell,0,0,0,0,0)) { [] return 4; }
        [load64,cell] var entry = load64(cell);
        [abiCall,symbol,entry] var path = abiCall(symbol("archive_entry_pathname"),entry,0,0,0,0,0,0);
        [msg1,classOf,path] var name = msg1(classOf("NSString"),"stringWithUTF8String:",path);
        [i] var expected = i==0 ? "mimetype" : i==1 ? "stack.xml" : i==2 ? "mergedimage.png" :
            i==3 ? "Thumbnails/thumbnail.png" : i==4 ? "data/layer0.png" : i==5 ? "data/layer1.png" : "data/paper.png";
        [msg1,name,ns,expected] if (!msg1(name,"isEqualToString:",ns(expected))) { [] return 5; }
        [abiCall,symbol,entry] var bytes = abiCall(symbol("archive_entry_size"),entry,0,0,0,0,0,0);
        [bytes] if (bytes<1 || bytes>33554432) { [] return 6; }
        [msg1,classOf,bytes] var member = msg1(classOf("NSMutableData"),"dataWithLength:",bytes);
        [abiCall,symbol,reader,msg,member,bytes] if (abiCall(symbol("archive_read_data"),reader,msg(member,"mutableBytes"),bytes,0,0,0,0)!=bytes) { [] return 7; }
        [i,msg1,member,ns] if (!i && !msg1(member,"isEqualToData:",msg1(ns("image/openraster"),"dataUsingEncoding:",4))) { [] return 8; }
        [i,checkStack,member] if (i==1 && !checkStack(member)) { [] return 9; }
        [i,checkOraImage,member] if (i>1 && !checkOraImage(member,i)) { [i] return 10+i; }
        [i] i = i+1;
    }
    [abiCall,symbol,reader,cell] return abiCall(symbol("archive_read_next_header"),reader,cell,0,0,0,0,0)==1 ? 0 : 17;
}

unverified proc replaceGrouped(count,active,pixels,metadata,grouped) uses [load32,installs,docBytes,abiCall,symbol,sampleLayers,fixtureLayerData] {
    [installs] installs[0] = installs[0]+1;
    [fixtureLayerData,pixels] var lower = fixtureLayerData(pixels,0);
    [count,fixtureLayerData,pixels] var upper = count==2 ? fixtureLayerData(pixels,1) : 0;
    [installs] if (installs[1]==2) {
        [docBytes] var stride = docBytes();
        [count,active,abiCall,symbol,lower,upper,sampleLayers,stride] return count==2 && active==1 &&
            !abiCall(symbol("memcmp"),lower,sampleLayers[0],stride,0,0,0,0) &&
            !abiCall(symbol("memcmp"),upper,sampleLayers[1],stride,0,0,0,0);
    }
    [installs] if (installs[1]) {
        [count,active,load32,lower,metadata] return count==1 && active==0 &&
            load32(lower,0)==2155872256 && load32(metadata,0)==1 &&
            load32(metadata,4)==100 && !load32(metadata,8) && !load32(metadata,12);
    }
    [count,active,load32,lower,upper,metadata] return count==2 && active==1 &&
        load32(lower,0)==2155872256 && !load32(lower,12) &&
        !load32(upper,0) && load32(upper,12)==4278255360 &&
        load32(metadata,0)==1 && load32(metadata,4)==100 && !load32(metadata,8) && !load32(metadata,12) &&
        !load32(metadata,16) && load32(metadata,20)==5 && load32(metadata,24)==1 && load32(metadata,28)==1;
}

// A standard archive without the KritaCL extensions, an old two-plane
// archive and a stack with an invalid upper layer all use the same PNGs.
unverified proc testStackVariants(data,url) uses [rasterLimitIssue,oraUnpack,msg1,ns,classOf,msg,zipEntry,zipFinish,msg2,loadORA,installs,docWidth,docHeight,transparentPaper,celHold,installCelHold] {
    [oraUnpack,data] var members = oraUnpack(data);
    [msg1,members,ns] var red = msg1(members,"objectForKey:",ns("data/layer0.png"));
    [msg1,members,ns] var white = msg1(members,"objectForKey:",ns("data/paper.png"));
    [msg1,members,ns] var mime = msg1(members,"objectForKey:",ns("mimetype"));
    [installs] installs[1] = 1;
    [installCelHold] installCelHold(0,42);
    [] var i = 0;
    [i] while (i<5) {
        [i] var xml = i==0 ? "<image w='1200' h='800'><stack><layer src='data/layer0.png'/></stack></image>" :
            i==1 ? "<image w='1200' h='800'><stack><layer name='圖層 1' src='data/layer0.png'/><layer name='白紙' src='data/paper.png'/></stack></image>" :
            i==2 ? "<image w='1600' h='810'><stack><layer src='data/missing.png'/><layer src='data/layer0.png'/></stack></image>" :
            i==3 ? "<image w='7680' h='4321'><stack><layer src='data/layer0.png'/></stack></image>" :
            "<image w='7681' h='800'><stack><layer src='data/layer0.png'/></stack></image>";
        [msg,classOf] var archive = msg(classOf("NSMutableData"),"data");
        [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
        [zipEntry,archive,dir,mime,red,white,msg1,ns,xml,zipFinish,msg2,url] if (
            !zipEntry(archive,dir,"mimetype",mime) ||
            !zipEntry(archive,dir,"stack.xml",msg1(ns(xml),"dataUsingEncoding:",4)) ||
            !zipEntry(archive,dir,"data/layer0.png",red) ||
            !zipEntry(archive,dir,"data/paper.png",white) ||
            !zipFinish(archive,dir,4) || !msg2(archive,"writeToURL:atomically:",url,1)) { [] return 26; }
        [rasterLimitIssue] rasterLimitIssue[0] = 0;
        [loadORA,url,i] if (loadORA(url)!=(i<2)) { [i] return 27+i; }
        [rasterLimitIssue,i] if (rasterLimitIssue[0]!=(i>=3)) { [] return 49; }
        [transparentPaper,i,celHold] if (transparentPaper()!=(i==0) || celHold(0)!=1) { [] return 33; }
        [docWidth,docHeight] if (docWidth()!=1200 || docHeight()!=800) { [] return 32; }
        [i] i = i+1;
    }
    [installs] return installs[0]==3 ? 0 : 30;
}

// The invalid hold is on the upper layer. The lower layer will already
// have decoded, but neither hold can be applied before a complete commit.
unverified proc invalidOraHolds(data) uses [oraUnpack,oraXML,msg1,ns,oraStage,installs,celHold,transparentPaper] {
    [oraUnpack,data] var members = oraUnpack(data);
    [oraXML,msg1,members,ns] var root = oraXML(msg1(members,"objectForKey:",ns("stack.xml")));
    [msg1,root] var top = msg1(msg1(root,"childAtIndex:",0),"childAtIndex:",0);
    [msg1,top,ns] var attr = msg1(top,"attributeForName:",ns("kritacl:hold"));
    [attr] if (!attr) { [] return 0; }
    [] var i = 0;
    [i] while (i<6) {
        [i] var bad = i==0 ? "0" : i==1 ? "241" : i==2 ? "1.5" : i==3 ? "-2" : i==4 ? "1x" : "";
        [msg1,attr,ns,bad] msg1(attr,"setStringValue:",ns(bad));
        [oraStage,root,members,installs,celHold,transparentPaper] if (oraStage(root,members) || installs[0] ||
            celHold(0)!=11 || celHold(1)!=12 || !transparentPaper()) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc oraReopenTest(data,url) uses [loadORA,installs,msg,msg1,msg2,ns,oraXML,store32,testStackVariants,setPaperTransparent,transparentPaper,celHold,installCelHold,invalidOraHolds] {
    [setPaperTransparent] setPaperTransparent(1);
    [installCelHold] installCelHold(0,11);
    [installCelHold] installCelHold(1,12);
    [invalidOraHolds,data] if (!invalidOraHolds(data)) { [] return 37; }
    [loadORA,url,installs,transparentPaper] if (!loadORA(url) || installs[0]!=1 || transparentPaper()) { [] return 23; }
    [celHold] if (celHold(0)!=1 || celHold(1)!=240) { [] return 38; }
    [msg1,ns] var dtd = msg1(ns("<!DOCTYPE image><image w='1200' h='800'><stack/></image>"),"dataUsingEncoding:",4);
    [oraXML,dtd] if (oraXML(dtd)) { [] return 24; }
    [msg,data] var broken = msg(msg(data,"mutableCopy"),"autorelease");
    [store32,msg,broken] store32(msg(broken,"mutableBytes"),38,0);
    [msg2,broken,url,loadORA,installs] if (!msg2(broken,"writeToURL:atomically:",url,1) || loadORA(url) || installs[0]!=1) { [] return 25; }
    [testStackVariants,data,url] return testStackVariants(data,url);
}

// The merged PNG must have the same transparent holes as the visible
// plane, while the hidden white paper remains intact in the archive.
unverified proc checkOraTransparent(url,ptr) uses [state,sampleLayers,setPaperTransparent,saveORA,oraUnpack,readProjectFile,msg1,ns,checkStack,checkOraImage,installs,loadORA,transparentPaper] {
    [sampleLayers,ptr] sampleLayers[1] = ptr+7680000;
    [state,sampleLayers] state[9] = sampleLayers[0];
    [setPaperTransparent] setPaperTransparent(1);
    [saveORA,url] if (!saveORA(url)) { [] return 34; }
    [oraUnpack,readProjectFile,url] var parts = oraUnpack(readProjectFile(url));
    [checkStack,msg1,parts,ns,checkOraImage] if (!checkStack(msg1(parts,"objectForKey:",ns("stack.xml"))) ||
        !checkOraImage(msg1(parts,"objectForKey:",ns("mergedimage.png")),4) ||
        !checkOraImage(msg1(parts,"objectForKey:",ns("data/paper.png")),6)) { [] return 35; }
    [state,ptr] state[9] = ptr;
    [installs] installs[1] = 0;
    [setPaperTransparent] setPaperTransparent(0);
    [loadORA,url,transparentPaper] return loadORA(url) && transparentPaper() ? 0 : 36;
}

unverified proc testOraFile(url,ptr) uses [abiCall,symbol,store32,state,sampleLayers,saveORA,msg,msg1,classOf,load32,verifyMembers,oraReopenTest,installCelHold] {
    [state,ptr] state[9] = ptr;
    [sampleLayers,ptr] sampleLayers[0] = ptr+3840000;
    [sampleLayers,ptr] sampleLayers[1] = ptr+7680000;
    [abiCall,symbol,ptr] abiCall(symbol("memset"),ptr,255,3840000,0,0,0,0);
    [store32,ptr] store32(ptr,0,4294934399);
    [store32,sampleLayers] store32(sampleLayers[0],0,2155872256);
    [store32,sampleLayers] store32(sampleLayers[1],12,4278255360);
    [installCelHold] installCelHold(1,240);
    [saveORA,url] if (!saveORA(url)) { [] return 18; }
    [msg1,classOf,url] var data = msg1(classOf("NSData"),"dataWithContentsOfURL:",url);
    [msg,data] if (msg(data,"length")<54) { [] return 19; }
    [msg,data] var start = msg(data,"bytes");
    [load32,start] if (load32(start,0)!=67324752 || load32(start,8)%65536 || load32(start,26)!=8) { [] return 20; }
    // An incomplete edit must not replace the previously exported file.
    [sampleLayers] sampleLayers[1] = 0;
    [saveORA,url,msg1,data,classOf] if (saveORA(url) || !msg1(data,"isEqualToData:",msg1(classOf("NSData"),"dataWithContentsOfURL:",url))) { [] return 21; }
    [abiCall,symbol] var reader = abiCall(symbol("archive_read_new"),0,0,0,0,0,0,0);
    [reader] if (!reader) { [] return 22; }
    [verifyMembers,reader,data,ptr] var status = verifyMembers(reader,data,ptr);
    [abiCall,symbol,reader] abiCall(symbol("archive_read_free"),reader,0,0,0,0,0,0);
    [status,oraReopenTest,data,url] return status ? status : oraReopenTest(data,url);
}

// The selection of project dimensions must precede vector staging.
// Reject a simulated failed vector payload, then reopen the same file.
unverified proc variableORA(url,ptr,w,h) uses [setExtent,docWidth,docHeight,docBytes,abiCall,symbol,sampleLayers,store32,saveORA,loadORA,installs,setPaperTransparent,transparentPaper] {
    [setPaperTransparent] setPaperTransparent(0);
    [setExtent,w,h] if (!setExtent(w,h)) { [] return 40; }
    [docBytes] var stride = docBytes();
    [abiCall,symbol,ptr,stride] abiCall(symbol("memset"),ptr,0,3*stride,0,0,0,0);
    [abiCall,symbol,ptr,stride] abiCall(symbol("memset"),ptr,255,stride,0,0,0,0);
    [sampleLayers,ptr,stride] sampleLayers[0] = ptr+stride;
    [sampleLayers,ptr,stride] sampleLayers[1] = ptr+2*stride;
    [store32,sampleLayers,stride] store32(sampleLayers[0],stride-4,2155872256);
    [store32,sampleLayers] store32(sampleLayers[1],0,4278255360);
    [saveORA,url] if (!saveORA(url)) { [] return 41; }
    [setExtent] setExtent(41,39);
    [setPaperTransparent] setPaperTransparent(1);
    [installs] var commits = installs[0];
    [installs] installs[1] = 3;
    [loadORA,url,docWidth,docHeight,installs,commits,transparentPaper] if (loadORA(url) || !transparentPaper() || docWidth()!=41 ||
        docHeight()!=39 || installs[0]!=commits) { [] return 42; }
    [installs] installs[1] = 2;
    [loadORA,url,docWidth,docHeight,w,h,transparentPaper] if (!loadORA(url) || transparentPaper() || docWidth()!=w || docHeight()!=h) { [] return 43; }
    [] return 0;
}

// Verify both copies of the ZIP metadata, raw DEFLATE, CRC handling and
// the STORE fallback. Each byte in the 256-byte sample occurs only once.
unverified proc testZipMethods() uses [msg,msg1,classOf,ns,store32,load32,zipEntry,zipFinish,oraUnpack] {
    [msg,classOf] var data = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [msg1,ns] var mime = msg1(ns("image/openraster"),"dataUsingEncoding:",4);
    [msg1,classOf] var plain = msg1(classOf("NSMutableData"),"dataWithLength:",4096);
    [msg1,classOf] var unique = msg1(classOf("NSMutableData"),"dataWithLength:",256);
    [msg,unique] var bytes = msg(unique,"mutableBytes");
    [] var i = 0;
    [i] while (i<256) {
        [store32,bytes,i] store32(bytes,i,i*16843009+50462976);
        [i] i = i+4;
    }
    [zipEntry,data,dir,mime,plain,unique,zipFinish] if (!zipEntry(data,dir,"mimetype",mime) ||
        !zipEntry(data,dir,"repeat",plain) || !zipEntry(data,dir,"unique",unique) ||
        !zipFinish(data,dir,3)) { [] return 0; }
    [msg,data] var p = msg(data,"mutableBytes");
    [msg,dir] var q = msg(dir,"bytes");
    [load32,p,q] if (load32(p,8)%65536 || load32(p,26)!=8 || load32(q,8) || load32(q,42)) { [] return 0; }
    // First header and central directory record are each 54 bytes.
    [load32,p] var packed = load32(p,54+18);
    [packed,load32,p,q] if (packed<1 || packed>=4096 || load32(p,54+8)%65536!=8 ||
        load32(q,54+8)!=8*65536 || load32(q,54+20)!=packed || load32(q,54+24)!=4096 ||
        load32(p,54+22)!=4096 || load32(p,54+14)!=load32(q,54+16)) { [] return 0; }
    [packed] var next = 54+36+packed;
    [load32,p,q,next] if (load32(p,next+8)%65536 || load32(p,next+18)!=256 ||
        load32(q,106+8) || load32(q,106+42)!=next) { [] return 0; }
    [oraUnpack,data] var entries = oraUnpack(data);
    [msg1,entries,ns,plain,unique] if (!msg1(plain,"isEqualToData:",msg1(entries,"objectForKey:",ns("repeat"))) ||
        !msg1(unique,"isEqualToData:",msg1(entries,"objectForKey:",ns("unique")))) { [] return 0; }
    // Corrupt the compressed block itself, leaving its headers intact.
    [store32,p] store32(p,90,4294967295);
    [oraUnpack,data] return !oraUnpack(data);
}

// Exercise the archive independently of the two-layer test document.
// Generate paths inside XML and as separate ZIP names. Each mask carries
// its own layer number and coverage so collisions cannot pass unnoticed.
unverified proc manyOraXML(count) uses [capture,put,num,putOraPath,putOraMaskPath,msg1,ns,finish] {
    [capture] capture();
    [put] put("<image w='1' h='1' xmlns:kritacl='urn:kritacl:document:1'><stack>");
    [count] while (count>0) {
        [count] count = count-1;
        [put] put("<layer name='Repeated &amp; escaped &amp; long &amp; names &amp; with &amp; alpha &amp; coverage &amp; distinct &amp; indices &amp; ");
        [num,count] num(count);
        [put] put("' x='0' y='0' composite-op='svg:src-over' opacity='1.00' visibility='visible' src='");
        [putOraPath,count] putOraPath(count);
        [put] put("' kritacl:opacity-mask='");
        [putOraMaskPath,count] putOraMaskPath(count);
        [put] put("'/>");
    }
    [put] put("</stack></image>");
    [msg1,ns,finish] return msg1(ns(finish()),"dataUsingEncoding:",4);
}

unverified proc manyOraEntries(archive,dir,png) uses [msg1,classOf,msg,store32,oraSelectionCRC,zipEntry,oraPath,oraMaskPath] {
    [msg1,classOf] var mask = msg1(classOf("NSMutableData"),"dataWithLength:",29);
    [msg,mask] var p = msg(mask,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [store32,p] store32(p,0,827147083);
    [store32,p] store32(p,4,1);
    [store32,p] store32(p,8,1);
    [store32,p,oraSelectionCRC,msg,png] store32(p,20,oraSelectionCRC(msg(png,"bytes"),msg(png,"length")));
    [] var i = 0;
    [i] while (i<128) {
        [store32,p,i] store32(p,12,i);
        [store32,p,i] store32(p,24,255-i);
        [store32,p,oraSelectionCRC] store32(p,25,oraSelectionCRC(p,25));
        [zipEntry,archive,dir,oraPath,i,png,oraMaskPath,mask] if (!zipEntry(archive,dir,oraPath(i),png) ||
            !zipEntry(archive,dir,oraMaskPath(i),mask)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc manyOraCheck(files,png) uses [msg,msg1,oraXML,ns,oraMaskMembers,oraAttribute,oraPath,oraMaskPath,load32] {
    [oraXML,msg1,files,ns] var root = oraXML(msg1(files,"objectForKey:",ns("stack.xml")));
    [msg1,root] var stack = msg1(root,"childAtIndex:",0);
    [msg,files,stack,oraMaskMembers] if (msg(files,"count")!=258 || msg(stack,"childCount")!=128 ||
        oraMaskMembers(files)!=128) { [] return 0; }
    [oraPath,oraMaskPath] if (oraPath(12)!="data/layer12.png" || oraMaskPath(99)!="KritaCL/opacity/99.bin" ||
        oraPath(100)!="data/layer100.png" || oraMaskPath(127)!="KritaCL/opacity/127.bin") { [] return 0; }
    [] var i = 0;
    [i] while (i<128) {
        [msg1,stack,i] var node = msg1(stack,"childAtIndex:",127-i);
        [oraAttribute,node,oraPath,i,oraMaskPath] if (!oraAttribute(node,"src",oraPath(i)) ||
            !oraAttribute(node,"kritacl:opacity-mask",oraMaskPath(i))) { [] return 0; }
        [msg1,files,ns,oraMaskPath,i] var mask = msg1(files,"objectForKey:",ns(oraMaskPath(i)));
        [msg,mask] var p = msg(mask,"bytes");
        [msg,mask,load32,p,i,msg1,png,files,ns,oraPath] if (msg(mask,"length")!=29 ||
            load32(p,12)!=i || load32(p,24)%256!=255-i ||
            !msg1(png,"isEqualToData:",msg1(files,"objectForKey:",ns(oraPath(i))))) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc testManyOra() uses [msg,msg1,classOf,ns,oraRender,manyOraXML,zipEntry,manyOraEntries,zipFinish,oraZipLayout,manyOraCheck,oraUnpack,oraPath] {
    [msg,classOf] var archive = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [msg1,ns] var mime = msg1(ns("image/openraster"),"dataUsingEncoding:",4);
    [oraRender] var png = oraRender(0,1,1);
    [manyOraXML] var xml = manyOraXML(128);
    [msg,xml,zipEntry,archive,dir,mime,manyOraEntries,png] if (msg(xml,"length")<=32768 ||
        !zipEntry(archive,dir,"mimetype",mime) || !zipEntry(archive,dir,"stack.xml",xml) ||
        !manyOraEntries(archive,dir,png)) { [] return 0; }
    [msg1,classOf,archive] var duplicate = msg1(classOf("NSMutableData"),"dataWithData:",archive);
    [zipFinish,archive,dir,oraZipLayout,manyOraCheck,oraUnpack,png] if (zipFinish(archive,dir,257) ||
        !zipFinish(archive,dir,258) || oraZipLayout(archive,0)!=258 ||
        oraZipLayout(archive,1) || oraZipLayout(archive,2) ||
        !manyOraCheck(oraUnpack(archive),png)) { [] return 0; }
    // Duplicate names still fail even when both declarations are late.
    [zipEntry,duplicate,dir,oraPath,png,zipFinish,oraUnpack] return zipEntry(duplicate,dir,oraPath(100),png) &&
        zipFinish(duplicate,dir,259) && !oraUnpack(duplicate);
}

// Simulate declared sizes in a small central directory. Never ask the
// inflater to allocate these records. Test the 576 MiB ordinary budget
// separately from the 640 MiB total shared by ORA and KRA.
unverified proc testOraZipBudget() uses [msg,msg1,classOf,ns,zipEntry,oraPath,oraMaskPath,zipFinish,store32,oraZipLayout,rasterLimitIssue] {
    [msg,classOf] var archive = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [msg1,ns] var mime = msg1(ns("image/openraster"),"dataUsingEncoding:",4);
    [zipEntry,archive,dir,mime] if (!zipEntry(archive,dir,"mimetype",mime)) { [] return 0; }
    [] var i = 0;
    [] var layer = 0;
    [i] while (i<4) {
        [msg,dir] layer = msg(dir,"length")+24;
        [zipEntry,archive,dir,oraPath,i,mime] if (!zipEntry(archive,dir,oraPath(i),mime)) { [] return 0; }
        [store32,msg,dir,layer,i,mime] store32(msg(dir,"mutableBytes"),layer,150994944-(i==3 ? msg(mime,"length") : 0));
        [i] i = i+1;
    }
    [] var mask = 0;
    [i] while (i<6) {
        [msg,dir] mask = msg(dir,"length")+24;
        [zipEntry,archive,dir,oraMaskPath,i,mime] if (!zipEntry(archive,dir,oraMaskPath(i-4),mime)) { [] return 0; }
        [store32,msg,dir,mask] store32(msg(dir,"mutableBytes"),mask,33554432);
        [i] i = i+1;
    }
    [msg,archive] var start = msg(archive,"length");
    [zipFinish,archive,dir,oraZipLayout] if (!zipFinish(archive,dir,7) ||
        oraZipLayout(archive,0)!=7 || oraZipLayout(archive,2)!=7) { [] return 0; }
    [msg,archive,start] var records = msg(archive,"mutableBytes")+start;
    [store32,records,mask] store32(records,mask,33554433);
    [rasterLimitIssue] rasterLimitIssue[0] = 0;
    [oraZipLayout,archive,rasterLimitIssue] if (oraZipLayout(archive,0) || rasterLimitIssue[0]!=4) { [] return 0; }
    [store32,records,mask] store32(records,mask,33554431);
    [store32,records,layer,msg,mime] store32(records,layer,150994945-msg(mime,"length"));
    [rasterLimitIssue] rasterLimitIssue[0] = 0;
    [oraZipLayout,archive,rasterLimitIssue] return !oraZipLayout(archive,0) && rasterLimitIssue[0]==4;
}

// A syntactically valid manifest at the size boundary parses, but one
// additional space prevents both writing and reading.
unverified proc testOraXMLLimit() uses [rasterLimitIssue,msg1,msg3,ns,msg,classOf,oraXML,zipEntry] {
    [msg,classOf] var archive = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [msg3,ns] var padded = msg3(ns("<image><stack/></image>"),"stringByPaddingToLength:withString:startingAtIndex:",2097152,ns(" "),0);
    [msg1,padded] var data = msg1(padded,"dataUsingEncoding:",4);
    [msg1,padded,ns] var excess = msg1(msg1(padded,"stringByAppendingString:",ns(" ")),"dataUsingEncoding:",4);
    [oraXML,data,excess,zipEntry,archive,dir,rasterLimitIssue] return oraXML(data) && !oraXML(excess) &&
        zipEntry(archive,dir,"stack.xml",data) && !zipEntry(archive,dir,"stack.xml",excess) && rasterLimitIssue[0]==6;
}

// Check literal interchange names, including our non-baseline Exclusion
// extension. Do not conflate Source Over blending with Plus.
unverified proc checkOraOperators() uses [fixtureMode,oraXML,oraStack,msg1,ns,oraAttribute,oraMode,oraArchive] {
    [] var i = 0;
    [i] while (i<12) {
        [fixtureMode,i] fixtureMode[0] = i+1;
        [oraXML,oraStack] var root = oraXML(oraStack(2));
        [msg1,root] var node = msg1(msg1(root,"childAtIndex:",0),"childAtIndex:",0);
        [i] var op = i==0 ? "svg:src-over" : i==1 ? "svg:multiply" : i==2 ? "svg:screen" :
            i==3 ? "svg:overlay" : i==4 ? "svg:darken" : i==5 ? "svg:lighten" :
            i==6 ? "svg:difference" : i==7 ? "kritacl:exclusion" : i==8 ? "svg:hard-light" :
            i==9 ? "svg:color-dodge" : i==10 ? "svg:color-burn" : "svg:soft-light";
        [oraAttribute,node,op,oraMode,i] if (!oraAttribute(node,"composite-op",op) || oraMode(node)!=i) { [] return 0; }
        [i] if (i==7) {
            [msg1,node,ns] var attr = msg1(node,"attributeForName:",ns("composite-op"));
            [msg1,attr,ns] msg1(attr,"setStringValue:",ns("svg:exclusion"));
            [oraMode,node] if (oraMode(node)!=7) { [] return 0; }
            [msg1,attr,ns] msg1(attr,"setStringValue:",ns("svg:plus"));
            [oraMode,node] if (oraMode(node)!= -1) { [] return 0; }
        }
        [i] i = i+1;
    }
    [fixtureMode] fixtureMode[0] = 13;
    [oraArchive] var rejected = !oraArchive();
    [fixtureMode] fixtureMode[0] = 0;
    [rejected] return rejected;
}

unverified proc testOra() uses [cocoaInit,library,msg,msg1,msg2,classOf,graphicsInit,memAlloc,memFree,ns,testOraFile,put,variableORA,nameChecks,testZipMethods,testManyOra,testOraXMLLimit,testOraZipBudget,checkOraTransparent,checkOraOperators] {
    [cocoaInit,library] if (!cocoaInit() || !library("/usr/lib/libarchive.2.dylib")) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit] if (!graphicsInit()) { [] return 1; }
    [memAlloc] var ptr = memAlloc(11520000);
    [ptr] if (!ptr) { [] return 1; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("ora"));
    [testOraFile,url,ptr] var status = testOraFile(url,ptr);
    [status] if (!status) { [checkOraTransparent,url,ptr] status = checkOraTransparent(url,ptr); }
    [status,testZipMethods] if (!status && !testZipMethods()) { [] status = 45; }
    [status,testManyOra] if (!status && !testManyOra()) { [] status = 47; }
    [status,testOraZipBudget] if (!status && !testOraZipBudget()) { [] status = 50; }
    [status,testOraXMLLimit] if (!status && !testOraXMLLimit()) { [] status = 48; }
    [status] if (!status) { [variableORA,url,ptr] status = variableORA(url,ptr,7680,7); }
    [status] if (!status) { [variableORA,url,ptr] status = variableORA(url,ptr,65,7679); }
    [status] if (!status) { [variableORA,url,ptr] status = variableORA(url,ptr,1,1); }
    [status,checkOraOperators] if (!status && !checkOraOperators()) { [] status = 46; }
    [status,nameChecks] if (!status && (nameChecks[0]!=12 || nameChecks[1])) { [] status = 44; }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [memFree,ptr] memFree(ptr);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("OpenRaster 258-entry ZIP, XML limits, variable sizes, rollback, layers and preview OK\n"); }
    [status] return status;
}

// The document integration suite exercises the optional vector payload.
unverified proc projectAttributes() uses [] { [] return 0; }
unverified proc projectSheet(archive,directory) uses [] { [] return 0; }
unverified proc projectPixels(pixels) uses [] { [pixels] return pixels; }
unverified proc projectStage(root,members) uses [installs,docWidth,docHeight,oraNumber,oraAttr] {
    [installs,docWidth,docHeight,oraNumber,oraAttr,root] return installs[1]!=3 &&
        docWidth()==oraNumber(oraAttr(root,"w",""),0) && docHeight()==oraNumber(oraAttr(root,"h",""),0);
}
unverified proc projectInstall(token) uses [] { [] return 1; }
unverified proc deepPreviewMatches(stack,count,pixels,scratch) uses [] { [] return 1; }
unverified proc draftRelinquish(url) uses [] { [] return 0; }
unverified proc bindSavedProject(url) uses [] { [] return 1; }

unverified proc allowCopyURL(url) uses [] { [] return 1; }
