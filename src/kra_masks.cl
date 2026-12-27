// Paint layers may own one raster transparency mask. Parse every child
// explicitly so that an unsupported filter, vector selection or additional
// mask cannot silently disappear when opening an editable document.
unverified proc kraMaskChild(layer) uses [msg,msg1,oraMaskRef,oraIs,oraAttr] {
    [msg,layer,oraMaskRef] if (msg(layer,"childCount")!=1 || oraMaskRef(layer)) { [] return 0; }
    [msg1,layer] var box = msg1(layer,"childAtIndex:",0);
    [msg,box,oraIs] if (msg(box,"kind")!=2 || !oraIs(msg(box,"name"),"masks") ||
        msg(msg(box,"attributes"),"count") || msg(box,"childCount")!=1) { [] return 0; }
    [msg1,box] var mask = msg1(box,"childAtIndex:",0);
    [msg,mask,oraIs,oraAttr,oraMaskRef] if (msg(mask,"kind")!=2 || !oraIs(msg(mask,"name"),"mask") ||
        msg(mask,"childCount") || oraMaskRef(mask) || !oraIs(oraAttr(mask,"nodetype",""),"transparencymask") ||
        !oraIs(oraAttr(mask,"keyframes",""),"") || !oraIs(oraAttr(mask,"intimeline","0"),"0") ||
        !oraIs(oraAttr(mask,"layerstyle",""),"") || !oraIs(oraAttr(mask,"opacity","255"),"255") ||
        !oraIs(oraAttr(mask,"compositeop","normal"),"normal")) { [] return 0; }
    [mask] return mask;
}

// The mask has its own device offset. Krita renumbers files during a
// save, so external files are resolved by XML, never by layer position.
unverified proc kraStageOneMask(mask,base,members,seen,slot,i) uses [oraAttr,oraNumber,kraNativeOffset,msg,msg1,ns,oraIs,kraMaskMember,memAlloc,docWidth,docHeight,store64,kraMaskPixels] {
    [oraAttr,mask] var file = oraAttr(mask,"filename","");
    [msg1,file,ns,msg,oraNumber] if (!msg1(file,"hasPrefix:",ns("mask")) || msg(file,"length")>12 ||
        oraNumber(msg1(file,"substringFromIndex:",4),0)<0) { [] return 0; }
    [oraNumber,oraAttr,mask] var visible = oraNumber(oraAttr(mask,"visible",""),0);
    [kraNativeOffset,oraAttr,mask] var left = kraNativeOffset(oraAttr(mask,"x","0"));
    [kraNativeOffset,oraAttr,mask] var top = kraNativeOffset(oraAttr(mask,"y","0"));
    [visible,left,top] if (visible<0 || visible>1 || left==9999 || top==9999) { [] return 0; }
    [msg1,base,ns,file] var path = msg1(base ? base : ns("KritaCL/layers/"),"stringByAppendingString:",file);
    [msg1,path,ns] var key = msg1(path,"stringByAppendingString:",ns(".pixelselection"));
    [msg1,seen,key] if (msg1(seen,"containsObject:",key)) { [] return 0; }
    [msg1,key,ns] var fallback = msg1(key,"stringByAppendingString:",ns(".defaultpixel"));
    [msg1,members,key] var data = msg1(members,"objectForKey:",key);
    [msg1,members,fallback] var defaults = msg1(members,"objectForKey:",fallback);
    [data,base,defaults,oraIs,key,kraMaskMember,i,left,top] if (!data ||
        (!base && (!defaults || !oraIs(key,kraMaskMember(i,0)) || left || top))) { [] return 0; }
    [msg1,seen,key] msg1(seen,"addObject:",key);
    [defaults] if (defaults) { [msg1,seen,fallback] msg1(seen,"addObject:",fallback); }
    [memAlloc,docWidth,docHeight] var dst = memAlloc(docWidth()*docHeight()+4);
    [dst] if (!dst) { [] return 0; }
    [store64,slot,dst] store64(slot,dst);
    [store64,slot,visible] store64(slot+8,1-visible);
    [kraMaskPixels,data,defaults,left,top,dst,docWidth,docHeight] return
        kraMaskPixels(data,defaults,left,top,dst,docWidth(),docHeight());
}

unverified proc kraStageMasks(stack,count,members,base,stage) uses [msg,classOf,msg1,kraMaskChild,kraStageOneMask,oraMaskMembers,ns,kraPaperDevice] {
    [msg,classOf] var seen = msg(classOf("NSMutableSet"),"set");
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,stack,count,i] var layer = msg1(stack,"childAtIndex:",count-1-i);
        [msg,layer] if (msg(layer,"childCount")) {
            [kraMaskChild,layer] var mask = kraMaskChild(layer);
            [mask,kraStageOneMask,base,members,seen,stage,i] if (!mask ||
                !kraStageOneMask(mask,base,members,seen,stage+i*16,i)) { [] return 0; }
        }
        [i] i = i+1;
    }
    [base] if (!base) {
        [oraMaskMembers,members] var old = oraMaskMembers(members);
        [old,msg,seen,members,count,kraPaperDevice,stack] return !(old && msg(seen,"count")) &&
            msg(members,"count")==5+3*(count+kraPaperDevice(stack))+old+msg(seen,"count");
    }
    // A shape selection takes precedence over a pixel selection in Krita.
    // Refuse either an unrepresented shape or an orphan raster attachment.
    [msg,members] var keys = msg(members,"allKeys");
    [msg,keys] i = msg(keys,"count");
    [i] while (i>0) {
        [i] i = i-1;
        [msg1,keys,i] var path = msg1(keys,"objectAtIndex:",i);
        [msg1,path,ns,seen] if (msg1(path,"containsString:",ns(".shapeselection/")) ||
            ((msg1(path,"hasSuffix:",ns(".pixelselection")) || msg1(path,"hasSuffix:",ns(".pixelselection.defaultpixel"))) &&
            !msg1(seen,"containsObject:",path))) { [] return 0; }
    }
    [] return 1;
}

// base == 0 identifies KritaCL archives, including the older KCM1 format.
unverified proc kraCommitMasks(stack,count,active,pixels,records,transparent,members,base) uses [memAlloc,oraMaskStage,kraStageMasks,commitMaskedStack] {
    [memAlloc,count] var stage = memAlloc(count*16);
    [stage] if (!stage) { [] return 0; }
    [base,oraMaskStage,stack,count,pixels,members,stage,kraStageMasks] var ok =
        (base || oraMaskStage(stack,count,pixels,members,1,stage)) &&
        kraStageMasks(stack,count,members,base,stage);
    [commitMaskedStack,stack,count,active,pixels,records,transparent,stage,ok] return
        commitMaskedStack(stack,count,active,pixels,records,transparent,stage,ok);
}
