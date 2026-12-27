// Live adjustment layers occupy an ordinary, empty paint device. Keeping
// the source layers untouched allows ORA editors to access the originals.
// Only the merged image and thumbnail contain the composited appearance.
// Each adjustment has four decimal fields, including unused zeroes.
// The root count makes missing or orphaned descriptors detectable.
unverified proc oraAdjustBlank(ptr) uses [load32,abiCall,symbol,docBytes] {
    [ptr,load32,abiCall,symbol,docBytes] return ptr && !load32(ptr,0) &&
        !abiCall(symbol("memcmp"),ptr,ptr+4,docBytes()-4,0,0,0,0);
}
unverified proc oraAdjustRoot(total) uses [celHold,stackInfo,layerSlot,layerPointer,oraAdjustBlank,adjustValid,layerLock,layerMask,folderMask,put,num] {
    [] var seen = 0;
    [] var i = 0;
    [i,total] while (i<total) {
        [layerSlot,i] var p = layerSlot(i);
        [p] if (p<0 || p>=12) { [] return 0; }
        [stackInfo,p] var kind = stackInfo[2492+p];
        [kind] if (kind) {
            [adjustValid,kind,stackInfo,p,layerLock,i,celHold,oraAdjustBlank,layerPointer] if (
                !adjustValid(kind,stackInfo[2504+p],stackInfo[2516+p],stackInfo[2528+p]) ||
                stackInfo[1202]==p+1 || layerLock(i) || celHold(i)!=1 || !oraAdjustBlank(layerPointer(i))) { [] return 0; }
            [seen] seen = seen+1;
        }
        [i] i = i+1;
    }
    [seen,stackInfo] if (seen!=stackInfo[2540]) { [] return 0; }
    [seen] if (seen) {
        [] i = 0;
        [i] while (i<12) {
            [i,total,layerMask] var link = i<total ? layerMask(i) : 0;
            [folderMask,i] var group = folderMask(i+1);
            [link,total,group,stackInfo,layerSlot] if (link>total || group>total ||
                (link && stackInfo[2492+layerSlot(link-1)]) ||
                (group && stackInfo[2492+layerSlot(group-1)])) { [] return 0; }
            [i] i = i+1;
        }
        [put] put(" kritacl:adjustments='");
        [num,seen] num(seen);
        [put] put("'");
    }
    [] return 1;
}
unverified proc oraAdjustAttribute(i) uses [layerSlot,stackInfo,put,num] {
    [layerSlot,i] var p = layerSlot(i);
    [stackInfo,p] if (!stackInfo[2492+p]) { [] return 0; }
    [put] put(" kritacl:adjustment='");
    [num,stackInfo,p] num(stackInfo[2492+p]);
    [put] put(",");
    [num,stackInfo,p] num(stackInfo[2504+p]);
    [put] put(",");
    [num,stackInfo,p] num(stackInfo[2516+p]);
    [put] put(",");
    [num,stackInfo,p] num(stackInfo[2528+p]);
    [put] put("'");
    [] return 1;
}

// Stage by logical bottom-up index. Each of the twelve records consists
// of a type and three parameters. Slot 48 holds the expected total.
buffer oraAdjustPending[49];
unverified proc oraAdjustRef(node,root) uses [msg1,ns] {
    [msg1,node,ns,root] return msg1(node,"attributeForName:",ns(root ? "kritacl:adjustments" : "kritacl:adjustment"));
}
unverified proc oraAdjustText(attr) uses [oraIs,msg] {
    [oraIs,msg,attr] return oraIs(msg(attr,"URI"),"urn:kritacl:document:1") ? msg(attr,"stringValue") : 0;
}
// oraNumber is capped at 4096. Duotone colors need up to eight digits.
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
unverified proc oraAdjustParse(s,base) uses [msg,msg1,ns,oraAdjustNumber,oraAdjustPending,adjustValid] {
    [s,msg] if (!s || msg(s,"length")>28) { [] return 0; }
    [msg1,s,ns] var fields = msg1(s,"componentsSeparatedByString:",ns(","));
    [msg,fields] if (msg(fields,"count")!=4) { [] return 0; }
    [] var j = 0;
    [j] while (j<4) {
        [oraAdjustNumber,msg1,fields,j] var value = oraAdjustNumber(msg1(fields,"objectAtIndex:",j));
        [value] if (value<0) { [] return 0; }
        [oraAdjustPending,base,j,value] oraAdjustPending[base+j] = value;
        [j] j = j+1;
    }
    [adjustValid,oraAdjustPending,base] return adjustValid(oraAdjustPending[base],oraAdjustPending[base+1],
        oraAdjustPending[base+2],oraAdjustPending[base+3]);
}
unverified proc oraAdjustStage(root,stack,count,members,metadata) uses [oraAdjustRef,oraAdjustText,oraAdjustNumber,oraAdjustPending,oraNumber,oraAttr,msg,msg1,oraIs,oraPath,oraAdjustParse,load32,oraDimension,docWidth,docHeight,xmlFolders] {
    [oraAdjustRef,root] var marker = oraAdjustRef(root,1);
    [marker,oraAdjustNumber,oraAdjustText] var expected = marker ? oraAdjustNumber(oraAdjustText(marker)) : 0;
    [marker,expected,count,msg,stack] if (marker && (expected<1 || expected>count || msg(stack,"childCount")!=count+1)) { [] return 0; }
    [oraAdjustPending,expected] oraAdjustPending[48] = expected;
    [oraNumber,oraAttr,root] var deep = oraNumber(oraAttr(root,"kritacl:rgba16","0"),0);
    [] var seen = 0;
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,stack,count,i] var node = msg1(stack,"childAtIndex:",count-1-i);
        [oraAdjustRef,node] if (oraAdjustRef(node,1)) { [] return 0; }
        [oraAdjustRef,node] var attr = oraAdjustRef(node,0);
        [oraAdjustPending,i] oraAdjustPending[4*i] = 0;
        [oraAttr,node] var path = oraAttr(node,"src","");
        [expected,oraIs,path,oraPath,i] if (expected && !oraIs(path,oraPath(i))) { [] return 0; }
        [attr] if (attr) {
            [seen,expected,deep,i,load32,metadata,oraIs,oraAttr,node,oraAdjustParse,oraAdjustText,attr] if (
                seen>=expected || deep==i+1 || load32(metadata,i*16+12)%2 ||
                !oraIs(oraAttr(node,"kritacl:hold","1"),"1") ||
                !oraIs(oraAttr(node,"x","0"),"0") || !oraIs(oraAttr(node,"y","0"),"0") ||
                !oraAdjustParse(oraAdjustText(attr),4*i)) { [] return 0; }
            // The decoded layer has already passed PNG header validation.
            [msg,msg1,members,path] var png = msg(msg1(members,"objectForKey:",path),"bytes");
            [png,oraDimension,load32,docWidth,docHeight] if (!png ||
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
        [i,xmlFolders] var group = i<xmlFolders[0] ? xmlFolders[6*(i+1)+4] : 0;
        [link,count,group,oraAdjustPending] if (link>count || group>count ||
            (link && oraAdjustPending[4*(link-1)]) || (group && oraAdjustPending[4*(group-1)])) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}
// Check the actual pixels after recovering any masked originals. For
// baked devices oraMaskRecover already matched the preview byte by byte.
unverified proc oraAdjustPixels(pixels,count) uses [oraAdjustPending,oraAdjustBlank,docBytes] {
    [count] while (count) {
        [count] count = count-1;
        [oraAdjustPending,count,oraAdjustBlank,pixels,docBytes] if (oraAdjustPending[4*count] &&
            !oraAdjustBlank(pixels+count*docBytes())) { [] return 0; }
    }
    [] return 1;
}
unverified proc oraAdjustInstall(count,transparent) uses [oraAdjustPending,stackInfo,layerSlot,docTiles,setPaperTransparent] {
    [oraAdjustPending] if (!oraAdjustPending[48]) { [] return 1; }
    [stackInfo,oraAdjustPending] stackInfo[2540] = oraAdjustPending[48];
    [] var i = 0;
    [i,count] while (i<count) {
        [oraAdjustPending,i] if (oraAdjustPending[4*i]) {
            [layerSlot,i] var p = layerSlot(i);
            [stackInfo,p,oraAdjustPending,i] stackInfo[2492+p] = oraAdjustPending[4*i];
            [stackInfo,p,oraAdjustPending,i] stackInfo[2504+p] = oraAdjustPending[4*i+1];
            [stackInfo,p,oraAdjustPending,i] stackInfo[2516+p] = oraAdjustPending[4*i+2];
            [stackInfo,p,oraAdjustPending,i] stackInfo[2528+p] = oraAdjustPending[4*i+3];
            [] var t = 0;
            [t,docTiles] while (t<docTiles()) {
                [stackInfo,p,t] stackInfo[3050+2432*p+t] = 0;
                [t] t = t+1;
            }
        }
        [i] i = i+1;
    }
    [setPaperTransparent,transparent] return setPaperTransparent(transparent);
}
