// Live adjustment layers occupy an ordinary, empty paint device. Keeping
// the source layers untouched allows ORA editors to access the originals.
// Only the merged image and thumbnail contain the composited appearance.
// Each adjustment has four decimal fields, including unused zeroes.
// The root count makes missing or orphaned descriptors detectable.
unverified proc oraAdjustBlank(ptr) uses [load32,abiCall,symbol,docBytes] {
    [ptr,load32,abiCall,symbol,docBytes] return ptr && !load32(ptr,0) &&
        !abiCall(symbol("memcmp"),ptr,ptr+4,docBytes()-4,0,0,0,0);
}
unverified proc oraAdjustRoot(total) uses [layerCapacity,celHold,stackInfo,layerSlot,layerRead,oraAdjustBlank,adjustValid,layerLock,layerMask,folderMask,put,num,slotFilter,slotFirst,slotSecond,slotThird] {
    [] var seen = 0;
    [] var i = 0;
    [i,total] while (i<total) {
        [layerSlot,i] var p = layerSlot(i);
        [p,layerCapacity] if (p<0 || p>=layerCapacity()) { [] return 0; }
        [p,slotFilter] var kind = slotFilter(p);
        [kind] if (kind) {
            [adjustValid,kind,stackInfo,p,layerLock,i,celHold,oraAdjustBlank,layerRead,slotFirst,slotSecond,slotThird] if (
                !adjustValid(kind,slotFirst(p),slotSecond(p),slotThird(p)) ||
                stackInfo[2]==p+1 || layerLock(i) || celHold(i)!=1 || !oraAdjustBlank(layerRead(i))) { [] return 0; }
            [seen] seen = seen+1;
        }
        [i] i = i+1;
    }
    [seen,stackInfo] if (seen!=stackInfo[8]) { [] return 0; }
    [seen] if (seen) {
        [] i = 0;
        [i,layerCapacity] while (i<layerCapacity()) {
            [i,total,layerMask] var link = i<total ? layerMask(i) : 0;
            [folderMask,i] var group = folderMask(i+1);
            [link,total,group,layerSlot,slotFilter] if (link>total || group>total ||
                (link && slotFilter(layerSlot(link-1))) ||
                (group && slotFilter(layerSlot(group-1)))) { [] return 0; }
            [i] i = i+1;
        }
        [put] put(" kritacl:adjustments='");
        [num,seen] num(seen);
        [put] put("'");
    }
    [] return 1;
}
unverified proc oraAdjustAttribute(i) uses [layerSlot,put,num,slotFilter,slotFirst,slotSecond,slotThird] {
    [layerSlot,i] var p = layerSlot(i);
    [p,slotFilter] if (!slotFilter(p)) { [] return 0; }
    [put] put(" kritacl:adjustment='");
    [num,p,slotFilter] num(slotFilter(p));
    [put] put(",");
    [num,p,slotFirst] num(slotFirst(p));
    [put] put(",");
    [num,p,slotSecond] num(slotSecond(p));
    [put] put(",");
    [num,p,slotThird] num(slotThird(p));
    [put] put("'");
    [] return 1;
}

// Four 32-bit values per layer, immediately following the layer metadata.
// The decoder owns this table up to the atomic document replacement.
unverified proc oraAdjustRef(node,root) uses [msg1,ns] {
    [msg1,node,ns,root] return msg1(node,"attributeForName:",ns(root ? "kritacl:adjustments" : "kritacl:adjustment"));
}
unverified proc oraAdjustText(attr) uses [oraIs,msg] {
    [oraIs,msg,attr] return oraIs(msg(attr,"URI"),"urn:kritacl:document:1") ? msg(attr,"stringValue") : 0;
}
// oraNumber is capped at the maximum canvas side. Duotone colors need up to eight digits.
// Keep a single canonical spelling for each integer, including zero.
unverified proc oraAdjustNumber(s) uses [msg,msg1] {
    [msg,s] var n = msg(s,"length");
    [n,msg1,s] if (n<1 || n>8 || (n>1 && msg1(s,"characterAtIndex:",0)==48)) { [] return -1; }
    [] var value = 0;
    [] var i = 0;
    [i,n] while (i<n) {
        [msg1,s,i] var digit = msg1(s,"characterAtIndex:",i)-48;
        [digit] if (digit<0 || digit>9) { [] return -1; }
        [value,digit] value = value*10+digit;
        [i] i = i+1;
    }
    [value] return value;
}
unverified proc oraAdjustParse(s,base) uses [msg,msg1,ns,oraAdjustNumber,store32,load32,adjustValid] {
    [s,msg] if (!s || msg(s,"length")>28) { [] return 0; }
    [msg1,s,ns] var fields = msg1(s,"componentsSeparatedByString:",ns(","));
    [msg,fields] if (msg(fields,"count")!=4) { [] return 0; }
    [] var j = 0;
    [j] while (j<4) {
        [oraAdjustNumber,msg1,fields,j] var value = oraAdjustNumber(msg1(fields,"objectAtIndex:",j));
        [value] if (value<0) { [] return 0; }
        [store32,base,j,value] store32(base,j*4,value);
        [j] j = j+1;
    }
    [adjustValid,load32,base] return adjustValid(load32(base,0),load32(base,4),load32(base,8),load32(base,12));
}
unverified proc oraAdjustStage(root,stack,count,members,metadata) uses [oraAdjustRef,oraAdjustText,oraAdjustNumber,folderStageField,oraLayerIndex,oraAttr,msg,msg1,oraIs,oraPath,oraAdjustParse,load32,oraDimension,docWidth,docHeight,xmlFolders] {
    [oraAdjustRef,root] var marker = oraAdjustRef(root,1);
    [marker,oraAdjustNumber,oraAdjustText] var expected = marker ? oraAdjustNumber(oraAdjustText(marker)) : 0;
    [marker,expected,count,msg,stack] if (marker && (expected<1 || expected>count || msg(stack,"childCount")!=count+1)) { [] return 0; }
    [metadata,count] var pending = metadata+16*count;
    [oraLayerIndex,oraAttr,root] var deep = oraLayerIndex(oraAttr(root,"kritacl:rgba16","0"));
    [] var seen = 0;
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,stack,count,i] var node = msg1(stack,"childAtIndex:",count-1-i);
        [oraAdjustRef,node] if (oraAdjustRef(node,1)) { [] return 0; }
        [oraAdjustRef,node] var attr = oraAdjustRef(node,0);
        [oraAttr,node] var path = oraAttr(node,"src","");
        [expected,oraIs,path,oraPath,i] if (expected && !oraIs(path,oraPath(i))) { [] return 0; }
        [attr] if (attr) {
            [seen,expected,deep,i,load32,metadata,oraIs,oraAttr,node,oraAdjustParse,oraAdjustText,attr,pending] if (
                seen>=expected || deep==i+1 || load32(metadata,i*16+12)%2 ||
                !oraIs(oraAttr(node,"kritacl:hold","1"),"1") ||
                !oraIs(oraAttr(node,"x","0"),"0") || !oraIs(oraAttr(node,"y","0"),"0") ||
                !oraAdjustParse(oraAdjustText(attr),pending+16*i)) { [] return 0; }
            // Full PNG decoding follows this metadata pass.
            [msg1,members,path] var data = msg1(members,"objectForKey:",path);
            [msg,data] var png = msg(data,"bytes");
            [png,msg,data,oraDimension,load32,docWidth,docHeight] if (!png || msg(data,"length")<24 ||
                oraDimension(load32(png,16))!=docWidth() || oraDimension(load32(png,20))!=docHeight()) { [] return 0; }
            [seen] seen = seen+1;
        }
        [i] i = i+1;
    }
    [expected,seen] if (seen!=expected) { [] return 0; }
    [seen] if (!seen) { [] return 1; }
    // Every alpha source must be a paint layer, even in a hidden group.
    [] i = 0;
    [i,count,xmlFolders] while (i<count || i<xmlFolders[0]) {
        [i,count,load32,metadata] var link = i<count ? load32(metadata,i*16+12)/8 : 0;
        [i,xmlFolders,folderStageField] var group = i<xmlFolders[0] ? folderStageField(i+1,4) : 0;
        [link,count,group,load32,pending] if (link>count || group>count ||
            (link && load32(pending,16*(link-1))) || (group && load32(pending,16*(group-1)))) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc oraAdjustInstall(count,transparent,pending) uses [load32,stackInfo,layerSlot,docTiles,setPaperTransparent,putSlotFilter,putSlotFirst,putSlotSecond,putSlotThird,putSlotTag] {
    [] var i = 0;
    [] var seen = 0;
    [i,count] while (i<count) {
        [load32,pending,i] if (load32(pending,16*i)) {
            [layerSlot,i] var p = layerSlot(i);
            [p,load32,pending,i,putSlotFilter] putSlotFilter(p,load32(pending,16*i));
            [p,load32,pending,i,putSlotFirst] putSlotFirst(p,load32(pending,16*i+4));
            [p,load32,pending,i,putSlotSecond] putSlotSecond(p,load32(pending,16*i+8));
            [p,load32,pending,i,putSlotThird] putSlotThird(p,load32(pending,16*i+12));
            [] var t = 0;
            [t,docTiles] while (t<docTiles()) {
                [p,t,putSlotTag] putSlotTag(p,t,0);
                [t] t = t+1;
            }
            [seen] seen = seen+1;
        }
        [i] i = i+1;
    }
    [seen] if (!seen) { [] return 1; }
    [stackInfo,seen] stackInfo[8] = seen;
    [setPaperTransparent,transparent] return setPaperTransparent(transparent);
}
