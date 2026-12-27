// The thumbnail and merged image must contain the live preview. The
// ordinary layer device underneath must stay red and the filter empty.
unverified proc adjustOraImage(files,path,color) uses [oraDecodePNG,msg1,ns,msg,classOf,docBytes,oraDrawLayer,releaseImage,load32] {
    [oraDecodePNG,msg1,files,ns,path] var image = oraDecodePNG(msg1(files,"objectForKey:",ns(path)));
    [image] if (!image) { [] return 0; }
    [msg,msg1,classOf,docBytes] var dst = msg(msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()),"mutableBytes");
    [dst,oraDrawLayer,image] var ok = dst && oraDrawLayer(image,dst,0,0);
    [releaseImage,image] releaseImage(image);
    [ok,load32,dst,color,docBytes] return ok && load32(dst,0)==color && load32(dst,docBytes()-4)==color;
}

unverified proc adjustOraReject(files,xml,from,to) uses [msg1,ns,msg2,oraXML,oraStage,revision,historyCursor,layerCount,adjustKind,load32,paper,selectionWeight,put] {
    [msg1,xml,ns,from] if (!msg1(xml,"containsString:",ns(from))) { [put,from] put(from); [] return 0; }
    [msg2,xml,ns,from,to] var changed = msg2(xml,"stringByReplacingOccurrencesOfString:withString:",ns(from),ns(to));
    [oraXML,msg1,changed] var root = oraXML(msg1(changed,"dataUsingEncoding:",4));
    [revision] var stamp = revision[0];
    [historyCursor] var undo = historyCursor[1];
    [root,oraStage,files,stamp,revision,undo,historyCursor,layerCount,adjustKind,load32,paper,selectionWeight] if (
        !root || oraStage(root,files) || stamp!=revision[0] || undo!=historyCursor[1] ||
        layerCount()!=3 || adjustKind(1)!=2 || load32(paper[0],0)!=4278255615 || selectionWeight(4,4)!=255) {
        [put,to] put(to);
        [] return 0;
    }
    [] return 1;
}

unverified proc adjustOraRollback() uses [vectorReset,createCanvas,bucket,adjustAdd,layerAdd,folderCreate,selectBox,oraUnpack,oraArchive,adjustOraImage,msg,msg1,msg2,classOf,ns,adjustOraReject,docBytes,oraStage,oraXML,adjustKind,paintUndo,paintRedo,load32,paper] {
    [vectorReset] vectorReset();
    [createCanvas,bucket,adjustAdd,layerAdd,folderCreate,selectBox] if (createCanvas(17,17,1)!=1 ||
        !bucket(0,0,16711680,100) || !adjustAdd(2,0,0,0) || !layerAdd() || !folderCreate() || !selectBox(3,3,9,9)) { [] return 1; }
    [oraUnpack,oraArchive] var files = oraUnpack(oraArchive());
    [files,adjustOraImage] if (!files || !adjustOraImage(files,"data/layer0.png",4294901760) ||
        !adjustOraImage(files,"data/layer1.png",0) || !adjustOraImage(files,"mergedimage.png",4278255615) ||
        !adjustOraImage(files,"Thumbnails/thumbnail.png",4278255615)) { [] return 2; }
    [msg1,files,ns] var data = msg1(files,"objectForKey:",ns("stack.xml"));
    [msg,msg2,classOf,data] var xml = msg(msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",data,4),"autorelease");
    [adjustOraReject,files,xml] if (!adjustOraReject(files,xml,"kritacl:adjustments='1'","") ||
        !adjustOraReject(files,xml,"kritacl:adjustments='1'","kritacl:adjustments='2'") ||
        !adjustOraReject(files,xml,"kritacl:adjustment='2,0,0,0'","") ||
        !adjustOraReject(files,xml,"urn:kritacl:document:1","urn:kritacl:document:2") ||
        !adjustOraReject(files,xml,"2,0,0,0","9,0,0,0") ||
        !adjustOraReject(files,xml,"2,0,0,0","2,0,0,1") ||
        !adjustOraReject(files,xml,"2,0,0,0","2,0,0") ||
        !adjustOraReject(files,xml,"2,0,0,0","2,00,0,0") ||
        !adjustOraReject(files,xml,"2,0,0,0","1,100,401,100") ||
        !adjustOraReject(files,xml,"2,0,0,0","6,256,0,0") ||
        !adjustOraReject(files,xml,"2,0,0,0","7,1,0,0") ||
        !adjustOraReject(files,xml,"2,0,0,0","8,16777216,0,0") ||
        !adjustOraReject(files,xml,"2,0,0,0","8,-1,0,0")) { [] return 3; }
    [adjustOraReject,files,xml] if (!adjustOraReject(files,xml,"src='data/layer1.png'","src='data/layer2.png'") ||
        !adjustOraReject(files,xml,"src='data/layer1.png'","src='data/layer1.png' kritacl:hold='2'") ||
        !adjustOraReject(files,xml,"src='data/layer1.png'","src='data/layer1.png' kritacl:alpha-locked='true'") ||
        !adjustOraReject(files,xml,"src='data/layer2.png'","src='data/layer2.png' kritacl:mask='2'") ||
        !adjustOraReject(files,xml,"<stack isolation","<stack kritacl:mask='2' isolation") ||
        !adjustOraReject(files,xml,"<stack isolation","<stack kritacl:adjustment='2,0,0,0' isolation") ||
        !adjustOraReject(files,xml,"src='data/paper.png'","src='data/paper.png' kritacl:adjustment='2,0,0,0'")) { [] return 4; }
    [msg1,files,ns] var blank = msg1(files,"objectForKey:",ns("data/layer1.png"));
    [msg2,files,msg1,ns] msg2(files,"setObject:forKey:",msg1(files,"objectForKey:",ns("data/layer0.png")),ns("data/layer1.png"));
    [adjustOraReject,files,xml] if (!adjustOraReject(files,xml,"2,0,0,0","3,0,0,0")) { [] return 5; }
    [msg2,files,blank,ns] msg2(files,"setObject:forKey:",blank,ns("data/layer1.png"));
    [msg2,files,msg1,classOf,docBytes,ns] msg2(files,"setObject:forKey:",
        msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2),ns("KritaCL/source.rgba16"));
    [adjustOraReject,files,xml] if (!adjustOraReject(files,xml,"<image ",
        "<image kritacl:rgba16='2' kritacl:gain='100' kritacl:contrast='100' kritacl:chroma='100' ")) { [] return 6; }
    [msg1,files,ns] msg1(files,"removeObjectForKey:",ns("KritaCL/source.rgba16"));
    [paintUndo,paintRedo,oraStage,oraXML,data,files,adjustKind,load32,paper] if (!paintUndo() ||
        !paintRedo() || !oraStage(oraXML(data),files) || adjustKind(1)!=2 ||
        load32(paper[0],0)!=4278255615 || paintUndo()) { [] return 7; }
    [] return 0;
}

// Recovery uses the exact project writer, reading back through a new
// physical slot order. All eleven filters share the same initial feather
// shape, but the recovered masks must be distinct, editable allocations.
unverified proc adjustOraDraft(dir) uses [createCanvas,folderCreate,folderSetTitle,ns,msg,msg1,msg2,classOf,docBytes,store32,deepBind,selectBox,selectFeather,adjustAdd,layerSetOpacity,layerSetMode,layerShift,bindMask,installLayerName,assignGroup,layerToggle,opacityCommand,layerSlot,stackInfo,paper,draftWrite,draftRelease,firstDraft,restoreDraft,projectDirty,layerCount,layerActive,folderCount,folderOf,folderParent,folderName,oraIs,deepSource,layerName,layerMask,layerGroup,layerVisible,adjustKind,layerMode,layerOpacity,oraAdjustBlank,layerPointer,load32,selectionWeight,abiCall,symbol,adjustUpdate,paintUndo,paintRedo,draftEnd,slotMap,slotTag,slotDisabled,slotFirst,slotSecond,slotThird] {
    [createCanvas,folderCreate,folderSetTitle,ns] if (createCanvas(17,17,1)!=1 || !folderCreate() ||
        !folderCreate() || !folderSetTitle(2,ns("霧 & 🌿"))) { [] return 10; }
    [msg1,classOf,docBytes] var raw = msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2);
    [msg,raw] var ptr = msg(raw,"mutableBytes");
    [ptr] if (!ptr) { [] return 11; }
    [] var j = 0;
    [j] while (j<289) {
        [store32,ptr,j] store32(ptr,8*j,18000+j+65536*31514);
        [store32,ptr,j] store32(ptr,8*j+4,48532+65536*65535);
        [j] j = j+1;
    }
    [deepBind,raw,selectBox,selectFeather] if (!deepBind(raw,0,110,92,111) ||
        !selectBox(3,3,13,13) || !selectFeather(2)) { [] return 12; }
    [] var i = 1;
    [i] while (i<=11) {
        [i] var kind = (i-1)%8+1;
        [kind] var a = kind==1 ? 112 : kind==5 ? 400 : kind==6 ? 255 : kind==7 ? 256 : kind==8 ? 12345678 : 0;
        [kind] var b = kind==1 ? 90 : kind==5 ? 32 : kind==8 ? 16777215 : 0;
        [kind] var c = kind==1 ? 78 : kind==5 ? 117 : 0;
        [adjustAdd,kind,a,b,c,layerSetOpacity,i,layerSetMode] if (!adjustAdd(kind,a,b,c) ||
            !layerSetOpacity(i*7) || !layerSetMode(i)) { [] return 13; }
        [i] i = i+1;
    }
    [layerShift,bindMask,installLayerName,ns,assignGroup,layerToggle,opacityCommand] if (!layerShift(-1) ||
        !bindMask(0) || !installLayerName(10,ns("灰調 🌙")) || !assignGroup(3) || !layerToggle(3) || !opacityCommand(4)) { [] return 14; }
    [msg2,classOf,paper,docBytes] var before = msg2(classOf("NSData"),"dataWithBytes:length:",paper[0],docBytes());
    [draftWrite,dir] if (!draftWrite(dir)) { [] return 15; }
    [draftRelease] draftRelease();
    [firstDraft,dir] var url = firstDraft(dir);
    [url,createCanvas,restoreDraft,projectDirty,layerCount,layerActive,folderCount,folderOf,folderParent,folderName,oraIs] if (
        !url || createCanvas(4,4,0)!=1 || !restoreDraft(url) || !projectDirty() || layerCount()!=12 || layerActive()!=10 ||
        folderCount()!=2 || folderOf(10)!=2 || folderParent(2)!=1 || !oraIs(folderName(2),"霧 & 🌿")) { [] return 16; }
    [msg1,deepSource,raw,stackInfo,oraIs,layerName,layerMask,layerGroup,layerVisible] if (
        !msg1(deepSource[0],"isEqualToData:",raw) || stackInfo[2]!=1 ||
        stackInfo[3]!=110 || stackInfo[4]!=92 || stackInfo[5]!=111 ||
        stackInfo[8]!=11 || !oraIs(layerName(10),"灰調 🌙") || layerMask(10)!=1 ||
        layerGroup(10)!=3 || layerVisible(3)) { [] return 17; }
    [] i = 1;
    [] var prior = 0;
    [i] while (i<=11) {
        [i] var src = i==10 ? 11 : i==11 ? 10 : i;
        [layerSlot,i] var p = layerSlot(i);
        [p,slotMap] var map = slotMap(p);
        [adjustKind,i,src,layerMode,layerOpacity,oraAdjustBlank,layerPointer,p,map,prior,slotTag,slotDisabled] if (
            adjustKind(i)!=(src-1)%8+1 || layerMode(i)!=src || layerOpacity(i)!=src*7 ||
            !oraAdjustBlank(layerPointer(i)) || slotTag(p,0) ||
            !map || map==prior || slotDisabled(p)!=(i==10)) { [] return 18; }
        [] j = 0;
        [j] while (j<289) {
            [load32,map,j,selectionWeight] if (load32(map,j)%256!=selectionWeight(j%17,j/17)) { [] return 19; }
            [j] j = j+1;
        }
        [map] prior = map;
        [i] i = i+1;
    }
    [abiCall,symbol,paper,msg,before,docBytes,slotFirst,slotSecond,slotThird] if (slotFirst(8)!=12345678 ||
        slotSecond(8)!=16777215 || slotThird(5)!=117 ||
        abiCall(symbol("memcmp"),paper[0],msg(before,"bytes"),docBytes(),0,0,0,0)) { [] return 20; }
    [adjustUpdate,paintUndo,adjustKind,paintRedo] if (!adjustUpdate(7,4,0,0) ||
        !paintUndo() || adjustKind(10)!=3 || !paintRedo() || adjustKind(10)!=7) { [] return 21; }
    [draftEnd] draftEnd();
    [firstDraft,dir] return firstDraft(dir) ? 22 : 0;
}

unverified proc adjustOraTests() uses [adjustOraRollback,msg,msg1,msg2,msg4,classOf,adjustOraDraft,draftEnd,num,put] {
    [adjustOraRollback] var result = adjustOraRollback();
    [result] if (!result) {
        [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
        [msg,classOf] var uuid = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
        [msg1,msg,manager,uuid] var dir = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",uuid);
        [msg4,manager,dir] if (!msg4(manager,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",dir,0,0,0)) { [] return 0; }
        [adjustOraDraft,dir] result = adjustOraDraft(dir);
        [draftEnd] draftEnd();
        [msg2,manager,dir] msg2(manager,"removeItemAtURL:error:",dir,0);
    }
    [result] if (result) { [put] put("Filter ORA failure "); [num,result] num(result); [put] put("\n"); }
    [result] return !result;
}
