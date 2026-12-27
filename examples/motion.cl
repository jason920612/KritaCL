// Sunlit carp. Twelve transparent cels, with a short hold at the crest
// and after re-entry. The poster cel is the highest point of the leap.
// Artboard coordinates are top-left, the body and fins use local axes.
buffer swimCurve[1];

unverified proc swimPush(x,y,angle) uses [abiCall,gfx,surface,abiVec,symbol,vec,qvec] {
    [abiCall,gfx,surface] abiCall(gfx[18],surface[0],0,0,0,0,0,0);
    [abiVec,symbol,surface,vec,x,y] abiVec(symbol("CGContextTranslateCTM"),surface[0],0,0,0,0,0,vec(x,y,0,0));
    [abiVec,symbol,surface,qvec,angle] return abiVec(symbol("CGContextRotateCTM"),surface[0],0,0,0,0,0,qvec(angle,0,0,0));
}
unverified proc swimPop() uses [abiCall,gfx,surface] {
    [abiCall,gfx,surface] return abiCall(gfx[20],surface[0],0,0,0,0,0,0);
}
unverified proc swimY(x,y) uses [swimCurve] {
    [x,y,swimCurve] return y+x*x*swimCurve[0]/25600;
}
unverified proc swimStart(x,y) uses [cg,vec,swimY] {
    [cg,vec,x,swimY,y] return cg(10,vec(x,swimY(x,y),0,0));
}
unverified proc arcTo(a,b,x,y) uses [abiVec,symbol,surface,vec,swimY] {
    [abiVec,symbol,surface,vec,a,b,x,y,swimY] return abiVec(symbol("CGContextAddQuadCurveToPoint"),surface[0],0,0,0,0,0,
        vec(a,swimY(a,b),x,swimY(x,y)));
}
unverified proc glaze(rgb,alpha) uses [cg,rgba,qvec] {
    [cg,rgba,rgb] cg(5,rgba(rgb));
    [cg,qvec,alpha] return cg(21,qvec(alpha,0,0,0));
}
unverified proc enamel(rgb,alpha) uses [glaze,abiCall,symbol,surface] {
    [glaze,rgb,alpha] glaze(rgb,alpha);
    [abiCall,symbol,surface] return abiCall(symbol("CGContextFillPath"),surface[0],0,0,0,0,0,0);
}
unverified proc pearl(x,y,rx,ry,rgb,alpha) uses [glaze,swimY,cg,vec] {
    [glaze,rgb,alpha] glaze(rgb,alpha);
    [cg,vec,x,swimY,y,rx,ry] return cg(7,vec(x-rx,swimY(x,y)-ry,2*rx,2*ry));
}
unverified proc finRay(x,y,a,b,u,v,rgb,alpha) uses [cg,rgba,qvec,swimStart,arcTo,abiCall,gfx,surface] {
    [cg,rgba,rgb] cg(8,rgba(rgb));
    [cg,qvec,alpha] cg(21,qvec(alpha,0,0,0));
    [cg,qvec] cg(9,qvec(410,0,0,0));
    [swimStart,x,y] swimStart(x,y);
    [arcTo,a,b,u,v] arcTo(a,b,u,v);
    [abiCall,gfx,surface] return abiCall(gfx[12],surface[0],0,0,0,0,0,0);
}
unverified proc swimColor(rgb) uses [msg,msgV,classOf,rgba] {
    [msg,msgV,classOf,rgba,rgb] return msg(msgV(classOf("NSColor"),"colorWithSRGBRed:green:blue:alpha:",0,0,0,0,rgba(rgb)),"CGColor");
}
unverified proc wash(x,y,xx,yy,a,b,c) uses [msg,msg1,classOf,swimColor,abiCall,abiVec,symbol,gfx,surface,vec,cg,qvec] {
    [msg,classOf] var colors = msg(classOf("NSMutableArray"),"array");
    [msg1,colors,swimColor,a] msg1(colors,"addObject:",swimColor(a));
    [msg1,colors,swimColor,b] msg1(colors,"addObject:",swimColor(b));
    [msg1,colors,swimColor,c] msg1(colors,"addObject:",swimColor(c));
    [abiCall,symbol,gfx,colors] var koiGradient = abiCall(symbol("CGGradientCreateWithColors"),gfx[0],colors,0,0,0,0,0);
    [abiCall,gfx,surface] abiCall(gfx[18],surface[0],0,0,0,0,0,0);
    [cg,qvec] cg(21,qvec(256,0,0,0));
    [abiCall,symbol,surface] abiCall(symbol("CGContextClip"),surface[0],0,0,0,0,0,0);
    [abiVec,symbol,surface,koiGradient,vec,x,y,xx,yy] abiVec(symbol("CGContextDrawLinearGradient"),surface[0],koiGradient,3,0,0,0,vec(x,y,xx,yy));
    [abiCall,gfx,surface] abiCall(gfx[20],surface[0],0,0,0,0,0,0);
    [abiCall,symbol,koiGradient] return abiCall(symbol("CGGradientRelease"),koiGradient,0,0,0,0,0,0);
}

// Confine the rays to the painted membrane while it bends.
unverified proc finWash(x,y,xx,yy,a,b,c) uses [abiCall,symbol,surface,wash,swimPush] {
    [abiCall,symbol,surface] var path = abiCall(symbol("CGContextCopyPath"),surface[0],0,0,0,0,0,0);
    [wash,x,y,xx,yy,a,b,c] wash(x,y,xx,yy,a,b,c);
    [swimPush] swimPush(0,0,0);
    [abiCall,symbol,surface,path] abiCall(symbol("CGContextAddPath"),surface[0],path,0,0,0,0,0);
    [abiCall,symbol,path] abiCall(symbol("CGPathRelease"),path,0,0,0,0,0,0);
    [abiCall,symbol,surface] return abiCall(symbol("CGContextClip"),surface[0],0,0,0,0,0,0);
}

// The two caudal lobes flex in opposite phases. Each ray follows its
// lobe so the thin outer membrane continues moving after the body turns.
unverified proc caudal(flick) uses [swimStart,arcTo,finWash,finRay,enamel,swimPop] {
    [flick] var high = -94+flick;
    [flick] var low = 77-flick/3;
    [swimStart] swimStart(15,-12);
    [arcTo] arcTo(-27,-15,-58,-42);
    [arcTo,high] arcTo(-92,high,-138,high);
    [arcTo,high] arcTo(-112,high+16,-117,-38);
    [arcTo] arcTo(-115,-23,-78,-10);
    [arcTo] arcTo(-53,-1,-82,10);
    [arcTo] arcTo(-116,18,-120,42);
    [arcTo,low] arcTo(-125,low-8,-149,low);
    [arcTo,low] arcTo(-94,low,-60,43);
    [arcTo] arcTo(-27,13,15,12);
    [finWash] finWash(-141,-15,4,24,16770210,16738351,11409228);
    [swimStart] swimStart(-15,-8);
    [arcTo,high] arcTo(-68,-24,-126,high+5);
    [arcTo] arcTo(-94,-24,-15,-8);
    [enamel] enamel(16774074,153);
    [] var i = 0;
    [i] while (i<5) {
        [finRay,i,high] finRay(-6,-11+2*i,-66,-25+4*i,-116+i*6,high+11+i*15,16774587,171-i*22);
        [finRay,i,low] finRay(-6,11-2*i,-70,23-4*i,-116+i*6,low-9-i*12,16775632,166-i*21);
        [i] i = i+1;
    }
    [swimPop] return swimPop();
}

unverified proc koiFins(flick) uses [swimStart,arcTo,finWash,finRay,swimPop] {
    // Arched dorsal and far pelvic fin.
    [swimStart] swimStart(-106,-24);
    [arcTo,flick] arcTo(-65,-33,-74,-78+flick/3);
    [arcTo] arcTo(-38,-72,3,-107);
    [arcTo] arcTo(18,-87,26,-54);
    [finWash] finWash(-18,-99,0,-21,16763739,16672315,9577547);
    [] var i = 0;
    [i] while (i<6) {
        [finRay,i] finRay(19-16*i,-47,-6-11*i,-62,2-13*i,-101+i*(10-i),16774081,177-i*20);
        [i] i = i+1;
    }
    [swimPop] swimPop();
    [swimStart] swimStart(-42,25);
    [arcTo] arcTo(-58,71,-107,67);
    [arcTo] arcTo(-76,50,-83,29);
    [finWash] finWash(-90,70,-57,21,16762437,16732985,11147096);
    [finRay] finRay(-91,62,-71,51,-65,30,16771760,145);
    [swimPop] return swimPop();
}

unverified proc koiContour() uses [swimStart,arcTo] {
    [swimStart] swimStart(-152,-16);
    [arcTo] arcTo(-125,-16,-65,-49);
    [arcTo] arcTo(-8,-83,63,-65);
    [arcTo] arcTo(121,-52,163,-12);
    [arcTo] arcTo(174,-6,167,1);
    [arcTo] arcTo(175,6,162,13);
    [arcTo] arcTo(113,65,40,67);
    [arcTo] arcTo(-17,69,-72,39);
    [arcTo] arcTo(-121,14,-152,16);
    [arcTo] return arcTo(-161,0,-152,-16);
}

unverified proc koiMarkings() uses [swimStart,arcTo,wash,enamel,finRay,pearl] {
    // Scarlet crown and two irregular saddles on the pearl body.
    [swimStart] swimStart(78,-78);
    [arcTo] arcTo(76,-39,101,-24);
    [arcTo] arcTo(103,-6,121,-12);
    [arcTo] arcTo(148,-21,177,2);
    [arcTo] arcTo(170,-61,78,-78);
    [wash] wash(112,-61,138,0,16760134,16736805,14687040);
    [swimStart] swimStart(-21,-82);
    [arcTo] arcTo(-43,-56,-24,-25);
    [arcTo] arcTo(-31,-6,-16,10);
    [arcTo] arcTo(2,28,28,14);
    [arcTo] arcTo(74,8,54,-27);
    [arcTo] arcTo(33,-48,46,-81);
    [wash] wash(14,-72,21,18,16765008,16737064,15541313);
    [swimStart] swimStart(-172,-17);
    [arcTo] arcTo(-118,-65,-61,-54);
    [arcTo] arcTo(-73,-27,-62,-16);
    [arcTo] arcTo(-49,0,-67,9);
    [arcTo] arcTo(-93,12,-87,29);
    [arcTo] arcTo(-110,19,-121,17);
    [arcTo] arcTo(-109,-14,-172,-17);
    [wash] wash(-107,-41,-100,30,16757559,16668217,12852309);
    // Deep blue sumi and the fine dark contour of the gill cover.
    [swimStart] swimStart(36,-81);
    [arcTo] arcTo(43,-37,64,-40);
    [arcTo] arcTo(78,-45,66,-68);
    [arcTo] arcTo(59,-79,36,-81);
    [enamel] enamel(1585749,248);
    [swimStart] swimStart(-65,-49);
    [arcTo] arcTo(-34,-66,-27,-42);
    [arcTo] arcTo(-23,-18,-43,-18);
    [arcTo] arcTo(-67,-15,-65,-49);
    [enamel] enamel(1458775,250);
    [pearl] pearl(-50,18,10,6,1851752,233);
    [pearl] pearl(-34,26,4,3,3368336,185);
    [swimStart] swimStart(100,-29);
    [arcTo] arcTo(72,10,112,39);
    [arcTo] arcTo(80,17,95,-21);
    [enamel] enamel(7549778,131);
    [swimStart] swimStart(95,2);
    [arcTo] arcTo(112,19,142,12);
    [arcTo] arcTo(114,36,95,2);
    [enamel] enamel(16419182,116);
    // Scales follow the same bent spine as the patches.
    [] var row = 0;
    [row] while (row<5) {
        [row] var x = -96+row%2*9;
        [x] while (x<79) {
            [row] var y = -39+row*15;
            [finRay,x,y,row] finRay(x,y,x-13,y+6,x,y+13,16775885,101-13*row);
            [x] x = x+18;
        }
        [row] row = row+1;
    }
    [swimStart] swimStart(-77,-32);
    [arcTo] arcTo(6,-92,86,-45);
    [arcTo] arcTo(14,-68,-77,-32);
    [enamel] return enamel(16777215,115);
}

unverified proc koiHead() uses [pearl,finRay,swimStart,arcTo,enamel] {
    [pearl] pearl(129,-6,13,13,7678268,239);
    [pearl] pearl(129,-6,11,11,16761671,256);
    [pearl] pearl(130,-6,8,9,1054769,256);
    [pearl] pearl(133,-10,3,3,16776945,256);
    [pearl] pearl(126,-3,1,1,16776692,256);
    [pearl] pearl(152,-12,3,2,10434859,220);
    [swimStart] swimStart(168,0);
    [arcTo] arcTo(154,10,144,4);
    [arcTo] arcTo(155,14,168,0);
    [enamel] enamel(9713985,237);
    [finRay] finRay(157,8,159,27,133,27,13264439,244);
    [finRay] return finRay(157,8,145,15,136,13,16758104,229);
}

unverified proc koiPectoral(flick) uses [swimStart,arcTo,finWash,finRay,swimPop] {
    [swimStart] swimStart(61,18);
    [arcTo,flick] arcTo(15,20,3,88+flick/3);
    [arcTo,flick] arcTo(-2,109+flick/3,-24,120+flick/2);
    [arcTo,flick] arcTo(40,123+flick/2,66,49);
    [arcTo] arcTo(78,17,61,18);
    [finWash] finWash(4,113,72,23,16774072,16751911,15282224);
    [] var i = 0;
    [i] while (i<5) {
        [finRay,i,flick] finRay(54+3*i,28+i*2,8+12*i,67,-5+11*i,109+flick/2-9*i,16774331,178-i*16);
        [i] i = i+1;
    }
    [swimPop] return swimPop();
}

unverified proc flyingKoi(t) uses [swimPush,swimPop,swimCurve,swimY,caudal,koiFins,koiContour,wash,abiCall,symbol,surface,koiMarkings,koiHead,koiPectoral,cg,qvec] {
    // A ballistic center of mass. The snout rotates through the apex
    // first, while the tail follows the tangent at the caudal peduncle.
    [t] var dt = t==11 ? -5 : t-4;
    [dt] var pitch = dt<=-4 ? -288 : dt==-3 ? -270 : dt==-2 ? -222 : dt==-1 ? -148 :
        dt==0 ? -33 : dt==1 ? 95 : dt==2 ? 194 : dt==3 ? 247 : 290;
    [dt] var bend = 47-dt*dt*4;
    [bend] if (bend<2) { [] bend = 2; }
    [t] var flick = t%6==0 ? -15 : t%6==1 ? -24 : t%6==2 ? -9 : t%6==3 ? 14 : t%6==4 ? 22 : 5;
    [swimPush,dt,pitch] swimPush(408+47*dt,173+15*dt*dt,pitch);
    [swimCurve,bend] swimCurve[0] = bend;
    [swimPush,swimY,bend,flick] swimPush(-146,swimY(-146,0),-bend*3+flick*2);
    [cg,qvec] cg(14,qvec(230,230,0,0));
    [swimCurve] swimCurve[0] = 0;
    [caudal,flick] caudal(flick);
    [swimPop] swimPop();
    [swimCurve,bend] swimCurve[0] = bend;
    [koiFins,flick] koiFins(flick);
    [koiContour] koiContour();
    [wash] wash(17,-66,5,101,16769698,16776430,8037061);
    [swimPush] swimPush(0,0,0);
    [koiContour] koiContour();
    [abiCall,symbol,surface] abiCall(symbol("CGContextClip"),surface[0],0,0,0,0,0,0);
    [koiMarkings] koiMarkings();
    [swimPop] swimPop();
    [koiHead] koiHead();
    [koiPectoral,flick] koiPectoral(flick);
    [swimCurve] swimCurve[0] = 0;
    [swimPop] return swimPop();
}

// Small wakes from the preceding jump carry over the frame boundary.
unverified proc ripple(cx,age) uses [swimStart,arcTo,enamel,finRay] {
    [age] var width = 54+11*age;
    [age] var depth = 10+age*3;
    [age] var alpha = 242-age*19;
    [swimStart,cx,width] swimStart(cx-width,417);
    [arcTo,cx,width,depth] arcTo(cx-width,417+depth,cx,417+depth);
    [arcTo,cx,width,depth] arcTo(cx+width,417+depth,cx+width,417);
    [arcTo,cx,width,depth] arcTo(cx+width,410+depth,cx,410+depth);
    [arcTo,cx,width,depth] arcTo(cx-width,410+depth,cx-width,417);
    [enamel,alpha] enamel(1276622,alpha);
    [finRay,cx,width,depth,alpha] finRay(cx-width/2,418+depth,cx+width/2,429+depth,cx+width,427,2398390,alpha);
    [finRay,cx,width,depth,alpha] return finRay(cx-width+12,412,cx-width/2,409-depth,cx+width/3,414-depth/2,8583927,alpha);
}

unverified proc waterDrop(x,y,size,lean) uses [swimPush,swimStart,arcTo,wash,pearl,swimPop] {
    [swimPush,x,y,lean] swimPush(x,y,lean);
    [swimStart,size] swimStart(0,-size*2);
    [arcTo,size] arcTo(size*2,0,size/2,size);
    [arcTo,size] arcTo(-size/2,size*2,-size,0);
    [arcTo,size] arcTo(-size,-size,0,-size*2);
    [wash,size] wash(-size,-size,size/2,size,13369343,2547684,688332);
    [pearl,size] pearl(-size/3,-size/2,1+size/5,1+size/4,16777215,225);
    [swimPop] return swimPop();
}

unverified proc splatter(cx,age,side) uses [waterDrop,pearl] {
    // Ballistic droplets have their own release time and initial velocity.
    [] var i = 0;
    [i] while (i<12) {
        [age,i] var k = age-1-i%3;
        [i,side] var vx = side*((i*29+7)%53-26);
        [i] var speed = 48+i*35%48;
        [cx,vx,k] var x = cx+vx*(k+1);
        [k,speed] var y = 404+10*k*k-speed*k;
        [k,y,x] if (k>0 && y<410 && x>24 && x<776) {
            [i] if (i%3==0) { [waterDrop,x,y,i,vx,k] waterDrop(x,y,8-i/3,vx*4+(k<4 ? -400 : 0)); }
            else {
                [pearl,x,y,i] pearl(x,y,3+i%4,3+i%4,1228760,240);
                [pearl,x,y] pearl(x-1,y-2,2,2,14155769,244);
            }
        }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc crest(cx,age,side) uses [swimStart,arcTo,wash,finRay] {
    [age] if (age>6) { [] return 0; }
    [age,side] var height = (11-(age-3)*(age-3))*(side==1 ? 7 : 9);
    [age,side] var dx = (36+age*10)*side;
    [swimStart,cx,side] swimStart(cx-9*side,423);
    [arcTo,cx,dx,height] arcTo(cx+dx/2,405-height,cx+dx,416-height);
    [arcTo,cx,dx,height] arcTo(cx+dx*2/3,432-height,cx+dx*2/3,415-height/3);
    [arcTo,cx,dx,height] arcTo(cx+dx,410-height/2,cx+dx*4/3,420-height/2);
    [arcTo,cx,dx] arcTo(cx+dx*4/5,414,cx+dx*3/2,418);
    [arcTo,cx,dx,side] arcTo(cx+dx/2,441,cx-9*side,423);
    [wash,cx,height] wash(cx,414-height,cx,430,12188927,2743516,1672398);
    [finRay,cx,dx,height] return finRay(cx+dx*3/4,429-height,cx+dx/2,417-height,cx+dx/3,412-height/2,15663099,203);
}

unverified proc pondBed(t) uses [pearl,swimStart,arcTo,wash,enamel,ripple,finRay] {
    [pearl] pearl(400,420,326,39,3786461,79);
    [swimStart] swimStart(90,423);
    [arcTo] arcTo(179,374,354,399);
    [arcTo] arcTo(520,364,716,417);
    [arcTo] arcTo(503,474,365,440);
    [arcTo] arcTo(191,460,90,423);
    [wash] wash(416,391,414,453,1017798,898516,1264299);
    [swimStart] swimStart(192,401);
    [arcTo] arcTo(339,390,410,417);
    [arcTo] arcTo(504,392,641,406);
    [arcTo] arcTo(462,402,406,429);
    [arcTo] arcTo(344,402,192,401);
    [enamel] enamel(9305074,185);
    [pearl,t] pearl(408+47*((t+1)%12-5),420,80,11,1392506,t==10 ? 0 : 105);
    [ripple,t] ripple(213,(t+1)%12);
    [ripple,t] ripple(606,(t+5)%12);
    [finRay] finRay(119,461,192,483,365,465,3524309,179);
    [finRay] return finRay(532,463,668,467,754,429,2134734,146);
}

// A floating lily responds to the splash before settling back down.
unverified proc waterLily(age) uses [swimPush,swimPop,swimStart,arcTo,wash,pearl,finRay] {
    [age] var bob = age==1 ? 2 : age==2 ? -4 : age==3 ? -6 : age==4 ? 3 : age==5 ? 4 : age==6 ? -2 : 0;
    [swimPush,bob] swimPush(653+bob,451+bob,bob*3);
    [pearl] pearl(6,6,71,16,1337756,117);
    [swimStart] swimStart(-1,0);
    [arcTo] arcTo(-27,-4,-57,-5);
    [arcTo] arcTo(-21,-24,44,-11);
    [arcTo] arcTo(88,1,29,13);
    [arcTo] arcTo(-46,25,-60,6);
    [arcTo] arcTo(-27,6,-1,0);
    [wash] wash(15,-14,28,19,11991146,3392655,1206412);
    [finRay] finRay(-5,2,28,3,45,7,14352338,129);
    [finRay] finRay(-3,1,6,7,8,13,14614417,144);
    [pearl] pearl(-33,9,5,2,14811086,208);
    [] var i = -2;
    [i] while (i<=2) {
        [swimPush,i] swimPush(-4,-2,i*141);
        [swimStart] swimStart(0,0);
        [arcTo] arcTo(-22,-18,0,-41);
        [arcTo] arcTo(19,-14,0,0);
        [wash] wash(-4,-35,1,0,16774380,16752828,14760572);
        [swimPop] swimPop();
        [i] i = i+1;
    }
    [pearl] pearl(-4,-13,9,6,16764739,253);
    [swimStart] swimStart(-4,-2);
    [arcTo] arcTo(-39,1,-46,-16);
    [arcTo] arcTo(-19,-20,-4,-2);
    [arcTo] arcTo(3,-16,31,-20);
    [arcTo] arcTo(34,-4,-4,-2);
    [wash] wash(-3,-18,-3,-1,16772591,16755648,15423101);
    [swimPop] return swimPop();
}

unverified proc pondScene(t) uses [pondBed,swimPush,cg,vec,flyingKoi,swimPop,crest,splatter,pearl,finRay,waterLily] {
    [pondBed,t] pondBed(t);
    [swimPush] swimPush(0,0,0);
    [cg,vec] cg(19,vec(0,0,800,421));
    [flyingKoi,t] flyingKoi(t);
    [swimPop] swimPop();
    [t] var launch = (t+1)%12;
    [t] var entry = (t+5)%12;
    [crest,launch] crest(213,launch,-1);
    [crest,launch] crest(213,launch,1);
    [crest,entry] crest(606,entry,-1);
    [crest,entry] crest(606,entry,1);
    [splatter,launch] splatter(213,launch,-1);
    [splatter,entry] splatter(606,entry,1);
    [finRay] finRay(163,425,248,439,343,426,10485751,236);
    [finRay] finRay(422,424,547,443,666,424,10485751,216);
    [pearl,t] pearl(128+t*4,421,35,3,10485751,224);
    [pearl,t] pearl(524+t*3,442,28,2,13434877,197);
    [pearl] pearl(385,456,51,2,4107721,208);
    [waterLily,entry] return waterLily(entry);
}

unverified proc paintPond(t) uses [newBitmap,surface,cg,vec,abiCall,abiVec,symbol,gfx,pondScene,memAlloc,docBytes,releaseImage,layerImport,memFree] {
    [surface,newBitmap] surface[0] = newBitmap(0,1600,1040);
    [surface] if (!surface[0]) { [] return 0; }
    [cg,vec] cg(14,vec(2,-2,0,0));
    [abiVec,symbol,surface,vec] abiVec(symbol("CGContextTranslateCTM"),surface[0],0,0,0,0,0,vec(0,-520,0,0));
    [abiCall,gfx,surface] abiCall(gfx[15],surface[0],1,0,0,0,0,0);
    [pondScene,t] pondScene(t);
    [abiCall,gfx,surface] var sceneImage = abiCall(gfx[3],surface[0],0,0,0,0,0,0);
    [abiCall,gfx,surface] abiCall(gfx[2],surface[0],0,0,0,0,0,0);
    [surface] surface[0] = 0;
    [sceneImage] if (!sceneImage) { [] return 0; }
    [memAlloc,docBytes] var pixels = memAlloc(docBytes());
    [newBitmap,pixels] var bitmap = pixels ? newBitmap(pixels,800,520) : 0;
    [bitmap] if (bitmap) {
        [abiCall,symbol,bitmap] abiCall(symbol("CGContextSetInterpolationQuality"),bitmap,3,0,0,0,0,0);
        [abiVec,gfx,bitmap,sceneImage,vec] abiVec(gfx[13],bitmap,sceneImage,0,0,0,0,vec(0,0,800,520));
        [abiCall,gfx,bitmap] abiCall(gfx[2],bitmap,0,0,0,0,0,0);
    }
    [releaseImage,sceneImage] releaseImage(sceneImage);
    [bitmap,layerImport,pixels] var ok = bitmap && layerImport(pixels);
    [memFree,pixels] memFree(pixels);
    [ok] return ok;
}

unverified proc motionCels() uses [layerAdd,paintPond,installCelHold] {
    [] var i = 0;
    [i] while (i<12) {
        [i,layerAdd] if (i && !layerAdd()) { [] return 0; }
        [i] var t = (i+4)%12;
        [paintPond,t,installCelHold,i] if (!paintPond(t) || !installCelHold(i,t==4 || t==10 ? 2 : 1)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc motionExample() uses [cocoaInit,msg,msg1,classOf,ns,graphicsInit,setExtent,paintInit,setPaperTransparent,motionCels,saveAPNG] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,setExtent,paintInit,setPaperTransparent] var ok = graphicsInit() && setExtent(800,520) && paintInit() && setPaperTransparent(1);
    [ok,motionCels] ok = ok && motionCels();
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/motion.png"));
    [ok,saveAPNG,url] ok = ok && saveAPNG(url,12);
    [msg,pool] msg(pool,"drain");
    [ok] return ok ? 0 : 2;
}
