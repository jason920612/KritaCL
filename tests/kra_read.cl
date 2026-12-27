unverified proc layerGroup(i) uses [] { [i] return i%4; }
unverified proc layerMask(i) uses [] { [i] return i==9 ? 12 : 0; }
// Simulate a full 12-layer workspace, including a completely empty plane.
// All twelve blend modes, visibility, alpha lock and varying opacity must
// survive without relying on the flattened white preview.
buffer state[10];
buffer devices[12];
buffer commits[1];
buffer nameChecks[2];
buffer kraPaperState[1];
unverified proc transparentPaper() uses [kraPaperState] { [kraPaperState] return kraPaperState[0]; }
unverified proc setPaperTransparent(flag) uses [kraPaperState] { [kraPaperState,flag] kraPaperState[0] = flag; [] return 1; }
unverified proc celHold(i) uses [] { [] return 1; }
unverified proc installCelHold(i,duration) uses [] { [] return 1; }
unverified proc drawUI(w,h) uses [] { [] return 0; }
unverified proc layerCount() uses [] { [] return 12; }
unverified proc layerActive() uses [] { [] return 7; }
unverified proc layerId(i) uses [] { [i] return 12-i; }
unverified proc layerOpacity(i) uses [] { [i] return i==11 ? 100 : i*9; }
unverified proc layerVisible(i) uses [] { [i] return i%3!=0; }
unverified proc layerMode(i) uses [] { [i] return i; }
unverified proc layerLock(i) uses [] { [i] return i%2; }
unverified proc layerRead(i) uses [devices] { [devices,i] return devices[i]; }

unverified proc layerName(i) uses [ns,capture,put,num,finish,layerId] {
    [i] if (i==11) { [ns] return ns("星河 '雲' & <月> \"青\" 🌙"); }
    [i] if (i==5) { [ns] return ns("A &amp; B </layer> <?xml?>"); }
    [capture] capture();
    [put] put("圖層 ");
    [num,layerId,i] num(layerId(i));
    [ns,finish] return ns(finish());
}

unverified proc installLayerName(i,text) uses [nameChecks,commits,msg1,layerName,ns] {
    [commits,ns,layerName,i] var expected = commits[0]==2 ? ns("紫 & <月> '葉' \"青\"") : layerName(i);
    [msg1,text,expected] if (!msg1(text,"isEqualToString:",expected)) { [nameChecks] nameChecks[1] = 1; }
    [nameChecks] nameChecks[0] = nameChecks[0]+1;
    [] return 1;
}

unverified proc replaceGrouped(count,active,pixels,metadata,grouped) uses [commits,abiCall,symbol,devices,load32,layerOpacity,layerVisible,layerLock,layerMode,layerMask,layerGroup,assertNativeInstall,docBytes,fixtureLayerData] {
    [commits] commits[0] = commits[0]+1;
    [count] if (count==1) { [assertNativeInstall,active,pixels,metadata,fixtureLayerData] return assertNativeInstall(active,fixtureLayerData(pixels,0),metadata); }
    [count,active] if (count!=12 || active!=7) { [] return 0; }
    [docBytes] var stride = docBytes();
    [] var i = 0;
    [i,count] while (i<count) {
        [abiCall,symbol,pixels,i,devices,stride,fixtureLayerData] if (abiCall(symbol("memcmp"),fixtureLayerData(pixels,i),devices[i],stride,0,0,0,0)) { [] return 0; }
        [load32,metadata,i,layerOpacity,layerVisible,layerLock,layerMode,layerMask,layerGroup] if (
            load32(metadata,i*16)!=layerVisible(i) || load32(metadata,i*16+4)!=layerOpacity(i) ||
            load32(metadata,i*16+8)!=layerMode(i) || load32(metadata,i*16+12)!=layerLock(i)+layerGroup(i)*2+layerMask(i)*8) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

// Rebuild a valid ZIP with a damaged native device. This exercises the
// whole open path including CRC verification, without touching real files.
unverified proc invalidKraArchive(members,url) uses [msg,msg1,msg2,classOf,ns,zipEntry,zipFinish,kraMember,loadKRA,commits,setExtent,docWidth,docHeight] {
    [msg,classOf] var out = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [] var i = 0;
    [i] while (i<44) {
        [i,kraMember] var path = i==0 ? "mimetype" : i==1 ? "maindoc.xml" : i==2 ? "mergedimage.png" :
            i==3 ? "preview.png" : i==4 ? "KritaCL/annotations/icc" :
            kraMember((i-5)/3-1,(i-5)%3==0 ? "" : (i-5)%3==1 ? ".defaultpixel" : ".icc");
        [msg1,members,ns,path] var data = msg1(members,"objectForKey:",ns(path));
        [zipEntry,out,dir,path,data] if (!zipEntry(out,dir,path,data)) { [] return 0; }
        [i] i = i+1;
    }
    [setExtent] setExtent(65,71);
    [zipFinish,out,dir,msg2,url,loadKRA,commits,docWidth,docHeight] return zipFinish(out,dir,44) &&
        msg2(out,"writeToURL:atomically:",url,1) && !loadKRA(url) && commits[0]==1 && docWidth()==65 && docHeight()==71;
}

// Verify the exact twelve-layer file first. A supported XML descriptor
// alone must never authorize replacing different pixels, ICC, ancillary
// image data or an unrepresented ZIP member.
unverified proc checkKraRisks(members,url) uses [kraSourceRisks,msg,msg1,msg2,ns,classOf,uiLanguage,syntheticKRA,unpackRasterZip,readLocalFile] {
    [kraSourceRisks,members] if (kraSourceRisks(members)) { [] return 90; }
    [msg,members] var files = msg(msg(members,"mutableCopy"),"autorelease");
    [msg1,ns] var data = msg1(ns("changed"),"dataUsingEncoding:",4);
    [msg2,files,data,ns] msg2(files,"setObject:forKey:",data,ns("documentinfo.xml"));
    [msg1,kraSourceRisks,files,ns] if (!msg1(kraSourceRisks(files),"containsString:",ns("額外"))) { [] return 91; }
    [msg1,files,ns] msg1(files,"removeObjectForKey:",ns("documentinfo.xml"));
    [msg2,files,data,ns] msg2(files,"setObject:forKey:",data,ns("KritaCL/layers/layer2"));
    [msg2,files,data,ns] msg2(files,"setObject:forKey:",data,ns("KritaCL/layers/paper.icc"));
    [msg2,files,data,ns] msg2(files,"setObject:forKey:",data,ns("mergedimage.png"));
    [msg2,files,data,ns] msg2(files,"setObject:forKey:",data,ns("preview.png"));
    [msg1,members,ns] var key = msg1(members,"objectForKey:",ns("maindoc.xml"));
    [msg,msg2,classOf,key] var xml = msg(msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",key,4),"autorelease");
    [msg2,xml,ns] xml = msg2(xml,"stringByReplacingOccurrencesOfString:withString:",ns("x-res='72'"),ns("x-res='85'"));
    [msg2,files,msg1,xml,ns] msg2(files,"setObject:forKey:",msg1(xml,"dataUsingEncoding:",4),ns("maindoc.xml"));
    [kraSourceRisks,files] var reasons = kraSourceRisks(files);
    [msg1,reasons,ns] if (!msg1(reasons,"containsString:",ns("原始像素")) ||
        !msg1(reasons,"containsString:",ns("ICC")) || !msg1(reasons,"containsString:",ns("合成圖")) ||
        !msg1(reasons,"containsString:",ns("縮圖")) || !msg1(reasons,"containsString:",ns("設定"))) { [] return 92; }
    [msg1,members,ns] var profile = msg1(members,"objectForKey:",ns("KritaCL/annotations/icc"));
    [syntheticKRA,url,profile] if (!syntheticKRA(url,profile,0)) { [] return 93; }
    [unpackRasterZip,readLocalFile,url] files = unpackRasterZip(readLocalFile(url),2);
    [kraSourceRisks,files] reasons = kraSourceRisks(files);
    [msg1,reasons,ns] if (!msg1(reasons,"containsString:",ns("外部 Krita")) || !msg1(reasons,"containsString:",ns("偏移")) ||
        msg1(reasons,"containsString:",ns("額外")) || msg1(reasons,"containsString:",ns("鎖定"))) { [] return 94; }
    [msg1,files,ns] key = msg1(files,"objectForKey:",ns("maindoc.xml"));
    [msg,msg2,classOf,key] xml = msg(msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",key,4),"autorelease");
    [msg2,xml,ns] xml = msg2(xml,"stringByReplacingOccurrencesOfString:withString:",ns("locked='0'"),ns("locked='1'"));
    [msg2,files,msg1,xml,ns] msg2(files,"setObject:forKey:",msg1(xml,"dataUsingEncoding:",4),ns("maindoc.xml"));
    [msg2,files,data,ns] msg2(files,"setObject:forKey:",data,ns("documentinfo.xml"));
    [uiLanguage] uiLanguage[0] = 1;
    [kraSourceRisks,files] reasons = kraSourceRisks(files);
    [uiLanguage] uiLanguage[0] = 0;
    [msg1,reasons,ns] return msg1(reasons,"containsString:",ns("locks")) && msg1(reasons,"containsString:",ns("offsets")) &&
        msg1(reasons,"containsString:",ns("extra")) ? 0 : 95;
}

unverified proc checkKraRead(url,ptr) uses [state,devices,abiCall,symbol,store32,saveKRA,loadKRA,commits,unpackRasterZip,readLocalFile,msg,msg1,msg2,ns,kraReadDevice,kraLayers,classOf,invalidKraArchive,setPaperTransparent,transparentPaper,kraInstall,checkKraRisks] {
    [state,ptr] state[9] = ptr;
    [abiCall,symbol,ptr] abiCall(symbol("memset"),ptr,255,3840000,0,0,0,0);
    [] var i = 0;
    [i] while (i<12) {
        [devices,i,ptr] devices[i] = ptr+(i+1)*3840000;
        [i] if (i>0) {
            [store32,devices,i] store32(devices[i],4*i,2155872256+i);
            [store32,devices,i] store32(devices[i],3839996,4278255360+i);
        }
        [i] i = i+1;
    }
    [saveKRA,url] if (!saveKRA(url)) { [] return 2; }
    [setPaperTransparent] setPaperTransparent(1);
    [loadKRA,url,commits,transparentPaper] if (!loadKRA(url) || commits[0]!=1 || transparentPaper()) { [] return 3; }
    [unpackRasterZip,readLocalFile,url] var members = unpackRasterZip(readLocalFile(url),2);
    [checkKraRisks,members,url] var riskCode = checkKraRisks(members,url);
    [riskCode] if (riskCode) { [riskCode] return riskCode; }
    // Inconsistent metadata must fail before the first device is read.
    [kraLayers,msg1,members,ns] var stack = kraLayers(msg1(members,"objectForKey:",ns("maindoc.xml")));
    [msg1,stack,ns] var visible = msg1(msg1(stack,"childAtIndex:",12),"attributeForName:",ns("visible"));
    [msg1,visible,ns] msg1(visible,"setStringValue:",ns("0"));
    [visible,kraInstall,members,stack,ptr,commits,transparentPaper] if (!visible ||
        kraInstall(members,stack,12,ptr,ptr+46080000) || commits[0]!=1 || transparentPaper()) { [] return 12; }
    [msg1,members,ns] var device = msg1(members,"objectForKey:",ns("KritaCL/layers/layer2"));
    [msg,device] if (msg(device,"length")<32770) { [] return 4; }
    // Truncated data, a duplicate tile and the compressed flag must all
    // be rejected. Never consume the flattened fallback on this path.
    [msg2,device,msg] var truncated = msg2(device,"subdataWithRange:",0,msg(device,"length")-1);
    [kraReadDevice,truncated,ptr] if (kraReadDevice(truncated,ptr)) { [] return 5; }
    [msg1,classOf,msg2,device] var duplicate = msg1(classOf("NSMutableData"),"dataWithData:",msg2(device,"subdataWithRange:",0,16455));
    [msg1,duplicate,msg2,device] msg1(duplicate,"appendData:",msg2(device,"subdataWithRange:",56,16399));
    [kraReadDevice,duplicate,ptr] if (kraReadDevice(duplicate,ptr)) { [] return 9; }
    [msg,device] var mutable = msg(device,"mutableBytes");
    [store32,mutable,msg,device] store32(mutable,msg(device,"length")-4,4294967295);
    [kraReadDevice,device,ptr] if (kraReadDevice(device,ptr)) { [] return 10; }
    [store32,mutable,msg,device] store32(mutable,msg(device,"length")-4,0);
    [store32,mutable] store32(mutable,70,1);
    [kraReadDevice,device,ptr] if (kraReadDevice(device,ptr)) { [] return 6; }
    [invalidKraArchive,members,url] if (!invalidKraArchive(members,url)) { [] return 11; }
    [msg1,ns] var dtd = msg1(ns("<?xml version='1.0' encoding='UTF-8'?>\n<!DOCTYPE DOC [<!ENTITY a 'b'>]><DOC/>"),"dataUsingEncoding:",4);
    [kraLayers,dtd] if (kraLayers(dtd)) { [] return 7; }
    [msg2,truncated,url,loadKRA,commits] if (!msg2(truncated,"writeToURL:atomically:",url,1) || loadKRA(url) || commits[0]!=1) { [] return 8; }
    [] return 0;
}

unverified proc variableKRA(url,ptr,w,h) uses [setExtent,docWidth,docHeight,docBytes,abiCall,symbol,devices,store32,saveKRA,loadKRA,setPaperTransparent,transparentPaper,kraSourceRisks,unpackRasterZip,readLocalFile] {
    [setExtent,w,h] if (!setExtent(w,h)) { [] return 60; }
    [docBytes] var bytes = docBytes();
    [abiCall,symbol,ptr,bytes] abiCall(symbol("memset"),ptr,0,bytes*13,0,0,0,0);
    [abiCall,symbol,ptr,bytes] abiCall(symbol("memset"),ptr,255,bytes,0,0,0,0);
    [] var i = 0;
    [i] while (i<12) {
        [devices,i,ptr,bytes] devices[i] = ptr+(i+1)*bytes;
        [store32,devices,i,bytes] store32(devices[i],bytes-4,4278255360+i);
        [i] i = i+1;
    }
    [w] var hidden = w!=4096;
    [setPaperTransparent,hidden] setPaperTransparent(hidden);
    [saveKRA,url] if (!saveKRA(url)) { [] return 61; }
    [setExtent] setExtent(3,2);
    [setPaperTransparent,hidden] setPaperTransparent(!hidden);
    [loadKRA,url,docWidth,w,docHeight,h,transparentPaper,hidden] if (!loadKRA(url) || docWidth()!=w || docHeight()!=h ||
        transparentPaper()!=hidden) { [] return 62; }
    [kraSourceRisks,unpackRasterZip,readLocalFile,url] return kraSourceRisks(unpackRasterZip(readLocalFile(url),2)) ? 65 : 0;
}

// The same twelve-layer fixture must preserve its full set of mode IDs
// through both project formats. Reuse the 1x1 fixture and metadata checks.
unverified proc allModesORA() uses [oraArchive,oraUnpack,oraXML,msg1,ns,oraStage] {
    [oraUnpack,oraArchive] var members = oraUnpack(oraArchive());
    [oraXML,msg1,members,ns] var root = oraXML(msg1(members,"objectForKey:",ns("stack.xml")));
    [root,oraStage,members] return root && oraStage(root,members);
}

unverified proc testKraRead() uses [cocoaInit,msg,msg1,msg2,classOf,graphicsInit,memAlloc,memFree,ns,checkKraRead,put,testNativeKRA,variableKRA,nameChecks,allModesORA] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit] if (!graphicsInit()) { [] return 1; }
    [memAlloc] var ptr = memAlloc(49920000);
    [ptr] if (!ptr) { [] return 1; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("kra"));
    [checkKraRead,url,ptr] var status = checkKraRead(url,ptr);
    [status] if (!status) { [testNativeKRA,url] status = testNativeKRA(url); }
    [status] if (!status) { [variableKRA,url,ptr] status = variableKRA(url,ptr,17,4096); }
    [status] if (!status) { [variableKRA,url,ptr] status = variableKRA(url,ptr,4096,13); }
    [status] if (!status) { [variableKRA,url,ptr] status = variableKRA(url,ptr,1,1); }
    [status,allModesORA] if (!status && !allModesORA()) { [] status = 64; }
    [status,nameChecks] if (!status && (nameChecks[0]!=61 || nameChecks[1])) { [] status = 63; }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [memFree,ptr] memFree(ptr);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("Variable KRA sizes, 12 layers, links, native LZF and rollback OK\n"); }
    [status] return status;
}

// The document integration suite exercises the optional vector payload.
unverified proc projectAttributes() uses [] { [] return 0; }
unverified proc projectSheet(archive,directory) uses [] { [] return 0; }
unverified proc projectPixels(pixels) uses [] { [pixels] return pixels; }
unverified proc projectStage(root,members) uses [] { [] return 1; }
unverified proc projectInstall(token) uses [] { [] return 1; }
unverified proc deepPreviewMatches(stack,count,pixels,scratch) uses [] { [] return 1; }
unverified proc draftRelinquish(url) uses [] { [] return 0; }
unverified proc bindSavedProject(url) uses [] { [] return 1; }

unverified proc kraSheetMode() uses [] { [] return 0; }
unverified proc kraSheetPixels() uses [] { [] return 0; }

unverified proc allowCopyURL(url) uses [] { [] return 1; }
unverified proc projectIdentity(url) uses [] { [] return 0; }
unverified proc rememberKraSource(url,identity,members) uses [] { [] return 0; }
