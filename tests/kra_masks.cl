// Native-style XML is built independently of the KritaCL XML writer.
// The displaced top mask and the disabled lower mask have file IDs that
// are unrelated to their paint layers. Malformed variants still have
// valid ZIP directories and checksums.
unverified proc maskDocXML(mode) uses [capture,put,finish,msg1,ns] {
    [capture] capture();
    [put] put("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE DOC PUBLIC '-//KDE//DTD krita 2.0//EN' 'http://www.calligra.org/DTD/krita-2.0.dtd'>\n");
    [put] put("<DOC xmlns='http://www.calligra.org/DTD/krita' editor='Krita' syntaxVersion='2.0'>");
    [put] put("<IMAGE width='4' height='3' profile='sRGB IEC61966-2.1' mime='application/x-kra' colorspacename='RGBA' name='KritaCL'><layers>");
    [put] put("<layer name='Red' filename='layer2' nodetype='paintlayer' compositeop='normal' colorspacename='RGBA' visible='1' opacity='255'>");
    [mode] if (mode!=1) {
        [put] put("<masks><mask name='");
        [put,mode] put(mode==17 ? "12345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345藍" : mode==18 ? "" : "Upper");
        [put] put("' nodetype='");
        [put,mode] put(mode==2 ? "filtermask" : "transparencymask");
        [put] put("' filename='");
        [put,mode] put(mode==3 ? "mask7" : mode==4 ? "mask4" : "mask10");
        [put] put("' visible='");
        [put,mode] put(mode==5 ? "2" : "1");
        [put] put("' x='");
        [put,mode] put(mode==6 ? "-7681" : "-1");
        [put] put("' y='1' locked='0' colorlabel='0' intimeline='0'");
        [mode] if (mode==7) { [put] put(" keyframes='mask10.keyframes'"); }
        [mode] if (mode==8) { [put] put(" opacity='128'"); }
        [mode] if (mode==9) { [put] put(" compositeop='multiply'"); }
        [put,mode] put(mode==10 ? "><mask/></mask>" : "/>");
        [mode] if (mode==11) { [put] put("<mask name='Third' nodetype='transparencymask' filename='mask7' visible='1'/>"); }
        [put] put("</masks>");
    }
    [put] put("</layer><layer name='Blue' filename='layer1' nodetype='paintlayer' compositeop='normal' colorspacename='RGBA' visible='1' opacity='255'>");
    [put] put("<masks><mask name='Lower' nodetype='transparencymask' filename='mask7' visible='0' x='0' y='0' locked='1'/></masks>");
    [put] put("</layer></layers></IMAGE></DOC>");
    [msg1,ns,finish] return msg1(ns(finish()),"dataUsingEncoding:",4);
}

unverified proc maskDocFile(files,url,mode) uses [msg,classOf,zipEntry,maskDocXML,msg1,ns,kraMember,kraMaskMember,zipFinish,msg2] {
    [msg,classOf] var outData = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [zipEntry,outData,dir,msg1,files,ns,maskDocXML,mode] if (
        !zipEntry(outData,dir,"mimetype",msg1(files,"objectForKey:",ns("mimetype"))) ||
        !zipEntry(outData,dir,"maindoc.xml",maskDocXML(mode)) ||
        !zipEntry(outData,dir,"KritaCL/annotations/icc",msg1(files,"objectForKey:",ns("KritaCL/annotations/icc")))) { [] return 0; }
    [] var j = 0;
    [j] while (j<6) {
        [kraMember,j] var path = kraMember(j/3,j%3==0 ? "" : j%3==1 ? ".icc" : ".defaultpixel");
        [zipEntry,outData,dir,path,msg1,files,ns] if (!zipEntry(outData,dir,path,msg1(files,"objectForKey:",ns(path)))) { [] return 0; }
        [j] j = j+1;
    }
    [] var count = 9;
    [] j = 0;
    [j] while (j<4) {
        [j,mode] if (!(j==3 && mode==16)) {
            [msg1,files,ns,kraMaskMember,j] var data = msg1(files,"objectForKey:",ns(kraMaskMember(j/2,j%2)));
            [j,mode] if (j==2 && mode==12) { [msg1,ns] data = msg1(ns("Invalid"),"dataUsingEncoding:",4); }
            [j,mode] if (j==3 && mode==13) { [msg1,ns] data = msg1(ns("XX"),"dataUsingEncoding:",4); }
            [zipEntry,outData,dir,j,data] if (!zipEntry(outData,dir,j==0 ? "KritaCL/layers/mask7.pixelselection" :
                j==1 ? "KritaCL/layers/mask7.pixelselection.defaultpixel" : j==2 ? "KritaCL/layers/mask10.pixelselection" :
                "KritaCL/layers/mask10.pixelselection.defaultpixel",data)) { [] return 0; }
            [count] count = count+1;
        }
        [j] j = j+1;
    }
    [mode] if (mode==14 || mode==15) {
        [zipEntry,outData,dir,mode,msg1,ns] if (!zipEntry(outData,dir,mode==14 ?
            "KritaCL/layers/mask10.shapeselection/content.svg" : "KritaCL/layers/mask11.pixelselection",
            msg1(ns("orphan"),"dataUsingEncoding:",4))) { [] return 0; }
        [count] count = count+1;
    }
    [zipFinish,outData,dir,count,msg2,url] return zipFinish(outData,dir,count) && msg2(outData,"writeToURL:atomically:",url,1);
}

// Confirm the original layers remain editable after loading. Changing
// mask state and undoing it must not alter the imported color pixels.
unverified proc maskDocCheck(fallback) uses [docWidth,docHeight,layerCount,layerActive,transparentPaper,layerSlot,load32,layerPointer,opacityCommand,paintUndo,paper,projectDirty,slotMap,slotDisabled] {
    [docWidth,docHeight,layerCount,layerActive,transparentPaper,projectDirty] if (
        docWidth()!=4 || docHeight()!=3 || layerCount()!=2 || layerActive()!=1 ||
        !transparentPaper() || projectDirty()) { [] return 1852; }
    [layerSlot] var red = layerSlot(1);
    [layerSlot] var blue = layerSlot(0);
    [red,slotMap] var map = slotMap(red);
    [red,blue,map,slotMap,slotDisabled] if (!map || !slotMap(blue) || slotDisabled(red) ||
        !slotDisabled(blue)) { [] return 1853; }
    [] var j = 0;
    [j] while (j<12) {
        [j,fallback] var coverage = j<4 ? fallback : j%4==3 ? 255 : (j-3)*23;
        [load32,map,j,coverage,blue,layerPointer,slotMap] if (load32(map,j)%256!=coverage ||
            load32(slotMap(blue),j)%256 || load32(layerPointer(0),4*j)!=4278190335 ||
            load32(layerPointer(1),4*j)!=4294901760) { [] return 1854; }
        [j] j = j+1;
    }
    [load32,paper] var mixed = load32(paper[0],16);
    [mixed,opacityCommand,load32,paper,paintUndo,red,map,slotMap] if (mixed==4294901760 || mixed==4278190335 ||
        !opacityCommand(4) || load32(paper[0],16)!=4294901760 || !paintUndo() ||
        load32(paper[0],16)!=mixed || slotMap(red)!=map) { [] return 1855; }
    [] return 0;
}

unverified proc maskDocTrials(url) uses [createCanvas,bucket,opacityCommand,opacityExit,layerAdd,layerSlot,maskByte,kraArchivePass,unpackRasterZip,maskDocFile,loadKRA,maskDocCheck,saveKRA,selectBox,selectFeather,selectMap,layerCount,docWidth,docHeight,opacityEditing,load32,layerPointer,projectDirty,paintUndo,paintRedo,slotMap,kraProtected,msg1,matteTitle,updateSavedProject,msg] {
    [createCanvas,bucket,opacityCommand,opacityExit,layerAdd] if (createCanvas(4,3,1)!=1 ||
        !bucket(0,0,255,100) || !opacityCommand(1) || !opacityExit() || !layerAdd() ||
        !bucket(0,0,16711680,100) || !opacityCommand(0) || !opacityExit()) { [] return 1850; }
    [] var i = 0;
    [i] while (i<12) {
        [maskByte,layerSlot,i,slotMap] maskByte(slotMap(layerSlot(1)),i,i*23);
        [i] i = i+1;
    }
    [unpackRasterZip,kraArchivePass] var files = unpackRasterZip(kraArchivePass(2),2);
    [files,maskDocFile,url,loadKRA] if (!files || !maskDocFile(files,url,0) || !loadKRA(url)) { [] return 1851; }
    [maskDocCheck] var result = maskDocCheck(255);
    [result] if (result) { [result] return result; }
    [saveKRA,url,loadKRA,maskDocCheck] if (!saveKRA(url) || !loadKRA(url) || maskDocCheck(255)) { [] return 1856; }
    [maskDocFile,files,url,loadKRA,maskDocCheck] if (!maskDocFile(files,url,16) ||
        !loadKRA(url) || maskDocCheck(0)) { [] return 1857; }

    [maskDocFile,files,url,loadKRA,kraProtected,msg1,matteTitle,updateSavedProject] if (!maskDocFile(files,url,17) || !loadKRA(url) || !kraProtected() ||
        msg1(matteTitle(1,0),"lengthOfBytesUsingEncoding:",4)!=95 || updateSavedProject()!= -3) { [] return 1915; }
    [maskDocFile,files,url,loadKRA,kraProtected,msg,matteTitle,maskDocCheck] if (!maskDocFile(files,url,18) || !loadKRA(url) || !kraProtected() ||
        !msg(matteTitle(1,0),"length") || maskDocCheck(255)) { [] return 1916; }
    // All late failures must preserve the editor's current document.
    [createCanvas,bucket,selectBox,selectFeather,opacityCommand] if (createCanvas(9,5,1)!=1 ||
        !bucket(0,0,255,100) || !selectBox(1,1,6,3) || !selectFeather(1) || !opacityCommand(2)) { [] return 1858; }
    [slotMap] var old = slotMap(0);
    [selectMap] var saved = selectMap[0];
    [] i = 1;
    [i] while (i<=15) {
        [maskDocFile,files,url,i,loadKRA] if (!maskDocFile(files,url,i) || loadKRA(url)) { [i] return 1860+i; }
        [layerCount,docWidth,docHeight,opacityEditing,old,selectMap,saved,load32,layerPointer,projectDirty,slotMap] if (
            layerCount()!=1 || docWidth()!=9 || docHeight()!=5 || !opacityEditing() || slotMap(0)!=old ||
            selectMap[0]!=saved || load32(layerPointer(0),0)!=4278190335 || !projectDirty()) { [] return 1876; }
        [i] i = i+1;
    }
    [paintUndo,paintRedo,old,slotMap] return paintUndo() && !slotMap(0) &&
        paintRedo() && slotMap(0)==old ? 0 : 1877;
}

// Exercise the actual project stack. The small KRA codec suite replaces
// the document and vector interfaces with flat test doubles.
unverified proc checkKraEditRisks(url) uses [createCanvas,layerAdd,renameLayer,ns,opacityCommand,opacityExit,bindMask,assignGroup,layerToggleLock,folderCreate,folderBindMask,kraEditRisks,saveKRA,loadKRA,layerLock,slotDisabled,slotMap,layerGroup,layerMask,folderMask,folderOf,folderParent,changeCelHold,paintUndo,adjustAdd,selectBox,vectorAdd,timeline,deepAttach,msg1,classOf,docBytes,uiLanguage,deepReset,vectorReset,confirmKraAlternative] {
    [createCanvas,layerAdd,renameLayer,ns,opacityCommand,opacityExit,bindMask,assignGroup,layerToggleLock] if (
        createCanvas(18,9,1)!=1 || !renameLayer(ns("Ink")) || !layerAdd() || !renameLayer(ns("花 & Rain")) ||
        !opacityCommand(0) || !opacityExit() || !opacityCommand(4) || !bindMask(0) ||
        !assignGroup(3) || !layerToggleLock(1)) { [] return 1880; }
    [folderCreate,folderBindMask] if (!folderCreate() || !folderBindMask(1,0) || !folderCreate()) { [] return 1881; }
    [timeline] timeline[0] = 1;
    [kraEditRisks,url,saveKRA,loadKRA,layerLock,slotDisabled,slotMap,layerGroup,layerMask,folderMask,folderParent,folderOf] if (
        kraEditRisks() || !saveKRA(url) || !loadKRA(url) || !layerLock(1) || !slotMap(1) || !slotDisabled(1) ||
        layerGroup(1)!=3 || layerMask(1)!=1 || folderMask(folderParent(folderOf(1)))!=1 || kraEditRisks()) { [] return 1882; }
    [timeline] timeline[0] = 0;
    [changeCelHold,kraEditRisks,paintUndo] if (!changeCelHold(5) || !kraEditRisks() || !paintUndo() ||
        kraEditRisks() || !changeCelHold(2)) { [] return 1883; }
    [adjustAdd,renameLayer,ns,selectBox,vectorAdd] if (!adjustAdd(2,0,0,0) || !renameLayer(ns("Fog")) ||
        !selectBox(1,1,4,5) || !vectorAdd(8,1,1,5,5,0,255,100)) { [] return 1884; }
    [timeline] timeline[2] = 24;
    [deepAttach,msg1,classOf,docBytes] deepAttach(msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2),0,0,0,0);
    [uiLanguage] uiLanguage[0] = 0;
    [kraEditRisks] var zh = kraEditRisks();
    [uiLanguage] uiLanguage[0] = 1;
    [kraEditRisks] var en = kraEditRisks();
    [uiLanguage] uiLanguage[0] = 0;
    [deepReset] deepReset();
    [vectorReset] vectorReset();
    [timeline] timeline[2] = 12;
    [msg1,zh,ns] if (!msg1(zh,"containsString:",ns("選區")) || !msg1(zh,"containsString:",ns("向量")) ||
        !msg1(zh,"containsString:",ns("16 位元")) || !msg1(zh,"containsString:",ns("濾鏡")) ||
        !msg1(zh,"containsString:",ns("幀率")) || !msg1(zh,"containsString:",ns("逐格"))) { [] return 1885; }
    [msg1,en,ns] if (!msg1(en,"containsString:",ns("selection")) || !msg1(en,"containsString:",ns("vector")) ||
        !msg1(en,"containsString:",ns("16-bit")) || !msg1(en,"containsString:",ns("filter")) ||
        !msg1(en,"containsString:",ns("frame rate")) || !msg1(en,"containsString:",ns("frame holds")) ||
        !msg1(en,"containsString:",ns("Fog")) || !msg1(en,"containsString:",ns("Ink")) ||
        !msg1(en,"containsString:",ns("花 & Rain"))) { [] return 1886; }
    [confirmKraAlternative,ns] if (confirmKraAlternative(0) || confirmKraAlternative(ns(""))) { [] return 1887; }
    [] return 0;
}

unverified proc checkKraEditLimits() uses [createCanvas,layerCount,layerAdd,setExtent,restoreExtent,kraEditRisks,folderCount,folderCreate] {
    [createCanvas] if (createCanvas(4,3,0)!=1) { [] return 1888; }
    [layerCount] while (layerCount()<4) {
        [layerAdd] if (!layerAdd()) { [] return 1889; }
    }
    [setExtent] var old = setExtent(7680,4320);
    [kraEditRisks] var limit = kraEditRisks();
    [old,restoreExtent,limit,kraEditRisks] if (!old || !restoreExtent(old) || !limit || kraEditRisks()) { [] return 1890; }
    [layerCount] while (layerCount()<13) {
        [layerAdd,kraEditRisks] if (kraEditRisks() || !layerAdd()) { [] return 1891; }
    }
    [kraEditRisks,createCanvas] if (!kraEditRisks() || createCanvas(4,3,0)!=1) { [] return 1892; }
    [folderCount] while (folderCount()<13) {
        [folderCreate,kraEditRisks] if (kraEditRisks() || !folderCreate()) { [] return 1893; }
    }
    [kraEditRisks] return kraEditRisks() ? 0 : 1894;
}

// A full-width gradient, a region with a hole and uniform masks exercise
// every byte value, the right edge and the two independent alpha defaults.
unverified proc kraGradient(value) uses [docWidth,docHeight,memAlloc,maskByte,applyMask] {
    [docWidth,docHeight] var n = docWidth()*docHeight();
    [memAlloc,n] var data = memAlloc(n+4);
    [data] if (!data) { [] return 0; }
    [] var j = 0;
    [j,n] while (j<n) {
        [j] var x = j%256;
        [value,j,x] var hole = value== -2 && j>=256 && j<512 && x>=24 && x<143;
        [maskByte,data,j,hole,value,x] maskByte(data,j,hole ? 0 : value<0 ? x : value);
        [j] j = j+1;
    }
    [applyMask,data] return applyMask(data,0);
}

unverified proc kraMatteScene() uses [createCanvas,bucket,folderCreate,folderDissolve,folderOf,folderParent,kraGradient,matteAction,ns,deselect] {
    [createCanvas,bucket] if (createCanvas(256,3,1)!=1 || !bucket(0,0,0,80)) { [] return 1; }
    // Force a different folder ID assignment on reopen.
    [folderCreate,folderDissolve,folderOf,folderParent] if (folderCreate()!=1 || folderCreate()!=2 || !folderDissolve(1) ||
        folderCreate()!=1 || folderOf(0)!=1 || folderParent(1)!=2) { [] return 2; }
    [kraGradient,matteAction,ns,deselect] if (!kraGradient(127) || !matteAction(0,-1,2,ns("127")) ||
        !kraGradient(-1) || !matteAction(0,0,2,ns("漸層 & 羽化")) ||
        !matteAction(-1000000,-1,2,ns("髮絲 & 輪廓")) ||
        !kraGradient(-2) || !matteAction(-1000000,0,2,ns("衣物 '甲'")) ||
        !kraGradient(190) || !matteAction(-1,-1,2,ns("內層")) ||
        !kraGradient(181) || !matteAction(-2,-1,2,ns("外層")) || !deselect()) { [] return 3; }
    [matteAction,ns] if (!matteAction(-2,0,1,ns("停用")) || !matteAction(-2,1,4,0) ||
        !matteAction(0,0,11,0)) { [] return 4; }
    // Exceed the former 12-device bound, without changing the result.
    [] var i = 0;
    [i] while (i<7) {
        [matteAction,i,ns] if (!matteAction(-1,i,0,ns("白色"))) { [] return 5; }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc kraMatteResult() uses [docWidth,docHeight,kraBound,kraProtected,layerCount,folderOf,folderParent,matteCount,matteActive,matteEnabled,oraIs,matteTitle,load32,layerPointer,paper,mattePixels] {
    [docWidth,docHeight,kraBound,kraProtected,layerCount,folderOf,folderParent,matteCount,matteActive,matteEnabled,oraIs,matteTitle] if (docWidth()!=256 || docHeight()!=3 || !kraBound() || kraProtected() ||
        layerCount()!=1 || folderOf(0)!=2 || folderParent(2)!=1 ||
        matteCount(0)!=2 || matteActive(0)!=0 || matteCount(-1)!=2 ||
        matteCount(-2)!=8 || matteCount(-1000000)!=2 || matteEnabled(-1,1) ||
        !oraIs(matteTitle(0,1),"漸層 & 羽化") || !oraIs(matteTitle(0,0),"127") ||
        !oraIs(matteTitle(-2,0),"內層") || !oraIs(matteTitle(-1,0),"外層") ||
        !oraIs(matteTitle(-1000000,0),"髮絲 & 輪廓") ||
        !oraIs(matteTitle(-1000000,1),"衣物 '甲'")) { [] return 1; }
    [] var j = 0;
    [load32,layerPointer] var alpha = load32(layerPointer(0),0)/16777216;
    [alpha] if (!alpha) { [] return 2; }
    [j] while (j<768) {
        [j] var x = j%256;
        [alpha] var a = (alpha*127+127)/255;
        [a,x] a = (a*x+127)/255;
        [a] a = (a*190+127)/255;
        [a] a = (a*181+127)/255;
        [load32,paper,j,a,mattePixels,x] if (load32(paper[0],4*j)/16777216!=a ||
            load32(mattePixels(-1000000,0),j)%256!=x ||
            load32(mattePixels(-1000000,1),j)%256!=(j>=280 && j<399 ? 0 : x)) { [] return 3; }
        [j] j = j+1;
    }
    [] return 0;
}

// Replacing a device with a different, valid ALPHA8 stream must be
// detected even for disabled masks or dormant named selections.
unverified proc kraAlterMask(data,row,i) uses [msg,unpackRasterZip,ns,kraMaskMember,kraMaskIndex,msg1,msg2,memAlloc,docBytes,kraCheckDevices,kraSourceRisks,memFree] {
    [msg,unpackRasterZip,data] var files = msg(unpackRasterZip(data,2),"mutableCopy");
    [files] if (!files) { [] return 0; }
    [msg,files] msg(files,"autorelease");
    [ns,kraMaskMember,kraMaskIndex,row,i] var key = ns(kraMaskMember(kraMaskIndex(row,i,1),0));
    [ns,kraMaskMember,kraMaskIndex] var other = ns(kraMaskMember(kraMaskIndex(0,0,1),0));
    [msg1,files,key] if (!msg1(files,"objectForKey:",key)) { [] return 0; }
    [msg2,files,msg1,other,key] msg2(files,"setObject:forKey:",msg1(files,"objectForKey:",other),key);
    [memAlloc,docBytes] var tmp = memAlloc(docBytes()+4);
    [msg1,files,ns] var profile = msg1(files,"objectForKey:",ns("KritaCL/annotations/icc"));
    [tmp,kraCheckDevices,files,profile,kraSourceRisks] var refused = tmp && !kraCheckDevices(files,profile,1,tmp) && kraSourceRisks(files);
    [memFree,tmp] memFree(tmp);
    [refused] return refused;
}

unverified proc kraRejectMaskXML(data,from,to) uses [msg,unpackRasterZip,ns,msg2,classOf,msg1,matteList,loadKraMembers] {
    [msg,unpackRasterZip,data] var files = msg(unpackRasterZip(data,2),"mutableCopy");
    [files] if (!files) { [] return 0; }
    [msg,files] msg(files,"autorelease");
    [ns] var key = ns("maindoc.xml");
    [msg,msg2,classOf,msg1,files,key] var text = msg(msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",msg1(files,"objectForKey:",key),4),"autorelease");
    [msg1,text,ns,from] if (!msg1(text,"containsString:",ns(from))) { [] return 0; }
    [msg2,text,ns,from,to] var altered = msg2(text,"stringByReplacingOccurrencesOfString:withString:",ns(from),ns(to));
    [msg2,files,msg1,altered,key] msg2(files,"setObject:forKey:",msg1(altered,"dataUsingEncoding:",4),key);
    [matteList] var before = matteList(-1000000);
    [loadKraMembers,files,before,matteList] return !loadKraMembers(files) && before && before==matteList(-1000000);
}

unverified proc kraMatteTests(url) uses [kraMatteScene,kraArchivePass,kraEditRisks,saveKRA,kraCheckArchive,readProjectFile,loadKRA,kraMatteResult,kraAlterMask,matteAction,ns,updateSavedProject,oraIs,matteTitle,kraProtected,selectionWeight,msg,unpackRasterZip,matteList,msg2,classOf,kraMaskMember,kraMaskIndex,loadKraMembers,kraRejectMaskXML] {
    [kraMatteScene] var result = kraMatteScene();
    [result] if (result) { [result] return 1900+result; }
    [kraArchivePass,kraEditRisks,saveKRA,url,kraCheckArchive,readProjectFile,loadKRA] if (kraArchivePass(0) || kraArchivePass(1) || kraEditRisks() ||
        !saveKRA(url) || !kraCheckArchive(readProjectFile(url)) || !loadKRA(url)) { [] return 1906; }
    [kraMatteResult] result = kraMatteResult();
    [result] if (result) { [result] return 1906+result; }
    [readProjectFile,url] var data = readProjectFile(url);
    [kraRejectMaskXML,data] if (!kraRejectMaskXML(data,"active='0'","active='1'") ||
        !kraRejectMaskXML(data,"nodetype='selectionmask'","nodetype='transparencymask'") ||
        !kraRejectMaskXML(data,"nodetype='transparencymask'","nodetype='filtermask'") ||
        !kraRejectMaskXML(data,"filename='mask14'","filename='mask14' kritacl:current='1'")) { [] return 1922; }
    [kraAlterMask,data] if (!kraAlterMask(data,12,1) || !kraAlterMask(data,24,0)) { [] return 1910; }
    [matteAction,ns,updateSavedProject,loadKRA,url,oraIs,matteTitle,kraProtected] if (!matteAction(-2,0,3,ns("改名")) || updateSavedProject()!=1 ||
        !loadKRA(url) || !oraIs(matteTitle(-2,0),"改名") || kraProtected()) { [] return 1911; }
    [matteAction,selectionWeight,updateSavedProject] if (!matteAction(-1000000,1,9,0) || selectionWeight(40,0)!=40 ||
        selectionWeight(40,1) || selectionWeight(255,2)!=255 || updateSavedProject()!= -3) { [] return 1912; }
    // A late damaged payload must not retire any of the existing lists.
    [msg,unpackRasterZip,data] var files = msg(unpackRasterZip(data,2),"mutableCopy");
    [files] if (!files) { [] return 1913; }
    [msg,files] msg(files,"autorelease");
    [matteList] var before = matteList(-2);
    [msg2,files,msg,classOf,ns,kraMaskMember,kraMaskIndex] msg2(files,"setObject:forKey:",msg(classOf("NSData"),"data"),
        ns(kraMaskMember(kraMaskIndex(13,0,1),0)));
    [loadKraMembers,files,matteList,before,oraIs,matteTitle,selectionWeight] if (loadKraMembers(files) || matteList(-2)!=before ||
        !oraIs(matteTitle(-2,0),"改名") || selectionWeight(255,2)!=255) { [] return 1914; }
    [] return 0;
}

// Exercise the native ZIP/device ceiling and a root containing no group.
// Large escaped names exceed the old 32 KiB maindoc.xml limit.
unverified proc kraMatteBoundary(url) uses [createCanvas,selectBox,ns,matteAction,deselect,saveKRA,kraCheckArchive,readProjectFile,loadKRA,kraProtected,matteCount,matteActive,msg1,matteTitle,kraEditRisks,updateSavedProject,kraArchivePass] {
    [createCanvas,selectBox] if (createCanvas(2,1,1)!=1 || !selectBox(0,0,0,0)) { [] return 1917; }
    [ns] var title = ns("A &&&&&&&&&&&&&&&&&&&&&&&&&&&&&& Z");
    [matteAction,title,deselect] if (!matteAction(-1000000,-1,2,title) || !deselect()) { [] return 1918; }
    [] var i = 1;
    [i] while (i<256) {
        [matteAction,i] if (!matteAction(-1000000,i-1,5,0)) { [] return 1919; }
        [i] i = i+1;
    }
    [saveKRA,url,kraCheckArchive,readProjectFile,loadKRA,kraProtected,matteCount,matteActive,msg1,matteTitle,title] if (!saveKRA(url) || !kraCheckArchive(readProjectFile(url)) || !loadKRA(url) ||
        kraProtected() || matteCount(-1000000)!=256 || matteActive(-1000000)!=255 ||
        !msg1(matteTitle(-1000000,255),"isEqualToString:",title)) { [] return 1920; }
    [matteAction,kraEditRisks,updateSavedProject,kraArchivePass,loadKRA,url,matteCount] if (!matteAction(0,-1,0,0) || !kraEditRisks() ||
        updateSavedProject()!= -3 || kraArchivePass(2) ||
        !loadKRA(url) || matteCount(0) || matteCount(-1000000)!=256) { [] return 1921; }
    [] return 0;
}

unverified proc kraColorizeEffect(owner) uses [tintOpen,layerRead,revision,store32,tintHints,tintUpdate,tintCommit,tintDrop] {
    [tintOpen,layerRead,revision] var draft = tintOpen(layerRead(0),13,9,0,96,2,revision[0]);
    [draft] if (!draft) { [] return 0; }
    [store32,tintHints,draft] store32(tintHints(draft),0,4278190080);
    [tintUpdate,draft,revision,tintCommit,owner] if (tintUpdate(draft,revision[0],0) && tintCommit(owner,draft)) { [] return 1; }
    [tintDrop,draft] tintDrop(draft);
    [] return 0;
}

// Recheck eligibility after every edit. Even a disabled effect must
// block both export and Save. Undoing its creation restores safe Save.
unverified proc kraEffectProtection(url,kind) uses [createCanvas,bucket,renameLayer,ns,saveKRA,loadKRA,kraBound,kraProtected,kraEditRisks,readProjectFile,msg,msg1,classOf,store64,layerSlot,matteEffectCommit,kraMaskDevices,kraArchivePass,updateSavedProject,matteAction,matteList,matteEnabled,kraCheckArchive,writeKraVerified,projectFile,uiLanguage,kraSaveWarnings,projectDirty,savedFileMatches,paintUndo,kraColorizeEffect] {
    [createCanvas,bucket,kind,renameLayer,ns,saveKRA,url,loadKRA,kraBound,kraProtected,kraEditRisks] if (createCanvas(13,9,1)!=1 || !bucket(0,0,kind==3 ? 16777215 : 255,100) || !renameLayer(ns("Cobalt")) ||
        !saveKRA(url) || !loadKRA(url) || !kraBound() || kraProtected() || kraEditRisks()) { [] return 1922; }
    [readProjectFile,url] var data = readProjectFile(url);
    [msg,msg1,classOf] var spec = msg(msg1(classOf("NSMutableData"),"dataWithLength:",96),"mutableBytes");
    [spec,data] if (!spec || !data) { [] return 1923; }
    [store64,spec,kind] store64(spec,kind);
    [store64,spec] store64(spec+8,2);
    [kind] if (kind==1) {
        [store64,spec] store64(spec+80,75);
    } else {
        [store64,spec] store64(spec+24,110);
        [store64,spec] store64(spec+32,95);
    }
    [layerSlot] var p = layerSlot(0);
    [kind,kraColorizeEffect,p,matteEffectCommit,spec,ns] var added = kind==3 ? kraColorizeEffect(p) : matteEffectCommit(p,-1,spec,ns("Effect"),1);
    [added,kraMaskDevices,kraArchivePass,updateSavedProject,matteAction,p] if (!added || kraMaskDevices(0,0)!= -2 ||
        kraArchivePass(2) || updateSavedProject()!= -3 || !matteAction(p,0,4,0)) { [] return 1924; }
    [matteList,p] var old = matteList(p);
    [matteEnabled,p,kraMaskDevices,kraArchivePass,saveKRA,url,updateSavedProject,kraCheckArchive,data,writeKraVerified,projectFile] if (matteEnabled(p,0) || kraMaskDevices(0,0)!= -2 || kraArchivePass(0) || kraArchivePass(1) ||
        saveKRA(url) || updateSavedProject()!= -3 || kraCheckArchive(data) ||
        writeKraVerified(url,data,projectFile[1])!= -1) { [] return 1925; }
    [uiLanguage] var language = uiLanguage[0];
    [uiLanguage] uiLanguage[0] = 0;
    [kraSaveWarnings] var zh = kraSaveWarnings(-3);
    [uiLanguage] uiLanguage[0] = 1;
    [kraSaveWarnings] var en = kraSaveWarnings(-3);
    [uiLanguage,language] uiLanguage[0] = language;
    [msg1,zh,ns,en] if (!msg1(zh,"containsString:",ns("上色遮罩")) || !msg1(en,"containsString:",ns("colorize")) ||
        !msg1(zh,"containsString:",ns("濾鏡遮罩")) || !msg1(zh,"containsString:",ns("變形遮罩")) ||
        !msg1(en,"containsString:",ns("filter or transform masks")) || !msg1(en,"containsString:",ns("Cobalt")) ||
        msg1(en,"containsString:",ns("256")) || msg1(zh,"containsString:",ns("256"))) { [] return 1926; }
    [matteList,p,old,projectDirty,savedFileMatches,msg1,data,readProjectFile,url,paintUndo,kraEditRisks,updateSavedProject] if (matteList(p)!=old || !projectDirty() || !savedFileMatches() || !msg1(data,"isEqualToData:",readProjectFile(url)) ||
        !paintUndo() || !kraEditRisks() || !paintUndo() || kraEditRisks() || updateSavedProject()!=1 ||
        !savedFileMatches()) { [] return 1927; }
    [] return 0;
}

unverified proc testKraMasks() uses [cocoaInit,msg,classOf,host,installMenu,graphicsInit,paintInit,controlInit,msg1,msg2,ns,maskDocTrials,testKraMaskPixels,put,num,checkKraEditRisks,checkKraEditLimits,kraMatteTests,kraMatteBoundary,kraEffectProtection] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [installMenu,graphicsInit,paintInit] if (!installMenu() || !graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("kra"));
    [testKraMaskPixels] var status = testKraMaskPixels();
    [status] if (!status) { [maskDocTrials,url] status = maskDocTrials(url); }
    [status] if (!status) { [checkKraEditRisks,url] status = checkKraEditRisks(url); }
    [status] if (!status) { [checkKraEditLimits] status = checkKraEditLimits(); }
    [status] if (!status) { [kraMatteTests,url] status = kraMatteTests(url); }
    [status] if (!status) { [kraMatteBoundary,url] status = kraMatteBoundary(url); }
    [status] if (!status) { [kraEffectProtection,url] status = kraEffectProtection(url,1); }
    [status] if (!status) { [kraEffectProtection,url] status = kraEffectProtection(url,2); }
    [status] if (!status) { [kraEffectProtection,url] status = kraEffectProtection(url,3); }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("KRA ALPHA8, nested masks, named selections, rollback and verified save OK\n"); }
    else { [put] put("KRA mask failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}
