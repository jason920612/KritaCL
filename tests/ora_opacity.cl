// 17×17 leaves an unaligned last coverage byte. The disabled mask and
// two enabled masks use all-black, all-white and full 8-bit coverage.
unverified proc fixtureMaskWeight(i,j) uses [] {
    [i,j] return i==8 || i==9 ? 0 : i==6 ? 255 : (j+13*i)%256;
}
unverified proc fixtureMaskColor(i,j) uses [] {
    [i] if (!i) { [] return 4294967295; }
    [j,i] var a = (j+17*i)%256;
    [a,i,j] return a*16777216+(a*i/12)*65536+(a*j/289)*256+a;
}

unverified proc fixtureMaskSetup(kra) uses [abiCall,symbol,msg,vectorReset,createCanvas,layerCount,layerAdd,layerShift,layerSelect,folderCreate,layerSlot,stackInfo,memAlloc,opacityAdopt,layerPointer,maskByte,fixtureMaskWeight,store32,fixtureMaskColor,msg1,classOf,docBytes,deepBind,vectorAdd,selectBox,selectFeather,setPaperTransparent] {
    [vectorReset] vectorReset();
    [createCanvas] if (createCanvas(17,17,1)!=1) { [] return 0; }
    [layerCount] while (layerCount()<12) {
        [layerAdd] if (!layerAdd()) { [] return 0; }
    }
    [layerShift,layerSelect,folderCreate] if (!layerShift(-1) || !layerSelect(11) ||
        !folderCreate() || !folderCreate()) { [] return 0; }
    [] var i = 0;
    [i] while (i<12) {
        [layerSlot,i] var p = layerSlot(i);
        [memAlloc] var map = memAlloc(293);
        [opacityAdopt,p,map,i] if (!opacityAdopt(p,map,i==8)) { [] return 0; }
        [layerPointer,i] var ptr = layerPointer(i);
        [] var j = 0;
        [j] while (j<289) {
            [maskByte,map,j,fixtureMaskWeight,i] maskByte(map,j,fixtureMaskWeight(i,j));
            [store32,ptr,j,fixtureMaskColor,i] store32(ptr,4*j,fixtureMaskColor(i,j));
            [j] j = j+1;
        }
        [stackInfo,p] stackInfo[3050+2432*p] = 1;
        [i] i = i+1;
    }
    [kra] if (!kra) {
        [msg1,classOf,docBytes] var deep = msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2);
        [deep] if (!deep) { [] return 0; }
        [abiCall,symbol,msg,deep,docBytes] abiCall(symbol("memset"),msg(deep,"mutableBytes"),255,docBytes()*2,0,0,0,0);
        [deepBind,deep,layerSlot,vectorAdd,selectBox,selectFeather] if (!deepBind(deep,layerSlot(0),100,100,100) ||
            !vectorAdd(8,2,2,15,11,0,255,80) || !selectBox(4,4,12,10) || !selectFeather(2)) { [] return 0; }
    }
    [setPaperTransparent] return setPaperTransparent(1);
}

unverified proc fixtureMaskCheck(kra,before) uses [layerCount,layerActive,folderCount,docWidth,docHeight,opacityEditing,projectDirty,selectionWeight,vectorCount,deepSource,layerSlot,stackInfo,load32,layerPointer,fixtureMaskColor,fixtureMaskWeight,abiCall,symbol,paper,msg,docBytes] {
    [layerCount,layerActive,folderCount,docWidth,docHeight,opacityEditing,projectDirty] if (
        layerCount()!=12 || layerActive()!=11 || folderCount()!=2 || docWidth()!=17 || docHeight()!=17 ||
        opacityEditing() || projectDirty()) { [] return 1756; }
    [kra,selectionWeight,vectorCount,deepSource] if (!kra && (!deepSource[0] || vectorCount()!=1 ||
        !selectionWeight(4,7) || selectionWeight(4,7)==255)) { [] return 1757; }
    [] var i = 0;
    [i] while (i<12) {
        [layerSlot,i] var p = layerSlot(i);
        [stackInfo,p] var map = stackInfo[2468+p];
        [map,stackInfo,p,i,load32] if (!map || stackInfo[2480+p]!=(i==8) || load32(map,288)>255) { [] return 1758; }
        [layerPointer,i] var ptr = layerPointer(i);
        [] var j = 0;
        [j] while (j<289) {
            [load32,ptr,j,fixtureMaskColor,i] if (load32(ptr,4*j)!=fixtureMaskColor(i,j)) { [] return 1759; }
            [load32,map,j,fixtureMaskWeight,i] if (load32(map,j)%256!=fixtureMaskWeight(i,j)) { [] return 1760; }
            [j] j = j+1;
        }
        [i] i = i+1;
    }
    [abiCall,symbol,paper,msg,before,docBytes] return abiCall(symbol("memcmp"),paper[0],msg(before,"bytes"),docBytes(),0,0,0,0) ? 1761 : 0;
}

// Read ordinary layers directly, bypassing all KritaCL extension code.
unverified proc fixtureMaskDevice(files,kra,i,bake) uses [msg,msg1,classOf,docBytes,ns,kraMember,oraPath,kraReadDevice,oraDecodePNG,oraDrawLayer,releaseImage,fixtureMaskColor,brushMix,fixtureMaskWeight,load32] {
    [msg,msg1,classOf,docBytes] var dst = msg(msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()),"mutableBytes");
    [msg1,files,ns,kra,kraMember,i,oraPath] var data = msg1(files,"objectForKey:",ns(kra ? kraMember(i,"") : oraPath(i)));
    [data,dst] if (!data || !dst) { [] return 0; }
    [kra] if (kra) {
        [kraReadDevice,data,dst] if (!kraReadDevice(data,dst)) { [] return 0; }
    } else {
        [oraDecodePNG,data] var image = oraDecodePNG(data);
        [image,oraDrawLayer,dst] var ok = image && oraDrawLayer(image,dst,0,0);
        [image] if (image) { [releaseImage,image] releaseImage(image); }
        [ok] if (!ok) { [] return 0; }
    }
    [] var j = 0;
    [j] while (j<289) {
        [fixtureMaskColor,i,j] var c = fixtureMaskColor(i,j);
        [bake,i] if (bake==1 && i!=8) { [brushMix,c,fixtureMaskWeight,i,j] c = brushMix(0,c,fixtureMaskWeight(i,j)); }
        [c,load32,dst,j] if (c!=load32(dst,j*4)) { [] return 0; }
        [j] j = j+1;
    }
    [] return 1;
}

unverified proc fixtureMaskRoundTrip(url,kra,bake) uses [fixtureMaskSetup,msg2,classOf,paper,docBytes,saveKRA,saveORA,kraArchivePass,oraArchivePass,unpackRasterZip,readProjectFile,msg,oraMaskMembers,fixtureMaskDevice,createCanvas,loadKRA,loadORA,fixtureMaskCheck] {
    [fixtureMaskSetup,kra] if (!fixtureMaskSetup(kra)) { [] return 1750; }
    [msg2,classOf,paper,docBytes] var before = msg2(classOf("NSData"),"dataWithBytes:length:",paper[0],docBytes());
    [bake,kra] if (bake==2 || (bake && !kra)) {
        [kra,saveKRA,url,saveORA] if (!(kra ? saveKRA(url) : saveORA(url))) { [] return 1751; }
    } else {
        [kra,kraArchivePass,oraArchivePass,bake] var archive = kra ? kraArchivePass(bake) : oraArchivePass(0);
        [archive,msg2,url] if (!archive || !msg2(archive,"writeToURL:atomically:",url,1)) { [] return 1752; }
    }
    [unpackRasterZip,readProjectFile,url,kra] var files = unpackRasterZip(readProjectFile(url),kra*2);
    [msg,files,kra,oraMaskMembers,bake] if (msg(files,"count")!=(bake==2 ? 65 : kra ? 56 : 32) ||
        oraMaskMembers(files)!=(bake==2 ? 0 : 12)) { [] return 1753; }
    [fixtureMaskDevice,files,kra,bake] if (!fixtureMaskDevice(files,kra,8,bake) ||
        !fixtureMaskDevice(files,kra,9,bake) || !fixtureMaskDevice(files,kra,11,bake)) { [] return 1754; }
    [createCanvas,kra,loadKRA,url,loadORA] if (createCanvas(1,1,0)!=1 ||
        !(kra ? loadKRA(url) : loadORA(url))) { [] return 1755; }
    [fixtureMaskCheck,kra,before] return fixtureMaskCheck(kra,before);
}

// Repack two masked layers with a damaged final attachment, retaining a
// valid directory and ZIP checksums. The lower layer has already staged
// an owned mask by the time a late failure is detected.
unverified proc fixtureMaskBreak(files,url,kra,mode) uses [msg,classOf,msg1,msg2,ns,kraMember,oraPath,oraMaskPath,zipEntry,zipFinish,store32,oraSelectionCRC] {
    [msg,classOf] var archive = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [kra] var count = kra ? 14 : 7;
    [] var j = 0;
    [j,count] while (j<count) {
        [j,kra,kraMember,oraPath] var path = j==0 ? "mimetype" : j==1 ? (kra ? "maindoc.xml" : "stack.xml") :
            j==2 ? "mergedimage.png" : j==3 ? (kra ? "preview.png" : "Thumbnails/thumbnail.png") :
            j==4 ? (kra ? "KritaCL/annotations/icc" : "data/paper.png") : kra ?
            kraMember((j-5)/3-1,(j-5)%3==0 ? "" : (j-5)%3==1 ? ".defaultpixel" : ".icc") : oraPath(j-5);
        [msg1,files,ns,path] var data = msg1(files,"objectForKey:",ns(path));
        [j,mode] if (j==1 && mode>=11) {
            [msg,msg2,classOf,data] var xml = msg(msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",data,4),"autorelease");
            [mode,ns] var from = ns(mode==13 ? "<stack>" : " kritacl:opacity-mask='KritaCL/opacity/1.bin'");
            [mode,ns] var to = ns(mode==13 ? "<stack kritacl:opacity-mask='KritaCL/opacity/1.bin'>" :
                mode==12 ? "" : " kritacl:opacity-mask='KritaCL/opacity/0.bin'");
            [msg1,xml,from] if (!msg1(xml,"containsString:",from)) { [] return 0; }
            [msg1,msg2,xml,from,to] data = msg1(msg2(xml,"stringByReplacingOccurrencesOfString:withString:",from,to),"dataUsingEncoding:",4);
        }
        [zipEntry,archive,dir,path,data] if (!zipEntry(archive,dir,path,data)) { [] return 0; }
        [j] j = j+1;
    }
    [zipEntry,archive,dir,oraMaskPath,msg1,files,ns] if (!zipEntry(archive,dir,oraMaskPath(0),
        msg1(files,"objectForKey:",ns(oraMaskPath(0))))) { [] return 0; }
    [msg1,classOf,files,ns,oraMaskPath] var record = msg1(classOf("NSMutableData"),"dataWithData:",
        msg1(files,"objectForKey:",ns(oraMaskPath(1))));
    [msg,record] var q = msg(record,"mutableBytes");
    [msg,record,q] if (msg(record,"length")!=88 || !q) { [] return 0; }
    [mode] if (mode==1) { [msg1,record] msg1(record,"setLength:",87); }
    [mode] if (mode==2) { [store32,q] store32(q,24,0); }
    [mode] if (mode==3) { [store32,q] store32(q,0,0); }
    [mode] if (mode==4) { [store32,q] store32(q,4,5); }
    [mode] if (mode==5) { [store32,q] store32(q,8,4); }
    [mode] if (mode==6) { [store32,q] store32(q,12,0); }
    [mode] if (mode==7) { [store32,q] store32(q,16,3); }
    [mode] if (mode==8) { [store32,q] store32(q,20,0); }
    [mode] if (mode==9) { [store32,q] store32(q,36,255); }
    [mode] if (mode==10) { [store32,q] store32(q,36,0); }
    [mode] if (mode>=3 && mode<=10) { [store32,q,oraSelectionCRC] store32(q,84,oraSelectionCRC(q,84)); }
    [mode,zipEntry,archive,dir,oraMaskPath,record,zipFinish,count,msg2,url] return
        (mode==0 || zipEntry(archive,dir,oraMaskPath(1),record)) &&
        zipFinish(archive,dir,count+(mode==0 ? 1 : 2)) && msg2(archive,"writeToURL:atomically:",url,1);
}

unverified proc fixtureMaskRollback(url,kra) uses [createCanvas,vectorReset,bucket,opacityCommand,opacityExit,layerAdd,unpackRasterZip,kraArchivePass,oraArchive,fixtureMaskBreak,loadKRA,loadORA,selectBox,selectFeather,selectMap,stackInfo,opacityEditing,docWidth,docHeight,layerCount,layerPointer,load32,projectDirty,paintUndo,paintRedo] {
    [vectorReset] vectorReset();
    [createCanvas,bucket,opacityCommand,opacityExit,layerAdd] if (createCanvas(4,3,1)!=1 ||
        !bucket(0,0,255,100) || !opacityCommand(1) || !opacityExit() || !layerAdd() ||
        !bucket(0,0,16711680,100) || !opacityCommand(0) || !opacityExit()) { [] return 1762; }
    [unpackRasterZip,kra,kraArchivePass,oraArchive] var files = unpackRasterZip(kra ? kraArchivePass(1) : oraArchive(),kra*2);
    [files,fixtureMaskBreak,url,kra,loadKRA,loadORA] if (!files || !fixtureMaskBreak(files,url,kra,-1) ||
        !(kra ? loadKRA(url) : loadORA(url))) { [] return 1763; }
    [createCanvas,bucket,selectBox,selectFeather,opacityCommand] if (createCanvas(9,5,1)!=1 ||
        !bucket(0,0,255,100) || !selectBox(1,1,6,3) || !selectFeather(1) || !opacityCommand(2)) { [] return 1764; }
    [stackInfo] var ptr = stackInfo[2468];
    [selectMap] var selectionPtr = selectMap[0];
    [] var mode = 0;
    [mode,kra] while (mode<=(kra ? 12 : 13)) {
        [fixtureMaskBreak,files,url,kra,mode,loadKRA,loadORA] if (!fixtureMaskBreak(files,url,kra,mode) ||
            (kra ? loadKRA(url) : loadORA(url))) { [mode] return 1765+mode; }
        [layerCount,docWidth,docHeight,opacityEditing,stackInfo,ptr,selectMap,selectionPtr,load32,layerPointer,projectDirty] if (
            layerCount()!=1 || docWidth()!=9 || docHeight()!=5 || !opacityEditing() || stackInfo[2468]!=ptr ||
            selectMap[0]!=selectionPtr || load32(layerPointer(0),0)!=4278190335 || !projectDirty()) { [] return 1779; }
        [mode] mode = mode+1;
    }
    [paintUndo,stackInfo,paintRedo,ptr] return paintUndo() && !stackInfo[2468] &&
        paintRedo() && stackInfo[2468]==ptr ? 0 : 1780;
}

// Recover a real autosave written with the mask editor active. An omitted
// lower-layer attachment must stay absent, and all hidden RGB survives.
unverified proc fixtureMaskDraft(manager) uses [createCanvas,bucket,layerAdd,opacityCommand,projectDirty,recovery,draftWrite,msg,msg2,draftRelease,loadORA,layerCount,stackInfo,load32,paper,layerPointer,opacityEditing] {
    [createCanvas,bucket,layerAdd,opacityCommand,projectDirty,recovery,draftWrite,msg,manager] if (
        createCanvas(7,9,1)!=1 || !bucket(0,0,255,100) || !layerAdd() || !bucket(0,0,16711680,100) ||
        !opacityCommand(1) || !projectDirty() || recovery[0] ||
        !draftWrite(msg(manager,"temporaryDirectory"))) { [] return 1781; }
    [msg,recovery] var url = msg(msg(recovery[0],"retain"),"autorelease");
    [draftRelease] draftRelease();
    [projectDirty,createCanvas,loadORA,url] var ok = projectDirty() && createCanvas(1,1,0)==1 && loadORA(url);
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [ok,layerCount,stackInfo,load32,paper,layerPointer,opacityEditing,projectDirty] if (!ok || layerCount()!=2 ||
        stackInfo[2468] || !stackInfo[2469] || load32(stackInfo[2469],62) || load32(paper[0],0)!=4278190335 ||
        load32(layerPointer(1),0)!=4294901760 || opacityEditing() || projectDirty()) { [] return 1782; }
    [opacityCommand,load32,paper] return opacityCommand(8) && load32(paper[0],0)==4294901760 ? 0 : 1783;
}

unverified proc testOraOpacity() uses [fixtureMaskDraft,fixtureMaskRollback,msg,msg1,msg2,classOf,ns,fixtureMaskRoundTrip] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var ora = msg1(base,"URLByAppendingPathExtension:",ns("ora"));
    [msg1,base,ns] var kra = msg1(base,"URLByAppendingPathExtension:",ns("kra"));
    [fixtureMaskRoundTrip,ora] var status = fixtureMaskRoundTrip(ora,0,1);
    [status] if (!status) { [fixtureMaskRoundTrip,kra] status = fixtureMaskRoundTrip(kra,1,2); }
    // Both older KCM1 variants still restore the original, unmasked pixels.
    [status] if (!status) { [fixtureMaskRoundTrip,kra] status = fixtureMaskRoundTrip(kra,1,1); }
    [status] if (!status) { [fixtureMaskRoundTrip,ora] status = fixtureMaskRoundTrip(ora,0,0); }
    [status] if (!status) { [fixtureMaskRoundTrip,kra] status = fixtureMaskRoundTrip(kra,1,0); }
    [status] if (!status) { [fixtureMaskRollback,ora] status = fixtureMaskRollback(ora,0); }
    [status] if (!status) { [fixtureMaskRollback,kra] status = fixtureMaskRollback(kra,1); }
    [status] if (!status) { [fixtureMaskDraft,manager] status = fixtureMaskDraft(manager); }
    [msg2,manager,ora] msg2(manager,"removeItemAtURL:error:",ora,0);
    [msg2,manager,kra] msg2(manager,"removeItemAtURL:error:",kra,0);
    [msg,pool] msg(pool,"drain");
    [status] return status;
}
