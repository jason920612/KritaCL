unverified proc testDraft() uses [memAlloc,store32,tintOpen,tintTake,tintUpdate,load32,colorizePoint,tintBegin,tintStroke,tintHints,tintFinish,tintSwap,tintRecolor,tintSettings,load64,tintDrop,memFree,put] {
    [memAlloc] var src = memAlloc(4096);
    [memAlloc] var hints = memAlloc(4096);
    [memAlloc] var saved = memAlloc(32);
    [src,hints,saved] if (!src || !hints || !saved) { [] return 2; }
    [] var i = 0;
    [i] while (i<32) {
        [store32,src,i] store32(src,4*(i*32+16),4278190080);
        [i] i = i+1;
    }
    [] var left = 4*(10*32+7);
    [] var right = 4*(10*32+25);
    [] var orange = 4294934528;
    [] var green = 4278255360;
    [] var blue = 4278190335;
    [store32,hints,left,orange] store32(hints,left,orange);
    [tintOpen,src,hints] var draft = tintOpen(src,32,32,hints,96,0,28);
    [draft,tintTake,saved,tintUpdate] if (!draft || tintTake(draft,28,saved) || tintUpdate(draft,29,0)) { [] return 3; }
    [tintUpdate,draft] var img = tintUpdate(draft,28,0);
    [img,load32,left,orange,right] if (!img || load32(img,left)!=orange || load32(img,right)) { [] return 4; }
    [colorizePoint] var start = colorizePoint(25,10);
    [tintBegin,draft,tintStroke,start,green,load32,tintHints,right,tintUpdate,tintFinish,tintSwap] if (!tintBegin(draft) || tintStroke(draft,start,start,2,green)<=0 ||
        load32(tintHints(draft),right)!=green || tintUpdate(draft,28,0) ||
        tintFinish(draft,0) || tintSwap(draft) || load32(tintHints(draft),right)) { [] return 5; }
    [tintBegin,draft,tintStroke,start,green,tintFinish,tintTake,saved,tintUpdate,load32,img,right] if (!tintBegin(draft) || !tintStroke(draft,start,start,2,green) || !tintFinish(draft,1) ||
        tintTake(draft,28,saved) || !tintUpdate(draft,28,0) || load32(img,right)!=green) { [] return 6; }
    [tintSwap,draft,tintUpdate,load32,img,right,green] if (!tintSwap(draft) || !tintUpdate(draft,28,0) || load32(img,right) ||
        !tintSwap(draft) || !tintUpdate(draft,28,0) || load32(img,right)!=green) { [] return 7; }
    [tintRecolor,draft,blue,tintTake,saved,tintUpdate,load32,img,left,right,green] if (tintRecolor(draft,7,10,blue,0)!=1 || tintTake(draft,28,saved) ||
        !tintUpdate(draft,28,0) || load32(img,left)!=blue || load32(img,right)!=green) { [] return 8; }
    [tintSettings,draft,tintTake,saved,tintUpdate] if (tintSettings(draft,256,0) || !tintSettings(draft,90,2) || tintTake(draft,28,saved) ||
        !tintUpdate(draft,28,0) || tintTake(draft,29,saved) || !tintTake(draft,28,saved)) { [] return 9; }
    [load64,saved,load32,left,blue,right,green,hints,orange] if (load64(saved+16)!=90 || load64(saved+24)!=2 || load32(load64(saved),left)!=blue ||
        load32(load64(saved+8),right)!=green || load32(hints,left)!=orange || load32(hints,right)) { [] return 10; }
    [tintOpen,src,load64,saved] draft = tintOpen(src,32,32,load64(saved),90,2,29);
    [tintRecolor,draft,tintUpdate,load32,load64,right,tintDrop,saved,green] if (tintRecolor(draft,25,10,1,0)<1 || !tintUpdate(draft,29,0) ||
        load32(load64(draft+48),right) || !tintDrop(draft) ||
        load32(load64(saved+8),right)!=green || load32(load64(saved),right)!=green) { [] return 11; }
    [store32,src] store32(src,16*4+32*16*4,0);
    [tintOpen,src,hints] draft = tintOpen(src,32,32,hints,90,0,30);
    [tintUpdate,draft] img = tintUpdate(draft,30,0);
    [img,load32,right,orange,tintSettings,draft,tintUpdate,tintDrop] if (!img || load32(img,right)!=orange || !tintSettings(draft,90,1) ||
        !tintUpdate(draft,30,0) || load32(img,right) || !tintDrop(draft)) { [] return 12; }
    [memFree,load64,saved] memFree(load64(saved));
    [memFree,load64,saved] memFree(load64(saved+8));
    [memFree,saved] memFree(saved);
    [memFree,src] memFree(src);
    [memFree,hints] memFree(hints);
    [put] put("Draft edit, cancel, redo, recolor, source revision, stale preview, transfer and line gap OK\n");
    [] return 0;
}
