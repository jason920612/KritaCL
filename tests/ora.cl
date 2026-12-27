unverified proc layerGroup(i) uses [] { [] return 0; }
unverified proc layerMask(i) uses [] { [] return 0; }
// Two reordered planes. Lower left as sparse 50% red on transparent.
// Upper is hidden and selected. Never bake its 5% opacity into its PNG.
buffer state[10];
buffer sampleLayers[2];
buffer nameChecks[2];
buffer installs[2];
unverified proc drawUI(w,h) uses [] { [] return 0; }
unverified proc layerCount() uses [] { [] return 2; }
unverified proc layerActive() uses [] { [] return 1; }
unverified proc layerId(i) uses [] { [i] return 2-i; }
unverified proc layerOpacity(i) uses [] { [i] return i ? 5 : 100; }
unverified proc layerVisible(i) uses [] { [i] return !i; }
unverified proc layerMode(i) uses [] { [i] return i ? 1 : 0; }
unverified proc layerLock(i) uses [] { [i] return i; }
unverified proc layerPointer(i) uses [sampleLayers] { [sampleLayers,i] return sampleLayers[i]; }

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

unverified proc checkStack(data) uses [msg,msg1,msg3,classOf,ns,oraAttribute] {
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

unverified proc replaceDocument(count,active,pixels,metadata) uses [load32,installs,docBytes,abiCall,symbol,sampleLayers] {
    [installs] installs[0] = installs[0]+1;
    [installs] if (installs[1]==2) {
        [docBytes] var stride = docBytes();
        [count,active,abiCall,symbol,pixels,sampleLayers,stride] return count==2 && active==1 &&
            !abiCall(symbol("memcmp"),pixels,sampleLayers[0],stride,0,0,0,0) &&
            !abiCall(symbol("memcmp"),pixels+stride,sampleLayers[1],stride,0,0,0,0);
    }
    [installs] if (installs[1]) {
        [count,active,load32,pixels,metadata] return count==1 && active==0 &&
            load32(pixels,0)==2155872256 && load32(metadata,0)==1 &&
            load32(metadata,4)==100 && !load32(metadata,8) && !load32(metadata,12);
    }
    [count,active,load32,pixels,metadata] return count==2 && active==1 &&
        load32(pixels,0)==2155872256 && !load32(pixels,12) &&
        !load32(pixels,3840000) && load32(pixels,3840012)==4278255360 &&
        load32(metadata,0)==1 && load32(metadata,4)==100 && !load32(metadata,8) && !load32(metadata,12) &&
        !load32(metadata,16) && load32(metadata,20)==5 && load32(metadata,24)==1 && load32(metadata,28)==1;
}

// A standard archive without the KritaCL extensions, an old two-plane
// archive and a stack with an invalid upper layer all use the same PNGs.
unverified proc testStackVariants(data,url) uses [oraUnpack,msg1,ns,classOf,msg,zipEntry,zipFinish,msg2,loadORA,installs,docWidth,docHeight] {
    [oraUnpack,data] var members = oraUnpack(data);
    [msg1,members,ns] var red = msg1(members,"objectForKey:",ns("data/layer0.png"));
    [msg1,members,ns] var white = msg1(members,"objectForKey:",ns("data/paper.png"));
    [msg1,members,ns] var mime = msg1(members,"objectForKey:",ns("mimetype"));
    [installs] installs[1] = 1;
    [] var i = 0;
    [i] while (i<5) {
        [i] var xml = i==0 ? "<image w='1200' h='800'><stack><layer src='data/layer0.png'/></stack></image>" :
            i==1 ? "<image w='1200' h='800'><stack><layer name='圖層 1' src='data/layer0.png'/><layer name='白紙' src='data/paper.png'/></stack></image>" :
            i==2 ? "<image w='1600' h='810'><stack><layer src='data/missing.png'/><layer src='data/layer0.png'/></stack></image>" :
            i==3 ? "<image w='4096' h='1025'><stack><layer src='data/layer0.png'/></stack></image>" :
            "<image w='4097' h='800'><stack><layer src='data/layer0.png'/></stack></image>";
        [msg,classOf] var archive = msg(classOf("NSMutableData"),"data");
        [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
        [zipEntry,archive,dir,mime,red,white,msg1,ns,xml,zipFinish,msg2,url] if (
            !zipEntry(archive,dir,"mimetype",mime) ||
            !zipEntry(archive,dir,"stack.xml",msg1(ns(xml),"dataUsingEncoding:",4)) ||
            !zipEntry(archive,dir,"data/layer0.png",red) ||
            !zipEntry(archive,dir,"data/paper.png",white) ||
            !zipFinish(archive,dir,4) || !msg2(archive,"writeToURL:atomically:",url,1)) { [] return 26; }
        [loadORA,url,i] if (loadORA(url)!=(i<2)) { [i] return 27+i; }
        [docWidth,docHeight] if (docWidth()!=1200 || docHeight()!=800) { [] return 32; }
        [i] i = i+1;
    }
    [installs] return installs[0]==3 ? 0 : 30;
}

unverified proc oraReopenTest(data,url) uses [loadORA,installs,msg,msg1,msg2,ns,oraXML,store32,testStackVariants] {
    [loadORA,url,installs] if (!loadORA(url) || installs[0]!=1) { [] return 23; }
    [msg1,ns] var dtd = msg1(ns("<!DOCTYPE image><image w='1200' h='800'><stack/></image>"),"dataUsingEncoding:",4);
    [oraXML,dtd] if (oraXML(dtd)) { [] return 24; }
    [msg,data] var broken = msg(msg(data,"mutableCopy"),"autorelease");
    [store32,msg,broken] store32(msg(broken,"mutableBytes"),38,0);
    [msg2,broken,url,loadORA,installs] if (!msg2(broken,"writeToURL:atomically:",url,1) || loadORA(url) || installs[0]!=1) { [] return 25; }
    [testStackVariants,data,url] return testStackVariants(data,url);
}

unverified proc testOraFile(url,ptr) uses [abiCall,symbol,store32,state,sampleLayers,saveORA,msg,msg1,classOf,load32,verifyMembers,oraReopenTest] {
    [state,ptr] state[9] = ptr;
    [sampleLayers,ptr] sampleLayers[0] = ptr+3840000;
    [sampleLayers,ptr] sampleLayers[1] = ptr+7680000;
    [abiCall,symbol,ptr] abiCall(symbol("memset"),ptr,255,3840000,0,0,0,0);
    [store32,ptr] store32(ptr,0,4294934399);
    [store32,sampleLayers] store32(sampleLayers[0],0,2155872256);
    [store32,sampleLayers] store32(sampleLayers[1],12,4278255360);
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
unverified proc variableORA(url,ptr,w,h) uses [setExtent,docWidth,docHeight,docBytes,abiCall,symbol,sampleLayers,store32,saveORA,loadORA,installs] {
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
    [installs] var commits = installs[0];
    [installs] installs[1] = 3;
    [loadORA,url,docWidth,docHeight,installs,commits] if (loadORA(url) || docWidth()!=41 ||
        docHeight()!=39 || installs[0]!=commits) { [] return 42; }
    [installs] installs[1] = 2;
    [loadORA,url,docWidth,docHeight,w,h] if (!loadORA(url) || docWidth()!=w || docHeight()!=h) { [] return 43; }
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

unverified proc testOra() uses [cocoaInit,library,msg,msg1,msg2,classOf,graphicsInit,memAlloc,memFree,ns,testOraFile,put,variableORA,nameChecks,testZipMethods] {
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
    [status,testZipMethods] if (!status && !testZipMethods()) { [] status = 45; }
    [status] if (!status) { [variableORA,url,ptr] status = variableORA(url,ptr,4096,7); }
    [status] if (!status) { [variableORA,url,ptr] status = variableORA(url,ptr,65,4095); }
    [status] if (!status) { [variableORA,url,ptr] status = variableORA(url,ptr,1,1); }
    [status,nameChecks] if (!status && (nameChecks[0]!=10 || nameChecks[1])) { [] status = 44; }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [memFree,ptr] memFree(ptr);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("OpenRaster variable sizes, rollback, XML, layers and preview OK\n"); }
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
