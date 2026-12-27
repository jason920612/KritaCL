// Put a 16-bit source inside one sibling of a nested stack. Its leaf
// index exceeds the number of direct children of the root, including
// synthetic paper. The other sibling uses a masked paint layer.
unverified proc makeFolderORA(url) uses [vectorReset,createCanvas,bucket,layerAdd,layerToggle,layerSelect,bindMask,installLayerName,installCelHold,msg1,classOf,msg,store32,deepBind,layerSlot,folderInstall,ns,folderConnect,setPaperTransparent,saveORA] {
    [vectorReset] vectorReset();
    [createCanvas,bucket,layerAdd,layerToggle] if (createCanvas(3,2,1)!=1 || !bucket(0,0,0,53) || !layerToggle(0) ||
        !layerAdd() || !bucket(0,0,255,96) || !layerAdd() || !bucket(0,0,16776960,87) ||
        !layerAdd() || !bucket(0,0,65535,100)) { [] return 1011; }
    [layerSelect,bindMask,installLayerName,ns,installCelHold] if (!layerSelect(2) || !bindMask(0) ||
        !installLayerName(2,ns("光與影")) || !installCelHold(2,27)) { [] return 1012; }
    [msg1,classOf] var raw = msg1(classOf("NSMutableData"),"dataWithLength:",48);
    [msg,raw] var ptr = msg(raw,"mutableBytes");
    [ptr] if (!ptr) { [] return 1013; }
    [] var offset = 0;
    [offset] while (offset<48) {
        [ptr,store32,offset] store32(ptr,offset,54321*65536+12345+offset);
        [ptr,store32,offset] store32(ptr,offset+4,65535*65536+3000);
        [offset] offset = offset+8;
    }
    [deepBind,raw,layerSlot] if (!deepBind(raw,layerSlot(3),100,100,100)) { [] return 1014; }
    // Deliberately use out-of-order IDs. Interchange retains hierarchy,
    // not the slot numbers assigned by the editor.
    [folderInstall,ns,folderConnect] if (!folderInstall(8,0,45,11,1,1,ns("山 <雨> & '雲' 🌙")) ||
        !folderInstall(6,8,99,7,0,0,ns("隱藏")) || !folderInstall(11,8,67,1,1,0,ns("日光")) ||
        !folderConnect(3,6) || !folderConnect(2,11) || !folderConnect(1,8)) { [] return 1015; }
    [setPaperTransparent,saveORA,url] return setPaperTransparent(1) && saveORA(url) ? 0 : 1016;
}

unverified proc checkFolderReadback() uses [folderCount,layerCount,layerActive,folderOf,folderParent,folderOpacity,folderMode,folderMask,folderVisible,folderName,oraIs,celHold,layerMask,layerName,layerVisible,transparentPaper,stackInfo,layerId,deepSource,msg,load32,paintDirty] {
    [folderCount,layerCount,layerActive,transparentPaper,paintDirty] if (folderCount()!=3 || layerCount()!=4 ||
        layerActive()!=2 || !transparentPaper() || paintDirty()) { [] return 1017; }
    [folderOf] var outer = folderOf(1);
    [folderOf] var upper = folderOf(3);
    [folderOf] var lower = folderOf(2);
    [outer,upper,lower,folderOf,folderParent] if (!outer || !upper || !lower || upper==lower || folderOf(0) ||
        folderParent(outer) || folderParent(upper)!=outer || folderParent(lower)!=outer) { [] return 1018; }
    [outer,folderOpacity,folderMode,folderMask,folderVisible,oraIs,folderName] if (folderOpacity(outer)!=45 ||
        folderMode(outer)!=11 || folderMask(outer)!=1 || !folderVisible(outer) ||
        !oraIs(folderName(outer),"山 <雨> & '雲' 🌙")) { [] return 1019; }
    [upper,lower,folderOpacity,folderMode,folderVisible,folderName,oraIs] if (folderVisible(upper) ||
        folderOpacity(upper)!=99 || folderMode(upper)!=7 || !oraIs(folderName(upper),"隱藏") ||
        !folderVisible(lower) || folderOpacity(lower)!=67 || folderMode(lower)!=1 || !oraIs(folderName(lower),"日光")) { [] return 1020; }
    [celHold,layerMask,layerName,oraIs,layerVisible] if (celHold(2)!=27 || layerMask(2)!=1 ||
        !oraIs(layerName(2),"光與影") || layerVisible(0)) { [] return 1021; }
    [stackInfo,layerId,deepSource,msg,load32] if (stackInfo[2]!=layerId(3) || msg(deepSource[0],"length")!=48 ||
        load32(msg(deepSource[0],"bytes"),40)!=54321*65536+12385) { [] return 1022; }
    [] return 0;
}

// These fixtures use only ordinary OpenRaster layers. The valid version
// uses the default isolation and has no application-specific metadata.
unverified proc nestedExternalORA(depth,extra) uses [capture,put,finish,oraXML,ns,msg1] {
    [capture] capture();
    [put] put("<image w='3' h='2'><stack>");
    [] var i = 0;
    [i,depth] while (i<depth) {
        [put] put("<stack name='nested'>");
        [i] i = i+1;
    }
    [put,extra] put(extra);
    [put] put("<layer src='data/layer0.png'/>");
    [i] while (i>0) {
        [put] put("</stack>");
        [i] i = i-1;
    }
    [put] put("</stack></image>");
    [oraXML,msg1,ns,finish] return oraXML(msg1(ns(finish()),"dataUsingEncoding:",4));
}

// The failed operations must leave the current pixels, source, selection
// and the undo entry for the layer opacity change available.
unverified proc checkFolderRejections(root,members) uses [msg1,ns,layerSetOpacity,revision,deepSource,state,load32,oraStage,folderCount,layerActive,layerOpacity,paintUndo,nestedExternalORA,folderDepth,folderOf,transparentPaper,folderOpacity,layerCount] {
    [msg1,root] var outer = msg1(msg1(root,"childAtIndex:",0),"childAtIndex:",0);
    [layerSetOpacity] if (!layerSetOpacity(61)) { [] return 1023; }
    [revision] var version = revision[0];
    [deepSource] var deep = deepSource[0];
    [load32,state] var pixel = load32(state[9],0);
    [] var i = 0;
    [i] while (i<6) {
        [i] var key = i<2 ? "kritacl:mask" : i==2 ? "isolation" : i==3 ? "composite-op" : i==4 ? "visibility" : "opacity";
        [i] var bad = i==0 ? "4" : i==1 ? "5" : i==2 ? "auto" : i==3 ? "svg:plus" : i==4 ? "partly" : "1.01";
        [msg1,outer,ns,key] var attr = msg1(outer,"attributeForName:",ns(key));
        [attr] if (!attr) { [] return 1024; }
        [msg1,attr,ns,bad] msg1(attr,"setStringValue:",ns(bad));
        [oraStage,root,members] if (oraStage(root,members)) { [] return 1025; }
        [i] var clean = i<2 ? "1" : i==2 ? "isolate" : i==3 ? "svg:soft-light" : i==4 ? "visible" : "0.45";
        [msg1,attr,ns,clean] msg1(attr,"setStringValue:",ns(clean));
        [i] i = i+1;
    }
    [msg1,members,ns] msg1(members,"removeObjectForKey:",ns("KritaCL/source.rgba16"));
    [oraStage,nestedExternalORA,members] if (oraStage(nestedExternalORA(129,""),members) ||
        oraStage(nestedExternalORA(2,"<stack/>"),members) ||
        oraStage(nestedExternalORA(2,"<stack x='1'><layer src='data/layer1.png'/></stack>"),members) ||
        oraStage(nestedExternalORA(2,"<layer opacity='0.123456' src='data/layer1.png'/>"),members) ||
        oraStage(nestedExternalORA(2,"<layer src='missing.png'/>"),members)) { [] return 1026; }
    [revision,version,deepSource,deep,load32,state,pixel,folderCount,layerActive,layerOpacity,paintUndo] if (
        revision[0]!=version || deepSource[0]!=deep || pixel!=load32(state[9],0) ||
        folderCount()!=3 || layerActive()!=2 || layerOpacity(2)!=61 || !paintUndo() ||
        layerOpacity(2)!=100) { [] return 1027; }
    [oraStage,nestedExternalORA,members,folderCount,folderDepth,folderOf,transparentPaper] if (
        !oraStage(nestedExternalORA(128,""),members) || folderCount()!=128 || folderDepth(folderOf(0))!=128 ||
        !transparentPaper()) { [] return 1028; }
    // The Qt writer rounds 114/255 and 170/255 to six significant figures.
    [oraStage,nestedExternalORA,members,folderOpacity,folderOf,layerCount,layerOpacity] if (
        !oraStage(nestedExternalORA(0,"<stack opacity='0.447059'><layer opacity='0.666667' src='data/layer1.png'/></stack>"),members) ||
        layerCount()!=2 || folderOpacity(folderOf(1))!=45 || layerOpacity(1)!=67) { [] return 1031; }
    [] return 0;
}

unverified proc checkOraFolders(url) uses [makeFolderORA,load32,state,createCanvas,loadORA,checkFolderReadback,oraUnpack,readLocalFile,oraXML,msg1,msg,ns,oraIs,oraAttr,checkFolderRejections,checkLargeORA,checkSparseORA] {
    [makeFolderORA,url] var status = makeFolderORA(url);
    [status] if (status) { [status] return status; }
    [load32,state] var pixel = load32(state[9],0);
    [createCanvas,loadORA,url,load32,state,pixel] if (!pixel || createCanvas(2,1,0)!=1 ||
        !loadORA(url) || pixel!=load32(state[9],0)) { [] return 1029; }
    [checkFolderReadback] status = checkFolderReadback();
    [status] if (status) { [status] return status; }
    [oraUnpack,readLocalFile,url] var members = oraUnpack(readLocalFile(url));
    [oraXML,msg1,members,ns] var root = oraXML(msg1(members,"objectForKey:",ns("stack.xml")));
    [msg1,root] var stack = msg1(root,"childAtIndex:",0);
    [msg1,stack] var outer = msg1(stack,"childAtIndex:",0);
    [msg,stack,outer,oraIs,oraAttr] if (msg(stack,"childCount")!=3 || msg(outer,"childCount")!=3 ||
        !oraIs(msg(outer,"name"),"stack") || !oraIs(oraAttr(outer,"isolation",""),"isolate")) { [] return 1030; }
    [checkFolderRejections,root,members] status = checkFolderRejections(root,members);
    [status] if (!status) { [checkLargeORA,url] status = checkLargeORA(url,13); }
    [status] if (!status) { [checkLargeORA,url] status = checkLargeORA(url,32); }
    [status] if (!status) { [checkLargeORA,url] status = checkLargeORA(url,100); }
    [status] if (!status) { [checkSparseORA,url] status = checkSparseORA(url,32); }
    [status] return status;
}

// Exercise the first formerly unavailable layer, the old ZIP member
// threshold, and a document with more than 200 named members. Each leaf
// gets a separate mask and group. The last also has a nested parent.
unverified proc makeLargeORA(n) uses [vectorReset,createCanvas,adjustAdd,layerAdd,bucket,installCelHold,msg1,classOf,docBytes,abiCall,symbol,msg,deepBind,layerSlot,installLayerName,ns,layerSelect,bindMask,layerReserve,memAlloc,opacityAdopt,folderInstall,folderConnect,setPaperTransparent] {
    [vectorReset] vectorReset();
    [createCanvas] if (createCanvas(7,5,1)!=1) { [] return 1032; }
    [] var i = 0;
    [i,n] while (i<n) {
        [i,n] if (i%5==2 && i<n-1) {
            [adjustAdd,i] if (!adjustAdd(1,100+i,88,42)) { [] return 1033; }
        } else {
            [i,layerAdd,bucket,installCelHold] if ((i && !layerAdd()) || !bucket(0,0,65793*(i+1),100) ||
                !installCelHold(i,i+1)) { [] return 1034; }
        }
        [i] i = i+1;
    }
    [msg1,classOf,docBytes] var raw = msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2);
    [abiCall,symbol,msg,raw,docBytes] abiCall(symbol("memset"),msg(raw,"mutableBytes"),255,docBytes()*2,0,0,0,0);
    [deepBind,raw,layerSlot,n,installLayerName,ns,layerSelect,bindMask,layerReserve] if (
        !deepBind(raw,layerSlot(n-1),100,100,100) || !installLayerName(n-1,ns("滿月 🌙")) ||
        !layerSelect(0) || !bindMask(n-1) || !layerSelect(n-2) || !layerReserve(n+1)) { [] return 1035; }
    [] i = 0;
    [i,n] while (i<n) {
        [memAlloc] var map = memAlloc(39);
        [map,opacityAdopt,layerSlot,i] if (!map || !opacityAdopt(layerSlot(i),map,i==1)) { [] return 1036; }
        [abiCall,symbol,map,i] abiCall(symbol("memset"),map,255-i,35,0,0,0,0);
        [folderInstall,i,n,ns,folderConnect] if (!folderInstall(i+1,0,100,0,1,i==0 ? n : 0,ns("群組")) ||
            !folderConnect(i,i+1)) { [] return 1037; }
        [i] i = i+1;
    }
    [folderInstall,n,ns,folderConnect,setPaperTransparent] return folderInstall(n+1,n,100,0,1,0,ns("子群組")) &&
        folderConnect(n-1,n+1) && setPaperTransparent(1) ? 0 : 1038;
}

unverified proc verifyLargeORA(n,pixel) uses [layerCount,layerActive,folderCount,folderDepth,folderOf,layerMask,folderMask,oraIs,layerName,folderName,stackInfo,layerId,load32,paper,layerSlot,slotMap,slotDisabled,adjustKind,slotFirst,slotSecond,slotThird,celHold,layerRead] {
    [layerCount,n,layerActive,folderCount,folderDepth,folderOf,layerMask,folderMask] if (
        layerCount()!=n || layerActive()!=n-2 || folderCount()!=n+1 || folderDepth(folderOf(n-1))!=2 ||
        layerMask(0)!=n || folderMask(folderOf(0))!=n) { [] return 1039; }
    [oraIs,layerName,n,folderName,folderOf,stackInfo,layerId,load32,paper,pixel] if (
        !oraIs(layerName(n-1),"滿月 🌙") || !oraIs(folderName(folderOf(n-1)),"子群組") ||
        stackInfo[2]!=layerId(n-1) || load32(paper[0],0)!=pixel) { [] return 1040; }
    [] var i = 0;
    [i,n] while (i<n) {
        [layerSlot,i] var p = layerSlot(i);
        [slotMap,p] var map = slotMap(p);
        [map,slotDisabled,p,i,load32] if (!map || slotDisabled(p)!=(i==1) ||
            load32(map,0)%256!=255-i || load32(map,34)%256!=255-i) { [] return 1041; }
        [i,n] var filter = i%5==2 && i<n-1;
        [adjustKind,i,filter,p,slotFirst,slotSecond,slotThird,celHold] if (adjustKind(i)!=filter ||
            (filter && (slotFirst(p)!=100+i || slotSecond(p)!=88 || slotThird(p)!=42)) ||
            celHold(i)!=(filter ? 1 : i+1)) { [] return 1042; }
        [layerRead,i] var ptr = layerRead(i);
        [filter,i,n] var color = filter ? 0 : i==n-1 ? 4294967295 : 4278190080+65793*(i+1);
        [ptr,load32,color] if (!ptr || load32(ptr,0)!=color || load32(ptr,136)!=color) { [] return 1043; }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc checkLargeORA(url,n) uses [makeLargeORA,load32,paper,saveORA,createCanvas,bucket,tileFailAfter,loadORA,docWidth,layerCount,paintUndo,projectDirty,verifyLargeORA,draftWrite,msg,classOf,recovery,draftRelease,restoreDraft,draftEnd] {
    [makeLargeORA,n] var status = makeLargeORA(n);
    [status] if (status) { [status] return status; }
    [load32,paper] var pixel = load32(paper[0],0);
    [saveORA,url,createCanvas,bucket] if (!saveORA(url) || createCanvas(1,1,0)!=1 ||
        !bucket(0,0,16711680,100)) { [] return 1044; }
    // Fail after several directories and masks have already been staged.
    [tileFailAfter,n] tileFailAfter(n/2);
    [loadORA,url] var replaced = loadORA(url);
    [tileFailAfter] tileFailAfter(-1);
    [replaced,docWidth,layerCount,paintUndo,loadORA,url,projectDirty] if (replaced || docWidth()!=1 ||
        layerCount()!=1 || !paintUndo() || !loadORA(url) || projectDirty()) { [] return 1045; }
    [verifyLargeORA,n,pixel] status = verifyLargeORA(n,pixel);
    [status,n] if (status || n<100) { [status] return status; }
    [draftWrite,msg,classOf] if (!draftWrite(msg(msg(classOf("NSFileManager"),"defaultManager"),"temporaryDirectory"))) { [] return 1046; }
    [msg,recovery] var draft = msg(msg(recovery[0],"retain"),"autorelease");
    [draftRelease] draftRelease();
    [createCanvas,restoreDraft,draft,projectDirty] if (createCanvas(1,1,0)!=1 ||
        !restoreDraft(draft) || !projectDirty()) { [] return 1047; }
    [draftEnd] draftEnd();
    [verifyLargeORA,n,pixel] return verifyLargeORA(n,pixel);
}

unverified proc checkSparseORA(url,n) uses [createCanvas,layerAdd,shapeLine,tileCount,saveORA,loadORA,layerRead,load32,layerCount,docBytes,docWidth,docHeight] {
    [createCanvas,shapeLine] if (createCanvas(2480,3508,1)!=1 || !shapeLine(0,0,5,5,2,255,100)) { [] return 1050; }
    [] var i = 1;
    [i,n] while (i<n) {
        [layerAdd] if (!layerAdd()) { [] return 1051; }
        [i] i = i+1;
    }
    [shapeLine,tileCount,saveORA,url] if (!shapeLine(2474,3502,2479,3507,2,16711680,100) || tileCount()!=2 ||
        !saveORA(url)) { [] return 1052; }
    [createCanvas,loadORA,url] if (createCanvas(2,2,1)!=1 || !loadORA(url)) { [] return 1053; }
    [tileCount,docWidth,docHeight,layerCount,n,load32,layerRead,docBytes] return tileCount()==2 && docWidth()==2480 && docHeight()==3508 &&
        layerCount()==n && load32(layerRead(0),0)==4278190335 && !load32(layerRead(n-2),0) &&
        load32(layerRead(n-1),docBytes()-4)==4294901760 ? 0 : 1054;
}
