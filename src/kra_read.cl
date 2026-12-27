// Match KritaCL devices and document structure strictly. External Krita
// documents use the separate parser in kra_native.cl. Never flatten an
// unsupported project on open.

// Read one ASCII decimal field with its delimiter. A nonnegative result
// stores the next byte offset in the high bits and the value below it.
unverified proc kraDecimal(p,n,pos,delimiter) uses [load32] {
    [pos] var i = pos;
    [] var v = 0;
    [i,n,pos] while (i<n && i<=pos+5) {
        // The DATA 0 line may end at EOF. Keep the whole word in bounds.
        [i,n,load32,p] var c = i<=n-4 ? load32(p,i)%256 :
            load32(p,n-4)/(i==n-3 ? 256 : i==n-2 ? 65536 : 16777216)%256;
        [c,delimiter,i,pos] if (c==delimiter && i>pos) { [i,v] return (i+1)*65536+v; }
        [c,i,pos,v] if (c<48 || c>57 || (i>pos && v==0)) { [] return -1; }
        [v,c] v = v*10+c-48;
        [v] if (v>65535) { [] return -1; }
        [i] i = i+1;
    }
    [] return -1;
}

unverified proc kraPremultiply(pixel) uses [] {
    [pixel] var a = pixel/16777216;
    [a] if (a==255) { [pixel] return pixel; }
    [pixel,a] var b = (pixel%256*a+127)/255;
    [pixel,a] var g = (pixel/256%256*a+127)/255;
    [pixel,a] var r = (pixel/65536%256*a+127)/255;
    [a,r,g,b] return a*16777216+r*65536+g*256+b;
}

// dst == 0 verifies the implicit white paper. Every other tile targets a
// newly zeroed staging plane. Reject nonempty samples outside the canvas.
unverified proc kraReadTile(p,dst,x,y) uses [load32,store32,kraPremultiply,kraStraight,docWidth,docHeight] {
    [] var row = 0;
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [row] while (row<64) {
        [] var col = 0;
        [col] while (col<64) {
            [load32,p,row,col] var pixel = load32(p,4*(row*64+col));
            [x,y,row,col,w,h] if (x+col>=w || y+row>=h) {
                [pixel] if (pixel) { [] return 0; }
            } else {
                [dst] if (!dst) {
                    [pixel] if (pixel!=4294967295) { [] return 0; }
                } else {
                    [pixel] if (pixel) {
                        [kraPremultiply,pixel] var v = kraPremultiply(pixel);
                        [kraStraight,v,pixel] if (kraStraight(v)!=pixel) { [] return 0; }
                        [store32,dst,y,row,x,col,v,w] store32(dst,4*((y+row)*w+x+col),v);
                    }
                }
            }
            [col] col = col+1;
        }
        [row] row = row+1;
    }
    [] return 1;
}

// Exactly 64x64 BGRA8 tiles, row-major order, no duplicates. The LZF
// container flag must be zero for an uncompressed interleaved tile.
unverified proc kraReadDevice(data,dst) uses [msg,abiCall,symbol,utf,len,kraDecimal,load32,kraReadTile,docWidth,docHeight,docTiles] {
    [] var header = "VERSION 2\nTILEWIDTH 64\nTILEHEIGHT 64\nPIXELSIZE 4\nDATA ";
    [msg,data] var n = msg(data,"length");
    [msg,data] var p = msg(data,"bytes");
    [symbol] var compare = symbol("memcmp");
    [p,n,len,header,abiCall,compare,utf] if (!p || n<len(header)+2 ||
        abiCall(compare,p,utf(header),len(header),0,0,0,0)) { [] return 0; }
    [kraDecimal,p,n,len,header] var first = kraDecimal(p,n,len(header),10);
    [first] var count = first%65536;
    [first,count,dst,docTiles] if (first<0 || count>docTiles() || (!dst && count!=docTiles())) { [] return 0; }
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [first] var pos = first/65536;
    [] var previous = -1;
    [] var tag = "LZF,16385\n";
    [count] while (count>0) {
        [kraDecimal,p,n,pos] var fieldX = kraDecimal(p,n,pos,44);
        [fieldX] if (fieldX<0) { [] return 0; }
        [kraDecimal,p,n,fieldX] var fieldY = kraDecimal(p,n,fieldX/65536,44);
        [fieldY] if (fieldY<0) { [] return 0; }
        [fieldX] var x = fieldX%65536;
        [fieldY] var y = fieldY%65536;
        [x,y,previous,width,height] if (x>=width || y>=height || x%64 || y%64 || y*width+x<=previous) { [] return 0; }
        [x,y,width] previous = y*width+x;
        [fieldY] pos = fieldY/65536;
        [pos,len,tag,n,abiCall,compare,p,utf] if (pos+len(tag)+16385>n ||
            abiCall(compare,p+pos,utf(tag),len(tag),0,0,0,0)) { [] return 0; }
        [pos,len,tag] pos = pos+len(tag);
        [load32,p,pos,kraReadTile,dst,x,y] if (load32(p,pos)%256 || !kraReadTile(p+pos+1,dst,x,y)) { [] return 0; }
        [pos] pos = pos+16385;
        [count] count = count-1;
    }
    [pos,n] return pos==n;
}

// Require our exact empty DOC doctype. Strip it before parsing to prevent
// any DTD processing. As with ORA, never resolve external entities.
unverified proc kraLayers(data) uses [msg,msg1,msg2,msg3,ns,classOf,abiCall,symbol,oraIs,oraAttr] {
    [msg,data] var n = msg(data,"length");
    [n] if (n<1 || n>32768) { [] return 0; }
    [msg2,msg,classOf,data] var text = msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",data,4);
    [text] if (!text) { [] return 0; }
    [msg,text] msg(text,"autorelease");
    [ns] var prefix = ns("<?xml version='1.0' encoding='UTF-8'?>\n<!DOCTYPE DOC>\n");
    [abiCall,symbol,msg,text,n,msg1,prefix] if (abiCall(symbol("strlen"),msg(text,"UTF8String"),0,0,0,0,0,0)!=n ||
        !msg1(text,"hasPrefix:",prefix)) { [] return 0; }
    [msg1,text,msg,prefix] text = msg1(text,"substringFromIndex:",msg(prefix,"length"));
    [msg1,text,ns] if (msg1(text,"containsString:",ns("<!")) || msg1(text,"containsString:",ns("<?"))) { [] return 0; }
    [msg3,msg,classOf,text] var doc = msg3(msg(classOf("NSXMLDocument"),"alloc"),"initWithXMLString:options:error:",text,524288,0);
    [doc] if (!doc) { [] return 0; }
    [msg,doc] msg(doc,"autorelease");
    [msg,doc] var root = msg(doc,"rootElement");
    [msg,root,oraIs,oraAttr] if (!oraIs(msg(root,"name"),"DOC") || msg(root,"childCount")!=1 ||
        !oraIs(msg(root,"URI"),"http://www.calligra.org/DTD/krita") || msg(msg(root,"attributes"),"count")!=2 ||
        !oraIs(oraAttr(root,"editor",""),"KritaCL") || !oraIs(oraAttr(root,"syntaxVersion",""),"2.0")) { [] return 0; }
    [msg1,root] var image = msg1(root,"childAtIndex:",0);
    // "transparent" denotes the old hidden white device, "none" its
    // explicit absence. Missing resolution attributes default to 72 ppi.
    [oraAttr,image] var marker = oraAttr(image,"kritacl:paper","");
    [oraIs,marker] var hidden = oraIs(marker,"transparent") || oraIs(marker,"none");
    [msg1,image,ns] var axes = (msg1(image,"attributeForName:",ns("x-res"))!=0)+
        (msg1(image,"attributeForName:",ns("y-res"))!=0);
    [msg,image,oraIs,oraAttr,hidden,axes] if (!oraIs(msg(image,"name"),"IMAGE") || msg(image,"childCount")!=1 ||
        msg(msg(image,"attributes"),"count")!=5+axes+hidden ||
        !oraIs(oraAttr(image,"colorspacename",""),"RGBA") || !oraIs(oraAttr(image,"name",""),"KritaCL") ||
        !oraIs(oraAttr(image,"mime",""),"application/x-kra")) { [] return 0; }
    [msg1,image] var stack = msg1(image,"childAtIndex:",0);
    [msg,stack,oraIs] return oraIs(msg(stack,"name"),"layers") && !msg(msg(stack,"attributes"),"count") ? stack : 0;
}

unverified proc kraPaperDevice(stack) uses [oraIs,oraAttr,msg] {
    [oraIs,oraAttr,msg,stack] return !oraIs(oraAttr(msg(stack,"parent"),"kritacl:paper",""),"none");
}

unverified proc kraModeID(op) uses [oraIs,kraMode] {
    [] var mode = 0;
    [mode] while (mode<12) {
        [oraIs,op,kraMode,mode] if (oraIs(op,kraMode(mode))) { [mode] return mode; }
        [mode] mode = mode+1;
    }
    [] return -1;
}

unverified proc kraLayerRecord(node,i,record,hidden) uses [oraMaskRef,msg,msg1,oraIs,oraAttr,oraNumber,capture,put,num,finish,kraModeID,store32] {
    [msg,node,oraIs,oraAttr,i] if (!oraIs(msg(node,"name"),"layer") || (i<0 && msg(node,"childCount")) ||
        !oraIs(oraAttr(node,"nodetype",""),"paintlayer") || !oraIs(oraAttr(node,"colorspacename",""),"RGBA") ||
        !oraIs(oraAttr(node,"x",""),"0") || !oraIs(oraAttr(node,"y",""),"0") ||
        !oraIs(oraAttr(node,"locked",""),"0")) { [] return -1; }
    [oraAttr,node] var file = oraAttr(node,"filename","");
    [oraNumber,oraAttr,node] var alpha = oraNumber(oraAttr(node,"opacity",""),0);
    [oraNumber,oraAttr,node] var visible = oraNumber(oraAttr(node,"visible",""),0);
    [oraAttr,node] var op = oraAttr(node,"compositeop","");
    [oraAttr,node] var selected = oraAttr(node,"selected","false");
    [oraAttr,node] var name = oraAttr(node,"name","");
    [msg,node] var fields = msg(msg(node,"attributes"),"count");
    [i] if (i<0) {
        [oraIs,file,alpha,visible,op,selected,name,fields,hidden] return oraIs(file,"paper") && alpha==255 && visible==1-hidden &&
            oraIs(op,"normal") && oraIs(selected,"false") && oraIs(name,"白紙") && fields==10 ? 0 : -1;
    }
    [oraNumber,oraAttr,node] var group = oraNumber(oraAttr(node,"kritacl:group","0"),0);
    [oraNumber,oraAttr,node] var mask = oraNumber(oraAttr(node,"kritacl:mask","0"),0);
    [group,mask,i] if (group<0 || group>3 || mask<0 || mask>12 || mask==i+1) { [] return -1; }
    [msg1,name] var bytes = msg1(name,"lengthOfBytesUsingEncoding:",4);
    [oraMaskRef,node] var attached = oraMaskRef(node)!=0;
    [bytes,fields,oraIs,selected,group,mask,attached] if (bytes<1 || bytes>96 ||
        fields!=(oraIs(selected,"true") ? 13 : 12)+(group>0)+(mask>0)+attached) { [] return -1; }
    [capture] capture();
    [put] put("layer");
    [num,i] num(i+1);
    [oraIs,file,finish,oraAttr,node,visible,alpha,selected] if (!oraIs(file,finish()) ||
        !oraIs(oraAttr(node,"channelflags",""),"1111") || visible<0 || visible>1 || alpha<0 || alpha>255 ||
        (!oraIs(selected,"true") && !oraIs(selected,"false"))) { [] return -1; }
    [oraAttr,node] var flags = oraAttr(node,"channellockflags","");
    [alpha] var percent = (alpha*100+127)/255;
    [kraModeID,op] var mode = kraModeID(op);
    [mode,percent,alpha,oraIs,flags] if (mode<0 || (percent*255+50)/100!=alpha ||
        (!oraIs(flags,"1110") && !oraIs(flags,"1111"))) { [] return -1; }
    [store32,record,visible] store32(record,0,visible);
    [store32,record,percent] store32(record,4,percent);
    [store32,record,mode] store32(record,8,mode);
    [store32,record,oraIs,flags,group,mask] store32(record,12,oraIs(flags,"1110")+group*2+mask*8);
    [oraIs,selected] return oraIs(selected,"true");
}

// Decode only isolated RGBA groups. Require exactly one nonempty
// <layers> collection and reject effects, keyframes and offsets whose
// meaning would otherwise be lost while installing the flattened index.
unverified proc kraFolderNode(node,parent) uses [oraMaskRef,oraIs,oraAttr,msg,kraModeID,oraNumber,folderStageAdd] {
    [oraMaskRef,node] if (oraMaskRef(node)) { [] return 0; }
    [node,msg,oraIs,oraAttr] if (msg(node,"childCount")!=1 ||
        !oraIs(oraAttr(node,"colorspacename",""),"RGBA") || !oraIs(oraAttr(node,"passthrough","0"),"0") ||
        !oraIs(oraAttr(node,"x","0"),"0") || !oraIs(oraAttr(node,"y","0"),"0") ||
        !oraIs(oraAttr(node,"locked","0"),"0") || !oraIs(oraAttr(node,"keyframes",""),"") ||
        !oraIs(oraAttr(node,"layerstyle",""),"") || !oraIs(oraAttr(node,"intimeline","0"),"0")) { [] return 0; }
    [oraAttr,node] var flags = oraAttr(node,"channelflags","");
    [oraIs,flags] if (!oraIs(flags,"") && !oraIs(flags,"1111")) { [] return 0; }
    [oraNumber,oraAttr,node] var opacity = oraNumber(oraAttr(node,"opacity",""),0);
    [opacity] if (opacity<0 || opacity>255) { [] return 0; }
    [kraModeID,oraAttr,node] var mode = kraModeID(oraAttr(node,"compositeop",""));
    [oraNumber,oraAttr,node] var visible = oraNumber(oraAttr(node,"visible",""),0);
    [oraNumber,oraAttr,node] var mask = oraNumber(oraAttr(node,"kritacl:mask","0"),0);
    [folderStageAdd,parent,opacity,mode,visible,mask,oraAttr,node] return folderStageAdd(
        parent,(opacity*100+127)/255,mode,visible,mask,oraAttr(node,"name",""));
}

// Preserve root attributes and selected flags while staging the hierarchy
// in preorder. Paint children are validated separately before commit.
unverified proc kraFlatStack(stack,paperFlag) uses [oraMaskRef,folderStageReset,oraBranches,msg,msg1,classOf,oraIs,oraAttr,kraFolderNode,folderStageLeaf,folderStageCheck,xmlFolders,xmlLeaves] {
    [folderStageReset] folderStageReset();
    [msg,classOf] var leaves = msg(classOf("NSMutableArray"),"array");
    [oraBranches,stack] oraBranches[0] = stack;
    [oraBranches] oraBranches[1] = 0;
    [] var id = 0;
    [id] while (id>=0) {
        [oraBranches,id] var branch = oraBranches[2*id];
        [oraBranches,id] var at = oraBranches[2*id+1];
        [msg,branch] var length = msg(branch,"childCount");
        [length,oraIs,msg,branch,oraMaskRef] if (length<1 || length>13 || !oraIs(msg(branch,"name"),"layers") || oraMaskRef(branch)) { [] return 0; }
        [at,length] if (at==length) {
            [xmlFolders,id] id = id ? xmlFolders[6*id] : -1;
        } else {
            [oraBranches,id,at] oraBranches[2*id+1] = at+1;
            [msg1,branch,at] var node = msg1(branch,"childAtIndex:",at);
            [msg,node,oraIs] if (msg(node,"kind")!=2 || !oraIs(msg(node,"name"),"layer")) { [] return 0; }
            [oraIs,oraAttr,node] if (oraIs(oraAttr(node,"nodetype",""),"grouplayer")) {
                [kraFolderNode,node,id] id = kraFolderNode(node,id);
                [id] if (!id) { [] return 0; }
                [oraBranches,id,node,msg1] oraBranches[2*id] = msg1(node,"childAtIndex:",0);
                [oraBranches,id] oraBranches[2*id+1] = 0;
            } else {
                [folderStageLeaf,id] if (!folderStageLeaf(id)) { [] return 0; }
                [msg1,leaves,msg,node] msg1(leaves,"addObject:",msg(msg(node,"copy"),"autorelease"));
            }
        }
    }
    [folderStageCheck,xmlLeaves,paperFlag] if (!folderStageCheck(xmlLeaves[0]-paperFlag,paperFlag)) { [] return 0; }
    [xmlFolders] if (!xmlFolders[0]) { [stack] return stack; }
    // Copy the parent as well to preserve KritaCL paper and extent fields.
    [msg,stack] var image = msg(msg(msg(stack,"parent"),"copy"),"autorelease");
    [] var i = 0;
    [i,msg,image] while (i<msg(image,"childCount")) {
        [msg1,image,i] var item = msg1(image,"childAtIndex:",i);
        [oraIs,msg,item] if (oraIs(msg(item,"name"),"layers")) {
            [msg1,item,leaves] msg1(item,"setChildren:",leaves);
            [item] return item;
        }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc kraInstall(members,stack,count,pixels,metadata) uses [msg,msg1,ns,kraMember,load32,kraLayerRecord,kraReadDevice,kraCommitMasks,docBytes,oraIs,oraAttr,kraPaperDevice] {
    [msg1,members,ns] var icc = msg1(members,"objectForKey:",ns("KritaCL/annotations/icc"));
    [msg,icc,load32] if (msg(icc,"length")<128 || load32(msg(icc,"bytes"),36)!=1886610273) { [] return 0; }
    [kraPaperDevice,stack] var paperFlag = kraPaperDevice(stack);
    [oraIs,oraAttr,msg,stack,paperFlag] var hidden = !paperFlag || oraIs(oraAttr(msg(stack,"parent"),"kritacl:paper",""),"transparent");
    [] var active = -1;
    [paperFlag] var i = 0-paperFlag;
    [i,count] while (i<count) {
        [msg1,stack,count,i] var node = msg1(stack,"childAtIndex:",count-1-i);
        [kraLayerRecord,node,i,metadata,hidden] var selected = kraLayerRecord(node,i,i<0 ? 0 : metadata+i*16,hidden);
        [selected,active] if (selected<0 || (selected && active>=0)) { [] return 0; }
        [i,load32,metadata,count] if (i>=0 && load32(metadata,i*16+12)/8>count) { [] return 0; }
        [selected] if (selected) { [i] active = i; }
        [msg1,members,ns,kraMember,i] var profile = msg1(members,"objectForKey:",ns(kraMember(i,".icc")));
        [msg1,members,ns,kraMember,i] var fallback = msg1(members,"objectForKey:",ns(kraMember(i,".defaultpixel")));
        [msg1,profile,icc,msg,fallback,load32] if (!msg1(profile,"isEqualToData:",icc) ||
            msg(fallback,"length")!=4 || load32(msg(fallback,"bytes"),0)) { [] return 0; }
        [msg1,members,ns,kraMember,i] var device = msg1(members,"objectForKey:",ns(kraMember(i,"")));
        [kraReadDevice,device,i,pixels,docBytes] if (!kraReadDevice(device,i<0 ? 0 : pixels+docBytes()*i)) { [] return 0; }
        [i] i = i+1;
    }
    [active,kraCommitMasks,stack,count,pixels,metadata,hidden,members] return active>=0 && kraCommitMasks(stack,count,active,pixels,metadata,hidden,members,0);
}

// Release the compressed file and parser temporaries before staging
// full-size planes. Retain only the validated, expanded members.
unverified proc loadKRA(url) uses [classOf,msg,unpackRasterZip,readProjectFile,loadKraMembers,projectIdentity,rememberKraSource] {
    [msg,url] msg(url,"retain");
    [projectIdentity,url] var identity = projectIdentity(url);
    [classOf,msg] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [unpackRasterZip,readProjectFile,url,msg] var members = msg(unpackRasterZip(readProjectFile(url),2),"retain");
    [msg,pool] msg(pool,"drain");
    [members,loadKraMembers] var ok = members && loadKraMembers(members);
    [ok] if (ok) { [rememberKraSource,url,identity,members] rememberKraSource(url,identity,members); }
    [msg,url] msg(url,"release");
    [msg,members] msg(members,"release");
    [ok] return ok;
}

unverified proc loadKraMembers(members) uses [oraMaskMembers,kraFlatStack,msg,msg1,ns,kraLayers,memAlloc,memFree,kraInstall,kraNativeOpen,oraReadNumber,oraAttr,openExtent,restoreExtent,docBytes,kraPaperDevice,parseResolution,setResolution,copyPlanesFit] {
    [msg1,members,ns] var mime = msg1(members,"objectForKey:",ns("mimetype"));
    [mime] if (!mime) { [] return 0; }
    [msg1,mime,ns] var canonical = msg1(mime,"isEqualToData:",msg1(ns("application/x-krita"),"dataUsingEncoding:",4));
    [canonical,msg,mime,msg1,ns] if (!canonical && msg(mime,"length") &&
        !msg1(mime,"isEqualToData:",msg1(ns("application/x-kra"),"dataUsingEncoding:",4))) { [] return 0; }
    [msg1,members,ns] var xml = msg1(members,"objectForKey:",ns("maindoc.xml"));
    [kraLayers,xml] var stack = kraLayers(xml);
    [stack] if (!stack) { [oraMaskMembers,members,kraNativeOpen,xml] return !oraMaskMembers(members) && kraNativeOpen(members,xml); }
    [canonical,msg,msg1,members,ns] if (!canonical || !msg(msg1(members,"objectForKey:",ns("mergedimage.png")),"length") ||
        !msg(msg1(members,"objectForKey:",ns("preview.png")),"length")) { [] return 0; }
    [kraPaperDevice,stack] var paperFlag = kraPaperDevice(stack);
    [kraFlatStack,stack,paperFlag] stack = kraFlatStack(stack,paperFlag);
    [stack] if (!stack) { [] return 0; }
    [msg,stack,paperFlag] var count = msg(stack,"childCount")-paperFlag;
    [count] if (count<1 || count>12) { [] return 0; }
    [msg,stack] var image = msg(stack,"parent");
    [oraReadNumber,oraAttr,image] var w = oraReadNumber(oraAttr(image,"width",""),0,2147483647);
    [oraReadNumber,oraAttr,image] var h = oraReadNumber(oraAttr(image,"height",""),0,2147483647);
    [parseResolution,oraAttr,image] var xr = parseResolution(oraAttr(image,"x-res","72"));
    [parseResolution,oraAttr,image] var yr = parseResolution(oraAttr(image,"y-res","72"));
    [xr,yr,copyPlanesFit,w,h,count] if (!xr || !yr || !copyPlanesFit(w,h,count)) { [] return 0; }
    [openExtent,w,h] var previous = openExtent(w,h);
    [previous] if (!previous) { [] return 0; }
    [docBytes,count] var bytes = docBytes()*count;
    [memAlloc,bytes,count] var pixels = memAlloc(bytes+count*16);
    [pixels,kraInstall,members,stack,count,bytes] var ok = pixels && kraInstall(members,stack,count,pixels,pixels+bytes);
    [pixels] if (pixels) { [memFree,pixels] memFree(pixels); }
    [ok] if (!ok) { [restoreExtent,previous] restoreExtent(previous); }
    else { [setResolution,xr,yr] setResolution(xr,yr); }
    [ok] return ok;
}

unverified proc openKraPanel() uses [classOf,msg,msg1,ns,loadKRA,tr] {
    [classOf,msg] var panel = msg(classOf("NSOpenPanel"),"openPanel");
    [panel] if (!panel) { [] return -1; }
    [msg1,panel] msg1(panel,"setCanChooseDirectories:",0);
    [msg1,panel] msg1(panel,"setAllowsMultipleSelection:",0);
    [msg1,panel,ns,tr] msg1(panel,"setMessage:",ns(tr(
        "限 12 個 sRGB 8 位元繪圖層，每層可附一張點陣透明度遮罩。每邊最多 7680 像素，總計 33,177,600 像素。圖層展開後合計最多 480 MiB，8K 最多 3 層。外部 KRA 會裁掉畫布外像素，解除編輯鎖定並截短過長的圖層名稱。不支援的檔案可嘗試匯入合成圖。",
        "Open up to 12 paint layers in 8-bit sRGB, each with one raster transparency mask. Limits are 7,680 px per side, 33,177,600 pixels in total and 480 MiB of full-size paint layers (3 at 8K). For external KRA files, KritaCL crops pixels outside the canvas, unlocks layers, and shortens long layer names. If a file won’t open, try importing its merged image.")));
    [msg1,classOf,ns] var type = msg1(classOf("UTType"),"typeWithFilenameExtension:",ns("kra"));
    [type] if (type) {
        [msg1,panel,classOf,type] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",type));
    } else {
        [msg1,panel,classOf,ns] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("kra")));
    }
    [msg,panel] var response = msg(panel,"runModal");
    [response] if (response!=1) { [response] return response==0 ? 0 : -1; }
    [msg,panel,loadKRA] return loadKRA(msg(panel,"URL")) ? 1 : -1;
}

// A successful import establishes editability. Replacing the source
// requires a stronger check against what this writer can reproduce.
unverified proc kraRisk(issues,zh,en) uses [msg1,ns,tr] {
    [msg1,issues,ns,tr,zh,en] msg1(issues,"addObject:",ns(tr(zh,en)));
    [] return 1;
}

// KritaCL assigns fresh group IDs in traversal order on open. Groups have
// no device and are never referenced by filename. Ignore just that numeric
// suffix, retaining all names, tree structure and other XML bytes.
unverified proc kraGroupXML(data) uses [msg,msg1,msg2,classOf,abiCall,cocoa,sel,ns] {
    [msg,msg2,classOf,data] var text = msg(msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",data,4),"autorelease");
    [text] if (!text) { [] return 0; }
    [abiCall,cocoa,text,sel,ns,msg] var normalized = abiCall(cocoa[0],text,
        sel("stringByReplacingOccurrencesOfString:withString:options:range:"),
        ns(" filename='group[1-9][0-9]{0,8}'"),ns(" filename='group'"),1024,0,msg(text,"length"));
    [msg1,normalized] return msg1(normalized,"dataUsingEncoding:",4);
}

unverified proc kraMatches(members,path,expected) uses [msg1,ns] {
    [expected,msg1,members,ns,path] return expected && msg1(msg1(members,"objectForKey:",ns(path)),"isEqualToData:",expected);
}

// Device equality covers hidden RGB, tile padding, default pixels and
// every mask sample, independently of the rendered image. Never stage a
// second whole archive, or keep the previous plane's encoding alive.
unverified proc kraDeviceRisks(issues,members,icc) uses [msg,msg1,classOf,abiCall,symbol,layerCount,transparentPaper,kraMatches,kraMember,kraDevice,kraRisk,layerRead,slotMap,layerSlot,kraMaskMember] {
    [msg1,classOf] var clear = msg1(classOf("NSMutableData"),"dataWithLength:",4);
    [msg1,classOf] var white = msg1(classOf("NSMutableData"),"dataWithLength:",1);
    [msg,white] var whitePtr = msg(white,"mutableBytes");
    [whitePtr] if (whitePtr) { [abiCall,symbol,whitePtr] abiCall(symbol("memset"),whitePtr,255,1,0,0,0,0); }
    [layerCount] var count = layerCount();
    [transparentPaper] var i = transparentPaper() ? 0 : -1;
    [count,i] var expected = 5+3*(count-i);
    [kraMatches,members,icc] var profiles = kraMatches(members,"KritaCL/annotations/icc",icc);
    [i,count] while (i<count) {
        [profiles] if (profiles) { [kraMatches,members,kraMember,i,icc] profiles = kraMatches(members,kraMember(i,".icc"),icc); }
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [i,layerRead] var pixels = i<0 ? 0 : layerRead(i);
        [i,pixels,kraMatches,members,kraMember,clear,kraDevice] if ((i>=0 && !pixels) ||
            !kraMatches(members,kraMember(i,".defaultpixel"),clear) ||
            !kraMatches(members,kraMember(i,""),kraDevice(pixels,0))) {
            [kraRisk,issues] kraRisk(issues,"• 圖層或白紙的原始像素無法完整還原。","• Original layer or paper pixels cannot be reproduced exactly.");
        }
        [msg,pool] msg(pool,"drain");
        [i,slotMap,layerSlot] var map = i<0 ? 0 : slotMap(layerSlot(i));
        [map] if (map) {
            [expected] expected = expected+2;
            [msg,classOf] pool = msg(classOf("NSAutoreleasePool"),"new");
            [whitePtr,kraMatches,members,kraMaskMember,i,white,kraDevice,map] if (!whitePtr ||
                !kraMatches(members,kraMaskMember(i,1),white) ||
                !kraMatches(members,kraMaskMember(i,0),kraDevice(map,1))) {
                [kraRisk,issues] kraRisk(issues,"• 透明度遮罩的原始像素無法完整還原。","• Original transparency mask pixels cannot be reproduced exactly.");
            }
            [msg,pool] msg(pool,"drain");
        }
        [i] i = i+1;
    }
    [profiles] if (!profiles) {
        [kraRisk,issues] kraRisk(issues,"• 文件或圖層使用不同的 ICC 色彩描述檔。","• The document or a layer uses a different ICC color profile.");
    }
    [msg,members,expected] return msg(members,"count")!=expected;
}

// Compare both generated PNGs, including auxiliary chunks. Even a change
// in the system PNG encoder is grounds to keep the original. The previous
// document's vector overlay may still be active until afterOpen runs.
unverified proc kraRenderRisks(issues,members) uses [msg,classOf,snapshot,state,docWidth,docHeight,oraPreview,oraPNG,kraMatches,kraRisk] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [state,snapshot,docWidth,docHeight] var merged = state[9] ? snapshot(state[9],docWidth(),docHeight()) : 0;
    [merged,kraMatches,members,oraPreview] if (!merged || !kraMatches(members,"preview.png",oraPreview(merged))) {
        [kraRisk,issues] kraRisk(issues,"• 縮圖或其附加資料會改變。","• The thumbnail or its metadata would change.");
    }
    [kraMatches,members,oraPNG,merged] if (!kraMatches(members,"mergedimage.png",oraPNG(merged))) {
        [kraRisk,issues] kraRisk(issues,"• 合成圖或其附加資料會改變。","• The composite or its metadata would change.");
    }
    [msg,pool] msg(pool,"drain");
    [] return 1;
}

// Only called for a document already accepted by the external reader.
// Remove all recognized device paths to distinguish extra ZIP members
// from normal Krita filenames and optional mask defaults.
unverified proc kraExternalRisks(issues,members,image,icc) uses [msg,msg1,ns,classOf,oraAttr,oraIs,kraRisk] {
    [kraRisk,issues] kraRisk(issues,"• 外部 Krita 文件的設定與畫布外像素無法保證保留。","• KritaCL cannot guarantee preservation of external Krita settings or pixels outside the canvas.");
    [msg1,classOf,msg,members] var keys = msg1(classOf("NSMutableSet"),"setWithArray:",msg(members,"allKeys"));
    [msg1,keys,ns] msg1(keys,"removeObject:",ns("mimetype"));
    [msg1,keys,ns] msg1(keys,"removeObject:",ns("maindoc.xml"));
    [msg1,keys,ns] msg1(keys,"removeObject:",ns("mergedimage.png"));
    [msg1,keys,ns] msg1(keys,"removeObject:",ns("preview.png"));
    [oraAttr,image] var name = oraAttr(image,"name","");
    [msg1,name,ns] var profile = msg1(name,"stringByAppendingString:",ns("/annotations/icc"));
    [msg1,keys,profile] msg1(keys,"removeObject:",profile);
    [icc,msg1,members,profile] if (!icc || !msg1(msg1(members,"objectForKey:",profile),"isEqualToData:",icc)) {
        [kraRisk,issues] kraRisk(issues,"• 文件使用不同的 ICC 色彩描述檔。","• The document uses a different ICC color profile.");
    }
    [msg1,name,ns] var base = msg1(name,"stringByAppendingString:",ns("/layers/"));
    [msg,image] var node = msg(image,"nextNode");
    [node] while (node) {
        [msg,node] var tag = msg(node,"name");
        [oraIs,tag] var mask = oraIs(tag,"mask");
        [msg,node,mask,oraIs,tag] if (msg(node,"kind")==2 && (mask || oraIs(tag,"layer"))) {
            [oraIs,oraAttr,node] if (!oraIs(oraAttr(node,"locked","0"),"0")) {
                [kraRisk,issues] kraRisk(issues,"• 圖層或遮罩的編輯鎖定會解除。","• Layer or mask editing locks would be removed.");
            }
            [oraIs,oraAttr,node] if (!oraIs(oraAttr(node,"x","0"),"0") || !oraIs(oraAttr(node,"y","0"),"0")) {
                [kraRisk,issues] kraRisk(issues,"• 圖層或遮罩的原始偏移量會遺失。","• Original layer or mask offsets would be lost.");
            }
            [msg1,oraAttr,node] if (msg1(oraAttr(node,"name",""),"lengthOfBytesUsingEncoding:",4)>96) {
                [kraRisk,issues] kraRisk(issues,"• 過長的圖層或群組名稱會截短。","• Long layer or group names would be shortened.");
            }
            [msg,oraAttr,node] var alpha = msg(oraAttr(node,"opacity","255"),"integerValue");
            [alpha] if (((alpha*100+127)/255*255+50)/100!=alpha) {
                [kraRisk,issues] kraRisk(issues,"• 部分不透明度會四捨五入為整數百分比。","• Some opacity values would be rounded to whole percentages.");
            }
            [mask,oraIs,oraAttr,node] if (mask || oraIs(oraAttr(node,"nodetype",""),"paintlayer")) {
                [msg1,base,oraAttr,node] var path = msg1(base,"stringByAppendingString:",oraAttr(node,"filename",""));
                [mask] if (mask) { [msg1,path,ns] path = msg1(path,"stringByAppendingString:",ns(".pixelselection")); }
                else { [msg1,keys,path,ns] msg1(keys,"removeObject:",msg1(path,"stringByAppendingString:",ns(".icc"))); }
                [msg1,keys,path] msg1(keys,"removeObject:",path);
                [msg1,keys,path,ns] msg1(keys,"removeObject:",msg1(path,"stringByAppendingString:",ns(".defaultpixel")));
            }
        }
        [msg,node] node = msg(node,"nextNode");
    }
    [msg,keys] return msg(keys,"count")!=0;
}

unverified proc kraSourceRisks(members) uses [msg,msg1,ns,classOf,tr,kraRisk,kraLayers,kraNativeXML,kraExternalRisks,kraDeviceRisks,kraRenderRisks,kraXML,kraGroupXML,layerCount,folderCount,swapVerifyLayers,kraMatches,abiCall,symbol,gfx] {
    [msg,classOf] var issues = msg(classOf("NSMutableOrderedSet"),"orderedSet");
    [issues,members] if (!issues || !members) { [ns,tr] return ns(tr("• 無法核對 KRA 原檔。","• Could not verify the original KRA.")); }
    [msg1,members,ns] var xml = msg1(members,"objectForKey:",ns("maindoc.xml"));
    [abiCall,symbol,gfx] var icc = abiCall(symbol("CGColorSpaceCopyICCData"),gfx[0],0,0,0,0,0,0);
    [] var extra = 0;
    [kraLayers,xml] if (!kraLayers(xml)) {
        [kraNativeXML,xml] var image = kraNativeXML(xml);
        [image] if (image) { [kraExternalRisks,issues,members,image,icc] extra = kraExternalRisks(issues,members,image,icc); }
        else { [kraRisk,issues] kraRisk(issues,"• 無法核對原始文件設定。","• The original document settings cannot be verified."); }
    } else {
        [kraXML,layerCount] var encoded = kraXML(layerCount(),0);
        [encoded,msg1,xml,folderCount,kraGroupXML] if (!encoded || (!msg1(xml,"isEqualToData:",encoded) &&
            (!folderCount() || !msg1(kraGroupXML(xml),"isEqualToData:",kraGroupXML(encoded))))) {
            [kraRisk,issues] kraRisk(issues,"• 原始文件、群組或圖層設定無法完整還原。","• Original document, group or layer settings cannot be reproduced exactly.");
        }
        [kraMatches,members,msg1,ns] if (!kraMatches(members,"mimetype",msg1(ns("application/x-krita"),"dataUsingEncoding:",4))) {
            [kraRisk,issues] kraRisk(issues,"• 文件的 MIME 類型會改變。","• The document MIME type would change.");
        }
        [swapVerifyLayers] if (!swapVerifyLayers()) {
            [kraRisk,issues] kraRisk(issues,"• 暫存磁碟上的圖層無法驗證。","• Layers on the scratch disk could not be verified.");
        } else {
            [kraDeviceRisks,issues,members,icc] extra = kraDeviceRisks(issues,members,icc);
            [kraRenderRisks,issues,members] kraRenderRisks(issues,members);
        }
    }
    [icc] if (icc) { [abiCall,symbol,icc] abiCall(symbol("CFRelease"),icc,0,0,0,0,0,0); }
    [extra] if (extra) { [kraRisk,issues] kraRisk(issues,"• KRA 封存檔含有額外或不符的檔案項目。","• The KRA archive has extra or unexpected entries."); }
    [msg,issues] if (!msg(issues,"count")) { [] return 0; }
    [msg1,msg,issues,ns] return msg1(msg(issues,"array"),"componentsJoinedByString:",ns("\n"));
}
