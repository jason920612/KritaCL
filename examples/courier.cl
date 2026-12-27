// "Comet courier". All curves are in 800 by 600 top-left canvas units.
unverified proc moveArt(x,y) uses [cg,vec] { [cg,vec,x,y] return cg(10,vec(x,600-y,0,0)); }
unverified proc toArt(x,y) uses [cg,vec] { [cg,vec,x,y] return cg(11,vec(x,600-y,0,0)); }
unverified proc arcArt(a,b,c,d,x,y) uses [abiCurve,gfx,surface] {
    [abiCurve,gfx,surface,a,b,c,d,x,y] return abiCurve(gfx[25],surface[0],a*256,(600-b)*256,c*256,(600-d)*256,x*256,(600-y)*256);
}
unverified proc pathArt(width) uses [cg,rgba,vec,abiCall,gfx,surface] {
    [cg,rgba] cg(8,rgba(3155776));
    [cg,vec,width] cg(9,vec(width,0,0,0));
    [abiCall,gfx,surface] return abiCall(gfx[12],surface[0],0,0,0,0,0,0);
}
// A transparent interior cuts out the previous outlines. Restore normal
// blending before stroking to keep antialiased line joins.
unverified proc shapeArt(width) uses [abiCall,gfx,surface,symbol,abiVec,vec,pathArt] {
    [abiCall,gfx,surface] abiCall(gfx[26],surface[0],0,0,0,0,0,0);
    [abiCall,symbol,surface] var path = abiCall(symbol("CGContextCopyPath"),surface[0],0,0,0,0,0,0);
    [path] if (!path) { [] return 0; }
    [abiCall,gfx,surface] abiCall(gfx[18],surface[0],0,0,0,0,0,0);
    [abiCall,symbol,surface] abiCall(symbol("CGContextClip"),surface[0],0,0,0,0,0,0);
    [abiVec,symbol,surface,vec] abiVec(symbol("CGContextClearRect"),surface[0],0,0,0,0,0,vec(0,0,800,600));
    [abiCall,gfx,surface] abiCall(gfx[20],surface[0],0,0,0,0,0,0);
    [abiCall,symbol,surface,path] abiCall(symbol("CGContextAddPath"),surface[0],path,0,0,0,0,0);
    [abiCall,symbol,path] abiCall(symbol("CGPathRelease"),path,0,0,0,0,0,0);
    [pathArt,width] return pathArt(width);
}
unverified proc ellipseArt(x,y,a,b,width) uses [cg,vec,shapeArt] {
    [cg,vec,x,a,y,b] cg(23,vec(x-a,600-y-b,2*a,2*b));
    [shapeArt,width] return shapeArt(width);
}
unverified proc sparkleArt(x,y,r,width) uses [moveArt,arcArt,shapeArt] {
    [moveArt,x,y,r] moveArt(x,y-r);
    [arcArt,x,r,y] arcArt(x+r/5,y-r/4,x+r/4,y-r/5,x+r,y);
    [arcArt,x,r,y] arcArt(x+r/4,y+r/5,x+r/5,y+r/4,x,y+r);
    [arcArt,x,r,y] arcArt(x-r/5,y+r/4,x-r/4,y+r/5,x-r,y);
    [arcArt,x,r,y] arcArt(x-r/4,y-r/5,x-r/5,y-r/4,x,y-r);
    [shapeArt,width] return shapeArt(width);
}
unverified proc courierEye(x,side) uses [moveArt,arcArt,shapeArt,ellipseArt,cg,rgba,vec,disk,pathArt,toArt,line] {
    [moveArt,x] moveArt(x-49,313);
    [arcArt,x] arcArt(x-49,250,x+45,246,x+48,310);
    [arcArt,x] arcArt(x+53,364,x-45,370,x-49,313);
    [shapeArt] shapeArt(5);
    [ellipseArt,x] ellipseArt(x+4,306,32,39,5);
    [cg,rgba] cg(5,rgba(3155776));
    [cg,vec,x] cg(7,vec(x-12,272,35,50));
    [disk,x] disk(x-9,286,10,16777215);
    [disk,x] disk(x+17,321,5,16777215);
    [moveArt,x] moveArt(x-49,309);
    [arcArt,x] arcArt(x-50,247,x+49,246,x+48,309);
    [pathArt] pathArt(8);
    [moveArt,x,side] moveArt(x+side*40,281);
    [toArt,x,side] toArt(x+side*59,273);
    [pathArt] pathArt(6);
    [moveArt,x,side] moveArt(x+side*46,293);
    [toArt,x,side] toArt(x+side*59,290);
    [pathArt] pathArt(5);
    [moveArt,x] moveArt(x-22,239);
    [arcArt,x] arcArt(x-11,229,x+10,225,x+25,233);
    [pathArt] pathArt(6);
    [] var k = 0;
    [k] while (k<3) {
        [line,x,side,k] line(x+side*37+10*k-7,361,x+side*37+10*k-12,370,4,13001832);
        [k] k = k+1;
    }
    [] return 1;
}
unverified proc courierInk(src) uses [surface,newBitmap,abiCall,gfx,moveArt,arcArt,shapeArt,pathArt,toArt,ellipseArt,sparkleArt,courierEye,disk,cg,rgba,line,vec,store32] {
    [surface,newBitmap,src] surface[0] = newBitmap(src,800,600);
    [surface] if (!surface[0]) { [] return 0; }
    [surface] surface[1] = 600;
    [abiCall,gfx,surface] abiCall(gfx[15],surface[0],1,0,0,0,0,0);
    [abiCall,gfx,surface] abiCall(gfx[28],surface[0],1,0,0,0,0,0);
    // Flared bob and turned ends.
    [moveArt] moveArt(210,190);
    [arcArt] arcArt(277,65,523,55,599,188);
    [arcArt] arcArt(665,280,616,340,669,392);
    [arcArt] arcArt(646,401,625,399,614,395);
    [arcArt] arcArt(624,415,640,426,654,431);
    [arcArt] arcArt(614,465,561,443,536,448);
    [arcArt] arcArt(518,473,277,474,258,450);
    [arcArt] arcArt(213,462,163,452,132,419);
    [arcArt] arcArt(154,416,165,405,174,391);
    [arcArt] arcArt(150,398,132,389,124,379);
    [arcArt] arcArt(183,362,132,269,210,190);
    [shapeArt] shapeArt(7);
    [moveArt] moveArt(197,334);
    [arcArt] arcArt(211,387,192,410,174,423);
    [pathArt] pathArt(4);
    [moveArt] moveArt(599,351);
    [arcArt] arcArt(591,382,595,404,608,415);
    [pathArt] pathArt(4);
    // Jacket, collar and neck.
    [moveArt] moveArt(222,544);
    [arcArt] arcArt(232,478,276,444,359,436);
    [toArt] toArt(441,436);
    [arcArt] arcArt(533,447,572,491,578,544);
    [arcArt] arcArt(509,584,293,584,222,544);
    [shapeArt] shapeArt(7);
    [moveArt] moveArt(284,520);
    [toArt] toArt(276,562);
    [pathArt] pathArt(5);
    [moveArt] moveArt(516,520);
    [toArt] toArt(524,562);
    [pathArt] pathArt(5);
    [ellipseArt] ellipseArt(400,454,58,54,6);
    [moveArt] moveArt(279,450);
    [arcArt] arcArt(294,429,332,423,347,431);
    [arcArt] arcArt(345,475,373,484,400,506);
    [arcArt] arcArt(358,525,292,509,279,450);
    [shapeArt] shapeArt(6);
    [moveArt] moveArt(521,450);
    [arcArt] arcArt(506,429,468,423,453,431);
    [arcArt] arcArt(455,475,427,484,400,506);
    [arcArt] arcArt(442,525,508,509,521,450);
    [shapeArt] shapeArt(6);
    [sparkleArt] sparkleArt(400,519,33,5);
    [ellipseArt] ellipseArt(400,520,8,8,3);
    // Ears and cheeks.
    [ellipseArt] ellipseArt(222,323,38,42,6);
    [ellipseArt] ellipseArt(578,323,38,42,6);
    [moveArt] moveArt(200,314);
    [arcArt] arcArt(213,300,225,317,219,333);
    [pathArt] pathArt(4);
    [moveArt] moveArt(600,314);
    [arcArt] arcArt(587,300,575,317,581,333);
    [pathArt] pathArt(4);
    [moveArt] moveArt(222,277);
    [arcArt] arcArt(225,156,295,112,400,112);
    [arcArt] arcArt(510,112,578,182,578,277);
    [arcArt] arcArt(579,401,499,458,400,461);
    [arcArt] arcArt(300,458,219,405,222,277);
    [shapeArt] shapeArt(7);
    [courierEye] courierEye(318,-1);
    [courierEye] courierEye(482,1);
    [moveArt] moveArt(395,336);
    [arcArt] arcArt(389,343,390,345,399,346);
    [pathArt] pathArt(4);
    [moveArt] moveArt(374,383);
    [arcArt] arcArt(390,394,410,394,426,383);
    [arcArt] arcArt(424,421,376,421,374,383);
    [shapeArt] shapeArt(4);
    [disk] disk(295,382,3,11100505);
    [disk] disk(305,388,2,11100505);
    [disk] disk(507,382,3,11100505);
    [disk] disk(496,387,2,11100505);
    // Wave-shaped fringe. A flat section at the crown is interrupted
    // later, after rasterization, to create an exact two-pixel break.
    [moveArt] moveArt(373,53);
    [toArt] toArt(428,53);
    [arcArt] arcArt(542,55,632,146,596,267);
    [arcArt] arcArt(586,302,569,314,553,326);
    [arcArt] arcArt(553,260,539,225,503,192);
    [arcArt] arcArt(488,204,469,209,443,209);
    [arcArt] arcArt(460,189,467,170,467,146);
    [arcArt] arcArt(448,202,379,216,339,209);
    [arcArt] arcArt(361,187,362,173,367,157);
    [arcArt] arcArt(344,208,275,191,249,276);
    [arcArt] arcArt(244,293,245,309,244,324);
    [arcArt] arcArt(185,280,165,211,203,150);
    [arcArt] arcArt(195,152,181,155,170,151);
    [arcArt] arcArt(196,141,207,116,232,101);
    [arcArt] arcArt(273,67,328,53,373,53);
    [shapeArt] shapeArt(7);
    [moveArt] moveArt(302,100);
    [arcArt] arcArt(258,118,217,161,216,211);
    [pathArt] pathArt(5);
    [moveArt] moveArt(329,156);
    [arcArt] arcArt(316,171,274,175,253,202);
    [pathArt] pathArt(4);
    [moveArt] moveArt(472,107);
    [arcArt] arcArt(498,154,550,166,569,230);
    [pathArt] pathArt(4);
    [moveArt] moveArt(402,161);
    [arcArt] arcArt(417,151,427,136,429,124);
    [pathArt] pathArt(4);
    // Comet pin, detachable star drops and orbiting sparks.
    [moveArt] moveArt(517,118);
    [arcArt] arcArt(552,126,591,115,627,96);
    [toArt] toArt(606,125);
    [toArt] toArt(635,128);
    [arcArt] arcArt(602,151,563,154,529,148);
    [shapeArt] shapeArt(5);
    [sparkleArt] sparkleArt(525,126,47,6);
    [disk] disk(525,126,6,3155776);
    [sparkleArt] sparkleArt(209,365,21,4);
    [sparkleArt] sparkleArt(591,365,21,4);
    [sparkleArt] sparkleArt(105,222,25,4);
    [sparkleArt] sparkleArt(688,303,37,5);
    [sparkleArt] sparkleArt(624,498,19,4);
    // Irregular glints on the lacquered wave, stripes at the jacket and
    // three small freckles on each cheek remain part of the original art.
    [moveArt] moveArt(247,172);
    [arcArt] arcArt(250,152,277,125,295,119);
    [arcArt] arcArt(282,130,268,153,264,165);
    [arcArt] arcArt(260,173,253,174,247,172);
    [cg,rgba] cg(5,rgba(16774876));
    [abiCall,gfx,surface] abiCall(gfx[27],surface[0],0,0,0,0,0,0);
    [line] line(269,165,276,153,5,16774876);
    [disk] disk(244,185,4,16774876);
    [moveArt] moveArt(419,85);
    [arcArt] arcArt(432,83,450,85,464,91);
    [arcArt] arcArt(448,89,431,95,419,89);
    [cg,rgba] cg(5,rgba(16774876));
    [abiCall,gfx,surface] abiCall(gfx[27],surface[0],0,0,0,0,0,0);
    [disk] disk(405,85,3,16774876);
    [line] line(552,201,564,222,5,16774876);
    [disk] disk(569,236,3,16774876);
    [moveArt] moveArt(307,467);
    [arcArt] arcArt(312,478,325,489,339,492);
    [cg,rgba] cg(8,rgba(16774876));
    [cg,vec] cg(9,vec(4,0,0,0));
    [abiCall,gfx,surface] abiCall(gfx[12],surface[0],0,0,0,0,0,0);
    [moveArt] moveArt(493,467);
    [arcArt] arcArt(488,478,475,489,461,492);
    [abiCall,gfx,surface] abiCall(gfx[12],surface[0],0,0,0,0,0,0);
    [line] line(290,547,313,552,4,16774876);
    [line] line(320,553,330,555,4,16774876);
    [line] line(509,547,486,552,4,16774876);
    [line] line(479,553,469,555,4,16774876);
    [disk] disk(143,249,5,3155776);
    [disk] disk(137,190,4,3155776);
    [disk] disk(717,252,6,3155776);
    [disk] disk(724,315,4,3155776);
    [disk] disk(175,507,6,3155776);
    [moveArt] moveArt(181,487);
    [arcArt] arcArt(168,483,160,475,153,465);
    [pathArt] pathArt(5);
    [abiCall,gfx,surface] abiCall(gfx[2],surface[0],0,0,0,0,0,0);
    [surface] surface[0] = 0;
    // Clear precisely two columns across the crown.
    [] var y = 43;
    [y] while (y<=62) {
        [store32,src,y] store32(src,(800*y+399)*4,0);
        [store32,src,y] store32(src,(800*y+400)*4,0);
        [y] y = y+1;
    }
    [] return 1;
}

// Use the same round brush as the editor. A negative swatch marks
// transparent paper. The two comet tails share the hair swatch.
unverified proc courierStroke(hints,x,y,u,v,r,rgb) uses [colorizeStroke,colorizePoint] {
    [colorizeStroke,hints,colorizePoint,x,y,u,v,r,rgb] return colorizeStroke(hints,800,600,colorizePoint(x,y),colorizePoint(u,v),r,rgb<0 ? 1 : 4278190080+rgb);
}
unverified proc courierHints(hints,hair) uses [courierStroke] {
    [courierStroke,hints] courierStroke(hints,67,389,91,367,4,-1);
    [courierStroke,hints,hair] courierStroke(hints,368,91,421,104,7,hair);
    [courierStroke,hints] courierStroke(hints,223,402,236,418,6,3697045);
    [courierStroke,hints] courierStroke(hints,569,397,583,410,6,3697045);
    [courierStroke,hints] courierStroke(hints,624,330,634,374,4,3697045);
    [courierStroke,hints] courierStroke(hints,177,270,176,305,4,3697045);
    [courierStroke,hints,hair] courierStroke(hints,539,104,546,110,3,hair);
    [courierStroke,hints,hair] courierStroke(hints,503,140,513,147,2,hair);
    [courierStroke,hints] courierStroke(hints,383,276,409,266,6,16767410);
    [courierStroke,hints] courierStroke(hints,454,178,457,174,1,16767410);
    [courierStroke,hints] courierStroke(hints,350,186,353,181,1,16767410);
    [courierStroke,hints] courierStroke(hints,317,348,330,348,1,16776946);
    [courierStroke,hints] courierStroke(hints,481,348,494,348,1,16776946);
    [courierStroke,hints] courierStroke(hints,200,331,205,339,4,16757913);
    [courierStroke,hints] courierStroke(hints,600,331,595,339,4,16757913);
    [courierStroke,hints] courierStroke(hints,326,333,338,329,4,5686720);
    [courierStroke,hints] courierStroke(hints,490,333,502,329,4,5686720);
    [courierStroke,hints] courierStroke(hints,281,311,283,322,3,16776946);
    [courierStroke,hints] courierStroke(hints,446,311,447,322,3,16776946);
    [courierStroke,hints] courierStroke(hints,360,309,355,324,2,16776946);
    [courierStroke,hints] courierStroke(hints,524,309,519,324,2,16776946);
    [courierStroke,hints] courierStroke(hints,395,400,404,400,3,15948645);
    [courierStroke,hints] courierStroke(hints,399,474,407,473,4,15308931);
    [courierStroke,hints] courierStroke(hints,315,471,326,484,5,15942496);
    [courierStroke,hints] courierStroke(hints,480,475,464,487,5,15942496);
    [courierStroke,hints] courierStroke(hints,333,536,357,543,6,16756022);
    [courierStroke,hints] courierStroke(hints,399,538,400,535,2,16708283);
    [courierStroke,hints] courierStroke(hints,399,503,400,510,2,16708283);
    [courierStroke,hints] courierStroke(hints,382,519,390,519,2,16708283);
    [courierStroke,hints] courierStroke(hints,410,519,418,519,2,16708283);
    [courierStroke,hints] courierStroke(hints,400,519,400,522,2,15095125);
    [courierStroke,hints] courierStroke(hints,525,107,521,113,3,16770150);
    [courierStroke,hints] courierStroke(hints,567,136,589,131,4,16741460);
    [courierStroke,hints] courierStroke(hints,209,362,209,366,3,16765239);
    [courierStroke,hints] courierStroke(hints,591,362,591,366,3,16765239);
    [courierStroke,hints] courierStroke(hints,105,216,105,225,3,16770150);
    [courierStroke,hints] courierStroke(hints,688,293,688,311,5,16280150);
    [courierStroke,hints] courierStroke(hints,624,495,624,500,3,3388588);
    [] return 1;
}
unverified proc courierPNG(ptr,path) uses [snapshot,savePNG,msg1,classOf,ns,releaseImage] {
    [snapshot,ptr] var image = snapshot(ptr,800,600);
    [image] if (!image) { [] return 0; }
    [savePNG,image,msg1,classOf,ns,path] var ok = savePNG(image,msg1(classOf("NSURL"),"fileURLWithPath:",ns(path)));
    [releaseImage,image] releaseImage(image);
    [ok] return ok;
}

// The blue-gray mark is a preview of the transparent hint. The saved
// plane keeps the transparent code, even though the PNG shows its stroke.
unverified proc courierPreview(src,hints,dst) uses [docBytes,load32,store32,colorizePreviewPixel,courierPNG] {
    [] var i = 0;
    [i,docBytes] while (i<docBytes()) {
        [load32,hints,i] var color = load32(hints,i);
        [color] if (color==1) { [] color = 4278190080+7439275; }
        [store32,dst,i,colorizePreviewPixel,load32,src,color] store32(dst,i,colorizePreviewPixel(load32(src,i),color,0));
        [i] i = i+4;
    }
    [courierPNG,dst] return courierPNG(dst,"build/courier-hints.png");
}

unverified proc courierPixel(p,x,y) uses [load32] {
    [load32,p,y,x] return load32(p,4*(800*y+x));
}

unverified proc courierBuild(src,hints) uses [editablePlane,courierInk,courierHints,editBegin,copyMem,planeAt,docBytes,docTiles,putSlotTag,flattenedTag,editTiles,editCommit,installLayerName,ns,tintOpen,layerRead,revision,tintUpdate,tintCommit,tintDrop,matteAction] {
    [editablePlane] var p = editablePlane();
    [p,courierInk,src,courierHints,hints] if (p<0 || !courierInk(src) || !courierHints(hints,5426628)) { [] return 0; }
    [editBegin,p] editBegin(p);
    [copyMem,planeAt,p,src,docBytes] copyMem(planeAt(p),src,docBytes());
    [docTiles] var t = docTiles();
    [t] while (t) {
        [t] t = t-1;
        [putSlotTag,p,t,flattenedTag,src] putSlotTag(p,t,flattenedTag(src,t));
        [editTiles,t] editTiles[t] = 1;
    }
    [editCommit,installLayerName,ns] if (!editCommit(0) || !installLayerName(0,ns("線稿 · Line art"))) { [] return 0; }
    [tintOpen,layerRead,hints,revision] var draft = tintOpen(layerRead(0),800,600,hints,96,2,revision[0]);
    [tintUpdate,draft,revision,tintCommit,p] if (!tintUpdate(draft,revision[0],0) || !tintCommit(p,draft)) {
        [tintDrop,draft] tintDrop(draft);
        [] return 0;
    }
    [matteAction,p,ns] return matteAction(p,0,3,ns("彗星 · Comet"));
}

unverified proc courierSame(a,b) uses [abiCall,symbol,docBytes] {
    [a,b,abiCall,symbol,docBytes] return a && b && !abiCall(symbol("memcmp"),a,b,docBytes(),0,0,0,0);
}

// Compare every byte, including empty tiles, the transparent hint,
// antialiased line edges, and colors hidden by opaque ink.
unverified proc courierCheck(src,hints,base,merged) uses [docWidth,docHeight,layerCount,layerActive,oraIs,layerName,layerSlot,matteTintOn,matteList,matteCount,matteActive,matteTitle,load64,courierSame,layerRead,matteTintHints,matteTintBase,paper] {
    [docWidth,docHeight,layerCount,layerActive,oraIs,layerName] if (docWidth()!=800 || docHeight()!=600 || layerCount()!=1 || layerActive() ||
        !oraIs(layerName(0),"線稿 · Line art")) { [] return 0; }
    [layerSlot] var p = layerSlot(0);
    [matteTintOn,matteList,p] var row = matteTintOn(matteList(p));
    [row,matteCount,p,matteActive,oraIs,matteTitle,load64] if (!row || matteCount(p)!=1 || matteActive(p) || !oraIs(matteTitle(p,0),"彗星 · Comet") ||
        load64(row+136)!=96 || load64(row+144)!=2 || load64(row+152)) { [] return 0; }
    [courierSame,src,layerRead,hints,matteTintHints,row,base,matteTintBase,merged,paper] return courierSame(src,layerRead(0)) && courierSame(hints,matteTintHints(row)) &&
        courierSame(base,matteTintBase(row)) && courierSame(merged,paper[0]);
}

unverified proc courierRecolor(src) uses [layerSlot,tintBeginEdit,tintRecolor,tintUpdate,revision,tintCommit,tintDrop,matteTintOn,matteList,matteTintHints,courierPixel,paper,courierSame,layerRead] {
    [layerSlot] var p = layerSlot(0);
    [tintBeginEdit,p] var draft = tintBeginEdit(p);
    [] var coral = 4294279813;
    [draft,tintRecolor,coral,tintUpdate,revision,tintCommit,p] if (!draft || tintRecolor(draft,368,91,coral,0)<=0 ||
        !tintUpdate(draft,revision[0],0) || !tintCommit(p,draft)) {
        [tintDrop,draft] tintDrop(draft);
        [] return 0;
    }
    [matteTintOn,matteList,p] var row = matteTintOn(matteList(p));
    [row] if (!row) { [] return 0; }
    [matteTintHints,row] var hints = matteTintHints(row);
    [] var hair = 4278190080+5426628;
    [courierPixel,hints,coral,hair,paper,courierSame,src,layerRead] return courierPixel(hints,368,91)==coral && courierPixel(hints,421,104)==coral &&
        courierPixel(hints,539,104)==hair && courierPixel(hints,503,140)==hair &&
        courierPixel(hints,67,389)==1 && courierPixel(paper[0],300,127)==coral &&
        !courierPixel(paper[0],400,33) && courierSame(src,layerRead(0));
}

unverified proc courierRun(src,hints,base,merged) uses [courierBuild,matteTintOn,matteList,layerSlot,copyMem,matteTintBase,docBytes,paper,courierCheck,courierPixel,courierPNG,msg1,classOf,ns,saveORA,createCanvas,loadORA,courierRecolor,paintUndo,courierPreview] {
    [courierBuild,src,hints] if (!courierBuild(src,hints)) { [] return 4; }
    [matteTintOn,matteList,layerSlot] var row = matteTintOn(matteList(layerSlot(0)));
    [row] if (!row) { [] return 5; }
    [copyMem,base,matteTintBase,row,docBytes] copyMem(base,matteTintBase(row),docBytes());
    [copyMem,merged,paper,docBytes] copyMem(merged,paper[0],docBytes());
    [] var hair = 4278190080+5426628;
    [courierCheck,src,hints,base,merged,courierPixel,hair] if (!courierCheck(src,hints,base,merged) || courierPixel(hints,67,389)!=1 ||
        !courierPixel(src,398,53) || courierPixel(src,399,53) || courierPixel(src,400,53) ||
        !courierPixel(src,401,53) || courierPixel(merged,400,33) || courierPixel(merged,400,53)!=hair ||
        courierPixel(base,300,127)!=hair || courierPixel(base,301,300)!=4278190080+5686720 ||
        courierPixel(base,465,300)!=4278190080+5686720) { [] return 6; }
    [courierPNG,merged,src] if (!courierPNG(merged,"build/courier.png") || !courierPNG(src,"build/courier-line.png")) { [] return 7; }
    [msg1,classOf,ns] var ora = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/courier.ora"));
    [saveORA,ora] if (!saveORA(ora)) { [] return 8; }
    [createCanvas,loadORA,ora,courierCheck,src,hints,base,merged] if (!createCanvas(4,4,1) || !loadORA(ora) || !courierCheck(src,hints,base,merged)) { [] return 9; }
    [courierRecolor,src,paintUndo,courierCheck,hints,base,merged] if (!courierRecolor(src) || !paintUndo() || !courierCheck(src,hints,base,merged)) { [] return 10; }
    [courierPreview,src,hints,merged] if (!courierPreview(src,hints,merged)) { [] return 11; }
    [] return 0;
}

unverified proc courierExample() uses [cocoaInit,msg,classOf,graphicsInit,paintInit,controlInit,createCanvas,docBytes,memAlloc,courierRun,memFree] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1340,816);
    [createCanvas] if (!createCanvas(800,600,1)) { [] return 3; }
    [docBytes] var n = docBytes();
    [memAlloc,n] var block = memAlloc(4*n);
    [block] if (!block) { [] return 3; }
    [courierRun,block,n] var result = courierRun(block,block+n,block+2*n,block+3*n);
    [memFree,block] memFree(block);
    [msg,pool] msg(pool,"drain");
    [result] return result;
}
