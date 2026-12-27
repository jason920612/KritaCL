// The XML traverser stages direct mask children of the root and each
// folder. Borrow these arrays only for the current synchronous import.
// Paint masks instead live in a <masks> element under their paint node.
buffer kraBranchMasks[13];

unverified proc kraBranchBegin(id) uses [kraBranchMasks,msg,classOf] {
    [id] if (id<0 || id>12) { [] return 0; }
    [kraBranchMasks,id,msg,classOf] kraBranchMasks[id] = msg(classOf("NSMutableArray"),"array");
    [kraBranchMasks,id] return kraBranchMasks[id];
}

unverified proc kraMaskSupported(mask,isSelection) uses [msg,oraIs,oraMaskRef,oraAttr,oraNumber] {
    [msg,mask,oraIs,oraMaskRef,oraAttr,isSelection] if (msg(mask,"kind")!=2 || !oraIs(msg(mask,"name"),"mask") ||
        msg(mask,"childCount") || oraMaskRef(mask) ||
        !oraIs(oraAttr(mask,"nodetype",""),isSelection ? "selectionmask" : "transparencymask") ||
        !oraIs(oraAttr(mask,"keyframes",""),"") || !oraIs(oraAttr(mask,"intimeline","0"),"0") ||
        !oraIs(oraAttr(mask,"layerstyle",""),"") || !oraIs(oraAttr(mask,"opacity","255"),"255") ||
        !oraIs(oraAttr(mask,"compositeop","normal"),"normal")) { [] return 0; }
    [oraNumber,oraAttr,mask] var off = oraNumber(oraAttr(mask,"kritacl:disabled","0"),0);
    [isSelection] if (!isSelection) { [off] return off==0; }
    [off,oraIs,oraAttr,mask] return off>=0 && off<=1 && oraIs(oraAttr(mask,"visible",""),"0") &&
        oraIs(oraAttr(mask,"active","0"),"0");
}

// 25 slots of pending lists, the total number of decoded mask planes,
// and one scratch slot for the device loader. Old single attachments
// travel through the existing stage to keep their exact representation.
unverified proc kraStageList(items,row,members,base,seen,stage,table) uses [msg,load64,docWidth,docHeight,store64,msg1,kraMaskSupported,oraNumber,oraAttr,oraIs,kraStageOneMask,matteMake,kraMaskIndex,matteFill,fitLayerName,cleanLayerName,ns] {
    [msg,items] var n = msg(items,"count");
    [n] if (!n) { [] return 1; }
    [load64,table,n] var total = load64(table+200)+n;
    [total,docWidth,docHeight] if (total>256 || total*docWidth()*docHeight()>503316480) { [] return 0; }
    [store64,table,total] store64(table+200,total);
    [] var current = -1;
    [] var i = 0;
    [i,n] while (i<n) {
        [msg1,items,n,i] var item = msg1(items,"objectAtIndex:",n-1-i);
        [kraMaskSupported,item,row] if (!kraMaskSupported(item,row==24)) { [] return 0; }
        [oraNumber,oraAttr,item] var chosen = oraNumber(oraAttr(item,"kritacl:current","0"),0);
        [chosen,current] if (chosen<0 || chosen>1 || (chosen && current>=0)) { [] return 0; }
        [chosen] if (chosen) { [i] current = i; }
        [i] i = i+1;
    }
    [msg1,items] var first = msg1(items,"objectAtIndex:",0);
    [row,n,current,oraIs,oraAttr,first] if (row<12 && n==1 && current<0 && oraIs(oraAttr(first,"name","透明度遮罩"),"透明度遮罩")) {
        [kraStageOneMask,first,base,members,seen,stage,row] return kraStageOneMask(first,base,members,seen,stage+16*row,row);
    }
    [matteMake,n,current] var list = matteMake(n,current<0 ? n-1 : current);
    [list] if (!list) { [] return 0; }
    [store64,table,row,list] store64(table+8*row,list);
    [table] var scratch = table+208;
    [] i = 0;
    [i,n] while (i<n) {
        [msg1,items,n,i] var mask = msg1(items,"objectAtIndex:",n-1-i);
        [kraMaskIndex,row,i] var id = kraMaskIndex(row,i,1);
        [kraStageOneMask,mask,base,members,seen,scratch,id] if (!kraStageOneMask(mask,base,members,seen,scratch,id)) { [] return 0; }
        [row,oraNumber,oraAttr,mask,load64,scratch] var enabled = row==24 ? !oraNumber(oraAttr(mask,"kritacl:disabled","0"),0) : !load64(scratch+8);
        [oraAttr,mask] var title = oraAttr(mask,"name","");
        [base] if (base) {
            // External names follow the layer import policy. An empty
            // display name is valid in Krita. Its file stays protected.
            [fitLayerName,cleanLayerName,title] title = fitLayerName(cleanLayerName(title));
            [msg,title] if (!msg(title,"length")) { [ns,row] title = ns(row==24 ? "選區" : "透明度遮罩"); }
        }
        [matteFill,list,i,title,enabled,load64,scratch] if (!matteFill(list,i,title,enabled,load64(scratch))) { [] return 0; }
        [store64,scratch] store64(scratch,0);
        [i] i = i+1;
    }
    [] return 1;
}

// Nothing is installed before the final device, tree and layer validation.
// Folder IDs were assigned by folderStageAdd in XML preorder.
unverified proc kraFinishLists(table,ok,transparent) uses [load64,layerSlot,matteInstall,matteDiscard,memFree,setPaperTransparent] {
    [] var row = 0;
    [] var installed = 0;
    [row] while (row<25) {
        [load64,table,row] var list = load64(table+8*row);
        [list] if (list) {
            [ok] if (ok) {
                [row,layerSlot] var owner = row<12 ? layerSlot(row) : row==24 ? -1000000 : 11-row;
                [matteInstall,owner,list] matteInstall(owner,list);
                [] installed = 1;
            } else { [matteDiscard,list] matteDiscard(list); }
        }
        [row] row = row+1;
    }
    [memFree,load64,table] memFree(load64(table+208));
    [memFree,table] memFree(table);
    [installed] if (installed) { [setPaperTransparent,transparent] setPaperTransparent(transparent); }
    [ok] return ok;
}
