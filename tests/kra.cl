// Share the two simulated layer descriptors from the OpenRaster tests.
// Independently check native paint-device data, not just the preview.
unverified proc checkKraXML(data) uses [msg,msg1,msg3,classOf,ns,oraIs,oraAttribute,transparentPaper] {
    [msg3,msg,classOf,data] var doc = msg3(msg(classOf("NSXMLDocument"),"alloc"),"initWithData:options:error:",data,524288,0);
    [doc] if (!doc) { [] return 0; }
    [msg,doc] msg(doc,"autorelease");
    [msg,doc] var root = msg(doc,"rootElement");
    [msg,doc,oraIs,root,oraAttribute] if (!oraIs(msg(msg(doc,"DTD"),"name"),"DOC") ||
        !oraIs(msg(root,"name"),"DOC") || !oraAttribute(root,"syntaxVersion","2.0")) { [] return 0; }
    [msg1,msg,root,ns] var image = msg(msg1(root,"elementsForName:",ns("IMAGE")),"firstObject");
    [oraAttribute,image] if (!oraAttribute(image,"width","1200") || !oraAttribute(image,"height","800") ||
        !oraAttribute(image,"name","KritaCL") || !oraAttribute(image,"mime","application/x-kra") ||
        !oraAttribute(image,"colorspacename","RGBA") || !oraAttribute(image,"x-res","72") ||
        !oraAttribute(image,"y-res","72")) { [] return 0; }
    [msg1,msg,image,ns] var stack = msg(msg1(image,"elementsForName:",ns("layers")),"firstObject");
    [msg1,stack,ns] var layers = msg1(stack,"elementsForName:",ns("layer"));
    [transparentPaper] var clear = transparentPaper();
    [msg,layers,clear] if (msg(layers,"count")!=3-clear) { [] return 0; }
    [msg1,layers] var top = msg1(layers,"objectAtIndex:",0);
    [msg1,layers] var bottom = msg1(layers,"objectAtIndex:",1);
    [clear,msg1,layers] var paper = clear ? 0 : msg1(layers,"objectAtIndex:",2);
    [oraAttribute,image,clear,paper] if (oraAttribute(image,"kritacl:paper","none")!=clear ||
        (!clear && (!oraAttribute(paper,"visible","1") || !oraAttribute(paper,"filename","paper")))) { [] return 0; }
    [oraAttribute,top,bottom] return oraAttribute(top,"filename","layer2") &&
        oraAttribute(top,"nodetype","paintlayer") && oraAttribute(top,"channellockflags","1110") &&
        oraAttribute(top,"compositeop","multiply") && oraAttribute(top,"opacity","13") &&
        oraAttribute(top,"visible","0") && oraAttribute(top,"selected","true") &&
        oraAttribute(bottom,"name","星河 '雲' & <月> \"青\" 🌙") &&
        oraAttribute(bottom,"filename","layer1") && oraAttribute(bottom,"opacity","255") &&
        oraAttribute(bottom,"visible","1");
}

unverified proc checkKraTransparent(url) uses [state,sampleLayers,setPaperTransparent,saveKRA,unpackRasterZip,readProjectFile,checkKraXML,msg1,ns,msg,checkOraImage] {
    [state,sampleLayers] state[9] = sampleLayers[0];
    [setPaperTransparent] setPaperTransparent(1);
    [saveKRA,url] if (!saveKRA(url)) { [] return 22; }
    [unpackRasterZip,readProjectFile,url] var parts = unpackRasterZip(readProjectFile(url),2);
    [checkKraXML,msg1,parts,ns,msg,checkOraImage] return
        checkKraXML(msg1(parts,"objectForKey:",ns("maindoc.xml"))) &&
        checkOraImage(msg1(parts,"objectForKey:",ns("mergedimage.png")),4) &&
        msg(parts,"count")==11 && !msg1(parts,"objectForKey:",ns("KritaCL/layers/paper")) ? 0 : 23;
}

unverified proc verifyKraDevice(data,index) uses [msg,abiCall,symbol,utf,len,load32] {
    [msg,data] var n = msg(data,"length");
    [msg,data] var p = msg(data,"bytes");
    [index] var header = index==0 ? "VERSION 2\nTILEWIDTH 64\nTILEHEIGHT 64\nPIXELSIZE 4\nDATA 1\n0,0,LZF,16385\n" :
        index==1 ? "VERSION 2\nTILEWIDTH 64\nTILEHEIGHT 64\nPIXELSIZE 4\nDATA 1\n1152,768,LZF,16385\n" :
        "VERSION 2\nTILEWIDTH 64\nTILEHEIGHT 64\nPIXELSIZE 4\nDATA 247\n0,0,LZF,16385\n";
    [len,header] var k = len(header);
    [p,n,k,abiCall,symbol,utf,header,load32] if (!p || n<k+16385 ||
        abiCall(symbol("memcmp"),p,utf(header),k,0,0,0,0) || load32(p,k)%256) { [] return 0; }
    // The first tile stores half-transparent red as straight (0,0,255,128).
    [index] if (!index) {
        [n,k,load32,p] return n==k+16385 && load32(p,k+1)==2164195328 && !load32(p,k+5);
    }
    // Final partial 64x64 tile has 48x32 in-canvas samples.
    [index] if (index==1) {
        [n,k,load32,p] return n==k+16385 && !load32(p,k+1) &&
            load32(p,k+1+4*(31*64+47))==4278255360 && !load32(p,k+1+4*(31*64+48));
    }
    [n,p,k,load32] return n>247*16385 && load32(p,k+1)==4294967295 &&
        load32(p,n-16384+4*(31*64+47))==4294967295 && !load32(p,n-16384+4*(31*64+48));
}

unverified proc verifyKraArchive(reader,data,cell) uses [abiCall,symbol,msg,msg1,classOf,load64,ns,oraIs,checkKraXML,verifyKraDevice,load32] {
    [abiCall,symbol,reader] if (abiCall(symbol("archive_read_support_format_zip"),reader,0,0,0,0,0,0)) { [] return 11; }
    [abiCall,symbol,reader,msg,data] if (abiCall(symbol("archive_read_open_memory"),reader,msg(data,"bytes"),msg(data,"length"),0,0,0,0)) { [] return 12; }
    [] var i = 0;
    [] var checks = 0;
    [i] while (i<14) {
        [abiCall,symbol,reader,cell] if (abiCall(symbol("archive_read_next_header"),reader,cell,0,0,0,0,0)) { [] return 13; }
        [load64,cell] var entry = load64(cell);
        [abiCall,symbol,entry] var path = abiCall(symbol("archive_entry_pathname"),entry,0,0,0,0,0,0);
        [msg1,classOf,path] var name = msg1(classOf("NSString"),"stringWithUTF8String:",path);
        [abiCall,symbol,entry] var bytes = abiCall(symbol("archive_entry_size"),entry,0,0,0,0,0,0);
        [bytes] if (bytes<1 || bytes>33554432) { [] return 14; }
        [msg1,classOf,bytes] var member = msg1(classOf("NSMutableData"),"dataWithLength:",bytes);
        [abiCall,symbol,reader,msg,member,bytes] if (abiCall(symbol("archive_read_data"),reader,msg(member,"mutableBytes"),bytes,0,0,0,0)!=bytes) { [] return 15; }
        [oraIs,name] if (oraIs(name,"maindoc.xml")) {
            [checkKraXML,member] if (!checkKraXML(member)) { [] return 16; }
            [checks] checks = checks+1;
        }
        [oraIs,name] if (oraIs(name,"KritaCL/layers/layer1")) {
            [verifyKraDevice,member] if (!verifyKraDevice(member,0)) { [] return 17; }
            [checks] checks = checks+2;
        }
        [oraIs,name] if (oraIs(name,"KritaCL/layers/layer2")) {
            [verifyKraDevice,member] if (!verifyKraDevice(member,1)) { [] return 18; }
            [checks] checks = checks+4;
        }
        [oraIs,name] if (oraIs(name,"KritaCL/layers/paper")) {
            [verifyKraDevice,member] if (!verifyKraDevice(member,2)) { [] return 19; }
            [checks] checks = checks+8;
        }
        [msg1,name,ns] if (msg1(name,"hasSuffix:",ns(".defaultpixel"))) {
            [bytes,load32,msg,member] if (bytes!=4 || load32(msg(member,"bytes"),0)) { [] return 20; }
            [checks] checks = checks+16;
        }
        [i] i = i+1;
    }
    [checks,abiCall,symbol,reader,cell] return checks==63 &&
        abiCall(symbol("archive_read_next_header"),reader,cell,0,0,0,0,0)==1 ? 0 : 21;
}

unverified proc testKraFile(url,ptr) uses [state,sampleLayers,abiCall,symbol,store32,saveKRA,importKra,msg1,msg2,classOf,verifyKraArchive,load32,zipEntry,msg,ns,zipFinish,fixtureMode,readProjectFile] {
    [state,ptr] state[9] = ptr;
    [sampleLayers,ptr] sampleLayers[0] = ptr+3840000;
    [sampleLayers,ptr] sampleLayers[1] = ptr+7680000;
    [abiCall,symbol,ptr] abiCall(symbol("memset"),ptr,255,3840000,0,0,0,0);
    [store32,ptr] store32(ptr,0,4294934399);
    [store32,sampleLayers] store32(sampleLayers[0],0,2155872256);
    [store32,sampleLayers] store32(sampleLayers[1],3839996,4278255360);
    [saveKRA,url] if (!saveKRA(url)) { [] return 2; }
    [ptr] var dst = ptr+11520000;
    [importKra,dst,url,load32] if (!importKra(dst,url) || load32(dst,0)!=4294934399 || load32(dst,3839996)!=4294967295) { [] return 3; }
    [msg1,classOf,url] var data = msg1(classOf("NSData"),"dataWithContentsOfURL:",url);
    // No unknown blend mode may be silently mapped to the last mode,
    // and a rejected export cannot replace a previously saved copy.
    [fixtureMode] fixtureMode[0] = 13;
    [saveKRA,url,msg1,data,readProjectFile] if (saveKRA(url) ||
        !msg1(data,"isEqualToData:",readProjectFile(url))) { [] return 24; }
    [fixtureMode] fixtureMode[0] = 0;
    // The full white paper device alone is over 4 MB before ZIP
    // compression. Keep the first MIME member uncompressed.
    [msg,data] var start = msg(data,"bytes");
    [start,msg,data,load32] if (!start || msg(data,"length")<57 || msg(data,"length")>1048576 ||
        load32(start,8)%65536 || load32(start,26)!=8 || load32(start,18)!=19) { [] return 7; }
    [abiCall,symbol] var reader = abiCall(symbol("archive_read_new"),0,0,0,0,0,0,0);
    [reader] if (!reader) { [] return 4; }
    [verifyKraArchive,reader,data,ptr] var status = verifyKraArchive(reader,data,ptr);
    [abiCall,symbol,reader] abiCall(symbol("archive_read_free"),reader,0,0,0,0,0,0);
    [status] if (status) { [status] return status; }
    // A file with a preview but no merged image cannot be imported.
    [msg,classOf] var partial = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [msg1,ns] var mime = msg1(ns("application/x-krita"),"dataUsingEncoding:",4);
    [zipEntry,partial,dir,mime,zipFinish,msg2,url] if (!zipEntry(partial,dir,"mimetype",mime) ||
        !zipEntry(partial,dir,"maindoc.xml",mime) || !zipEntry(partial,dir,"preview.png",mime) ||
        !zipFinish(partial,dir,3) || !msg2(partial,"writeToURL:atomically:",url,1)) { [] return 5; }
    [importKra,dst,url,load32] return !importKra(dst,url) && load32(dst,0)==4294934399 ? 0 : 6;
}

unverified proc testKra() uses [cocoaInit,library,msg,msg1,msg2,classOf,graphicsInit,memAlloc,memFree,ns,testKraFile,put,checkKraTransparent] {
    [cocoaInit,library] if (!cocoaInit() || !library("/usr/lib/libarchive.2.dylib")) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit] if (!graphicsInit()) { [] return 1; }
    [memAlloc] var ptr = memAlloc(15360000);
    [ptr] if (!ptr) { [] return 1; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("kra"));
    [testKraFile,url,ptr] var status = testKraFile(url,ptr);
    [status] if (!status) { [checkKraTransparent,url] status = checkKraTransparent(url); }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [memFree,ptr] memFree(ptr);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("KRA XML, native paint tiles and merged image OK\n"); }
    [status] return status;
}

unverified proc kraSheetMode() uses [] { [] return 0; }
unverified proc kraSheetPixels() uses [] { [] return 0; }
