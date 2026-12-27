// Colorize mask sidecars. Each 32-bit word is LE.
// HINT or BASE | w | h | binding | BGRA8 | final CRC.
// Bind HINT to the owning mask and BASE to the validated HINT record,
// using the respective parent CRC (computed without its trailing CRC).
// Kind 1 is hints, kind 2 is base. Pass this data directly to zipEntry.
// Do not use a PNG encoder: 1 is a deliberate zero-alpha sentinel.
unverified proc oraHintKind(w,h,kind,binding) uses [validExtent] {
    [validExtent,w,h,binding] if (!validExtent(w,h) || binding<0 || binding>4294967295) { [] return 0; }
    [kind] return kind==1 ? 1414416712 : kind==2 ? 1163084098 : 0;
}

unverified proc oraHintPixels(p,n,kind) uses [maxPlaneBytes,load32] {
    [p,n,maxPlaneBytes,kind] if (!p || n<4 || n%4 || n>maxPlaneBytes() || (kind!=1 && kind!=2)) { [] return 0; }
    [] var i = 0;
    [i,n] while (i<n) {
        [load32,p,i] var pixel = load32(p,i);
        [pixel,kind] if (pixel && pixel<4278190080 && (pixel!=1 || kind!=1)) { [] return 0; }
        [i] i = i+4;
    }
    [] return 1;
}

// src must reference exactly n bytes. Return autoreleased NSData or zero.
unverified proc oraHintRecord(src,n,w,h,kind,binding) uses [oraHintKind,oraHintPixels,msg1,classOf,msg,store32,copyMem,oraSelectionCRC] {
    [oraHintKind,w,h,kind,binding] var tag = oraHintKind(w,h,kind,binding);
    [tag,src,n,w,h,oraHintPixels,kind] if (!tag || !src || n!=4*w*h || !oraHintPixels(src,n,kind)) { [] return 0; }
    [msg1,classOf,n] var data = msg1(classOf("NSMutableData"),"dataWithLength:",n+20);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [store32,p,tag] store32(p,0,tag);
    [store32,p,w] store32(p,4,w);
    [store32,p,h] store32(p,8,h);
    [store32,p,binding] store32(p,12,binding);
    [copyMem,p,src,n] copyMem(p+16,src,n);
    [oraSelectionCRC,p,n] var crc = oraSelectionCRC(p,n+16);
    [crc] if (crc<0) { [] return 0; }
    [store32,p,n,crc] store32(p,n+16,crc);
    [data] return data;
}

// Decode from oraUnpack only after validating the owning mask. No global
// state changes. Caller owns a fresh 4*w*h byte allocation on success.
unverified proc oraHintStage(data,w,h,kind,binding) uses [oraHintKind,msg,load32,oraSelectionCRC,oraHintPixels,memAlloc,copyMem] {
    [oraHintKind,w,h,kind,binding] var tag = oraHintKind(w,h,kind,binding);
    [tag,data,msg,w,h] if (!tag || !data || msg(data,"length")!=4*w*h+20) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [w,h] var n = 4*w*h;
    [p,load32,tag,w,h,binding,n,oraSelectionCRC,oraHintPixels,kind] if (!p || load32(p,0)!=tag || load32(p,4)!=w ||
        load32(p,8)!=h || load32(p,12)!=binding || load32(p,n+16)!=oraSelectionCRC(p,n+16) ||
        !oraHintPixels(p+16,n,kind)) { [] return 0; }
    [memAlloc,n] var dst = memAlloc(n);
    [dst] if (dst) { [copyMem,dst,p,n] copyMem(dst,p+16,n); }
    [dst] return dst;
}

// Shared ordinal with the owning KCM3 record, independent of physical
// slots and filenames supplied by XML. Reserve the entire prefix so
// unknown, orphaned and misplaced sidecars cannot be silently discarded.
unverified proc oraHintPath(index,kind) uses [capture,put,num,finish] {
    [capture] capture();
    [put] put("KritaCL/colorize/");
    [num,index] num(index);
    [put,kind] put(kind==1 ? ".hints" : ".base");
    [finish] return finish();
}

unverified proc oraHintMembers(members) uses [oraMembersUnder,ns] {
    [oraMembersUnder,members,ns] return oraMembersUnder(members,ns("KritaCL/colorize/"));
}

// Sidecars use the ordinary expanded-data allowance. Coverage records
// also count against the whole-project limit. Check this lower bound
// before any full-size preview or sidecar is encoded. oraZipLayout will
// check the exact bytes of all archive members, including other layers.
unverified proc oraHintFits(pairs,planes,w,h) uses [validExtent,projectFileLimit] {
    [pairs,planes,validExtent,w,h] if (pairs<0 || pairs>planes || planes>=65535 || !validExtent(w,h)) { [] return 0; }
    [pairs,w,h] var extra = pairs*(8*w*h+40);
    [extra,projectFileLimit,planes,w,h,pairs] return extra<=projectFileLimit()-67108864 &&
        extra+planes*(49+w*h)+96*pairs<=projectFileLimit();
}

unverified proc oraHintPairs(count) uses [matteTint,matteList,layerSlot] {
    [] var pairs = 0;
    [count] while (count>0) {
        [count] count = count-1;
        [matteTint,matteList,layerSlot,count] if (matteTint(matteList(layerSlot(count)))) { [pairs] pairs = pairs+1; }
    }
    [pairs] return pairs;
}

// Drain each full-size record and its DEFLATE scratch before allocating
// the next. A CRC of zero is valid, so use -1 as the internal sentinel.
unverified proc oraHintWrite(archive,dir,index,row,binding) uses [msg,classOf,matteTintHints,matteTintBase,oraHintRecord,docBytes,docWidth,docHeight,zipEntry,oraHintPath,load32] {
    [] var kind = 1;
    [kind] while (kind<=2) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [kind,matteTintHints,row,matteTintBase] var src = kind==1 ? matteTintHints(row) : matteTintBase(row);
        [oraHintRecord,src,docBytes,docWidth,docHeight,kind,binding] var data =
            oraHintRecord(src,docBytes(),docWidth(),docHeight(),kind,binding);
        [data,zipEntry,archive,dir,oraHintPath,index,kind,load32,msg,docBytes] binding =
            data && zipEntry(archive,dir,oraHintPath(index,kind),data) ? load32(msg(data,"bytes"),16+docBytes()) : -1;
        [msg,pool] msg(pool,"drain");
        [binding] if (binding<0) { [] return 0; }
        [kind] kind = kind+1;
    }
    [] return 1;
}

// Only transfer both planes to a bound row after the entire pair has
// passed validation. Later failure frees them via the staged matte list.
unverified proc oraHintRead(members,index,row,binding) uses [msg1,ns,oraHintPath,oraHintStage,docWidth,docHeight,load32,msg,docBytes,matteTintAdopt,memFree] {
    [msg1,members,ns,oraHintPath,index] var data = msg1(members,"objectForKey:",ns(oraHintPath(index,1)));
    [oraHintStage,data,docWidth,docHeight,binding] var hints = oraHintStage(data,docWidth(),docHeight(),1,binding);
    [hints] if (!hints) { [] return 0; }
    [load32,msg,data,docBytes] var parent = load32(msg(data,"bytes"),16+docBytes());
    [msg1,members,ns,oraHintPath,index] data = msg1(members,"objectForKey:",ns(oraHintPath(index,2)));
    [oraHintStage,data,docWidth,docHeight,parent] var base = oraHintStage(data,docWidth(),docHeight(),2,parent);
    [base,matteTintAdopt,row,hints] if (base && matteTintAdopt(row,hints,base)) { [] return 1; }
    [memFree,hints] memFree(hints);
    [memFree,base] memFree(base);
    [] return 0;
}
