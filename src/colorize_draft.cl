// Modal colorize editor. Source is a read-only borrowed plane
// pinned for the lifetime of the draft. The caller must close the draft
// before changing documents. Nothing writes into the source or previous
// committed hints. A successful take transfers both newly owned planes.
// Offsets: 0 source, 8 width, 16 height, 24 threshold, 32 gap,
// 40 hints, 48 preview, 56 clean preview, 64 prior hints, 72 stroke,
// 80 changed, 88 source stamp, 96 saved preview state, 104 remove white.
unverified proc tintOpen(src,w,h,hints,threshold,gap,stamp) uses [validExtent,memAlloc,memFree,colorizeGround,copyMem,store64] {
    [src,validExtent,w,h,threshold,gap] if (!src || !validExtent(w,h) || threshold<1 || threshold>255 || gap<0 || gap>32) { [] return 0; }
    [memAlloc] var draft = memAlloc(112);
    [draft] if (!draft) { [] return 0; }
    [w,h] var bytes = w*h*4;
    [memAlloc,bytes] var plane = memAlloc(bytes);
    [plane] if (!plane) { [memFree,draft] memFree(draft); [] return 0; }
    [hints] if (hints) { [copyMem,plane,hints,bytes] copyMem(plane,hints,bytes); }
    [colorizeGround,src,plane,bytes] var alpha = colorizeGround(src,plane,bytes);
    [alpha] if (alpha<0) { [memFree,plane] memFree(plane); [memFree,draft] memFree(draft); [] return 0; }
    [store64,draft,alpha] store64(draft+104,!alpha);
    [store64,draft,src] store64(draft,src);
    [store64,draft,w] store64(draft+8,w);
    [store64,draft,h] store64(draft+16,h);
    [store64,draft,threshold] store64(draft+24,threshold);
    [store64,draft,gap] store64(draft+32,gap);
    [store64,draft,plane] store64(draft+40,plane);
    [store64,draft,stamp] store64(draft+88,stamp);
    [draft] return draft;
}
unverified proc tintDrop(draft) uses [load64,memFree] {
    [draft] if (!draft) { [] return 0; }
    [] var i = 40;
    [i] while (i<=72) {
        [i,load64,draft] if (i!=56 && load64(draft+i)) { [memFree,load64,draft,i] memFree(load64(draft+i)); }
        [i] i = i+8;
    }
    [memFree,draft] memFree(draft);
    [] return 1;
}
// Use a private stroke plane. Allocation failure leaves the prior undo
// intact. Ending a stroke with zero touched pixels also preserves it.
unverified proc tintBegin(draft) uses [load64,memAlloc,copyMem,store64] {
    [draft,load64] if (!draft || load64(draft+72)) { [] return 0; }
    [load64,draft] var bytes = load64(draft+8)*load64(draft+16)*4;
    [memAlloc,bytes] var plane = memAlloc(bytes);
    [plane] if (!plane) { [] return 0; }
    [copyMem,plane,load64,draft,bytes] copyMem(plane,load64(draft+40),bytes);
    [store64,draft,plane] store64(draft+72,plane);
    [store64,draft,load64] store64(draft+96,load64(draft+56));
    [store64,draft] store64(draft+80,0);
    [] return 1;
}
unverified proc tintHints(draft) uses [load64] {
    [load64,draft] return load64(draft+72) ? load64(draft+72) : load64(draft+40);
}
unverified proc tintStroke(draft,from,to,radius,color) uses [load64,colorizeStroke,store64] {
    [draft,load64] if (!draft || !load64(draft+72)) { [] return -1; }
    [colorizeStroke,load64,draft,from,to,radius,color] var n = colorizeStroke(load64(draft+72),load64(draft+8),load64(draft+16),from,to,radius,color);
    [n] if (n>0) { [store64,draft] store64(draft+80,1); [store64,draft] store64(draft+56,0); }
    [n] return n;
}
unverified proc tintFinish(draft,keep) uses [load64,store64,memFree] {
    [draft,load64] if (!draft || !load64(draft+72)) { [] return 0; }
    [load64,draft] var plane = load64(draft+72);
    [store64,draft] store64(draft+72,0);
    [keep,load64,draft] if (!keep || !load64(draft+80)) {
        [store64,draft,load64] store64(draft+56,load64(draft+96));
        [memFree,plane] memFree(plane);
        [] return 0;
    }
    [load64,draft] if (load64(draft+64)) { [memFree,load64,draft] memFree(load64(draft+64)); }
    [store64,draft,load64] store64(draft+64,load64(draft+40));
    [store64,draft,plane] store64(draft+40,plane);
    [store64,draft] store64(draft+56,0);
    [] return 1;
}
unverified proc tintRecolor(draft,x,y,color,workspace) uses [tintBegin,colorizeReplace,load64,store64,tintFinish] {
    [tintBegin,draft] if (!tintBegin(draft)) { [] return -1; }
    [colorizeReplace,load64,draft,x,y,color,workspace] var n = colorizeReplace(load64(draft+72),load64(draft+8),load64(draft+16),x,y,color,workspace);
    [store64,draft,n] store64(draft+80,n>0);
    [tintFinish,draft,n] tintFinish(draft,n>0);
    [n] return n;
}
unverified proc tintSwap(draft) uses [load64,store64] {
    [draft,load64] if (!draft || load64(draft+72) || !load64(draft+64)) { [] return 0; }
    [load64,draft] var hints = load64(draft+40);
    [store64,draft,load64] store64(draft+40,load64(draft+64));
    [store64,draft,hints] store64(draft+64,hints);
    [store64,draft] store64(draft+56,0);
    [] return 1;
}
unverified proc tintSettings(draft,threshold,gap) uses [load64,store64] {
    [draft,load64,threshold,gap] if (!draft || load64(draft+72) || threshold<1 || threshold>255 || gap<0 || gap>32) { [] return 0; }
    [threshold,load64,draft,gap] if (threshold!=load64(draft+24) || gap!=load64(draft+32)) {
        [store64,draft,threshold] store64(draft+24,threshold);
        [store64,draft,gap] store64(draft+32,gap);
        [store64,draft] store64(draft+56,0);
    }
    [] return 1;
}
unverified proc tintUpdate(draft,stamp,workspace) uses [load64,memAlloc,store64,colorizeWithQueue] {
    [draft,load64,stamp] if (!draft || load64(draft+72) || stamp!=load64(draft+88)) { [] return 0; }
    [load64,draft] if (load64(draft+56)) { [load64,draft] return load64(draft+48); }
    [load64,draft] var w = load64(draft+8);
    [load64,draft] var h = load64(draft+16);
    [load64,draft] var dst = load64(draft+48);
    [dst] if (!dst) {
        [memAlloc,w,h] dst = memAlloc(w*h*4);
        [dst] if (!dst) { [] return 0; }
        [store64,draft,dst] store64(draft+48,dst);
    }
    [colorizeWithQueue,load64,draft,dst,w,h,workspace] if (!colorizeWithQueue(load64(draft),load64(draft+40),dst,w,h,load64(draft+24),load64(draft+32),workspace)) { [] return 0; }
    [store64,draft] store64(draft+56,1);
    [dst] return dst;
}
// A four-word, initially empty output: hints, generated base, threshold,
// gap. On failure the caller still owns the draft and may update or cancel.
unverified proc tintTake(draft,stamp,result) uses [load64,store64,tintDrop] {
    [draft,result,stamp,load64] if (!draft || !result || stamp!=load64(draft+88) || load64(draft+72) ||
        !load64(draft+56) || load64(result) || load64(result+8)) { [] return 0; }
    [store64,result,load64,draft] store64(result,load64(draft+40));
    [store64,result,load64,draft] store64(result+8,load64(draft+48));
    [store64,result,load64,draft] store64(result+16,load64(draft+24));
    [store64,result,load64,draft] store64(result+24,load64(draft+32));
    [store64,draft] store64(draft+40,0);
    [store64,draft] store64(draft+48,0);
    [tintDrop,draft] return tintDrop(draft);
}

unverified proc tintWhite(draft) uses [load64] {
    [draft,load64] return draft ? load64(draft+104) : 0;
}
unverified proc tintSetWhite(draft,white) uses [store64] {
    [draft,white] if (!draft || (white!=0 && white!=1)) { [] return 0; }
    [store64,draft,white] store64(draft+104,white);
    [] return 1;
}
