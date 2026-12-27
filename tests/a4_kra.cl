// A4 uses 39 x 55 tiles and A3 uses 55 x 78 in portrait. Force all
// paint and mask tiles into the file, including both partial edges.
unverified proc a4KraPaint(w,h) uses [createCanvasPreset,docWidth,docHeight,docTiles,docXRes,docYRes,shapeDraw,layerAdd,installLayerName,ns,shapeLine,opacityCommand,opacityExit,paintUndo,paintRedo,layerPointer,load32,layerSlot,docBytes,slotMap] {
    [w,h] var a3 = w==4961 || h==4961;
    [createCanvasPreset,a3,w,h,docWidth,docHeight,docTiles,docXRes,docYRes] if (createCanvasPreset((a3 ? 3 : 1)+(w>h),1)!=1 ||
        docWidth()!=w || docHeight()!=h || docTiles()!=(a3 ? 4290 : 2145) || docXRes()!=300000 || docYRes()!=300000) { [] return 3101; }
    [shapeDraw,w,h,layerAdd,installLayerName,ns] if (!shapeDraw(8,0,0,w-1,h-1,0,65280,100) ||
        !installLayerName(0,ns("綠色底圖")) || !layerAdd() || !installLayerName(1,ns("線條 & 遮罩"))) { [] return 3102; }
    [docBytes] var end = docBytes()-4;
    [shapeLine,w,h,load32,layerPointer,end,paintUndo,paintRedo] if (!shapeLine(w-97,h-97,w-1,h-1,4,16711680,100) ||
        load32(layerPointer(1),end)!=4294901760 || !paintUndo() || load32(layerPointer(1),end) ||
        load32(layerPointer(0),end)!=4278255360 || !paintRedo() || load32(layerPointer(1),end)!=4294901760) { [] return 3103; }
    [opacityCommand,shapeLine,w,h,opacityExit] if (!opacityCommand(1) ||
        !shapeLine(w-97,h-97,w-1,h-1,2,16777215,100) || !opacityExit()) { [] return 3104; }
    [layerSlot] var slot = layerSlot(1);
    [slot,slotMap] var map = slotMap(slot);
    [map,load32,end,paintUndo,slot,paintRedo,layerPointer,slotMap] if (!map || load32(map,0) ||
        load32(map,end/4)%256!=255 || !paintUndo() || !slotMap(slot) ||
        load32(slotMap(slot),end/4)%256 || !paintRedo() || slotMap(slot)!=map ||
        load32(layerPointer(0),end)!=4278255360 || load32(layerPointer(1),end)!=4294901760) { [] return 3105; }
    [] return 0;
}

unverified proc a4KraReopen(url,w,h,expected) uses [createCanvas,loadKRA,docWidth,docHeight,docXRes,docYRes,layerCount,layerActive,transparentPaper,layerName,oraIs,layerSlot,docBytes,abiCall,symbol,layerPointer,slotMap,slotDisabled] {
    [createCanvas,loadKRA,url] if (createCanvas(7,5,0)!=1 || !loadKRA(url)) { [] return 3108; }
    [docWidth,docHeight,w,h,docXRes,docYRes,layerCount,layerActive,transparentPaper,oraIs,layerName] if (
        docWidth()!=w || docHeight()!=h || docXRes()!=300000 || docYRes()!=300000 ||
        layerCount()!=2 || layerActive()!=1 || !transparentPaper() || !oraIs(layerName(0),"綠色底圖") ||
        !oraIs(layerName(1),"線條 & 遮罩")) { [] return 3109; }
    [docBytes] var n = docBytes();
    [layerSlot,slotMap] var map = slotMap(layerSlot(1));
    [map,layerSlot,slotDisabled,slotMap] if (!map || slotDisabled(layerSlot(1)) || slotMap(layerSlot(0))) { [] return 3110; }
    [symbol] var compare = symbol("memcmp");
    [abiCall,compare,expected,n,layerPointer,map] if (
        abiCall(compare,expected,layerPointer(0),n,0,0,0,0) ||
        abiCall(compare,expected+n,layerPointer(1),n,0,0,0,0) ||
        abiCall(compare,expected+n*2,map,n/4,0,0,0,0)) { [] return 3111; }
    [] return 0;
}

unverified proc a4KraRoundTrip(url,w,h) uses [a4KraPaint,saveKRA,docBytes,memAlloc,copyMem,layerPointer,layerSlot,a4KraReopen,memFree,slotMap] {
    [a4KraPaint,w,h] var status = a4KraPaint(w,h);
    [status] if (status) { [status] return status; }
    [docBytes] var n = docBytes();
    [memAlloc,n] var expected = memAlloc(n*2+n/4);
    [expected] if (!expected) { [] return 3106; }
    [copyMem,expected,layerPointer,n] copyMem(expected,layerPointer(0),n);
    [copyMem,expected,n,layerPointer] copyMem(expected+n,layerPointer(1),n);
    [copyMem,expected,n,layerSlot,slotMap] copyMem(expected+n*2,slotMap(layerSlot(1)),n/4);
    [saveKRA,url,a4KraReopen,w,h,expected] status = saveKRA(url) ? a4KraReopen(url,w,h,expected) : 3107;
    [memFree,expected] memFree(expected);
    [status] return status;
}

// Change one field of a valid 7680 x 3 document, then rebuild the ZIP
// directory and CRCs. The first rejected size is just one row over
// 33,177,600 pixels. A damaged device fails after temporary resize.
unverified proc a4KraVariant(members,url,variant) uses [msg,msg1,msg2,classOf,ns,zipEntry,zipFinish] {
    [msg,classOf] var out = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [] var i = 0;
    [i] while (i<8) {
        [i] var path = i==0 ? "mimetype" : i==1 ? "maindoc.xml" : i==2 ? "mergedimage.png" :
            i==3 ? "preview.png" : i==4 ? "KritaCL/annotations/icc" : i==5 ? "KritaCL/layers/layer1" :
            i==6 ? "KritaCL/layers/layer1.defaultpixel" : "KritaCL/layers/layer1.icc";
        [msg1,members,ns,path] var data = msg1(members,"objectForKey:",ns(path));
        [data] if (!data) { [] return 0; }
        [i,variant] if (i==1 && variant!=3) {
            [msg2,msg,classOf,data] var xml = msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",data,4);
            [msg,xml] msg(xml,"autorelease");
            [ns,variant] var old = ns(variant==1 ? "height='3'" : variant==2 ? "y-res='299.099'" :
                " x-res='300.125' y-res='299.099'");
            [ns,variant] var replacement = ns(variant==1 ? "height='4321'" : variant==2 ? "y-res='0'" : "");
            [msg1,xml,old] if (!msg1(xml,"containsString:",old)) { [] return 0; }
            [msg1,msg2,xml,old,replacement] data = msg1(msg2(xml,"stringByReplacingOccurrencesOfString:withString:",
                old,replacement),"dataUsingEncoding:",4);
        }
        [i,variant] if (i==5 && variant==3) {
            [msg2,data,msg] data = msg2(data,"subdataWithRange:",0,msg(data,"length")-1);
        }
        [zipEntry,out,dir,path,data] if (!zipEntry(out,dir,path,data)) { [] return 0; }
        [i] i = i+1;
    }
    [zipFinish,out,dir,msg2,url] return zipFinish(out,dir,8) && msg2(out,"writeToURL:atomically:",url,1);
}

unverified proc a4KraRollback(url) uses [createCanvas,setResolution,bucket,saveKRA,loadKRA,docXRes,docYRes,unpackRasterZip,readProjectFile,paintUndo,paintRedo,selectEllipse,selectFeather,selectMap,revision,historyCursor,a4KraVariant,docWidth,docHeight,load32,layerPointer,selectUndo,selectRedo] {
    [createCanvas,setResolution,bucket,saveKRA,url,loadKRA,docXRes,docYRes] if (createCanvas(7680,3,1)!=1 ||
        !setResolution(300125,299099) || !bucket(0,0,255,100) || !saveKRA(url) || createCanvas(1,1,0)!=1 ||
        !loadKRA(url) || docXRes()!=300125 || docYRes()!=299099) { [] return 3112; }
    [unpackRasterZip,readProjectFile,url] var members = unpackRasterZip(readProjectFile(url),2);
    [members,createCanvas,setResolution,bucket,paintUndo,selectEllipse,selectFeather] if (!members ||
        createCanvas(9,7,1)!=1 || !setResolution(92456,99000) || !bucket(0,0,255,100) ||
        !bucket(0,0,16711680,100) || !paintUndo() || !selectEllipse(1,1,6,5) || !selectFeather(1)) { [] return 3113; }
    [selectMap] var map = selectMap[0];
    [revision] var stamp = revision[0];
    [historyCursor] var head = historyCursor[0];
    [] var i = 1;
    [i] while (i<=3) {
        [a4KraVariant,members,url,i,loadKRA] if (!a4KraVariant(members,url,i) || loadKRA(url)) { [i] return 3113+i; }
        [docWidth,docHeight,docXRes,docYRes,map,selectMap,revision,stamp,historyCursor,head,load32,layerPointer] if (
            docWidth()!=9 || docHeight()!=7 || docXRes()!=92456 || docYRes()!=99000 || !map || selectMap[0]!=map ||
            revision[0]!=stamp || historyCursor[0]!=head || historyCursor[2]!=1 ||
            load32(layerPointer(0),0)!=4278190335) { [] return 3117; }
        [i] i = i+1;
    }
    [paintRedo,load32,layerPointer,paintUndo,selectUndo,selectRedo,selectMap,map] if (
        !paintRedo() || load32(layerPointer(0),0)!=4294901760 || !paintUndo() ||
        load32(layerPointer(0),0)!=4278190335 || !selectUndo() || !selectRedo() || selectMap[0]!=map) { [] return 3118; }
    [a4KraVariant,members,url,loadKRA,docXRes,docYRes] return a4KraVariant(members,url,4) && loadKRA(url) &&
        docXRes()==72000 && docYRes()==72000 ? 0 : 3119;
}

unverified proc testA4KRA() uses [msg,msg1,msg2,classOf,ns,a4KraRoundTrip,a4KraRollback] {
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("kra"));
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [a4KraRoundTrip,url] var status = a4KraRoundTrip(url,2480,3508);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) {
        [msg,classOf] pool = msg(classOf("NSAutoreleasePool"),"new");
        [a4KraRoundTrip,url] status = a4KraRoundTrip(url,3508,2480);
        [msg,pool] msg(pool,"drain");
    }
    [status] if (!status) {
        [msg,classOf] pool = msg(classOf("NSAutoreleasePool"),"new");
        [a4KraRoundTrip,url] status = a4KraRoundTrip(url,3508,4961);
        [msg,pool] msg(pool,"drain");
    }
    [status] if (!status) { [a4KraRollback,url] status = a4KraRollback(url); }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [status] return status;
}
