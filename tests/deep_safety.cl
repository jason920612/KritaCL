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

unverified proc checkDeepSafety(url) uses [vectorReset,newCanvas,layerAdd,deepSafetyRamp,deepBind,saveORA,loadORA,msg1,deepSource,oraUnpack,readProjectFile,oraXML,ns,deepSafetyChanges,layerCount,paintDirty,paintUndo,stackInfo,oraStage] {
    [vectorReset] vectorReset();
    [newCanvas,layerAdd] if (newCanvas(256,256)!=1 || !layerAdd()) { [] return 161; }
    [deepSafetyRamp] var data = deepSafetyRamp();
    [data,deepBind,saveORA,url] if (!data || !deepBind(data,0,100,100,100) || !saveORA(url)) { [] return 162; }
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
    [oraStage,root,members] return oraStage(root,members) ? 0 : 173;
}
