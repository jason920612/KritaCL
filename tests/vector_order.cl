// Test permutations against the source index of every record. Include
// different-length paths and verify dormant handles as well as anchors.
unverified proc orderSeed(n) uses [vectorReset,vectorAdd,pathWork,pathPoint,pathCommit,vectorSaved] {
    [vectorReset] vectorReset();
    [] var i = 0;
    [i,n] while (i<n) {
        [i] var kind = i%5;
        [kind] if (kind<2) {
            [kind,pathWork] pathWork[0] = kind ? 2 : 64;
            [] var p = 0;
            [p,pathWork] while (p<3*pathWork[0]) {
                [pathWork,p,pathPoint,i] pathWork[1+p] = pathPoint(3+p%32,2+(p*3+i)%24);
                [p] p = p+1;
            }
            [pathCommit,kind,i] if (!pathCommit(-1,20+kind,2,1000+i,70+i%30)) { [] return 0; }
        } else {
            [vectorAdd,kind,i] if (!vectorAdd(5+kind,2,3,10,13,2,1000+i,70+i%30)) { [] return 0; }
        }
        [i] i = i+1;
    }
    [pathWork] pathWork[0] = 1;
    [pathWork] pathWork[1] = 4321;
    [vectorSaved] return vectorSaved();
}

unverified proc orderMatches(n,src,to,duplicate) uses [vectorCount,vectorSelected,vectorGet,pathCount,pathGet,pathPoint,pathWork] {
    [vectorCount,n,duplicate,vectorSelected,to,pathWork] if (vectorCount()!=n+duplicate || vectorSelected()!=to ||
        pathWork[0]!=1 || pathWork[1]!=4321) { [] return 0; }
    [] var i = 0;
    [i,n,duplicate] while (i<n+duplicate) {
        [i,src,to,duplicate] var id = i==to ? src : duplicate ? i-(i>to) :
            i>=src && i<to ? i+1 : i>to && i<=src ? i-1 : i;
        [id] var kind = id%5;
        [kind] var nodes = kind==0 ? 64 : kind==1 ? 2 : 0;
        [vectorGet,i,kind,nodes,id,pathCount] if (vectorGet(i,0)!=(nodes ? 20+kind : 5+kind) ||
            vectorGet(i,5)!=2 || vectorGet(i,6)!=1000+id || vectorGet(i,7)!=70+id%30 || pathCount(i)!=nodes) { [] return 0; }
        [] var p = 0;
        [p,nodes] while (p<nodes*3) {
            [pathGet,i,p,pathPoint,id] if (pathGet(i,p/3,p%3)!=pathPoint(3+p%32,2+(p*3+id)%24)) { [] return 0; }
            [p] p = p+1;
        }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc orderTrial(n,src,to,duplicate) uses [vectorSelect,vectorState,vectorArrange,vectorDuplicate,orderMatches,vectorUndo,vectorRedo,vectorDirty] {
    [vectorSelect,src] vectorSelect(src);
    [vectorState] var serial = vectorState[4];
    [duplicate,vectorDuplicate,vectorArrange,to] var changed = duplicate ? vectorDuplicate() : vectorArrange(to);
    [changed,vectorState,serial,vectorDirty,orderMatches,n,src,to,duplicate,vectorRedo] if (
        !changed || vectorState[4]!=serial+1 || !vectorDirty() || !orderMatches(n,src,to,duplicate) || vectorRedo()) { [] return 0; }
    [vectorUndo,vectorDirty,orderMatches,n,src] if (!vectorUndo() || vectorDirty() || !orderMatches(n,src,src,0)) { [] return 0; }
    // Invalid actions cannot delete the redo branch.
    [vectorArrange,src,n,vectorRedo,orderMatches,to,duplicate,vectorUndo,vectorDirty] return
        !vectorArrange(-1) && !vectorArrange(src) && !vectorArrange(n) && vectorRedo() &&
        orderMatches(n,src,to,duplicate) && vectorUndo() && !vectorDirty() && orderMatches(n,src,src,0);
}

unverified proc orderExercise() uses [vectorReset,vectorArrange,vectorDuplicate,vectorUndo,createCanvas,orderSeed,orderTrial,vectorSelect,vectorState,vectorCount,vectorDirty,vectorMove,vectorGet,pathGet,pathPoint,vectorRedo,svgEncode,svgStage,svgInstall,msg1] {
    [vectorReset] vectorReset();
    [vectorArrange,vectorDuplicate,vectorUndo,createCanvas] if (vectorArrange(0) || vectorDuplicate() ||
        vectorUndo() || createCanvas(48,40,1)!=1) { [] return 2901; }
    [orderSeed,vectorSelect,vectorArrange,vectorDuplicate,vectorDirty] if (!orderSeed(7) || !vectorSelect(-1) ||
        vectorArrange(2) || vectorDuplicate() || vectorDirty()) { [] return 2902; }
    [] var i = 0;
    [i] while (i<7) {
        [] var j = 0;
        [j] while (j<7) {
            [i,j,orderTrial] if (i!=j && !orderTrial(7,i,j,0)) { [] return 2903; }
            [j] j = j+1;
        }
        [orderTrial,i] if (!orderTrial(7,i,i+1,1)) { [] return 2904; }
        [i] i = i+1;
    }
    [orderSeed,orderTrial,vectorDuplicate] if (!orderSeed(127) || !orderTrial(127,0,1,1) || !vectorDuplicate()) { [] return 2905; }
    [vectorState] var serial = vectorState[4];
    [vectorDuplicate,vectorState,serial,vectorCount,vectorUndo,vectorRedo] if (vectorDuplicate() ||
        vectorState[4]!=serial || vectorCount()!=128 || !vectorUndo() || vectorCount()!=127 || !vectorRedo()) { [] return 2906; }
    [orderSeed,orderTrial] if (!orderSeed(128) || !orderTrial(128,0,127,0) || !orderTrial(128,127,0,0)) { [] return 2907; }
    // Editing the duplicate must not move its source. Move one to the
    // opposite end of the stack and check the exported paint order.
    [orderSeed,vectorSelect,vectorDuplicate,vectorMove,pathGet,pathPoint,vectorArrange] if (
        !orderSeed(5) || !vectorSelect(0) || !vectorDuplicate() || !vectorMove(2,3) ||
        pathGet(0,0,0)!=pathPoint(3,2) || pathGet(1,0,0)!=pathPoint(5,5) || !vectorArrange(5)) { [] return 2908; }
    [svgEncode] var data = svgEncode(6,0);
    [svgStage,data,svgInstall,vectorGet,pathGet,pathPoint,msg1,svgEncode] if (svgStage(data)!=7 || !svgInstall(6) ||
        vectorGet(1,0)!=21 || vectorGet(4,0)!=9 || pathGet(0,0,0)!=pathPoint(3,2) ||
        pathGet(5,0,0)!=pathPoint(5,5) || !msg1(data,"isEqualToData:",svgEncode(6,0))) { [] return 2909; }
    [] return 0;
}

// The visible pixel and hit target change together, independently of
// the selected object. A duplicate remains just behind the top rectangle.
unverified proc orderPixel(rgb) uses [vectorHit,vectorCount,vectorPixels,paper,load32] {
    [vectorPixels,paper] var rendered = vectorPixels(paper[0]);
    [rendered,load32,rgb,vectorHit,vectorCount] return rendered &&
        load32(rendered,4*(17*48+16))==4278190080+rgb && vectorHit(16,17)==vectorCount()-1;
}
unverified proc orderArtwork(url) uses [vectorReset,vectorAdd,pathWork,pathPoint,pathCommit,enterVectorEdit,orderPixel,vectorArrange,vectorDuplicate,saveORA,loadORA,vectorCount,vectorGet,pathCount] {
    [vectorReset] vectorReset();
    [vectorAdd] if (!vectorAdd(8,3,3,29,30,0,16711680,100)) { [] return 2910; }
    [pathWork] pathWork[0] = 2;
    [pathWork,pathPoint] pathWork[1] = pathPoint(4,17);
    [pathWork,pathPoint] pathWork[2] = pathPoint(8,32);
    [pathWork,pathPoint] pathWork[3] = pathPoint(8,4);
    [pathWork,pathPoint] pathWork[4] = pathPoint(30,17);
    [pathWork,pathPoint] pathWork[5] = pathPoint(26,4);
    [pathWork,pathPoint] pathWork[6] = pathPoint(26,32);
    [pathCommit] if (!pathCommit(-1,21,0,255,100)) { [] return 2911; }
    [enterVectorEdit] enterVectorEdit();
    [orderPixel,vectorArrange,vectorDuplicate,saveORA,url] if (!orderPixel(255) || !vectorArrange(0) ||
        !orderPixel(16711680) || !vectorDuplicate() || !orderPixel(16711680) || !saveORA(url)) { [] return 2912; }
    [vectorArrange,orderPixel] if (!vectorArrange(2) || !orderPixel(255)) { [] return 2913; }
    [loadORA,url,vectorCount,vectorGet,pathCount,orderPixel] return loadORA(url) && vectorCount()==3 &&
        pathCount(0)==2 && pathCount(1)==2 && vectorGet(2,0)==8 && orderPixel(16711680) ? 0 : 2914;
}

unverified proc vectorOrderTest() uses [orderExercise,orderArtwork,vectorReset,leaveVectorMode,msg,msg1,msg2,classOf,ns] {
    [leaveVectorMode] leaveVectorMode();
    [orderExercise] var result = orderExercise();
    [result] if (!result) {
        [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
        [msg,classOf] var uuid = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
        [msg1,msg,manager,uuid] var name = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",uuid);
        [msg1,name,ns] var url = msg1(name,"URLByAppendingPathExtension:",ns("ora"));
        [orderArtwork,url] result = orderArtwork(url);
        [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    }
    [leaveVectorMode] leaveVectorMode();
    [vectorReset] vectorReset();
    [result] return result;
}
