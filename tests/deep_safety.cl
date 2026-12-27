// Every pair of premultiplied 8-bit red and alpha values occurs at least
// once. The other channels exercise the PNG straight-alpha conversion too.
unverified proc deepSafetyRamp() uses [msg1,classOf,docBytes,msg,store32] {
    [msg1,classOf,docBytes] var data = msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [] var i = 0;
    [i] while (i<65536) {
        [i] var a = i/256;
        [i,a] var r = i%256>a ? a : i%256;
        [store32,p,i,r,a] store32(p,8*i,257*(r+(a-r)*65536));
        [store32,p,i,r,a] store32(p,8*i+4,257*(r*122%(a+1)+a*65536));
        [i] i = i+1;
    }
    [data] return data;
}

// Use the same decoded archive and XML, changing one field at a time.
// Reject stale metadata before replacing the live document.
unverified proc deepSafetyChanges(root,members) uses [msg1,msg2,ns,oraStage,oraPath,layerPointer,docBytes,classOf,msg,load32,store32,oraPNG,snapshot] {
    [msg1,root] var stack = msg1(root,"childAtIndex:",0);
    [msg1,stack] var sheet = msg1(stack,"childAtIndex:",2);
    [msg1,stack] var source = msg1(stack,"childAtIndex:",1);
    [msg1,sheet,ns] var visible = msg1(sheet,"attributeForName:",ns("visibility"));
    [msg1,visible,ns] msg1(visible,"setStringValue:",ns("hidden"));
    [oraStage,root,members] if (oraStage(root,members)) { [] return 165; }
    [msg1,visible,ns] msg1(visible,"setStringValue:",ns("visible"));

    // Substituting a duplicate of the indexed PNG at the bottom would
    // pass both the path and pixel checks without paper verification.
    [msg1,sheet,ns] var bottom = msg1(sheet,"attributeForName:",ns("src"));
    [ns,oraPath] var path = ns(oraPath(0));
    [msg1,bottom,path] msg1(bottom,"setStringValue:",path);
    [oraStage,root,members] if (oraStage(root,members)) { [] return 166; }
    [msg1,bottom,ns] msg1(bottom,"setStringValue:",ns("data/paper.png"));

    [msg1,source,ns] var src = msg1(source,"attributeForName:",ns("src"));
    [ns] var alias = ns("data/reordered.png");
    [msg2,members,msg1,path,alias] msg2(members,"setObject:forKey:",msg1(members,"objectForKey:",path),alias);
    [msg1,src,alias] msg1(src,"setStringValue:",alias);
    [oraStage,root,members] if (oraStage(root,members)) { [] return 167; }
    [msg1,src,path] msg1(src,"setStringValue:",path);

    [msg1,root,ns] var gain = msg1(root,"attributeForName:",ns("kritacl:gain"));
    [msg1,gain,ns] msg1(gain,"setStringValue:",ns("101"));
    [oraStage,root,members] if (oraStage(root,members)) { [] return 168; }
    [msg1,gain,ns] msg1(gain,"setStringValue:",ns("100"));

    // Alter just the last red sample, then just the first alpha sample.
    [msg2,classOf,layerPointer,docBytes] var copy = msg2(classOf("NSMutableData"),"dataWithBytes:length:",layerPointer(0),docBytes());
    [msg,copy] var p = msg(copy,"mutableBytes");
    [p] if (!p) { [] return 169; }
    [docBytes] var end = docBytes()-4;
    [load32,p,end] var last = load32(p,end);
    [store32,p,end,last] store32(p,end,last-65536);
    [oraPNG,snapshot,p] var png = oraPNG(snapshot(p,256,256));
    [png] if (!png) { [] return 169; }
    [msg2,members,png,path] msg2(members,"setObject:forKey:",png,path);
    [oraStage,root,members] if (oraStage(root,members)) { [] return 170; }
    [store32,p,end,last] store32(p,end,last);
    [store32,p] store32(p,0,16777216);
    [oraPNG,snapshot,p] png = oraPNG(snapshot(p,256,256));
    [png] if (!png) { [] return 169; }
    [msg2,members,png,path] msg2(members,"setObject:forKey:",png,path);
    [oraStage,root,members] if (oraStage(root,members)) { [] return 171; }
    [msg2,members,msg1,alias,path] msg2(members,"setObject:forKey:",msg1(members,"objectForKey:",alias),path);
    [] return 0;
}

// A standalone RGBA16 PNG is a supported deep source. The same file as
// an ordinary ORA paint layer cannot be preserved in a BGRA8 plane.
unverified proc rejectDeepLayer(png) uses [msg,load32,msg1,msg2,classOf,ns,oraXML,oraStage,deepSource,layerCount,transparentPaper,revision] {
    [msg,png,load32] if (msg(png,"length")<28 || load32(msg(png,"bytes"),24)%256!=16) { [] return 0; }
    [msg2,classOf,png,ns] var members = msg2(classOf("NSDictionary"),"dictionaryWithObject:forKey:",png,ns("data/test.png"));
    [oraXML,msg1,ns] var root = oraXML(msg1(ns("<image w='256' h='256'><stack><layer src='data/test.png'/></stack></image>"),"dataUsingEncoding:",4));
    [deepSource] var live = deepSource[0];
    [revision] var saved = revision[0];
    [root,members,oraStage,deepSource,live,layerCount,transparentPaper,revision,saved] return root && members &&
        !oraStage(root,members) && deepSource[0]==live && layerCount()==2 && transparentPaper() && revision[0]==saved;
}

// The 256 × 256 ramp occupies sixteen nonempty preview tiles. Reject
// a partial regrade, then a partial import with a redo still reachable.
unverified proc checkDeepPreviewTiles(png) uses [tileCount,tileHistoryCount,tileResident,deepSource,oraSelectionCRC,paper,docBytes,tileFailAfter,gradeSource,paintDirty,paintUndo,paintRedo,openDeep,stackInfo,revision] {
    [tileCount,tileHistoryCount,tileResident] if (tileCount()!=16 || tileHistoryCount() ||
        tileResident[0]==2) { [] return 3240; }
    [deepSource] var source = deepSource[0];
    [revision] var id = revision[0];
    [oraSelectionCRC,paper,docBytes] var initial = oraSelectionCRC(paper[0],docBytes());
    [tileFailAfter] tileFailAfter(1);
    [gradeSource] var graded = gradeSource(150,100,100);
    [tileFailAfter] tileFailAfter(-1);
    [graded,revision,id,paintDirty,stackInfo,tileCount,tileHistoryCount,oraSelectionCRC,paper,docBytes,initial] if (
        graded || revision[0]!=id || paintDirty() || stackInfo[1203]!=100 || tileCount()!=16 ||
        tileHistoryCount() || oraSelectionCRC(paper[0],docBytes())!=initial) { [] return 3241; }
    [gradeSource,tileResident,tileCount,tileHistoryCount] if (!gradeSource(150,100,100) ||
        tileResident[0] || tileCount()!=16 || tileHistoryCount()!=16) { [] return 3242; }
    [oraSelectionCRC,paper,docBytes] var adjusted = oraSelectionCRC(paper[0],docBytes());
    [initial,adjusted,paintUndo] if (adjusted==initial || !paintUndo()) { [] return 3243; }
    [tileFailAfter] tileFailAfter(1);
    [openDeep,png] var opened = openDeep(png);
    [tileFailAfter] tileFailAfter(-1);
    [opened,deepSource,source,revision,id,paintDirty,tileCount,tileHistoryCount,oraSelectionCRC,paper,docBytes,initial] if (
        opened || deepSource[0]!=source || revision[0]!=id || paintDirty() || tileCount()!=16 ||
        tileHistoryCount()!=16 || oraSelectionCRC(paper[0],docBytes())!=initial) { [] return 3244; }
    [paintRedo,oraSelectionCRC,paper,docBytes,adjusted,paintUndo] if (!paintRedo() ||
        oraSelectionCRC(paper[0],docBytes())!=adjusted || !paintUndo()) { [] return 3245; }
    [] return 0;
}

// A transparent canvas still stores a real white sheet, explicitly
// hidden. Its visibility must agree with the declared project setting.
unverified proc checkDeepPaper(url) uses [setPaperTransparent,transparentPaper,saveORA,loadORA,layerCount,load32,state,oraUnpack,readProjectFile,oraXML,msg1,ns,oraStage,exportImage,readLocalFile,openDeep,deepSampleType,msg,classOf,store32,docBytes,abiCall,symbol,rejectDeepLayer,checkDeepPreviewTiles,tileCount,tileHistoryCount,tileResident] {
    [setPaperTransparent] setPaperTransparent(1);
    [saveORA,url] if (!saveORA(url)) { [] return 174; }
    [setPaperTransparent] setPaperTransparent(0);
    [oraUnpack,readProjectFile,url] var members = oraUnpack(readProjectFile(url));
    [oraXML,msg1,members,ns] var root = oraXML(msg1(members,"objectForKey:",ns("stack.xml")));
    [msg1,root] var sheet = msg1(msg1(root,"childAtIndex:",0),"childAtIndex:",2);
    [msg1,sheet,ns] var visible = msg1(sheet,"attributeForName:",ns("visibility"));
    [msg1,visible,ns] msg1(visible,"setStringValue:",ns("visible"));
    [root,visible,oraStage,members,transparentPaper] if (!root || !visible || oraStage(root,members) || transparentPaper()) { [] return 175; }
    [loadORA,url,transparentPaper,layerCount,load32,state] if (!loadORA(url) || !transparentPaper() ||
        layerCount()!=2 || load32(state[9],0)) { [] return 176; }
    [exportImage,url] if (!exportImage(url,5,100)) { [] return 177; }
    [readLocalFile,url] var png = readLocalFile(url);
    [rejectDeepLayer,png] if (!rejectDeepLayer(png)) { [] return 182; }
    [checkDeepPreviewTiles,png] var status = checkDeepPreviewTiles(png);
    [status] if (status) { [status] return status; }
    [setPaperTransparent] setPaperTransparent(0);
    [openDeep,png,transparentPaper] if (!openDeep(png) || !transparentPaper()) { [] return 178; }
    [tileCount,tileHistoryCount,tileResident] if (tileCount()!=16 || tileHistoryCount() ||
        tileResident[0]) { [] return 3246; }
    // A 16-bit alpha of 65534 rounds up to 255 in the preview.
    [msg1,classOf,docBytes] var data = msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return 179; }
    [abiCall,symbol,p,docBytes] abiCall(symbol("memset"),p,255,docBytes()*2,0,0,0,0);
    [deepSampleType,data] if (deepSampleType(data)!=1) { [] return 180; }
    [store32,p,docBytes] store32(p,docBytes()*2-8,0);
    [store32,p,docBytes] store32(p,docBytes()*2-4,65534*65536);
    [deepSampleType,data] return deepSampleType(data)==2 ? 0 : 181;
}

// A transparent A4 RGBA16 bitmap has 69,598,720 bytes before the file
// header. In particular, an uncompressed TIFF exceeds the old 64 MiB cap.
unverified proc checkLargeDeep(url,kind) uses [createCanvas,paintLineDown,paintUp,exportImage,openImageFile,docWidth,docHeight,layerCount,transparentPaper,deepSource,msg,docBytes,tileCount,tileResident,tilePixel,paper,load32] {
    [createCanvas,paintLineDown,paintUp,exportImage,url,kind] if (createCanvas(2480,3508,1)!=1 ||
        !paintLineDown(2479,3507,4,16711680,100) || !paintUp() || !exportImage(url,kind,100)) { [] return 3231; }
    [createCanvas,openImageFile,url,kind,docWidth,docHeight,layerCount,transparentPaper,deepSource,msg,docBytes] if (
        createCanvas(2,3,0)!=1 || openImageFile(url,kind==2)!=1 || docWidth()!=2480 || docHeight()!=3508 ||
        layerCount()!=2 || !transparentPaper() || msg(deepSource[0],"length")!=2*docBytes()) { [] return 3232; }
    [tileCount,tileResident,tilePixel,docBytes,load32,paper] return tileCount()==1 && !tileResident[0] &&
        !tilePixel(0,0) && tilePixel(0,docBytes()-4)==4294901760 &&
        load32(paper[0],docBytes()-4)==4294901760 ? 0 : 3233;
}

unverified proc checkDeepSafety(url) uses [vectorReset,newCanvas,layerAdd,deepSafetyRamp,deepBind,saveORA,loadORA,msg1,deepSource,oraUnpack,readProjectFile,oraXML,ns,deepSafetyChanges,layerCount,paintDirty,paintUndo,stackInfo,oraStage,checkDeepPaper,msg,classOf,checkLargeDeep,tileFailAfter,tileCount,tileResident] {
    [vectorReset] vectorReset();
    [newCanvas,layerAdd] if (newCanvas(256,256)!=1 || !layerAdd()) { [] return 161; }
    [deepSafetyRamp] var data = deepSafetyRamp();
    [data] if (!data) { [] return 162; }
    [tileFailAfter] tileFailAfter(8);
    [deepBind,data] var bound = deepBind(data,0,100,100,100);
    [tileFailAfter] tileFailAfter(-1);
    [bound,deepSource,stackInfo,tileCount] if (bound || deepSource[0] || stackInfo[1202] || tileCount()) { [] return 3247; }
    [data,deepBind,tileCount,tileResident,saveORA,url] if (!deepBind(data,0,100,100,100) ||
        tileCount()!=16 || tileResident[0] || !saveORA(url)) { [] return 162; }
    [newCanvas,loadORA,url,msg1,deepSource,data] if (newCanvas(3,5)!=1 || !loadORA(url) ||
        !msg1(deepSource[0],"isEqualToData:",data)) { [] return 163; }
    [oraUnpack,readProjectFile,url] var members = oraUnpack(readProjectFile(url));
    [oraXML,msg1,members,ns] var root = oraXML(msg1(members,"objectForKey:",ns("stack.xml")));
    [root,layerAdd] if (!root || !layerAdd()) { [] return 164; }
    [deepSource] var live = deepSource[0];
    [deepSafetyChanges,root,members] var status = deepSafetyChanges(root,members);
    [status] if (status) { [status] return status; }
    [layerCount,deepSource,live,stackInfo,paintDirty,paintUndo] if (layerCount()!=3 || deepSource[0]!=live ||
        stackInfo[1202]!=1 || !paintDirty() || !paintUndo() || layerCount()!=2 || paintDirty()) { [] return 172; }
    // The same staged document must pass again after restoring the PNG.
    [oraStage,root,members] if (!oraStage(root,members)) { [] return 173; }
    [checkDeepPaper,url] status = checkDeepPaper(url);
    [] var kind = 2;
    [status,kind] while (!status && kind<=5) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [checkLargeDeep,url,kind] status = checkLargeDeep(url,kind);
        [msg,pool] msg(pool,"drain");
        [kind] kind = kind+3;
    }
    [status] return status;
}
