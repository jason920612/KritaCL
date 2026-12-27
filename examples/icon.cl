// KritaCL application icon. The original paths use a 1024-point artboard,
// with a top-left origin. Paint at 2x, then build the complete mip chain
// by halving the result. No external drawings, fonts or display required.
unverified proc drawUI(w,h) uses [] { [] return 0; }

unverified proc inkStart(x,y) uses [cg,vec] {
    [cg,vec,x,y] return cg(10,vec(x,y,0,0));
}
unverified proc inkLine(x,y) uses [cg,vec] {
    [cg,vec,x,y] return cg(11,vec(x,y,0,0));
}
unverified proc inkCurve(a,b,x,y) uses [abiVec,symbol,surface,vec] {
    [abiVec,symbol,surface,vec,a,b,x,y] return abiVec(symbol("CGContextAddQuadCurveToPoint"),surface[0],0,0,0,0,0,vec(a,b,x,y));
}
unverified proc inkColor(rgb,alpha) uses [qvec] {
    [rgb] var r = rgb/65536%256;
    [rgb] var g = rgb/256%256;
    [rgb] var b = rgb%256;
    [qvec,r,g,b,alpha] return qvec(r+r/128,g+g/128,b+b/128,alpha);
}
unverified proc inkFill(rgb,alpha) uses [cg,inkColor,abiCall,symbol,surface] {
    [cg,inkColor,rgb,alpha] cg(5,inkColor(rgb,alpha));
    [abiCall,symbol,surface] return abiCall(symbol("CGContextFillPath"),surface[0],0,0,0,0,0,0);
}
unverified proc colorRef(rgb,alpha) uses [msg,msgV,classOf,inkColor] {
    [msg,msgV,classOf,inkColor,rgb,alpha] return msg(msgV(classOf("NSColor"),"colorWithSRGBRed:green:blue:alpha:",0,0,0,0,inkColor(rgb,alpha)),"CGColor");
}
unverified proc inkGradient(x,y,xx,yy,a,b,c,d) uses [msg,msg1,classOf,colorRef,abiCall,abiVec,symbol,gfx,surface,vec] {
    [msg,classOf] var colors = msg(classOf("NSMutableArray"),"array");
    [msg1,colors,colorRef,a] msg1(colors,"addObject:",colorRef(a,256));
    [msg1,colors,colorRef,b] msg1(colors,"addObject:",colorRef(b,256));
    [msg1,colors,colorRef,c] msg1(colors,"addObject:",colorRef(c,256));
    [msg1,colors,colorRef,d] msg1(colors,"addObject:",colorRef(d,256));
    [abiCall,symbol,gfx,colors] var ramp = abiCall(symbol("CGGradientCreateWithColors"),gfx[0],colors,0,0,0,0,0);
    [abiCall,gfx,surface] abiCall(gfx[18],surface[0],0,0,0,0,0,0);
    [abiCall,symbol,surface] abiCall(symbol("CGContextClip"),surface[0],0,0,0,0,0,0);
    [abiVec,symbol,surface,ramp,vec,x,y,xx,yy] abiVec(symbol("CGContextDrawLinearGradient"),surface[0],ramp,3,0,0,0,vec(x,y,xx,yy));
    [abiCall,gfx,surface] abiCall(gfx[20],surface[0],0,0,0,0,0,0);
    [abiCall,symbol,ramp] return abiCall(symbol("CGGradientRelease"),ramp,0,0,0,0,0,0);
}
unverified proc inkShadow(dy,blur,alpha) uses [abiVec,symbol,surface,colorRef,vec] {
    [abiVec,symbol,surface,colorRef,alpha,vec,dy,blur] return abiVec(symbol("CGContextSetShadowWithColor"),surface[0],colorRef(197663,alpha),0,0,0,0,vec(0,-dy*2,blur*2,0));
}

// Continuous corners, with broad shoulders and a narrow lit edge.
unverified proc tilePath(inset) uses [inkStart,inkLine,inkCurve] {
    [inset] var lo = 100+inset;
    [inset] var hi = 924-inset;
    [inset] var near = 154+inset*3/4;
    [near] var far = 1024-near;
    [inkStart,lo] inkStart(321,lo);
    [inkLine,lo] inkLine(703,lo);
    [inkCurve,lo,far,near] inkCurve(816,lo,far,near);
    [inkCurve,hi] inkCurve(hi,208,hi,321);
    [inkLine,hi] inkLine(hi,703);
    [inkCurve,hi,far] inkCurve(hi,816,far,far);
    [inkCurve,hi] inkCurve(816,hi,703,hi);
    [inkLine,hi] inkLine(321,hi);
    [inkCurve,hi,near,far] inkCurve(208,hi,near,far);
    [inkCurve,lo] inkCurve(lo,816,lo,703);
    [inkLine,lo] inkLine(lo,321);
    [inkCurve,lo,near] inkCurve(lo,208,near,near);
    [inkCurve,lo] return inkCurve(208,lo,321,lo);
}
unverified proc iconTile() uses [abiCall,gfx,surface,inkShadow,tilePath,inkFill,inkGradient] {
    [abiCall,gfx,surface] abiCall(gfx[18],surface[0],0,0,0,0,0,0);
    [inkShadow] inkShadow(14,22,95);
    [tilePath] tilePath(0);
    [inkFill] inkFill(1183784,256);
    [abiCall,gfx,surface] abiCall(gfx[20],surface[0],0,0,0,0,0,0);
    [tilePath] tilePath(0);
    [inkGradient] inkGradient(490,100,490,924,8686022,4671876,2957387,1381159);
    [tilePath] tilePath(4);
    [inkGradient] return inkGradient(333,75,575,950,3356518,2237522,1513018,1051944);
}

// A single continuous edge keeps the individual streaks inside the arc.
unverified proc arcPath() uses [inkStart,inkCurve] {
    [inkStart] inkStart(652,222);
    [inkCurve] inkCurve(444,253,375,420);
    [inkCurve] inkCurve(308,591,473,652);
    [inkCurve] inkCurve(672,724,840,469);
    [inkCurve] inkCurve(812,711,614,800);
    [inkCurve] inkCurve(441,878,282,755);
    [inkCurve] inkCurve(153,654,195,481);
    [inkCurve] inkCurve(237,313,421,245);
    [inkCurve] return inkCurve(528,206,652,222);
}

// The curved, overlapping bands follow the turn of the stroke, from
// cool turquoise to hot vermilion.
unverified proc iconPaint() uses [arcPath,inkStart,inkCurve,inkGradient,inkFill,abiCall,symbol,gfx,surface] {
    [arcPath] arcPath();
    [inkGradient] inkGradient(361,249,485,813,3602669,2193407,8463094,16727441);
    [abiCall,gfx,surface] abiCall(gfx[18],surface[0],0,0,0,0,0,0);
    [arcPath] arcPath();
    [abiCall,symbol,surface] abiCall(symbol("CGContextClip"),surface[0],0,0,0,0,0,0);

    [inkStart] inkStart(652,222);
    [inkCurve] inkCurve(410,171,245,352);
    [inkCurve] inkCurve(129,492,204,630);
    [inkCurve] inkCurve(215,474,360,400);
    [inkCurve] inkCurve(412,373,467,337);
    [inkCurve] inkCurve(557,260,652,222);
    [inkGradient] inkGradient(555,231,190,592,10354656,2292711,1557503,2254578);

    [inkStart] inkStart(505,260);
    [inkCurve] inkCurve(298,350,329,571);
    [inkCurve] inkCurve(346,687,512,734);
    [inkCurve] inkCurve(311,728,286,584);
    [inkCurve] inkCurve(258,384,505,260);
    [inkGradient] inkGradient(471,260,296,708,3800296,2464252,6506746,12865012);

    [inkStart] inkStart(208,649);
    [inkCurve] inkCurve(322,774,483,685);
    [inkCurve] inkCurve(541,652,612,636);
    [inkCurve] inkCurve(770,593,840,469);
    [inkCurve] inkCurve(819,669,611,758);
    [inkCurve] inkCurve(323,875,208,649);
    [inkGradient] inkGradient(236,751,792,575,7745270,14299354,16728427,16755519);

    [inkStart] inkStart(316,775);
    [inkCurve] inkCurve(482,857,670,681);
    [inkCurve] inkCurve(812,557,840,469);
    [inkCurve] inkCurve(819,728,619,808);
    [inkCurve] inkCurve(448,872,316,775);
    [inkGradient] inkGradient(411,854,829,521,15476908,16725845,16742429,16767830);

    [inkStart] inkStart(245,433);
    [inkCurve] inkCurve(322,301,494,260);
    [inkCurve] inkCurve(344,311,245,433);
    [inkFill] inkFill(14221307,145);
    [inkStart] inkStart(417,762);
    [inkCurve] inkCurve(631,709,802,538);
    [inkCurve] inkCurve(650,720,417,762);
    [inkFill] inkFill(16768166,163);
    [inkStart] inkStart(387,803);
    [inkCurve] inkCurve(531,836,710,650);
    [inkCurve] inkCurve(570,831,387,803);
    [inkFill] inkFill(16772797,180);
    [abiCall,gfx,surface] return abiCall(gfx[20],surface[0],0,0,0,0,0,0);
}

// The brush has its own coordinates along the shaft. Its pointed tuft
// curves toward the end of the paint stroke instead of a straight cone.
unverified proc tuftPath() uses [inkStart,inkCurve,inkLine] {
    [inkStart] inkStart(-8,-5);
    [inkCurve] inkCurve(24,4,60,-43);
    [inkCurve] inkCurve(97,-94,172,-53);
    [inkLine] inkLine(172,53);
    [inkCurve] inkCurve(75,111,-8,-5);
    [] return 0;
}
unverified proc brushTuft() uses [tuftPath,inkGradient,inkStart,inkCurve,inkFill] {
    [tuftPath] tuftPath();
    [inkGradient] inkGradient(29,-24,161,39,16770694,16733031,13970895,6889909);
    [inkStart] inkStart(-8,-5);
    [inkCurve] inkCurve(52,60,103,16);
    [inkCurve] inkCurve(140,-15,172,10);
    [inkCurve] inkCurve(115,97,-8,-5);
    [inkFill] inkFill(16730984,134);
    [inkStart] inkStart(22,1);
    [inkCurve] inkCurve(44,4,85,-36);
    [inkCurve] inkCurve(118,-67,161,-43);
    [inkCurve] inkCurve(117,-58,86,-26);
    [inkCurve] inkCurve(52,8,22,1);
    [inkFill] inkFill(16776131,194);
    [inkStart] inkStart(85,1);
    [inkCurve] inkCurve(124,-36,160,-16);
    [inkCurve] inkCurve(121,-28,85,1);
    [inkFill] return inkFill(16109567,162);
}

unverified proc barrelPath() uses [inkStart,inkCurve,inkLine] {
    [inkStart] inkStart(258,-58);
    [inkLine] inkLine(562,-48);
    [inkCurve] inkCurve(609,-46,609,0);
    [inkCurve] inkCurve(609,46,562,48);
    [inkLine] return inkLine(258,58);
}

unverified proc ferrulePath(a,b,ra,rb) uses [inkStart,inkLine,inkCurve] {
    [inkStart,a,ra] inkStart(a,-ra);
    [inkLine,b,rb] inkLine(b,-rb);
    [inkCurve,b,rb] inkCurve(b+17,0,b,rb);
    [inkLine,a,ra] inkLine(a,ra);
    [inkCurve,a,ra] return inkCurve(a+17,0,a,-ra);
}

unverified proc iconBrush() uses [abiCall,abiVec,symbol,surface,vec,qvec,gfx,inkShadow,tuftPath,barrelPath,ferrulePath,inkFill,inkGradient,inkStart,inkLine,inkCurve,brushTuft] {
    [abiCall,gfx,surface] abiCall(gfx[18],surface[0],0,0,0,0,0,0);
    [abiVec,symbol,surface,vec] abiVec(symbol("CGContextTranslateCTM"),surface[0],0,0,0,0,0,vec(393,614,0,0));
    [abiVec,symbol,surface,qvec] abiVec(symbol("CGContextRotateCTM"),surface[0],0,0,0,0,0,qvec(-201,0,0,0));
    [abiCall,gfx,surface] abiCall(gfx[18],surface[0],0,0,0,0,0,0);
    [inkShadow] inkShadow(13,20,206);
    [tuftPath] tuftPath();
    [ferrulePath] ferrulePath(146,283,56,59);
    [barrelPath] barrelPath();
    [inkFill] inkFill(2302540,256);
    [abiCall,gfx,surface] abiCall(gfx[20],surface[0],0,0,0,0,0,0);

    [brushTuft] brushTuft();
    [barrelPath] barrelPath();
    [inkGradient] inkGradient(380,-54,380,54,14935807,16777215,15397631,10266332);
    [inkStart] inkStart(295,-34);
    [inkLine] inkLine(560,-27);
    [inkCurve] inkCurve(588,-26,598,-6);
    [inkCurve] inkCurve(577,-17,550,-16);
    [inkLine] inkLine(295,-17);
    [inkFill] inkFill(16777215,243);

    [ferrulePath] ferrulePath(148,285,55,59);
    [inkGradient] inkGradient(210,-55,210,58,8945074,15265535,10332900,4801927);
    [ferrulePath] ferrulePath(149,158,56,56);
    [inkGradient] inkGradient(156,-56,156,56,13552895,16775935,12764400,7632325);
    [ferrulePath] ferrulePath(161,165,55,55);
    [inkFill] inkFill(4469622,114);
    [ferrulePath] ferrulePath(253,273,59,59);
    [inkGradient] inkGradient(260,-59,260,59,4144499,6509972,4338544,2434125);
    [ferrulePath] ferrulePath(273,282,59,59);
    [inkGradient] inkGradient(280,-59,280,59,13487103,16777215,12831219,7630779);
    [abiCall,gfx,surface] return abiCall(gfx[20],surface[0],0,0,0,0,0,0);
}

unverified proc iconMaster() uses [newBitmap,surface,cg,vec,symbol,abiVec,iconTile,iconPaint,iconBrush,gfx,abiCall] {
    [surface,newBitmap] surface[0] = newBitmap(0,2048,2048);
    [surface] if (!surface[0]) { [] return 0; }
    [cg,vec] cg(14,vec(2,-2,0,0));
    [abiVec,symbol,surface,vec] abiVec(symbol("CGContextTranslateCTM"),surface[0],0,0,0,0,0,vec(0,-1024,0,0));
    [iconTile] iconTile();
    [iconPaint] iconPaint();
    [iconBrush] iconBrush();
    [abiCall,gfx,surface] var image = abiCall(gfx[3],surface[0],0,0,0,0,0,0);
    [abiCall,gfx,surface] abiCall(gfx[2],surface[0],0,0,0,0,0,0);
    [surface] surface[0] = 0;
    [image] return image;
}

unverified proc iconReduce(image,size) uses [newBitmap,abiCall,symbol,abiVec,gfx,vec] {
    [newBitmap,size] var bitmap = newBitmap(0,size,size);
    [bitmap] if (!bitmap) { [] return 0; }
    [abiCall,symbol,bitmap] abiCall(symbol("CGContextSetInterpolationQuality"),bitmap,3,0,0,0,0,0);
    [abiVec,gfx,bitmap,image,vec,size] abiVec(gfx[13],bitmap,image,0,0,0,0,vec(0,0,size,size));
    [abiCall,gfx,bitmap] var result = abiCall(gfx[3],bitmap,0,0,0,0,0,0);
    [abiCall,gfx,bitmap] abiCall(gfx[2],bitmap,0,0,0,0,0,0);
    [result] return result;
}

unverified proc iconFile(image,points,retina) uses [capture,put,num,finish,ns,msg1,classOf,savePNG] {
    [capture] capture();
    [put] put("build/KritaCL.iconset/icon_");
    [num,points] num(points);
    [put] put("x");
    [num,points] num(points);
    [retina,put] put(retina ? "@2x.png" : ".png");
    [msg1,classOf,ns,finish] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns(finish()));
    [savePNG,image,url] return savePNG(image,url);
}

unverified proc iconSet() uses [iconMaster,iconReduce,releaseImage,iconFile] {
    [iconMaster] var image = iconMaster();
    [image] if (!image) { [] return 0; }
    [] var size = 1024;
    [] var ok = 1;
    [size,ok] while (size>=16 && ok) {
        [iconReduce,image,size] var child = iconReduce(image,size);
        [releaseImage,image] releaseImage(image);
        [child] if (!child) { [] return 0; }
        [child] image = child;
        [size] if (size!=1024 && size!=64) { [iconFile,image,size] ok = iconFile(image,size,0); }
        [size,ok] if (ok && size!=128 && size!=16) { [iconFile,image,size] ok = iconFile(image,size/2,1); }
        [size] size = size/2;
    }
    [releaseImage,image] releaseImage(image);
    [ok] return ok;
}

unverified proc makeIcon() uses [cocoaInit,msg,classOf,graphicsInit,iconSet] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,iconSet] var ok = graphicsInit() && iconSet();
    [msg,pool] msg(pool,"drain");
    [ok] return ok ? 0 : 2;
}
