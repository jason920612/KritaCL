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
buffer xmlFolders[78];
buffer xmlLeaves[14];
unverified proc folderStageReset() uses [xmlFolders,xmlLeaves] {
    [xmlFolders] xmlFolders[0] = 0;
    [xmlLeaves] xmlLeaves[0] = 0;
    [] return 1;
}
unverified proc folderStageAdd(parent,pct,mode,visible,mask,name) uses [xmlFolders] {
    [xmlFolders] var id = xmlFolders[0]+1;
    [parent,id,pct,mode,visible,mask,name] if (id>12 || parent<0 || parent>=id || pct<0 || pct>100 ||
        mode<0 || mode>11 || visible<0 || visible>1 || mask<0 || mask>12 || !name) { [] return 0; }
    [xmlFolders,id] xmlFolders[0] = id;
    [xmlFolders,id,parent] xmlFolders[id*6] = parent;
    [xmlFolders,id,pct] xmlFolders[id*6+1] = pct;
    [xmlFolders,id,mode] xmlFolders[id*6+2] = mode;
    [xmlFolders,id,visible] xmlFolders[id*6+3] = visible;
    [xmlFolders,id,mask] xmlFolders[id*6+4] = mask;
    [xmlFolders,id,name] xmlFolders[id*6+5] = name;
    [id] return id;
}
unverified proc folderStageLeaf(parent) uses [xmlFolders,xmlLeaves] {
    [xmlFolders,xmlLeaves,parent] if (parent<0 || parent>xmlFolders[0] || xmlLeaves[0]>=13) { [] return 0; }
    [xmlLeaves] xmlLeaves[0] = xmlLeaves[0]+1;
    [xmlLeaves,parent] xmlLeaves[xmlLeaves[0]] = parent;
    [] return 1;
}
unverified proc folderStageCheck(count,paperFlag) uses [xmlFolders,xmlLeaves] {
    [xmlLeaves,count,paperFlag] if (count<1 || count>12 || xmlLeaves[0]!=count+paperFlag ||
        (paperFlag && xmlLeaves[count+1])) { [] return 0; }
    [] var id = 1;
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
unverified proc folderStageCommit(count) uses [xmlFolders,xmlLeaves,folderInstall,folderConnect] {
    [] var id = 1;
    [id,xmlFolders] while (id<=xmlFolders[0]) {
        [id] var pos = id*6;
        [folderInstall,id,xmlFolders,pos] folderInstall(id,xmlFolders[pos],xmlFolders[pos+1],
            xmlFolders[pos+2],xmlFolders[pos+3],xmlFolders[pos+4],xmlFolders[pos+5]);
        [id] id = id+1;
    }
    [] var i = 0;
    [i,count] while (i<count) {
        [xmlLeaves,count,i] var parent = xmlLeaves[count-i];
        [parent] if (parent) { [folderConnect,i,parent] folderConnect(i,parent); }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc oraFolderNode(node,parent) uses [oraOpacity,oraIs,oraAttr,oraNumber,oraMode,folderStageAdd] {
    // ORA 0.0.6 defaults to isolation. Do not approximate a passthrough
    // stack or turn unknown group effects and offsets into regular paint.
    [oraIs,oraAttr,node] if (!oraIs(oraAttr(node,"isolation","isolate"),"isolate") ||
        !oraIs(oraAttr(node,"edit-locked","false"),"false") ||
        !oraIs(oraAttr(node,"x","0"),"0") || !oraIs(oraAttr(node,"y","0"),"0") ||
        !oraIs(oraAttr(node,"src",""),"")) { [] return 0; }
    [oraAttr,node] var visible = oraAttr(node,"visibility","visible");
    [oraIs,visible] if (!oraIs(visible,"visible") && !oraIs(visible,"hidden")) { [] return 0; }
    [oraOpacity,node] var pct = oraOpacity(node);
    [oraNumber,oraAttr,node] var mask = oraNumber(oraAttr(node,"kritacl:mask","0"),0);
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
buffer oraBranches[26];
unverified proc oraFlatRoot(root) uses [oraCopyLeaf,oraAdjustRef,oraMaskRef,folderStageReset,oraBranches,msg,msg1,classOf,oraIs,oraFolderNode,folderStageLeaf,xmlFolders] {
    [folderStageReset] folderStageReset();
    [oraMaskRef,root,oraAdjustRef] if (oraMaskRef(root) || oraAdjustRef(root,0)) { [] return 0; }
    [msg1,root] var stack = msg1(root,"childAtIndex:",0);
    [msg,stack,oraIs] if (!oraIs(msg(stack,"name"),"stack") || !msg(stack,"childCount")) { [] return 0; }
    [msg,classOf] var leaves = msg(classOf("NSMutableArray"),"array");
    [oraBranches,stack] oraBranches[0] = stack;
    [oraBranches] oraBranches[1] = 0;
    [] var id = 0;
    [id] while (id>=0) {
        [oraBranches,id] var branch = oraBranches[2*id];
        [oraBranches,id] var at = oraBranches[2*id+1];
        [msg,branch] var length = msg(branch,"childCount");
        [length,oraMaskRef,branch,oraAdjustRef] if (length<1 || length>13 || oraMaskRef(branch) ||
            oraAdjustRef(branch,0) || oraAdjustRef(branch,1)) { [] return 0; }
        [at,length] if (at==length) {
            [xmlFolders,id] id = id ? xmlFolders[6*id] : -1;
        } else {
            [oraBranches,id,at] oraBranches[2*id+1] = at+1;
            [msg1,branch,at] var node = msg1(branch,"childAtIndex:",at);
            [msg,node] if (msg(node,"kind")!=2) { [] return 0; }
            [oraIs,msg,node] if (oraIs(msg(node,"name"),"stack")) {
                [oraFolderNode,node,id] id = oraFolderNode(node,id);
                [id] if (!id) { [] return 0; }
                [oraBranches,id,node] oraBranches[2*id] = node;
                [oraBranches,id] oraBranches[2*id+1] = 0;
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
