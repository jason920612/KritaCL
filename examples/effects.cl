// Three more studies on the same warm paper as brushes.cl. All artwork,
// including the small sample strips, passes through the live brush engines.
unverified proc studyDab(x,y,r,color,opacity) uses [paintDown,paintUp] {
    [paintDown,x,y,r,color,opacity] paintDown(x,y,r,color,opacity,0);
    [paintUp] return paintUp();
}

// Four silhouettes in the haze. Short irregularities keep the contours
// distinct even where two washes are close in value.
unverified proc studyRidgeY(band,x) uses [affineSin,viewAbs] {
    [band,x] var a = x+57*band;
    [a,affineSin] var fine = (4*affineSin(a*13)+2*affineSin(a*28)+affineSin(a*59))/16777216;
    [band] if (!band) {
        [viewAbs,x] var left = 157+viewAbs(x-193)*7/10;
        [viewAbs,x] var middle = 179+viewAbs(x-242)*4/5;
        [viewAbs,x] var right = 170+viewAbs(x-362)*7/10;
        [left,middle] if (middle<left) { [middle] left = middle; }
        [left,right,fine] return (left<right ? left : right)+fine;
    }
    [a,affineSin] var swell = 9*affineSin(3*a)/16777216;
    [band,x,swell,fine,viewAbs] return band==1 ? 193+(x-145)*7/20+swell+fine/2 :
        band==2 ? 206+(376-x)*7/16+swell+fine/2 :
        band==3 ? 342-viewAbs(x-255)*3/5+swell/2+fine/3 : 361+(x-257)/5+swell/3+fine/4;
}

// Traverse the full contour in one wet pass. The paper grain and pooling
// are produced by the watercolor engine, without a bitmap texture.
unverified proc studyRidge(band,base,r,color,opacity) uses [studyRidgeY,paintDown,paintMove,paintUp] {
    [band] var x = band%2 ? 104 : 406;
    [band,r] var step = band%2 ? r : -r;
    [paintDown,x,base,r,color,opacity] paintDown(x,base,r,color,opacity,0);
    [x] while (x>=104 && x<=406) {
        [studyRidgeY,band,x] var y = studyRidgeY(band,x);
        [base,y] if (y<base) {
            [paintMove,x,y,r] paintMove(x,y+r);
            [paintMove,x,base] paintMove(x,base);
        }
        [x,step] x = x+step;
    }
    [paintUp] return paintUp();
}

unverified proc studyFir(x,y,size) uses [paintDown,paintMove,paintUp,setPenPressure] {
    [setPenPressure] setPenPressure(102);
    [x,y,size,paintDown] paintDown(x,y-size,size>34 ? 2 : 1,1319999,100,0);
    [] var tier = 1;
    [tier] while (tier<12) {
        [size,tier] var half = (size*tier)/82+1;
        [setPenPressure,tier] setPenPressure(142+tier*10);
        [y,size,tier] var at = y-size+size*tier/12;
        [paintMove,x,half,at,size] paintMove(x-half,at+size/10);
        [paintMove,x,at] paintMove(x,at);
        [paintMove,x,half,at,size] paintMove(x+half,at+size/10);
        [paintMove,x,at,size] paintMove(x,at+size/9);
        [tier] tier = tier+1;
    }
    [paintUp] paintUp();
    [setPenPressure] return setPenPressure(256);
}

unverified proc waterStudy() uses [setBrushStyle,setWaterWetness,selectEllipse,studyStroke,studyDab,studyRidge,studyRidgeY,studyFir,deselect,layerAdd,viewAbs] {
    [setBrushStyle] setBrushStyle(8);
    [selectEllipse] selectEllipse(115,90,395,370);
    [setWaterWetness] setWaterWetness(48);
    [studyStroke] studyStroke(88,183,421,171,100,16637883,100);
    [setWaterWetness] setWaterWetness(85);
    [studyStroke] studyStroke(106,62,421,65,65,16490629,85);
    [studyDab] studyDab(303,154,56,16761448,52);
    [studyDab] studyDab(303,154,38,16490629,60);
    [setWaterWetness] setWaterWetness(60);
    [studyDab] studyDab(303,154,26,16735555,100);
    [studyDab] studyDab(303,154,26,16735555,94);
    [studyStroke] studyStroke(355,142,295,143,2,16644589,85);
    [studyStroke] studyStroke(348,148,314,147,1,16644589,95);
    [layerAdd] layerAdd();
    [setWaterWetness] setWaterWetness(41);
    [studyRidge] studyRidge(0,375,3,6841505,90);
    [studyRidge] studyRidge(0,375,4,6459311,73);
    [setWaterWetness] setWaterWetness(81);
    [studyStroke] studyStroke(258,214,192,192,19,16644589,72);
    [setWaterWetness] setWaterWetness(39);
    [studyRidge] studyRidge(1,375,4,6459311,100);
    [studyRidge] studyRidge(1,375,6,549494,95);
    [setWaterWetness] setWaterWetness(72);
    [studyStroke] studyStroke(113,257,320,230,14,16644589,72);
    [layerAdd] layerAdd();
    [setWaterWetness] setWaterWetness(26);
    [studyRidge] studyRidge(2,375,3,230550,100);
    [studyRidge] studyRidge(2,375,5,549494,100);
    [setWaterWetness] setWaterWetness(72);
    [studyStroke] studyStroke(406,269,89,262,9,16644589,83);
    [studyStroke] studyStroke(99,324,426,326,61,312494,74);
    [studyStroke] studyStroke(413,323,101,326,61,6459311,75);
    [studyStroke] studyStroke(96,349,394,336,45,549494,85);
    [setWaterWetness] setWaterWetness(28);
    [] var i = 0;
    [i] while (i<29) {
        [i] var x = 280-i+((i+91)*(i+13)*23)%32;
        [i] var y = 267+i+i*i/38;
        [i] var span = 3+i*23%15;
        [studyStroke,x,y,span,i] studyStroke(x,y,x+span,y,1,i%2 ? 16771764 : 16644589,32+i*13%34);
        [i] i = i+1;
    }
    [layerAdd] layerAdd();
    [setWaterWetness] setWaterWetness(35);
    [studyRidge] studyRidge(3,375,4,671833,100);
    [studyRidge] studyRidge(3,375,5,671833,100);
    [studyRidge] studyRidge(3,375,7,671833,100);
    [setWaterWetness] setWaterWetness(8);
    [] i = 0;
    [i] while (i<61) {
        [i] var x = 131+i*4;
        [x] if (x<235 || x>300) {
            [studyFir,x,studyRidgeY,i,viewAbs] studyFir(x,studyRidgeY(3,x)+7,
                9+(i*i*13%31)*viewAbs(x-253)/120);
        }
        [i] i = i+1;
    }
    [studyFir] studyFir(156,298,43);
    [studyFir] studyFir(169,302,56);
    [studyFir] studyFir(180,312,43);
    [studyFir] studyFir(185,315,31);
    [studyFir] studyFir(201,317,37);
    [studyFir] studyFir(345,299,36);
    [studyRidge] studyRidge(4,375,4,1059149,100);
    [studyRidge] studyRidge(4,375,3,1059149,100);
    [studyFir] studyFir(198,348,49);
    [studyFir] studyFir(214,355,64);
    [studyFir] studyFir(229,360,33);
    [studyFir] studyFir(237,360,45);
    [studyFir] studyFir(250,365,36);
    [studyFir] studyFir(258,369,23);
    [studyStroke] studyStroke(232,135,237,138,1,671833,88);
    [studyStroke] studyStroke(237,138,242,135,1,671833,88);
    [studyStroke] studyStroke(248,126,251,128,1,671833,78);
    [studyStroke] studyStroke(251,128,255,126,1,671833,78);
    [deselect] deselect();
    [] i = 0;
    [i] while (i<5) {
        [setWaterWetness,i] setWaterWetness(68-i*6);
        [studyDab,i] studyDab(127+i*64,441,44,i==0 ? 16735555 : i==1 ? 16761448 :
            i==2 ? 6841505 : i==3 ? 230550 : 671833,98);
        [i] i = i+1;
    }
    [] return 1;
}

// Each of the three loops follows part of the same trefoil projection.
// Overlap the tapered ends so that the bundles interleave at the crossings.
unverified proc studyLoop(start,color,r,orbit,count) uses [setParticleCount,affineSin,setPenPressure,paintDown,paintMove,paintUp] {
    [setParticleCount,count] setParticleCount(count);
    [] var t = 0;
    [t] while (t<=168) {
        [start,t] var a = start+t-24;
        [orbit,affineSin,a] var x = 720+orbit*(affineSin(a)+2*affineSin(2*a))/16777216;
        [orbit,affineSin,a] var y = 247+orbit*(affineSin(a+90)-2*affineSin(2*a+90))/16777216;
        [setPenPressure,affineSin,t] setPenPressure(15+241*affineSin(t*180/168)/16777216);
        [t] if (!t) { [paintDown,x,y,r,color] paintDown(x,y,r,color,100,0); }
        else { [paintMove,x,y] paintMove(x,y); }
        [t] t = t+2;
    }
    [paintUp] return paintUp();
}

unverified proc studyFilament(color,phase) uses [affineSin,setPenPressure,paintDown,paintMove,paintUp] {
    [] var t = 0;
    [t] while (t<=360) {
        [t,phase,affineSin] var y = 441+13*affineSin(t*2+phase)/16777216;
        [setPenPressure,t,affineSin] setPenPressure(26+230*affineSin(t/2)/16777216);
        [t] if (!t) { [paintDown,y,color] paintDown(540,y,20,color,100,0); }
        else { [paintMove,t,y] paintMove(540+t,y); }
        [t] t = t+3;
    }
    [paintUp] return paintUp();
}

unverified proc particleStudy() uses [setBrushStyle,studyLoop,setParticleCount,studyFilament,setPenPressure] {
    [setBrushStyle] setBrushStyle(9);
    [studyLoop] studyLoop(0,237479,34,42,58);
    [studyLoop] studyLoop(120,15544180,34,42,58);
    [studyLoop] studyLoop(240,4796824,34,42,58);
    [studyLoop] studyLoop(0,312494,18,39,34);
    [studyLoop] studyLoop(120,13900389,18,39,30);
    [studyLoop] studyLoop(240,1465324,18,39,34);
    [studyLoop] studyLoop(20,671833,8,44,12);
    [studyLoop] studyLoop(140,16154148,8,44,12);
    [studyLoop] studyLoop(260,6754700,8,44,12);
    [setParticleCount] setParticleCount(24);
    [studyFilament] studyFilament(237479,55);
    [studyFilament] studyFilament(15544180,0);
    [studyFilament] studyFilament(4796824,-55);
    [setPenPressure] return setPenPressure(256);
}

// Fit the large flowers first, then tuck smaller ones into remaining
// gaps. One fixed seed keeps both their positions and palette repeatable.
buffer studyFlowers[1200];
unverified proc studyRoom(n,x,y,r) uses [studyFlowers] {
    [x,y,r] if (x*x+y*y>(141-r)*(141-r)) { [] return 0; }
    [] var i = 0;
    [i,n] while (i<n) {
        [x,studyFlowers,i] var dx = x-studyFlowers[i*3];
        [y,studyFlowers,i] var dy = y-studyFlowers[i*3+1];
        [r,studyFlowers,i] var gap = r+studyFlowers[i*3+2];
        [dx,dy,gap] if ((dx*dx+dy*dy)*100<gap*gap*82) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc studyFlowersLayout() uses [studyRoom,studyFlowers] {
    [] var n = 0;
    [] var seed = 4783;
    [] var r = 29;
    [r] while (r>4) {
        [] var i = 0;
        [i,n] while (i<620 && n<400) {
            [seed] seed = seed*48271%2147483647;
            [seed] var x = seed%281-140;
            [seed] seed = seed*48271%2147483647;
            [seed] var y = seed%281-140;
            [studyRoom,n,x,y,r] if (studyRoom(n,x,y,r)) {
                [studyFlowers,n,x] studyFlowers[3*n] = x;
                [studyFlowers,n,y] studyFlowers[3*n+1] = y;
                [studyFlowers,n,r] studyFlowers[3*n+2] = r;
                [n] n = n+1;
            }
            [i] i = i+1;
        }
        [r] r = r*4/5;
    }
    [n] return n;
}
unverified proc studyPalette(a,b,level) uses [] {
    [a,b,level] var r = (a/65536*(100-level)+b/65536*level)/100;
    [a,b,level] var g = (a/256%256*(100-level)+b/256%256*level)/100;
    [a,b,level] var blue = (a%256*(100-level)+b%256*level)/100;
    [r,g,blue] return r*65536+g*256+blue;
}
unverified proc studyPetals(value) uses [studyPalette,uiClamp] {
    [uiClamp,value] var v = uiClamp(value,0,240);
    [v,studyPalette] return v<50 ? studyPalette(16761448,15952726,2*v) :
        v<100 ? studyPalette(15952726,15809900,2*v-100) :
        v<160 ? studyPalette(15809900,12329055,(v-100)*100/60) :
        studyPalette(12329055,4398169,(v-160)*100/80);
}
unverified proc customStudy() uses [setBrushStyle,setCustomStrength,studyFlowersLayout,studyFlowers,studyDab,studyPetals] {
    [setBrushStyle] setBrushStyle(10);
    [setCustomStrength] setCustomStrength(100);
    [studyFlowersLayout] var n = studyFlowersLayout();
    [n] while (n) {
        [n] n = n-1;
        [studyFlowers,n] var x = studyFlowers[3*n];
        [studyFlowers,n] var y = studyFlowers[3*n+1];
        [studyFlowers,n] var r = studyFlowers[3*n+2];
        [x,y,n] var light = ((x+68)*(x+68)+(y+64)*(y+64))/170+n*73%43-15;
        [studyDab,x,y,r,studyPetals,light] studyDab(1185+x,230+y,r+1,studyPetals(light),100);
        [r] if (r>=13) { [studyDab,x,y,r] studyDab(1185+x,230+y,r/4,16771764,93); }
    }
    [] var i = 0;
    [i] while (i<7) {
        [studyDab,i,studyPetals] studyDab(1010+43*i+i*i*2,441,11+4*i,studyPetals(40*i),100);
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc effectExample() uses [cocoaInit,msg,msg1,classOf,graphicsInit,setExtent,paintInit,bucket,waterStudy,particleStudy,customStudy,beginUI,snapshot,abiVec,gfx,surface,vec,releaseImage,swatchLabel,rect,abiCall,finishUI,ns,savePNG] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [setExtent,graphicsInit] if (!setExtent(1440,510) || !graphicsInit()) { [] return 2; }
    [paintInit] var pixels = paintInit();
    [pixels,bucket] if (!pixels || !bucket(0,0,16513782,100)) { [] return 3; }
    [waterStudy] waterStudy();
    [particleStudy] particleStudy();
    [customStudy] customStudy();
    [beginUI] if (!beginUI(1440,510,1)) { [] return 4; }
    [snapshot,pixels] var img = snapshot(pixels,1440,510);
    [abiVec,gfx,surface,img,vec] abiVec(gfx[13],surface[0],img,0,0,0,0,vec(0,0,1440,510));
    [releaseImage,img] releaseImage(img);
    [rect] rect(487,32,1,440,14606043);
    [rect] rect(952,32,1,440,14606043);
    [swatchLabel] swatchLabel(74,"水彩筆","WATERCOLOR",16735555,230550,671833);
    [swatchLabel] swatchLabel(537,"粒子筆","PARTICLES",237479,15544180,4796824);
    [swatchLabel] swatchLabel(1002,"自訂筆","CODE BRUSH",16761448,15809900,4398169);
    [abiCall,gfx,surface] img = abiCall(gfx[3],surface[0],0,0,0,0,0,0);
    [finishUI] finishUI();
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/effects.png"));
    [savePNG,img,url] var ok = savePNG(img,url);
    [releaseImage,img] releaseImage(img);
    [msg,pool] msg(pool,"drain");
    [ok] return ok ? 0 : 5;
}
