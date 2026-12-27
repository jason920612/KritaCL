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
        [put] put("<masks><mask name='Upper' nodetype='");
        [put,mode] put(mode==2 ? "filtermask" : "transparencymask");
        [put] put("' filename='");
        [put,mode] put(mode==3 ? "mask7" : mode==4 ? "mask4" : "mask10");
        [put] put("' visible='");
        [put,mode] put(mode==5 ? "2" : "1");
        [put] put("' x='");
        [put,mode] put(mode==6 ? "-4097" : "-1");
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
unverified proc maskDocCheck(fallback) uses [docWidth,docHeight,layerCount,layerActive,transparentPaper,layerSlot,stackInfo,load32,layerPointer,opacityCommand,paintUndo,paper,projectDirty] {
    [docWidth,docHeight,layerCount,layerActive,transparentPaper,projectDirty] if (
        docWidth()!=4 || docHeight()!=3 || layerCount()!=2 || layerActive()!=1 ||
        !transparentPaper() || projectDirty()) { [] return 1852; }
    [layerSlot] var red = layerSlot(1);
    [layerSlot] var blue = layerSlot(0);
    [stackInfo,red] var map = stackInfo[2468+red];
    [stackInfo,red,blue,map] if (!map || !stackInfo[2468+blue] || stackInfo[2480+red] ||
        !stackInfo[2480+blue]) { [] return 1853; }
    [] var j = 0;
    [j] while (j<12) {
        [j,fallback] var coverage = j<4 ? fallback : j%4==3 ? 255 : (j-3)*23;
        [load32,map,j,coverage,stackInfo,blue,layerPointer] if (load32(map,j)%256!=coverage ||
            load32(stackInfo[2468+blue],j)%256 || load32(layerPointer(0),4*j)!=4278190335 ||
            load32(layerPointer(1),4*j)!=4294901760) { [] return 1854; }
        [j] j = j+1;
    }
    [load32,paper] var mixed = load32(paper[0],16);
    [mixed,opacityCommand,load32,paper,paintUndo,stackInfo,red,map] if (mixed==4294901760 || mixed==4278190335 ||
        !opacityCommand(4) || load32(paper[0],16)!=4294901760 || !paintUndo() ||
        load32(paper[0],16)!=mixed || stackInfo[2468+red]!=map) { [] return 1855; }
    [] return 0;
}

unverified proc maskDocTrials(url) uses [createCanvas,bucket,opacityCommand,opacityExit,layerAdd,layerSlot,stackInfo,maskByte,kraArchivePass,unpackRasterZip,maskDocFile,loadKRA,maskDocCheck,saveKRA,selectBox,selectFeather,selectMap,layerCount,docWidth,docHeight,opacityEditing,load32,layerPointer,projectDirty,paintUndo,paintRedo] {
    [createCanvas,bucket,opacityCommand,opacityExit,layerAdd] if (createCanvas(4,3,1)!=1 ||
        !bucket(0,0,255,100) || !opacityCommand(1) || !opacityExit() || !layerAdd() ||
        !bucket(0,0,16711680,100) || !opacityCommand(0) || !opacityExit()) { [] return 1850; }
    [] var i = 0;
    [i] while (i<12) {
        [maskByte,stackInfo,layerSlot,i] maskByte(stackInfo[2468+layerSlot(1)],i,i*23);
        [i] i = i+1;
    }
    [unpackRasterZip,kraArchivePass] var files = unpackRasterZip(kraArchivePass(2),2);
    [files,maskDocFile,url,loadKRA] if (!files || !maskDocFile(files,url,0) || !loadKRA(url)) { [] return 1851; }
    [maskDocCheck] var result = maskDocCheck(255);
    [result] if (result) { [result] return result; }
    [saveKRA,url,loadKRA,maskDocCheck] if (!saveKRA(url) || !loadKRA(url) || maskDocCheck(255)) { [] return 1856; }
    [maskDocFile,files,url,loadKRA,maskDocCheck] if (!maskDocFile(files,url,16) ||
        !loadKRA(url) || maskDocCheck(0)) { [] return 1857; }

    // All late failures must preserve the editor's current document.
    [createCanvas,bucket,selectBox,selectFeather,opacityCommand] if (createCanvas(9,5,1)!=1 ||
        !bucket(0,0,255,100) || !selectBox(1,1,6,3) || !selectFeather(1) || !opacityCommand(2)) { [] return 1858; }
    [stackInfo] var old = stackInfo[2468];
    [selectMap] var saved = selectMap[0];
    [] i = 1;
    [i] while (i<=15) {
        [maskDocFile,files,url,i,loadKRA] if (!maskDocFile(files,url,i) || loadKRA(url)) { [i] return 1860+i; }
        [layerCount,docWidth,docHeight,opacityEditing,stackInfo,old,selectMap,saved,load32,layerPointer,projectDirty] if (
            layerCount()!=1 || docWidth()!=9 || docHeight()!=5 || !opacityEditing() || stackInfo[2468]!=old ||
            selectMap[0]!=saved || load32(layerPointer(0),0)!=4278190335 || !projectDirty()) { [] return 1876; }
        [i] i = i+1;
    }
    [paintUndo,stackInfo,paintRedo,old] return paintUndo() && !stackInfo[2468] &&
        paintRedo() && stackInfo[2468]==old ? 0 : 1877;
}

unverified proc testKraMasks() uses [cocoaInit,msg,classOf,host,installMenu,graphicsInit,paintInit,controlInit,msg1,msg2,ns,maskDocTrials,testKraMaskPixels,put,num] {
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
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("KRA native ALPHA8 masks, offsets, editability and rollback OK\n"); }
    else { [put] put("KRA mask failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}
