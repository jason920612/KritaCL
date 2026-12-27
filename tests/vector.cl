// Headless editor and renderer exercising an isolated temporary SVG.
unverified proc drawUI(w,h) uses [] { [] return 0; }

unverified proc vectorEditorCases() uses [vectorSelect,vectorSelected,vectorGet,vectorAdd,vectorCount,vectorDirty,vectorSaved,vectorHit,vectorStyle,vectorMove,vectorDelete,vectorClear,vectorUndo,vectorRedo,vectorReset] {
    [vectorGet,vectorSelected,vectorDelete,vectorClear,vectorUndo] if (vectorGet(0,0)!= -1 || vectorSelected()!= -1 ||
        vectorDelete() || vectorClear() || vectorUndo()) { [] return 11; }
    [vectorAdd,vectorDirty] if (vectorAdd(6,0,0,1,1,2,0,100) || vectorAdd(7,0,0,1200,799,2,0,100) ||
        vectorAdd(8,0,0,0,0,101,0,100) || vectorAdd(9,1,1,2,2,0,16777216,100) ||
        vectorAdd(9,1,1,2,2,0,0,0) || vectorDirty()) { [] return 12; }
    // A topmost ellipse outline lets hits in its center reach the rectangle.
    [vectorAdd,vectorHit] if (!vectorAdd(8,110,110,10,10,0,16711680,100) ||
        !vectorAdd(9,20,20,100,100,4,255,100) || vectorHit(60,60)!=0 ||
        vectorHit(60,20)!=1 || vectorHit(0,0)!= -1 || vectorHit(-1,0)!= -1) { [] return 13; }
    [vectorSaved] vectorSaved();
    [vectorSelect,vectorDirty,vectorMove,vectorGet] if (!vectorSelect(0) || vectorDirty() ||
        !vectorMove(2147483647,-2147483648) || vectorGet(0,1)!=1199 || vectorGet(0,2)!=100 ||
        vectorGet(0,3)!=1099 || vectorGet(0,4) || !vectorDirty()) { [] return 14; }
    [vectorUndo,vectorRedo,vectorDirty,vectorSelected,vectorGet] if (!vectorUndo() || vectorDirty() ||
        vectorSelected()!=0 || !vectorRedo() || vectorGet(0,3)!=1099 || !vectorUndo()) { [] return 15; }
    [vectorStyle,vectorRedo,vectorHit,vectorGet] if (!vectorStyle(2,65280,50) || vectorRedo() ||
        vectorHit(60,60)!= -1 || vectorGet(0,6)!=65280 || vectorGet(0,7)!=50) { [] return 16; }
    [vectorDelete,vectorSelected,vectorCount,vectorGet,vectorUndo] if (!vectorDelete() ||
        vectorSelected()!= -1 || vectorCount()!=1 || vectorGet(0,0)!=9 || !vectorUndo() ||
        vectorSelected()!=0 || vectorCount()!=2) { [] return 17; }
    [vectorAdd,vectorHit,vectorGet] if (!vectorAdd(7,20,20,100,100,0,0,100) || vectorGet(2,5)!=1 ||
        vectorHit(60,60)!=2 || vectorHit(60,80)!= -1 || vectorHit(3,3)!= -1) { [] return 18; }
    [vectorClear,vectorUndo,vectorCount,vectorRedo] if (!vectorClear() || !vectorUndo() ||
        vectorCount()!=3 || !vectorRedo() || vectorCount()!=0) { [] return 19; }
    [vectorReset] vectorReset();
    [] return 0;
}

unverified proc vectorAt(p,x,y) uses [load32,rasterOffset] {
    [p,load32,rasterOffset,x,y] return p ? load32(p,rasterOffset(x,y)) : 0;
}
unverified proc vectorRenderCases() uses [vectorAdd,vectorRasterize,vectorGet,vectorCount,vectorPixels,vectorAt,vectorPreview,paper,paintDirty,layerPointer,layerActive,layerCount,paintUndo,paintRedo,selectBox,selection] {
    [vectorRasterize,vectorPixels,paper] if (vectorRasterize() || vectorPixels(paper[0])!=paper[0]) { [] return 21; }
    [vectorAdd] if (!vectorAdd(8,35,55,10,20,0,16711680,100) ||
        !vectorAdd(9,60,20,120,80,0,255,50) ||
        !vectorAdd(7,130,30,180,80,2,16711935,100) ||
        !vectorAdd(7,220,44,220,44,4,65280,100) ||
        !vectorAdd(9,300,50,400,150,5,0,100) ||
        !vectorAdd(8,1199,799,1160,760,2,255,100)) { [] return 22; }
    [vectorPixels,paper] var preview = vectorPixels(paper[0]);
    [vectorAt,preview,paper,paintDirty] if (preview==paper[0] || vectorAt(preview,20,30)!=4294901760 ||
        vectorAt(preview,155,55)!=4294902015 || vectorAt(preview,220,44)!=4278255360 ||
        vectorAt(preview,350,100)!=4294967295 || vectorAt(preview,350,50)!=4278190080 ||
        vectorAt(preview,1199,799)!=4278190335 || vectorAt(paper[0],20,30)!=4294967295 || paintDirty()) { [] return 23; }
    [vectorPreview,paper] preview = vectorPreview(paper[0],510,310,550,350);
    [vectorAt,preview,vectorGet] if (vectorAt(preview,510,330)!=4278190335 ||
        vectorAt(preview,1199,799)!=4294967295 || vectorGet(5,1)!=1199) { [] return 24; }
    [selectBox] selectBox(0,0,1,1);
    [vectorRasterize,layerActive,layerCount,selection,vectorCount] if (!vectorRasterize() ||
        layerActive()!=1 || layerCount()!=2 || !selection[0] || vectorCount()!=6) { [] return 25; }
    [layerPointer] var pixels = layerPointer(1);
    [vectorAt,pixels] var blue = vectorAt(pixels,90,50);
    [blue,vectorAt,pixels,paper] if ((blue!=2147483776 && blue!=2130706559) ||
        vectorAt(pixels,0,0) || vectorAt(pixels,350,100) || vectorAt(pixels,20,30)!=4294901760 ||
        vectorAt(paper[0],1199,799)!=4278190335) { [] return 26; }
    [paintUndo,paintRedo,layerCount,vectorCount,vectorAt,paper] if (!paintUndo() || layerCount()!=1 ||
        vectorCount()!=6 || vectorAt(paper[0],20,30)!=4294967295 || !paintRedo() ||
        layerCount()!=2 || vectorAt(paper[0],20,30)!=4294901760) { [] return 27; }
    [] return 0;
}

unverified proc svgCases(url) uses [saveSVG,loadSVG,vectorDirty,vectorCount,vectorGet,vectorSelected,vectorMove,vectorUndo,vectorClear,vectorSelect,readLocalFile,classOf,msg,msg1,msg2,msg3,ns] {
    [saveSVG,url,vectorDirty] if (saveSVG(0) || !vectorDirty() || !saveSVG(url) || vectorDirty()) { [] return 31; }
    [readLocalFile,url] var data = readLocalFile(url);
    // Independently parse the generated file and inspect visible geometry.
    [msg3,msg,classOf,data] var xml = msg3(msg(classOf("NSXMLDocument"),"alloc"),"initWithData:options:error:",data,524288,0);
    [xml] if (!xml) { [] return 32; }
    [msg,xml] var root = msg(xml,"rootElement");
    [msg1,root,ns,msg] var valid = msg1(msg(root,"name"),"isEqualToString:",ns("svg")) &&
        msg(msg1(root,"elementsForName:",ns("rect")),"count")==2 &&
        msg(msg1(root,"elementsForName:",ns("ellipse")),"count")==2 &&
        msg(msg1(root,"elementsForName:",ns("path")),"count")==2;
    [msg,xml] msg(xml,"release");
    [valid] if (!valid) { [] return 33; }
    [msg2,msg,classOf,data] var src = msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",data,4);
    [msg1,src,ns] if (!msg1(src,"containsString:",ns("cx='90.5' cy='50.5' rx='30.5' ry='30.5'")) ||
        !msg1(src,"containsString:",ns("d='M 130.5 30.5 L 180.5 80.5'")) ||
        !msg1(src,"containsString:",ns("fill='rgb(0,0,255)' opacity='0.50'"))) { [] return 34; }
    [vectorClear,loadSVG,url,vectorCount,vectorGet,vectorSelected,vectorDirty,vectorUndo] if (!vectorClear() ||
        !loadSVG(url) || vectorCount()!=6 || vectorSelected()!= -1 || vectorDirty() || vectorUndo() ||
        vectorGet(0,1)!=35 || vectorGet(0,3)!=10 || vectorGet(1,7)!=50 || vectorGet(2,6)!=16711935) { [] return 35; }
    [vectorSelect,vectorMove] if (!vectorSelect(2) || !vectorMove(2,4)) { [] return 36; }
    // Keep the metadata untouched but tamper with the visible geometry.
    // A failed import leaves live objects, selection and history intact.
    [msg2,src,ns] var changed = msg2(src,"stringByReplacingOccurrencesOfString:withString:",ns("L 180.5"),ns("L 999.5"));
    [msg1,changed] var bad = msg1(changed,"dataUsingEncoding:",4);
    [msg2,bad,url,loadSVG,vectorSelected,vectorDirty,vectorGet] if (!msg2(bad,"writeToURL:atomically:",url,1) ||
        loadSVG(url) || vectorSelected()!=2 || !vectorDirty() || vectorGet(2,1)!=132) { [] return 37; }
    [msg2,src,ns] changed = msg2(src,"stringByReplacingOccurrencesOfString:withString:",ns("</svg>"),ns("<script/></svg>"));
    [msg,src] msg(src,"release");
    [msg1,changed] bad = msg1(changed,"dataUsingEncoding:",4);
    [msg2,bad,url,loadSVG,vectorUndo,vectorDirty,vectorGet] if (!msg2(bad,"writeToURL:atomically:",url,1) ||
        loadSVG(url) || !vectorUndo() || vectorDirty() || vectorGet(2,1)!=130) { [] return 38; }
    [] return 0;
}

unverified proc vectorLimitCases(url) uses [vectorReset,vectorAdd,vectorCount,vectorUndo,vectorRedo,saveSVG,loadSVG,vectorGet,layerCount,layerAdd,vectorRasterize] {
    [vectorReset] vectorReset();
    [] var i = 0;
    [i] while (i<128) {
        [vectorAdd,i] if (!vectorAdd(9,i,700,1199,799,100,16777215,100)) { [] return 41; }
        [i] i = i+1;
    }
    [vectorAdd] if (vectorAdd(8,0,0,1,1,0,0,100)) { [] return 42; }
    [vectorUndo] while (vectorUndo()) { [i] i = i-1; }
    [i,vectorCount] if (i!=104 || vectorCount()!=104) { [] return 43; }
    [vectorRedo] while (vectorRedo()) { [i] i = i+1; }
    [i,vectorCount,saveSVG,url,loadSVG,vectorGet] if (i!=128 || vectorCount()!=128 || !saveSVG(url) ||
        !loadSVG(url) || vectorCount()!=128 || vectorGet(127,1)!=127) { [] return 44; }
    [layerCount] while (layerCount()<12) { [layerAdd] if (!layerAdd()) { [] return 45; } }
    [vectorRasterize,vectorCount,layerCount] if (!vectorRasterize() || vectorCount()!=128 || layerCount()!=13) { [] return 46; }
    [] return 0;
}

unverified proc vectorSizeCase(w,h) uses [setExtent,restoreExtent,docBytes,memAlloc,memFree,vectorAdd,vectorPixels,vectorHit,vectorReset,load32] {
    [setExtent,w,h] var previous = setExtent(w,h);
    [previous] if (!previous) { [] return 0; }
    [docBytes] var bytes = docBytes();
    [memAlloc,bytes] var source = memAlloc(bytes);
    [source,vectorAdd,w,h,vectorHit] var valid = source && vectorAdd(8,w-1,h-1,w-1,h-1,0,255,100) &&
        !vectorAdd(8,w,0,w,0,0,255,100) && vectorHit(w-1,h-1)==0 && vectorHit(w,h-1)== -1;
    [valid] if (valid) {
        [vectorPixels,source] var preview = vectorPixels(source);
        [preview,source,load32,bytes] valid = preview && preview!=source &&
            load32(preview,bytes-4)==4278190335 && !load32(source,bytes-4) &&
            (bytes==4 || !load32(preview,bytes-8));
    }
    [memFree,source] memFree(source);
    [vectorReset] vectorReset();
    [restoreExtent,previous] restoreExtent(previous);
    [valid] return valid;
}

unverified proc main() uses [cocoaInit,msg,msg1,msg2,ns,classOf,graphicsInit,paintInit,vectorEditorCases,vectorRenderCases,svgCases,vectorLimitCases,put,num,vectorSizeCase] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit] if (!graphicsInit()) { [] return 2; }
    [vectorSizeCase] if (!vectorSizeCase(1,1) || !vectorSizeCase(4096,1024) ||
        !vectorSizeCase(191,319) || !vectorSizeCase(1024,4096)) { [] return 51; }
    [paintInit] if (!paintInit()) { [] return 3; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("svg"));
    [vectorEditorCases] var failed = vectorEditorCases();
    [failed] if (!failed) { [vectorRenderCases] failed = vectorRenderCases(); }
    [failed] if (!failed) { [svgCases,url] failed = svgCases(url); }
    [failed] if (!failed) { [vectorLimitCases,url] failed = vectorLimitCases(url); }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [msg,pool] msg(pool,"drain");
    [failed] if (failed) {
        [put] put("vector test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("editable vectors, SVG and rasterization tests passed\n");
    [] return 0;
}
