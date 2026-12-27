// Shared by both XML writers. A change of direct parent closes every
// branch below the common ancestor, then opens the new path outermost first.
unverified proc folderCommon(a,b) uses [folderParent] {
    [a] while (a) {
        [b] var next = b;
        [next] while (next) {
            [next,a] if (next==a) { [a] return a; }
            [next,folderParent] next = folderParent(next);
        }
        [folderParent,a] a = folderParent(a);
    }
    [] return 0;
}
unverified proc folderNext(parent,id) uses [folderParent] {
    [id,folderParent,parent] while (id && folderParent(id)!=parent) {
        [folderParent,id] id = folderParent(id);
    }
    [id] return id;
}

unverified proc oraTransition(xml,prev,target) uses [folderCommon,folderNext,folderParent,put,appendXMLName,folderMode,oraOperation,folderOpacity,num,folderVisible,folderMask,finish] {
    [folderCommon,prev,target] var common = folderCommon(prev,target);
    [prev,common] while (prev!=common) {
        [put] put("    </stack>\n");
        [folderParent,prev] prev = folderParent(prev);
    }
    [prev,target] while (prev!=target) {
        [prev,folderNext,target] prev = folderNext(prev,target);
        [prev] if (!prev) { [finish] finish(); [] return 0; }
        [put] put("    <stack isolation='isolate' name='");
        [appendXMLName,xml,prev] if (!appendXMLName(xml,-prev)) { [] return 0; }
        [folderMode,oraOperation,prev] var op = oraOperation(folderMode(prev));
        [folderOpacity,prev] var pct = folderOpacity(prev);
        [op,pct] if (op=="" || pct<0 || pct>100) { [finish] finish(); [] return 0; }
        [put] put("' composite-op='");
        [put,op] put(op);
        [put,pct] put(pct==100 ? "' opacity='1." : "' opacity='0.");
        [num,pct] num(pct/10%10);
        [num,pct] num(pct%10);
        [put,folderVisible,prev] put(folderVisible(prev) ? "' visibility='visible'" : "' visibility='hidden'");
        [folderMask,prev] var mask = folderMask(prev);
        [mask] if (mask) {
            [put] put(" kritacl:mask='");
            [num,mask] num(mask);
            [put] put("'");
        }
        [put] put(">\n");
    }
    [] return 1;
}

// Reader staging is independent of the live document. Parent IDs are
// allocated in preorder and must precede their children. Names borrow
// NSStrings from the active XML document until synchronous installation.
// [0] count. Six fields per folder: parent, opacity, mode, visible, mask,
// name. Leaves are indexed in XML order including any paper at the bottom.
// PSD and KRA readers retain bounded scratch rows. For OpenRaster the
// two dynamically growing tables below belong to the current open only.
// The first six fields have the same meaning in both representations.
// ORA also stores each folder's half-open leaf range in document order.
buffer oraTree[2];
buffer xmlFolders[78];
buffer xmlLeaves[14];
unverified proc folderStageReset() uses [xmlFolders,xmlLeaves,oraTree] {
    [oraTree] oraTree[0] = 0;
    [oraTree] oraTree[1] = 0;
    [xmlFolders] xmlFolders[0] = 0;
    [xmlLeaves] xmlLeaves[0] = 0;
    [] return 1;
}
unverified proc folderStageField(id,field) uses [oraTree,xmlFolders,load64,msg] {
    [oraTree] if (!oraTree[0]) { [xmlFolders,id,field] return xmlFolders[6*id+field]; }
    [load64,msg,oraTree,id,field] return load64(msg(oraTree[0],"bytes")+64*(id-1)+8*field);
}
unverified proc folderStageParent(ordinal) uses [oraTree,xmlLeaves,load32,msg] {
    [oraTree] if (!oraTree[1]) { [xmlLeaves,ordinal] return xmlLeaves[ordinal]; }
    [load32,msg,oraTree,ordinal] return load32(msg(oraTree[1],"bytes"),4*(ordinal-1));
}
unverified proc folderStageAdd(parent,pct,mode,visible,mask,name) uses [xmlFolders,xmlLeaves,oraTree,msg1,msg,store64] {
    [xmlFolders] var id = xmlFolders[0]+1;
    [parent,id,pct,mode,visible,mask,name,oraTree] if (parent<0 || parent>=id || pct<0 || pct>100 ||
        mode<0 || mode>11 || visible<0 || visible>1 || mask<0 || !name ||
        (!oraTree[0] && (id>12 || mask>12))) { [] return 0; }
    [xmlFolders,id] xmlFolders[0] = id;
    [oraTree] if (oraTree[0]) {
        [msg1,oraTree,id] msg1(oraTree[0],"setLength:",id*64);
        [msg,oraTree] var rows = msg(oraTree[0],"mutableBytes");
        [rows] if (!rows) { [] return 0; }
        [rows,id] var row = rows+(id-1)*64;
        [store64,row,parent] store64(row,parent);
        [store64,row,pct] store64(row+8,pct);
        [store64,row,mode] store64(row+16,mode);
        [store64,row,visible] store64(row+24,visible);
        [store64,row,mask] store64(row+32,mask);
        [store64,row,name] store64(row+40,name);
        [store64,row,xmlLeaves] store64(row+48,xmlLeaves[0]);
        [id] return id;
    }
    [xmlFolders,id,parent] xmlFolders[id*6] = parent;
    [xmlFolders,id,pct] xmlFolders[id*6+1] = pct;
    [xmlFolders,id,mode] xmlFolders[id*6+2] = mode;
    [xmlFolders,id,visible] xmlFolders[id*6+3] = visible;
    [xmlFolders,id,mask] xmlFolders[id*6+4] = mask;
    [xmlFolders,id,name] xmlFolders[id*6+5] = name;
    [id] return id;
}
unverified proc folderStageLeaf(parent) uses [xmlFolders,xmlLeaves,oraTree,msg1,msg,store32] {
    [xmlFolders,xmlLeaves,parent,oraTree] if (parent<0 || parent>xmlFolders[0] ||
        xmlLeaves[0]>=(oraTree[1] ? 65534 : 13)) { [] return 0; }
    [xmlLeaves] xmlLeaves[0] = xmlLeaves[0]+1;
    [oraTree] if (oraTree[1]) {
        [msg1,oraTree,xmlLeaves] msg1(oraTree[1],"setLength:",xmlLeaves[0]*4);
        [msg,oraTree] var rows = msg(oraTree[1],"mutableBytes");
        [rows] if (!rows) { [] return 0; }
        [store32,rows,xmlLeaves,parent] store32(rows,4*(xmlLeaves[0]-1),parent);
        [] return 1;
    }
    [xmlLeaves,parent] xmlLeaves[xmlLeaves[0]] = parent;
    [] return 1;
}
unverified proc folderStageCheck(count,paperFlag) uses [xmlFolders,xmlLeaves,oraTree,folderStageParent,folderStageField] {
    [xmlLeaves,count,paperFlag,oraTree,folderStageParent] if (count<1 || (!oraTree[0] && count>12) ||
        xmlLeaves[0]!=count+paperFlag || (paperFlag && folderStageParent(count+1))) { [] return 0; }
    [] var id = 1;
    [oraTree] if (oraTree[0]) {
        // Source indices run bottom-up and are one-based. Reject empty
        // groups or a group sourcing its own descendant in one pass.
        [id,xmlFolders] while (id<=xmlFolders[0]) {
            [folderStageField,id] var link = folderStageField(id,4);
            [folderStageField,id] var first = folderStageField(id,6);
            [folderStageField,id] var end = folderStageField(id,7);
            [link,count,first,end] if (first>=end || end>count || link>count ||
                (link && count-link>=first && count-link<end)) { [] return 0; }
            [id] id = id+1;
        }
        [] return 1;
    }
    [id,xmlFolders] while (id<=xmlFolders[0]) {
        [xmlFolders,id] var mask = xmlFolders[6*id+4];
        [mask,count] if (mask>count) { [] return 0; }
        [] var members = 0;
        [] var i = 0;
        [i,count] while (i<count) {
            [xmlLeaves,count,i] var ancestor = xmlLeaves[count-i];
            [ancestor,id] while (ancestor>id) { [xmlFolders,ancestor] ancestor = xmlFolders[6*ancestor]; }
            [ancestor,id] if (ancestor==id) {
                [mask,i] if (mask==i+1) { [] return 0; }
                [members] members = members+1;
            }
            [i] i = i+1;
        }
        [members] if (!members) { [] return 0; }
        [id] id = id+1;
    }
    [] return 1;
}
unverified proc folderStageCommit(count) uses [xmlFolders,folderStageParent,folderStageField,folderInstall,folderConnect] {
    [] var id = 1;
    [id,xmlFolders] while (id<=xmlFolders[0]) {
        [folderInstall,id,folderStageField] folderInstall(id,folderStageField(id,0),folderStageField(id,1),
            folderStageField(id,2),folderStageField(id,3),folderStageField(id,4),folderStageField(id,5));
        [id] id = id+1;
    }
    [] var i = 0;
    [i,count] while (i<count) {
        [folderStageParent,count,i] var parent = folderStageParent(count-i);
        [parent] if (parent) { [folderConnect,i,parent] folderConnect(i,parent); }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc oraFolderNode(node,parent) uses [oraOpacity,oraIs,oraAttr,oraLayerIndex,oraMode,folderStageAdd] {
    // ORA 0.0.6 defaults to isolation. Do not approximate a passthrough
    // stack or turn unknown group effects and offsets into regular paint.
    [oraIs,oraAttr,node] if (!oraIs(oraAttr(node,"isolation","isolate"),"isolate") ||
        !oraIs(oraAttr(node,"edit-locked","false"),"false") ||
        !oraIs(oraAttr(node,"x","0"),"0") || !oraIs(oraAttr(node,"y","0"),"0") ||
        !oraIs(oraAttr(node,"src",""),"")) { [] return 0; }
    [oraAttr,node] var visible = oraAttr(node,"visibility","visible");
    [oraIs,visible] if (!oraIs(visible,"visible") && !oraIs(visible,"hidden")) { [] return 0; }
    [oraOpacity,node] var pct = oraOpacity(node);
    [oraLayerIndex,oraAttr,node] var mask = oraLayerIndex(oraAttr(node,"kritacl:mask","0"));
    [folderStageAdd,parent,pct,oraMode,node,oraIs,visible,mask,oraAttr] return folderStageAdd(parent,pct,
        oraMode(node),oraIs(visible,"visible"),mask,oraAttr(node,"name",""));
}

// On some macOS versions NSXMLElement.copy treats the local name "mask"
// as a suffix match for "opacity-mask", dropping one when both occur on
// the same leaf. If copying lost an attribute, rebuild them in reverse
// order. Reject an incomplete copy before any layer can be installed.
unverified proc oraCopyLeaf(node) uses [msg,msg1,classOf] {
    [msg,node] var copy = msg(msg(node,"copy"),"autorelease");
    [msg,node] var attrs = msg(node,"attributes");
    [msg,attrs] var count = msg(attrs,"count");
    [msg,copy,count] if (msg(msg(copy,"attributes"),"count")==count) { [copy] return copy; }
    [msg,classOf] var fields = msg(classOf("NSMutableArray"),"array");
    [count] var i = count;
    [i] while (i) {
        [i] i = i-1;
        [msg,msg1,attrs,i] var attr = msg(msg(msg1(attrs,"objectAtIndex:",i),"copy"),"autorelease");
        [attr] if (!attr) { [] return 0; }
        [msg1,fields,attr] msg1(fields,"addObject:",attr);
    }
    [msg1,copy,fields] msg1(copy,"setAttributes:",fields);
    [msg,copy,count] return msg(msg(copy,"attributes"),"count")==count ? copy : 0;
}

// A bounded depth-first walk produces a flat XML view for the existing
// decoding, paper verification, layer naming and 16-bit source checks.
// Preserve the original XML even if a later raster or SVG fails validation.
// The stack follows nesting depth, independent of sibling count.
buffer oraBranches[258];
unverified proc oraFlatRoot(root) uses [oraCopyLeaf,oraAdjustRef,oraMaskRef,folderStageReset,oraBranches,msg,msg1,classOf,oraIs,oraFolderNode,folderStageLeaf,xmlFolders,xmlLeaves,oraTree,folderStageField,store64,oraSourceRef] {
    [folderStageReset] folderStageReset();
    [oraTree,msg,classOf] oraTree[0] = msg(classOf("NSMutableData"),"data");
    [oraTree,msg,classOf] oraTree[1] = msg(classOf("NSMutableData"),"data");
    [oraTree] if (!oraTree[0] || !oraTree[1]) { [] return 0; }
    [oraMaskRef,root,oraAdjustRef,oraSourceRef] if (oraMaskRef(root) || oraAdjustRef(root,0) || oraSourceRef(root,0)) { [] return 0; }
    [msg1,root] var stack = msg1(root,"childAtIndex:",0);
    [msg,stack,oraIs] if (!oraIs(msg(stack,"name"),"stack") || !msg(stack,"childCount")) { [] return 0; }
    [msg,classOf] var leaves = msg(classOf("NSMutableArray"),"array");
    [oraBranches,stack] oraBranches[0] = stack;
    [oraBranches] oraBranches[1] = 0;
    [] var id = 0;
    [] var depth = 0;
    [depth] while (depth>=0) {
        [oraBranches,depth] var branch = oraBranches[2*depth];
        [oraBranches,depth] var at = oraBranches[2*depth+1];
        [msg,branch] var length = msg(branch,"childCount");
        [length,oraMaskRef,branch,oraAdjustRef,oraSourceRef] if (length<1 || oraMaskRef(branch) || oraSourceRef(branch,0) || oraSourceRef(branch,1) ||
            oraAdjustRef(branch,0) || oraAdjustRef(branch,1)) { [] return 0; }
        [at,length] if (at==length) {
            [id] if (id) {
                [store64,msg,oraTree,id,xmlLeaves] store64(msg(oraTree[0],"mutableBytes")+64*(id-1)+56,xmlLeaves[0]);
                [folderStageField,id] id = folderStageField(id,0);
            }
            [depth] depth = depth-1;
        } else {
            [oraBranches,depth,at] oraBranches[2*depth+1] = at+1;
            [msg1,branch,at] var node = msg1(branch,"childAtIndex:",at);
            [msg,node] if (msg(node,"kind")!=2) { [] return 0; }
            [oraIs,msg,node] if (oraIs(msg(node,"name"),"stack")) {
                [oraFolderNode,node,id] id = oraFolderNode(node,id);
                [id] if (!id) { [] return 0; }
                [depth] if (depth>=128) { [] return 0; }
                [depth] depth = depth+1;
                [oraBranches,depth,node] oraBranches[2*depth] = node;
                [oraBranches,depth] oraBranches[2*depth+1] = 0;
            } else {
                [oraIs,msg,node,folderStageLeaf,id] if (!oraIs(msg(node,"name"),"layer") ||
                    msg(node,"childCount") || !folderStageLeaf(id)) { [] return 0; }
                [oraCopyLeaf,node] var leaf = oraCopyLeaf(node);
                [leaf] if (!leaf) { [] return 0; }
                [msg1,leaves,leaf] msg1(leaves,"addObject:",leaf);
            }
        }
    }
    [xmlFolders] if (!xmlFolders[0]) { [root] return root; }
    [msg,root] var flat = msg(msg(root,"copy"),"autorelease");
    [msg1,flat,leaves] msg1(msg1(flat,"childAtIndex:",0),"setChildren:",leaves);
    [flat] return flat;
}
