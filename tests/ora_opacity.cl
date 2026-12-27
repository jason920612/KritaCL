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

unverified proc fixtureMaskSetup(kra) uses [abiCall,symbol,msg,vectorReset,createCanvas,layerCount,layerAdd,layerShift,layerSelect,folderCreate,layerSlot,memAlloc,opacityAdopt,layerPointer,maskByte,fixtureMaskWeight,store32,fixtureMaskColor,msg1,classOf,docBytes,deepBind,vectorAdd,selectBox,selectFeather,setPaperTransparent,putSlotTag] {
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
        [p,putSlotTag] putSlotTag(p,0,1);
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

unverified proc fixtureMaskCheck(kra,before) uses [layerCount,layerActive,folderCount,docWidth,docHeight,opacityEditing,projectDirty,selectionWeight,vectorCount,deepSource,layerSlot,load32,layerPointer,fixtureMaskColor,fixtureMaskWeight,abiCall,symbol,paper,msg,docBytes,slotMap,slotDisabled] {
    [layerCount,layerActive,folderCount,docWidth,docHeight,opacityEditing,projectDirty] if (
        layerCount()!=12 || layerActive()!=11 || folderCount()!=2 || docWidth()!=17 || docHeight()!=17 ||
        opacityEditing() || projectDirty()) { [] return 1756; }
    [kra,selectionWeight,vectorCount,deepSource] if (!kra && (!deepSource[0] || vectorCount()!=1 ||
        !selectionWeight(4,7) || selectionWeight(4,7)==255)) { [] return 1757; }
    [] var i = 0;
    [i] while (i<12) {
        [layerSlot,i] var p = layerSlot(i);
        [p,slotMap] var map = slotMap(p);
        [map,p,i,load32,slotDisabled] if (!map || slotDisabled(p)!=(i==8) || load32(map,288)>255) { [] return 1758; }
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

unverified proc fixtureMaskRollback(url,kra) uses [createCanvas,vectorReset,bucket,opacityCommand,opacityExit,layerAdd,unpackRasterZip,kraArchivePass,oraArchive,fixtureMaskBreak,loadKRA,loadORA,selectBox,selectFeather,selectMap,opacityEditing,docWidth,docHeight,layerCount,layerPointer,load32,projectDirty,paintUndo,paintRedo,slotMap] {
    [vectorReset] vectorReset();
    [createCanvas,bucket,opacityCommand,opacityExit,layerAdd] if (createCanvas(4,3,1)!=1 ||
        !bucket(0,0,255,100) || !opacityCommand(1) || !opacityExit() || !layerAdd() ||
        !bucket(0,0,16711680,100) || !opacityCommand(0) || !opacityExit()) { [] return 1762; }
    [unpackRasterZip,kra,kraArchivePass,oraArchive] var files = unpackRasterZip(kra ? kraArchivePass(1) : oraArchive(),kra*2);
    [files,fixtureMaskBreak,url,kra,loadKRA,loadORA] if (!files || !fixtureMaskBreak(files,url,kra,-1) ||
        !(kra ? loadKRA(url) : loadORA(url))) { [] return 1763; }
    [createCanvas,bucket,selectBox,selectFeather,opacityCommand] if (createCanvas(9,5,1)!=1 ||
        !bucket(0,0,255,100) || !selectBox(1,1,6,3) || !selectFeather(1) || !opacityCommand(2)) { [] return 1764; }
    [slotMap] var ptr = slotMap(0);
    [selectMap] var selectionPtr = selectMap[0];
    [] var mode = 0;
    [mode,kra] while (mode<=(kra ? 12 : 13)) {
        [fixtureMaskBreak,files,url,kra,mode,loadKRA,loadORA] if (!fixtureMaskBreak(files,url,kra,mode) ||
            (kra ? loadKRA(url) : loadORA(url))) { [mode] return 1765+mode; }
        [layerCount,docWidth,docHeight,opacityEditing,ptr,selectMap,selectionPtr,load32,layerPointer,projectDirty,slotMap] if (
            layerCount()!=1 || docWidth()!=9 || docHeight()!=5 || !opacityEditing() || slotMap(0)!=ptr ||
            selectMap[0]!=selectionPtr || load32(layerPointer(0),0)!=4278190335 || !projectDirty()) { [] return 1779; }
        [mode] mode = mode+1;
    }
    [paintUndo,paintRedo,ptr,slotMap] return paintUndo() && !slotMap(0) &&
        paintRedo() && slotMap(0)==ptr ? 0 : 1780;
}

// Recover a real autosave written with the mask editor active. An omitted
// lower-layer attachment must stay absent, and all hidden RGB survives.
unverified proc fixtureMaskDraft(manager) uses [createCanvas,bucket,layerAdd,opacityCommand,projectDirty,recovery,draftWrite,msg,msg2,draftRelease,loadORA,layerCount,load32,paper,layerPointer,opacityEditing,slotMap] {
    [createCanvas,bucket,layerAdd,opacityCommand,projectDirty,recovery,draftWrite,msg,manager] if (
        createCanvas(7,9,1)!=1 || !bucket(0,0,255,100) || !layerAdd() || !bucket(0,0,16711680,100) ||
        !opacityCommand(1) || !projectDirty() || recovery[0] ||
        !draftWrite(msg(manager,"temporaryDirectory"))) { [] return 1781; }
    [msg,recovery] var url = msg(msg(recovery[0],"retain"),"autorelease");
    [draftRelease] draftRelease();
    [projectDirty,createCanvas,loadORA,url] var ok = projectDirty() && createCanvas(1,1,0)==1 && loadORA(url);
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [ok,layerCount,load32,paper,layerPointer,opacityEditing,projectDirty,slotMap] if (!ok || layerCount()!=2 ||
        slotMap(0) || !slotMap(1) || load32(slotMap(1),62) || load32(paper[0],0)!=4278190335 ||
        load32(layerPointer(1),0)!=4294901760 || opacityEditing() || projectDirty()) { [] return 1782; }
    [opacityCommand,load32,paper] return opacityCommand(8) && load32(paper[0],0)==4294901760 ? 0 : 1783;
}


// Mix a legacy KCM1 layer with advanced lists, noncontiguous group IDs
// and the selection library. All planes include an unaligned last byte.
unverified proc oraMatteFixtureTitle(i) uses [ns] {
    [ns,i] return ns(i==0 ? "髮絲 <&> 🌿" : i==1 ? "水彩\t暗部" :
        "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef");
}
unverified proc oraMatteFixtureRows(owner,n,tag,write) uses [matteMake,matteList,matteCount,matteActive,memAlloc,mattePixels,oraMatteFixtureTitle,matteFill,memFree,matteDiscard,matteEnabled,msg1,matteTitle,maskByte,load32,matteInstall] {
    [n] var active = n-1;
    [write,matteMake,n,active,matteList,owner] var list = write ? matteMake(n,active) : matteList(owner);
    [list,write,matteCount,owner,n,matteActive,active] if (!list || (!write && (matteCount(owner)!=n || matteActive(owner)!=active))) { [] return 0; }
    [] var i = 0;
    [i,n] while (i<n) {
        [write,memAlloc,mattePixels,owner,i] var map = write ? memAlloc(293) : mattePixels(owner,i);
        [oraMatteFixtureTitle,i] var title = oraMatteFixtureTitle(i);
        [map] if (!map) { [] return 0; }
        [write] if (write) {
            [matteFill,list,i,title,map] if (!matteFill(list,i,title,i!=1,map)) { [memFree,map] memFree(map); [matteDiscard,list] matteDiscard(list); [] return 0; }
        } else {
            [matteEnabled,owner,i,msg1,matteTitle,title] if (matteEnabled(owner,i)!=(i!=1) ||
                !msg1(matteTitle(owner,i),"isEqualToString:",title)) { [] return 0; }
        }
        [] var j = 0;
        [j] while (j<289) {
            [j,tag,i] var weight = (j+tag*37+i*97)%256;
            [write] if (write) { [maskByte,map,j,weight] maskByte(map,j,weight); }
            else { [load32,map,j,weight] if (load32(map,j)%256!=weight) { [] return 0; } }
            [j] j = j+1;
        }
        [i] i = i+1;
    }
    [write] if (write) { [matteInstall,owner,list] matteInstall(owner,list); }
    [] return 1;
}
unverified proc oraMatteFixtureSetup() uses [vectorReset,createCanvas,bucket,opacityCommand,opacityExit,layerAdd,layerShift,layerReserve,folderInstall,ns,folderConnect,oraMatteFixtureRows,layerSlot,setPaperTransparent,memAlloc,maskByte,applyMask,matteAction,selectBox,selectFeather,selectCombine] {
    [vectorReset] vectorReset();
    [createCanvas,bucket,opacityCommand,opacityExit,layerAdd,layerShift,layerReserve] if (createCanvas(17,17,1)!=1 || !bucket(0,0,255,100) || !opacityCommand(0) || !opacityExit() ||
        !layerAdd() || !bucket(0,0,16711680,100) || !layerAdd() || !bucket(0,0,65280,100) ||
        !layerShift(-1) || !layerReserve(8)) { [] return 0; }
    [folderInstall,ns,folderConnect,oraMatteFixtureRows,layerSlot,setPaperTransparent] if (!folderInstall(8,0,85,0,1,0,ns("天空")) || !folderInstall(6,8,72,0,1,0,ns("內層")) ||
        !folderConnect(2,6) || !folderConnect(1,8) || !oraMatteFixtureRows(layerSlot(1),1,1,1) ||
        !oraMatteFixtureRows(layerSlot(2),3,2,1) || !oraMatteFixtureRows(-8,2,3,1) ||
        !oraMatteFixtureRows(-6,1,4,1) || !setPaperTransparent(1)) { [] return 0; }
    [memAlloc] var weights = memAlloc(293);
    [weights] if (!weights) { [] return 0; }
    [] var i = 0;
    [i] while (i<289) {
        [maskByte,weights,i] maskByte(weights,i,i%256);
        [i] i = i+1;
    }
    [applyMask,weights,matteAction,ns,selectBox,selectFeather,selectCombine] return applyMask(weights,0) && matteAction(-1000000,-1,2,ns("灰階")) &&
        selectBox(0,0,15,14) && selectFeather(2) && selectCombine(8,8,8,8,0,2) &&
        matteAction(-1000000,-1,2,ns("羽化")) && selectBox(4,4,6,6);
}

unverified proc oraMatteFixtureCheck(before,weights) uses [layerCount,docWidth,docHeight,folderCount,folderParent,folderOf,transparentPaper,matteList,layerSlot,slotMap,selectionWeight,load32,layerPointer,oraMatteFixtureRows,abiCall,symbol,paper,msg,docBytes,matteCount,matteActive,oraIs,matteTitle,matteSelect,selectMap,mattePixels] {
    [layerCount,docWidth,docHeight,folderCount,folderParent,folderOf,transparentPaper,matteList,layerSlot,slotMap,selectionWeight,load32,layerPointer] if (layerCount()!=3 || docWidth()!=17 || docHeight()!=17 || folderCount()!=2 ||
        folderParent(folderOf(2))!=folderOf(1) || !folderOf(1) || !transparentPaper() ||
        matteList(layerSlot(0)) || !slotMap(layerSlot(0)) || !selectionWeight(4,4) ||
        selectionWeight(3,3) || load32(layerPointer(2),0)!=4294901760) { [] return 0; }
    [oraMatteFixtureRows,layerSlot,folderOf,abiCall,symbol,paper,msg,before,docBytes] if (!oraMatteFixtureRows(layerSlot(1),1,1,0) || !oraMatteFixtureRows(layerSlot(2),3,2,0) ||
        !oraMatteFixtureRows(-folderOf(1),2,3,0) || !oraMatteFixtureRows(-folderOf(2),1,4,0) ||
        abiCall(symbol("memcmp"),paper[0],msg(before,"bytes"),docBytes(),0,0,0,0)) { [] return 0; }
    [matteCount,matteActive,oraIs,matteTitle,matteSelect] if (matteCount(-1000000)!=2 || matteActive(-1000000)!=1 ||
        !oraIs(matteTitle(-1000000,0),"灰階") || !oraIs(matteTitle(-1000000,1),"羽化") ||
        !matteSelect(-1000000,0)) { [] return 0; }
    [] var i = 0;
    [i] while (i<289) {
        [selectionWeight,i] if (selectionWeight(i%17,i/17)!=i%256) { [] return 0; }
        [i] i = i+1;
    }
    [matteSelect,selectMap,mattePixels,selectionWeight,abiCall,symbol,msg,weights] return matteSelect(-1000000,1) && selectMap[0] && selectMap[0]!=mattePixels(-1000000,1) &&
        !selectionWeight(8,8) && !abiCall(symbol("memcmp"),selectMap[0],msg(weights,"bytes"),289,0,0,0,0);
}

// Mutate the parsed members so ZIP integrity alone cannot explain a
// rejection. Most cases fail at the last record with four lists staged.
unverified proc oraMatteFixtureBad(files,mode) uses [msg1,classOf,ns,oraMattePath,msg2,msg,oraPath,oraMaskPath,store32,oraSelectionCRC,loadOraMembers] {
    [msg1,classOf,files] var damaged = msg1(classOf("NSMutableDictionary"),"dictionaryWithDictionary:",files);
    [ns,oraMattePath] var key = ns(oraMattePath(8));
    [msg1,damaged,key] var item = msg1(damaged,"objectForKey:",key);
    [item] if (!item) { [] return 0; }
    [mode] if (mode==0) { [msg1,damaged,key] msg1(damaged,"removeObjectForKey:",key); }
    [mode] if (mode==1) { [msg2,damaged,item,ns,oraMattePath] msg2(damaged,"setObject:forKey:",item,ns(oraMattePath(9))); }
    [mode] if (mode==2) {
        [msg1,damaged,ns] var xml = msg1(damaged,"objectForKey:",ns("stack.xml"));
        [msg,msg2,classOf,xml] var old = msg(msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",xml,4),"autorelease");
        [msg2,old,ns] var changed = msg2(old,"stringByReplacingOccurrencesOfString:withString:",ns("天空"),ns("夕陽"));
        [msg2,damaged,msg1,changed,ns] msg2(damaged,"setObject:forKey:",msg1(changed,"dataUsingEncoding:",4),ns("stack.xml"));
    }
    [mode] if (mode==3) {
        [msg1,files,ns,oraPath] var png = msg1(files,"objectForKey:",ns(oraPath(1)));
        [msg2,damaged,png,ns,oraPath] msg2(damaged,"setObject:forKey:",png,ns(oraPath(2)));
    }
    [mode] if (mode==4) { [msg1,damaged,ns,oraMaskPath] msg1(damaged,"removeObjectForKey:",ns(oraMaskPath(0))); }
    [mode] if (mode>=5) {
        [msg1,classOf,item] var data = msg1(classOf("NSMutableData"),"dataWithData:",item);
        [msg,data] var p = msg(data,"mutableBytes");
        [msg,data] var end = msg(data,"length")-4;
        [p,end] if (!p || end<50) { [] return 0; }
        [mode] if (mode==5) { [store32,p] store32(p,0,0); }
        [mode] if (mode==6) { [store32,p] store32(p,4,16); }
        [mode] if (mode==7) { [store32,p] store32(p,12,6); }
        [mode] if (mode==8) { [store32,p] store32(p,16,0); }
        [mode] if (mode==9) { [store32,p] store32(p,20,257); }
        [mode] if (mode==10) { [store32,p] store32(p,24,0); }
        [mode] if (mode==11) { [store32,p] store32(p,28,2); }
        [mode] if (mode==12) { [store32,p] store32(p,32,97); }
        [mode] if (mode==13) { [store32,p] store32(p,44,4294967295); }
        [mode] if (mode==14) { [store32,p] store32(p,44,0); }
        [mode] if (mode==15) { [store32,p] store32(p,40,1); }
        [mode] if (mode==16) { [store32,p] store32(p,55,1234); }
        [mode] if (mode<16) { [store32,p,end,oraSelectionCRC] store32(p,end,oraSelectionCRC(p,end)); }
        [mode] if (mode==17) { [msg1,data,end] msg1(data,"setLength:",end+3); }
        [msg2,damaged,data,key] msg2(damaged,"setObject:forKey:",data,key);
    }
    [damaged,loadOraMembers] return damaged && !loadOraMembers(damaged);
}

unverified proc oraMatteFixtureRollback(files) uses [createCanvas,bucket,selectBox,selectFeather,matteAction,ns,matteList,selectMap,revision,oraMatteFixtureBad,layerCount,docWidth,docHeight,projectDirty,load32,layerPointer,paintUndo,paintRedo,tileFailAfter,loadOraMembers] {
    [createCanvas,bucket,selectBox,selectFeather,matteAction,ns] if (createCanvas(9,5,1)!=1 || !bucket(0,0,255,100) || !selectBox(0,0,6,3) ||
        !selectFeather(1) || !matteAction(-1000000,-1,2,ns("保留"))) { [] return 2280; }
    [matteList] var list = matteList(-1000000);
    [selectMap] var old = selectMap[0];
    [revision] var stamp = revision[0];
    [] var mode = 0;
    [mode] while (mode<18) {
        [oraMatteFixtureBad,files,mode] if (!oraMatteFixtureBad(files,mode)) { [mode] return 2281+mode; }
        [list,matteList,old,selectMap,stamp,revision,layerCount,docWidth,docHeight,projectDirty,load32,layerPointer] if (list!=matteList(-1000000) || old!=selectMap[0] || stamp!=revision[0] ||
            layerCount()!=1 || docWidth()!=9 || docHeight()!=5 || !projectDirty() ||
            load32(layerPointer(0),0)!=4278190335) { [] return 2299; }
        [mode] mode = mode+1;
    }
    // Fail the second raster tile after all lists have been staged.
    [tileFailAfter] tileFailAfter(1);
    [loadOraMembers,files] var replaced = loadOraMembers(files);
    [tileFailAfter] tileFailAfter(-1);
    [replaced,list,matteList,old,selectMap,stamp,revision,docWidth,docHeight] if (replaced || list!=matteList(-1000000) || old!=selectMap[0] || stamp!=revision[0] ||
        docWidth()!=9 || docHeight()!=5) { [] return 2306; }
    [paintUndo,matteList,paintRedo,list] return paintUndo() && !matteList(-1000000) && paintRedo() && matteList(-1000000)==list ? 0 : 2300;
}

// A selection library can be the only extension in a flat document.
// The upper bound and a non-final active index both survive reopening.
unverified proc oraMatteFixtureCapacity(url) uses [createCanvas,matteMake,memAlloc,matteDiscard,maskByte,matteFill,ns,memFree,matteInstall,saveORA,loadORA,matteCount,matteActive,matteList,slotMap,selection,matteSelect,selectionWeight] {
    [createCanvas] if (createCanvas(1,1,1)!=1) { [] return 2301; }
    [matteMake] var list = matteMake(256,31);
    [list] if (!list) { [] return 2302; }
    [] var i = 0;
    [i] while (i<256) {
        [memAlloc] var plane = memAlloc(5);
        [plane] if (!plane) { [matteDiscard,list] matteDiscard(list); [] return 2303; }
        [maskByte,plane,i] maskByte(plane,0,i ? i : 255);
        [matteFill,list,i,ns,plane] if (!matteFill(list,i,ns("單點"),1,plane)) {
            [memFree,plane] memFree(plane);
            [matteDiscard,list] matteDiscard(list);
            [] return 2304;
        }
        [i] i = i+1;
    }
    [matteInstall,list] matteInstall(-1000000,list);
    [saveORA,url,createCanvas,loadORA,matteCount,matteActive,matteList,slotMap,selection,matteSelect,selectionWeight] if (!saveORA(url) || createCanvas(2,2,1)!=1 || !loadORA(url) ||
        matteCount(-1000000)!=256 || matteActive(-1000000)!=31 || matteList(0) || slotMap(0) ||
        selection[0] || !matteSelect(-1000000,31) || selectionWeight(0,0)!=31 ||
        !matteSelect(-1000000,255) || selectionWeight(0,0)!=255) { [] return 2305; }
    [] return 0;
}

unverified proc oraMatteFixture(url,manager) uses [oraMatteFixtureSetup,msg2,classOf,paper,docBytes,mattePixels,saveORA,oraUnpack,readProjectFile,oraMaskMembers,msg1,ns,oraMaskPath,createCanvas,loadORA,projectDirty,oraMatteFixtureCheck,matteAction,recovery,msg,draftTickAt,draftRelease,restoreDraft,oraIs,matteTitle,matteCount,layerSlot,folderOf,abiCall,symbol,draftEnd,oraMatteFixtureRollback,oraMatteFixtureCapacity] {
    [oraMatteFixtureSetup] if (!oraMatteFixtureSetup()) { [] return 2270; }
    [msg2,classOf,paper,docBytes] var before = msg2(classOf("NSData"),"dataWithBytes:length:",paper[0],docBytes());
    [msg2,classOf,mattePixels] var weights = msg2(classOf("NSData"),"dataWithBytes:length:",mattePixels(-1000000,1),289);
    [saveORA,url] if (!saveORA(url)) { [] return 2271; }
    [oraUnpack,readProjectFile,url] var files = oraUnpack(readProjectFile(url));
    [files,oraMaskMembers,msg1,ns,oraMaskPath] if (!files || oraMaskMembers(files)!=10 || !msg1(files,"objectForKey:",ns(oraMaskPath(0))) ||
        msg1(files,"objectForKey:",ns(oraMaskPath(1))) || msg1(files,"objectForKey:",ns(oraMaskPath(2)))) { [] return 2272; }
    [createCanvas,loadORA,url,projectDirty,oraMatteFixtureCheck,before,weights] if (createCanvas(1,1,0)!=1 || !loadORA(url) || projectDirty() ||
        !oraMatteFixtureCheck(before,weights)) { [] return 2273; }
    // A library-only edit must start the autosave timer even when the
    // project was clean. Restore the real draft and verify the new name.
    [matteAction,ns,projectDirty,recovery] if (!matteAction(-1000000,1,3,ns("羽化 2")) || !projectDirty() || recovery[0]) { [] return 2274; }
    [msg,manager] var dir = msg(manager,"temporaryDirectory");
    [draftTickAt,dir] if (draftTickAt(1,dir) || draftTickAt(60000000001,dir)!=1) { [] return 2275; }
    [msg,recovery] var draft = msg(msg(recovery[0],"retain"),"autorelease");
    [draftRelease] draftRelease();
    [createCanvas,restoreDraft,draft,projectDirty,oraIs,matteTitle,matteCount,layerSlot,folderOf,abiCall,symbol,paper,msg,before,docBytes] var ok = createCanvas(1,1,0)==1 && restoreDraft(draft) && projectDirty() &&
        oraIs(matteTitle(-1000000,1),"羽化 2") && matteCount(layerSlot(2))==3 &&
        matteCount(-folderOf(1))==2 && !abiCall(symbol("memcmp"),paper[0],msg(before,"bytes"),docBytes(),0,0,0,0);
    [draftEnd] draftEnd();
    [msg2,manager,draft] msg2(manager,"removeItemAtURL:error:",draft,0);
    [ok] if (!ok) { [] return 2276; }
    [oraMatteFixtureRollback,files] var status = oraMatteFixtureRollback(files);
    [status,oraMatteFixtureCapacity,url] return status ? status : oraMatteFixtureCapacity(url);
}

// Mix ordinary masks, a selected-area filter and two transforms. A
// transform always covers its entire layer, even with a live selection.
unverified proc oraEffectScene(spec) uses [oraMatteFixtureSetup,layerSlot,store64,copyMem,matteEffectCommit,ns,matteAction] {
    [spec,oraMatteFixtureSetup] if (!spec || !oraMatteFixtureSetup()) { [] return 0; }
    [layerSlot] var p = layerSlot(2);
    [store64,spec] store64(spec,1);
    [store64,spec] store64(spec+8,1);
    [store64,spec] store64(spec+16,85);
    [store64,spec] store64(spec+24,125);
    [store64,spec] store64(spec+32,210);
    [store64,spec] store64(spec+72,3);
    [store64,spec] store64(spec+80,73);
    [spec] var move = spec+96;
    [store64,move] store64(move,2);
    [store64,move] store64(move+8,-2);
    [store64,move] store64(move+16,3);
    [store64,move] store64(move+24,117);
    [store64,move] store64(move+32,85);
    [store64,move] store64(move+40,-15);
    [store64,move] store64(move+48,-7);
    [store64,move] store64(move+56,12);
    [store64,move] store64(move+64,-18);
    [store64,move] store64(move+72,1);
    [copyMem,spec,move] copyMem(spec+192,move,96);
    [store64,spec] store64(spec+200,1);
    [store64,spec] store64(spec+264,0);
    [matteEffectCommit,p,spec,ns,move,matteAction,layerSlot] return matteEffectCommit(p,-1,spec,ns("調色 & 光"),1) &&
        matteEffectCommit(p,-1,move,ns("備用角度"),1) && matteAction(p,4,4,0) &&
        matteEffectCommit(p,-1,spec+192,ns("透視"),1) &&
        matteEffectCommit(layerSlot(1),-1,move,ns("遠景"),1);
}

unverified proc oraEffectMatch(spec,merged) uses [layerCount,docWidth,docHeight,slotMap,layerSlot,matteCount,matteActive,matteEnabled,oraIs,matteTitle,load32,mattePixels,abiCall,symbol,matteRow,matteList,paper,msg,docBytes] {
    [layerCount,docWidth,docHeight,slotMap,layerSlot] if (layerCount()!=3 || docWidth()!=17 || docHeight()!=17 || !slotMap(layerSlot(0))) { [] return 0; }
    [layerSlot] var p = layerSlot(2);
    [layerSlot] var q = layerSlot(1);
    [matteCount,q,p,matteActive,matteEnabled,oraIs,matteTitle,load32,mattePixels,abiCall,symbol,matteRow,matteList,spec,paper,msg,merged,docBytes] if (matteCount(q)!=2 || matteCount(p)!=6 || matteActive(p)!=5 || !matteEnabled(p,3) ||
        matteEnabled(p,4) || !matteEnabled(p,5) || !oraIs(matteTitle(p,3),"調色 & 光") ||
        !oraIs(matteTitle(p,4),"備用角度") || !oraIs(matteTitle(p,5),"透視") ||
        load32(mattePixels(p,3),0)%256 || load32(mattePixels(p,3),72)%256!=255 ||
        abiCall(symbol("memcmp"),matteRow(matteList(q),1)+128,spec+96,96,0,0,0,0) ||
        abiCall(symbol("memcmp"),paper[0],msg(merged,"bytes"),docBytes(),0,0,0,0)) { [] return 0; }
    [] var i = 0;
    [i] while (i<3) {
        [abiCall,symbol,matteRow,matteList,p,i,spec] if (abiCall(symbol("memcmp"),matteRow(matteList(p),3+i)+128,spec+96*i,96,0,0,0,0)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

// Keep the outer ZIP out of the test. Reseal the modified row except
// for the CRC case. Mode 12 promotes a plain, ineligible row to a filter.
unverified proc oraEffectBad(files,index,mode) uses [msg1,classOf,ns,oraMattePath,msg,store32,store64,maskByte,abiCall,symbol,oraSelectionCRC,msg2,loadOraMembers,load32] {
    [msg1,classOf,files] var bad = msg1(classOf("NSMutableDictionary"),"dictionaryWithDictionary:",files);
    [ns,oraMattePath,index] var key = ns(oraMattePath(index));
    [msg1,files,key] var item = msg1(files,"objectForKey:",key);
    [item] if (!item) { [] return 0; }
    [msg1,classOf,item] var rec = msg1(classOf("NSMutableData"),"dataWithData:",item);
    [msg,rec] var end = msg(rec,"length")-4;
    [mode] if (mode==12) {
        [end] end = end+96;
        [msg1,rec,end] msg1(rec,"setLength:",end+4);
    }
    [msg,rec] var p = msg(rec,"mutableBytes");
    [p,end] if (!p || end<141) { [] return 0; }
    [p,end] var e = p+end-96;
    [p,load32] var coverage = p+44+load32(p,32);
    [e,coverage] if (e<=coverage) { [] return 0; }
    [mode] if (mode==0) { [store32,p] store32(p,28,1); }
    [mode] if (mode==1) { [store64,e] store64(e+24,0); }
    [mode] if (mode==2) { [store64,e] store64(e+88,1); }
    [mode] if (mode==3) { [store64,e] store64(e,0); }
    [mode] if (mode==4) { [store64,e] store64(e,4); }
    [mode] if (mode==5) { [store32,p] store32(p,0,843924299); }
    [mode] if (mode==6) { [maskByte,e] maskByte(e-1,0,254); }
    [mode] if (mode==7) { [abiCall,symbol,e,coverage] abiCall(symbol("memset"),coverage,0,e-coverage,0,0,0,0); }
    [mode] if (mode==8) { [store64,e] store64(e+72,12); }
    [mode] if (mode==9) { [store64,e] store64(e+80,101); }
    [mode] if (mode==10) { [store64,e] store64(e+8,9); }
    [mode] if (mode==11) { [store64,e] store64(e+8,0); }
    [mode] if (mode==12) { [store32,p] store32(p,0,860701515); [store64,e] store64(e,1); [store64,e] store64(e+8,2); }
    [mode] if (mode==13) { [store64,e] store64(e+72,2); }
    [mode] if (mode==14) { [store64,e] store64(e+56,80); }
    [mode] if (mode!=11) { [store32,p,end,oraSelectionCRC] store32(p,end,oraSelectionCRC(p,end)); }
    [msg2,bad,rec,key] msg2(bad,"setObject:forKey:",rec,key);
    [bad,loadOraMembers] return bad && !loadOraMembers(bad);
}

unverified proc oraEffectRollback(files) uses [createCanvas,bucket,selectBox,matteAction,ns,matteList,revision,oraEffectBad,projectDirty,layerCount,docWidth,docHeight,load32,layerPointer,paintUndo,paintRedo,adjustAdd,oraMatteFixtureRows,layerSlot,layerActive,oraUnpack,oraArchive,adjustKind] {
    [createCanvas,bucket,selectBox,matteAction,ns] if (createCanvas(9,5,1)!=1 || !bucket(0,0,255,100) || !selectBox(1,1,4,3) ||
        !matteAction(-1000000,-1,2,ns("保留"))) { [] return 2320; }
    [matteList] var old = matteList(-1000000);
    [revision] var stamp = revision[0];
    [] var mode = 0;
    [mode] while (mode<15) {
        [mode] var index = mode==12 ? 8 : mode>=8 && mode<=10 ? 5 : 6;
        [oraEffectBad,files,index,mode,projectDirty,matteList,old,stamp,revision,layerCount,docWidth,docHeight,load32,layerPointer] if (!oraEffectBad(files,index,mode) || !projectDirty() ||
            matteList(-1000000)!=old || stamp!=revision[0] || layerCount()!=1 ||
            docWidth()!=9 || docHeight()!=5 || load32(layerPointer(0),0)!=4278190335) { [mode] return 2321+mode; }
        [mode] mode = mode+1;
    }
    [oraEffectBad,files,paintUndo,matteList,paintRedo,old] if (!oraEffectBad(files,11,12) || !paintUndo() || matteList(-1000000) ||
        !paintRedo() || matteList(-1000000)!=old) { [] return 2336; }
    [createCanvas,adjustAdd,oraMatteFixtureRows,layerSlot,layerActive] if (createCanvas(17,17,1)!=1 || !adjustAdd(2,0,0,0) ||
        !oraMatteFixtureRows(layerSlot(layerActive()),1,1,1)) { [] return 2337; }
    [oraUnpack,oraArchive] var adjustment = oraUnpack(oraArchive());
    [adjustment,oraEffectBad,adjustKind,layerActive] if (!adjustment || !oraEffectBad(adjustment,0,12) || !adjustKind(layerActive())) { [] return 2338; }
    [] return 0;
}

unverified proc oraEffectFixture(url,manager) uses [msg,msg1,classOf,oraEffectScene,msg2,paper,docBytes,mattePixels,layerSlot,maskByte,oraArchive,saveORA,oraUnpack,readProjectFile,ns,oraMaskPath,oraMattePath,load32,createCanvas,loadORA,projectDirty,oraEffectMatch,matteAction,recovery,draftTickAt,draftRelease,restoreDraft,oraIs,matteTitle,draftEnd,oraEffectRollback] {
    [msg,msg1,classOf] var spec = msg(msg1(classOf("NSMutableData"),"dataWithLength:",288),"mutableBytes");
    [oraEffectScene,spec] if (!oraEffectScene(spec)) { [] return 2307; }
    [msg2,classOf,paper,docBytes] var merged = msg2(classOf("NSData"),"dataWithBytes:length:",paper[0],docBytes());
    [mattePixels,layerSlot] var map = mattePixels(layerSlot(2),4);
    [map] if (!map) { [] return 2308; }
    [maskByte,map] maskByte(map,288,254);
    [oraArchive] var accepted = oraArchive();
    [maskByte,map] maskByte(map,288,255);
    [accepted,saveORA,url] if (accepted || !saveORA(url)) { [] return 2308; }
    [oraUnpack,readProjectFile,url] var files = oraUnpack(readProjectFile(url));
    [files,msg1,ns,oraMaskPath] if (!files || !msg1(files,"objectForKey:",ns(oraMaskPath(0)))) { [] return 2309; }
    [] var i = 0;
    [i] while (i<13) {
        [msg1,files,ns,oraMattePath,i] var record = msg1(files,"objectForKey:",ns(oraMattePath(i)));
        [i] var effect = i==1 || (i>=5 && i<=7);
        [record,load32,msg,effect] if (!record || load32(msg(record,"bytes"),0)!=(effect ? 860701515 : 843924299)) { [] return 2310; }
        [i] i = i+1;
    }
    [createCanvas,loadORA,url,projectDirty,oraEffectMatch,spec,merged] if (createCanvas(1,1,0)!=1 || !loadORA(url) || projectDirty() || !oraEffectMatch(spec,merged)) { [] return 2311; }
    [matteAction,ns,projectDirty,recovery] if (!matteAction(-1000000,1,3,ns("灰階 2")) || !projectDirty() || recovery[0]) { [] return 2312; }
    [msg,manager] var dir = msg(manager,"temporaryDirectory");
    [draftTickAt,dir] if (draftTickAt(1,dir) || draftTickAt(60000000001,dir)!=1) { [] return 2313; }
    [msg,recovery] var draft = msg(msg(recovery[0],"retain"),"autorelease");
    [draftRelease] draftRelease();
    [createCanvas,restoreDraft,draft,projectDirty,oraIs,matteTitle,oraEffectMatch,spec,merged] var ok = createCanvas(1,1,0)==1 && restoreDraft(draft) && projectDirty() &&
        oraIs(matteTitle(-1000000,1),"灰階 2") && oraEffectMatch(spec,merged);
    [draftEnd] draftEnd();
    [msg2,manager,draft] msg2(manager,"removeItemAtURL:error:",draft,0);
    [ok,oraEffectRollback,files] return ok ? oraEffectRollback(files) : 2314;
}

unverified proc testOraOpacity() uses [fixtureMaskDraft,fixtureMaskRollback,msg,msg1,msg2,classOf,ns,fixtureMaskRoundTrip,oraMatteFixture,oraEffectFixture,oraColorizeFixture] {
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
    [status] if (!status) { [oraMatteFixture,ora,manager] status = oraMatteFixture(ora,manager); }
    [status] if (!status) { [oraEffectFixture,ora,manager] status = oraEffectFixture(ora,manager); }
    [status] if (!status) { [oraColorizeFixture,ora,manager] status = oraColorizeFixture(ora,manager); }
    [msg2,manager,ora] msg2(manager,"removeItemAtURL:error:",ora,0);
    [msg2,manager,kra] msg2(manager,"removeItemAtURL:error:",kra,0);
    [msg,pool] msg(pool,"drain");
    [status] return status;
}
