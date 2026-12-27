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
    [stackInfo,layerId,deepSource,msg,load32] if (stackInfo[1202]!=layerId(3) || msg(deepSource[0],"length")!=48 ||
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
    [oraStage,nestedExternalORA,members] if (oraStage(nestedExternalORA(13,""),members) ||
        oraStage(nestedExternalORA(2,"<stack/>"),members) ||
        oraStage(nestedExternalORA(2,"<stack x='1'><layer src='data/layer1.png'/></stack>"),members) ||
        oraStage(nestedExternalORA(2,"<layer opacity='0.123456' src='data/layer1.png'/>"),members) ||
        oraStage(nestedExternalORA(2,"<layer src='missing.png'/>"),members)) { [] return 1026; }
    [revision,version,deepSource,deep,load32,state,pixel,folderCount,layerActive,layerOpacity,paintUndo] if (
        revision[0]!=version || deepSource[0]!=deep || pixel!=load32(state[9],0) ||
        folderCount()!=3 || layerActive()!=2 || layerOpacity(2)!=61 || !paintUndo() ||
        layerOpacity(2)!=100) { [] return 1027; }
    [oraStage,nestedExternalORA,members,folderCount,folderDepth,folderOf,transparentPaper] if (
        !oraStage(nestedExternalORA(12,""),members) || folderCount()!=12 || folderDepth(folderOf(0))!=12 ||
        !transparentPaper()) { [] return 1028; }
    // The Qt writer rounds 114/255 and 170/255 to six significant figures.
    [oraStage,nestedExternalORA,members,folderOpacity,folderOf,layerCount,layerOpacity] if (
        !oraStage(nestedExternalORA(0,"<stack opacity='0.447059'><layer opacity='0.666667' src='data/layer1.png'/></stack>"),members) ||
        layerCount()!=2 || folderOpacity(folderOf(1))!=45 || layerOpacity(1)!=67) { [] return 1031; }
    [] return 0;
}

unverified proc checkOraFolders(url) uses [makeFolderORA,load32,state,createCanvas,loadORA,checkFolderReadback,oraUnpack,readLocalFile,oraXML,msg1,msg,ns,oraIs,oraAttr,checkFolderRejections] {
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
    [checkFolderRejections,root,members] return checkFolderRejections(root,members);
}
