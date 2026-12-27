// A 100-layer project. Each firefly has its own transparent layer.
// Nine small groups can be hidden independently or moved together.
unverified proc fireflyName(prefix,n) uses [capture,put,num,ns,finish] {
    [capture] capture();
    [put,prefix] put(prefix);
    [n] if (n<10) { [put] put("0"); }
    [num,n] num(n);
    [ns,finish] return ns(finish());
}

unverified proc fireflyLight(p,i) uses [auroraGlow] {
    // Deterministic jitter in nine clusters near the water and pines.
    [i] var a = (7141+i*3853)*48271%2147483647;
    [a] var b = a*48271%2147483647;
    [i,a] var x = 80+i/10*130+a%139-69;
    [x] var side = x<600 ? x : 1200-x;
    [side,b] var y = 450+(side<260 ? side*3/5 : 156)+b%182;
    [a] var r = 1+(a/139)%3;
    [b] var color = b%3 ? 16764183 : 9633745;
    [i] if (i%10==9) {
        [auroraGlow,p,x,y,color] auroraGlow(p,x,y,39,color,24);
        [] r = 5;
    }
    [auroraGlow,p,x,y,r,color] auroraGlow(p,x,y,6*r,color,49);
    [auroraGlow,p,x,y,r,color] auroraGlow(p,x,y,3*r,color,115);
    [auroraGlow,p,x,y,r] auroraGlow(p,x,y,r+1,16777165,252);
    [] return 1;
}

unverified proc fireflyBuild() uses [auroraBuild,layerSelect,layerAdd,editablePlane,editBegin,fireflyLight,editCommit,installLayerName,fireflyName,folderInstall,ns,folderConnect,docTiles,layerTile] {
    [auroraBuild,layerSelect] if (!auroraBuild() || !layerSelect(9)) { [] return 0; }
    [] var i = 0;
    [i] while (i<90) {
        [layerAdd] if (!layerAdd()) { [] return 0; }
        [editablePlane] var p = editablePlane();
        [p] if (p<0) { [] return 0; }
        [editBegin,p] editBegin(p);
        [fireflyLight,p,i] fireflyLight(p,i);
        [editCommit,installLayerName,i,fireflyName] if (!editCommit(1) || !installLayerName(10+i,fireflyName("流螢 ",i+1))) { [] return 0; }
        [i] i = i+1;
    }
    [folderInstall,ns] if (!folderInstall(1,0,100,0,1,0,ns("湖畔螢火"))) { [] return 0; }
    [] i = 0;
    [i] while (i<90) {
        [i] var group = i/10+2;
        [i,folderInstall,group,fireflyName] if (!(i%10) && !folderInstall(group,1,100,0,1,0,fireflyName("光簇 ",group-1))) { [] return 0; }
        [folderConnect,i,group] if (!folderConnect(10+i,group)) { [] return 0; }
        [i] i = i+1;
    }
    [docTiles] i = docTiles();
    [i] while (i) {
        [i] i = i-1;
        [layerTile,i] layerTile(i);
    }
    [] return 1;
}

unverified proc firefliesExample() uses [cocoaInit,msg,classOf,graphicsInit,paintInit,controlInit,msg1,ns,fireflyBuild,saveORA,createCanvas,loadORA,layerCount,folderCount,layerActive,folderDepth,folderOf,renderLandscapePreview] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,classOf] msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1340,816);
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/fireflies.ora"));
    [fireflyBuild,saveORA,url] if (!fireflyBuild() || !saveORA(url)) { [] return 3; }
    [createCanvas,loadORA,url,layerCount,folderCount,layerActive,folderDepth,folderOf] if (createCanvas(4,4,1)!=1 || !loadORA(url) || layerCount()!=100 || folderCount()!=10 ||
        layerActive()!=99 || folderDepth(folderOf(99))!=2) { [] return 4; }
    [renderLandscapePreview] var ok = renderLandscapePreview(1340,816,"build/fireflies.png");
    [msg,pool] msg(pool,"drain");
    [ok] return ok ? 0 : 5;
}
