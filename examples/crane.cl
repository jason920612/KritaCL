// A print built entirely with editable vector shapes. The drawing uses a
// 1200 x 800 coordinate space and absolute cubic controls, like SVG C.
// The same path model and renderer are used by the Pen in the app.
buffer craneState[2]; // drawing error, featured object

unverified proc contour(x,y) uses [pathWork,pathPoint] {
    [pathWork] pathWork[0] = 1;
    [pathWork,pathPoint,x,y] pathWork[1] = pathPoint(x,y);
    [pathWork] pathWork[2] = pathWork[1];
    [pathWork] pathWork[3] = pathWork[1];
    [] return 1;
}
unverified proc cubic(u,v,s,t,x,y) uses [pathWork,pathPoint,craneState] {
    [pathWork] var k = 3*pathWork[0];
    [pathWork,k,pathPoint,u,v] pathWork[k] = pathPoint(u,v);
    [pathPoint,x,y] var p = pathPoint(x,y);
    [p,pathWork] if (p==pathWork[1]) {
        [pathWork,pathPoint,s,t] pathWork[2] = pathPoint(s,t);
        [] return 1;
    }
    [k] if (k>=192) { [craneState] craneState[0] = 1; [] return 0; }
    [pathWork,k,p] pathWork[k+1] = p;
    [pathWork,k,pathPoint,s,t] pathWork[k+2] = pathPoint(s,t);
    [pathWork,k,p] pathWork[k+3] = p;
    [pathWork] pathWork[0] = pathWork[0]+1;
    [] return 1;
}
unverified proc edgeTo(x,y) uses [cubic,pathWork,pathX,pathY] {
    [pathWork] var a = pathWork[pathWork[0]*3-2];
    [cubic,pathX,a,pathY,x,y] return cubic(pathX(a),pathY(a),x,y,x,y);
}
unverified proc printPath(rgb,radius,opacity) uses [pathCommit,craneState] {
    [pathCommit,radius,rgb,opacity] if (!pathCommit(-1,radius ? 20 : 21,radius,rgb,opacity)) {
        [craneState] craneState[0] = 1;
        [] return 0;
    }
    [] return 1;
}
unverified proc fieldColor(rgb) uses [printPath] { [printPath,rgb] return printPath(rgb,0,100); }
unverified proc roundel(x,y,r,c) uses [vectorAdd,craneState] {
    [vectorAdd,x,y,r,c] if (!vectorAdd(9,x-r,y-r,x+r,y+r,0,c,100)) { [craneState] craneState[0] = 1; [] return 0; }
    [] return 1;
}

unverified proc craneSky() uses [contour,cubic,edgeTo,printPath,fieldColor,roundel] {
    [contour] contour(-2,-2);
    [edgeTo] edgeTo(1202,-2);
    [edgeTo] edgeTo(1202,805);
    [edgeTo] edgeTo(-2,805);
    [fieldColor] fieldColor(16180931);
    [roundel] roundel(751,342,264,15425603);
    // Broken bands of light across the rising sun.
    [] var i = 0;
    [i] while (i<8) {
        [i] var r = 178-i*5;
        [i] var y = 395+i*17;
        [contour,r,y] contour(751-r,y);
        [cubic,r,y,i] cubic(730,y-5,817,y-10-i,751+r,y);
        [cubic,y,r] cubic(785,y,658,y+10,751-r,y);
        [printPath,i] printPath(16757864,0,26+i*6);
        [i] i = i+1;
    }
    [contour] contour(880,193);
    [cubic] cubic(1000,184,1061,115,1220,145);
    [edgeTo] edgeTo(1220,195);
    [cubic] cubic(1122,131,1011,213,880,193);
    [printPath] printPath(16774874,0,83);
    [contour] contour(797,215);
    [cubic] cubic(962,235,1095,120,1215,215);
    [printPath] printPath(16775654,1,92);
    [contour] contour(-11,142);
    [cubic] cubic(53,121,118,135,181,177);
    [cubic] cubic(242,216,298,200,355,192);
    [cubic] cubic(203,268,117,149,-11,201);
    [fieldColor] fieldColor(16774874);
    [contour] contour(-5,207);
    [cubic] cubic(147,178,212,274,352,219);
    [printPath] printPath(16776693,2,100);
    [] return 1;
}

unverified proc craneHills() uses [contour,cubic,edgeTo,printPath,fieldColor] {
    [contour] contour(-1,397);
    [cubic] cubic(166,377,318,554,535,508);
    [cubic] cubic(824,449,871,526,1062,421);
    [cubic] cubic(1127,378,1184,360,1208,365);
    [edgeTo] edgeTo(1208,802);
    [edgeTo] edgeTo(-1,802);
    [fieldColor] fieldColor(14133892);
    [contour] contour(-1,460);
    [cubic] cubic(112,487,128,467,283,523);
    [cubic] cubic(485,613,533,475,732,471);
    [cubic] cubic(913,496,978,393,1082,397);
    [cubic] cubic(1146,401,1144,426,1208,426);
    [edgeTo] edgeTo(1208,802);
    [edgeTo] edgeTo(-1,802);
    [fieldColor] fieldColor(9410960);
    [contour] contour(-1,418);
    [cubic] cubic(184,461,228,585,497,532);
    [cubic] cubic(776,473,877,604,1100,492);
    [edgeTo] edgeTo(1210,465);
    [edgeTo] edgeTo(1210,802);
    [edgeTo] edgeTo(-1,802);
    [fieldColor] fieldColor(4682880);
    [contour] contour(-5,520);
    [cubic] cubic(122,497,226,652,481,571);
    [cubic] cubic(674,507,881,637,1230,460);
    [edgeTo] edgeTo(1230,805);
    [edgeTo] edgeTo(-5,805);
    [fieldColor] fieldColor(2510949);
    [contour] contour(-5,584);
    [cubic] cubic(264,629,224,744,603,621);
    [cubic] cubic(765,570,969,715,1210,543);
    [edgeTo] edgeTo(1210,805);
    [edgeTo] edgeTo(-5,805);
    [fieldColor] fieldColor(1125955);
    [] var k = 0;
    [k] while (k<10) {
        [k] var v = k*13;
        [contour,v] contour(-6,523+v);
        [cubic,v] cubic(165,503+v,226,663+v,495,575+v);
        [cubic,v] cubic(651,534+v,933,651+v,1215,475+v);
        [printPath,k] printPath(11198926,1,49-k*4);
        [k] k = k+1;
    }
    [] k = 0;
    [k] while (k<10) {
        [k] var offset = 17*k;
        [contour,offset] contour(-12,686+offset);
        [cubic,offset] cubic(140,722+offset,308,720+offset,522,665+offset);
        [cubic,offset] cubic(806,593+offset,920,763+offset,1230,563+offset);
        [printPath,k] printPath(14926728,1,k%3 ? 41 : 75);
        [k] k = k+1;
    }
    [] return 1;
}

// Three distant silhouettes against a bank of high cloud.
unverified proc distantBird(x,y,u) uses [contour,cubic,fieldColor] {
    [contour,x,y] contour(x,y);
    [cubic,x,y,u] cubic(x-u*2,y-u*4,x-u*6,y-u*3,x-8*u,y-5*u);
    [cubic,x,y,u] cubic(x-5*u,y-u*5,x-u,y-u*4,x+u,y-u*2);
    [cubic,x,y,u] cubic(x+u*2,y-5*u,x+u*4,y-5*u,x+6*u,y-6*u);
    [cubic,x,y,u] cubic(x+5*u,y-u*4,x+2*u,y-4*u,x,y);
    [fieldColor] return fieldColor(1713987);
}

unverified proc craneTail() uses [contour,cubic,edgeTo,fieldColor,printPath] {
    // Legs and toes trail behind the upstroke.
    [] var k = 0;
    [k] while (k<2) {
        [k] var d = k*12;
        [contour,d] contour(435,389+d);
        [cubic,d] cubic(304,391+d,214,409+d,124,421+d);
        [printPath] printPath(1255486,3,100);
        [contour,d] contour(146,418+d);
        [cubic,d] cubic(112,427+d,110,419+d,72,429+d*2);
        [cubic,d] cubic(110,425+d*2,128,430+d,146,418+d);
        [fieldColor] fieldColor(1122872);
        [contour,d] contour(121,421+d);
        [edgeTo,d] edgeTo(82,415+d*2);
        [printPath] printPath(1122872,1,100);
        [k] k = k+1;
    }
    [contour] contour(527,370);
    [cubic] cubic(462,360,346,337,270,327);
    [cubic] cubic(282,343,310,352,349,363);
    [cubic] cubic(326,359,303,363,254,352);
    [cubic] cubic(299,387,366,385,395,392);
    [edgeTo] edgeTo(289,395);
    [cubic] cubic(325,422,468,423,527,370);
    [fieldColor] fieldColor(1452092);
    [contour] contour(311,360);
    [cubic] cubic(352,373,392,365,458,383);
    [printPath] printPath(7574943,1,90);
    [] return 1;
}

unverified proc farWing() uses [contour,cubic,fieldColor,printPath] {
    [contour] contour(550,346);
    [cubic] cubic(615,311,661,372,675,424);
    [cubic] cubic(709,542,789,588,928,632);
    [cubic] cubic(899,641,831,625,798,610);
    [cubic] cubic(816,627,839,639,875,654);
    [cubic] cubic(813,648,753,628,718,601);
    [cubic] cubic(733,622,794,655,816,672);
    [cubic] cubic(751,669,666,612,639,587);
    [cubic] cubic(669,625,732,660,748,677);
    [cubic] cubic(689,667,584,592,550,534);
    [cubic] cubic(528,488,479,388,550,346);
    [fieldColor] fieldColor(1254969);
    [] var k = 0;
    [k] while (k<5) {
        [k] var t = k*36;
        [contour,t] contour(560+t/2,475-t/6);
        [cubic,t] cubic(580+t/2,556-t/8,637+t,621-t/5,719+t,664-t/3);
        [printPath] printPath(7640736,1,78);
        [k] k = k+1;
    }
    [contour] contour(486,360);
    [cubic] cubic(567,322,634,310,678,425);
    [cubic] cubic(713,513,781,589,844,598);
    [cubic] cubic(798,611,730,573,688,524);
    [cubic] cubic(682,536,679,534,664,521);
    [cubic] cubic(660,530,657,540,643,525);
    [cubic] cubic(629,545,622,540,610,527);
    [cubic] cubic(590,556,530,470,486,360);
    [fieldColor] fieldColor(11912899);
    [contour] contour(588,345);
    [cubic] cubic(693,344,678,526,829,592);
    [cubic] cubic(666,554,674,396,588,345);
    [fieldColor] fieldColor(16775647);
    [contour] contour(602,385);
    [cubic] cubic(662,425,654,481,707,538);
    [printPath] printPath(7970724,2,100);
    [] return 1;
}

unverified proc craneBody() uses [contour,cubic,edgeTo,fieldColor,printPath,roundel] {
    // The long neck goes across the sun and ends in a lacquer-red crown.
    [contour] contour(334,375);
    [cubic] cubic(392,350,475,299,591,333);
    [cubic] cubic(659,352,695,338,781,301);
    [cubic] cubic(816,286,826,285,851,270);
    [cubic] cubic(870,252,904,262,912,285);
    [cubic] cubic(911,303,869,302,851,305);
    [cubic] cubic(735,341,661,423,559,419);
    [cubic] cubic(463,414,362,404,334,375);
    [fieldColor] fieldColor(16776169);
    [contour] contour(368,376);
    [cubic] cubic(490,345,577,436,717,352);
    [cubic] cubic(632,441,497,441,368,376);
    [fieldColor] fieldColor(13621968);
    [contour] contour(583,407);
    [cubic] cubic(646,404,733,352,799,322);
    [cubic] cubic(832,304,846,283,882,279);
    [edgeTo] edgeTo(916,284);
    [cubic] cubic(895,311,861,298,834,314);
    [cubic] cubic(748,349,649,420,583,407);
    [fieldColor] fieldColor(1254969);
    [contour] contour(832,283);
    [cubic] cubic(854,249,884,247,906,270);
    [cubic] cubic(874,265,857,280,832,283);
    [fieldColor] fieldColor(12069419);
    [contour] contour(893,270);
    [edgeTo] edgeTo(1066,275);
    [edgeTo] edgeTo(896,294);
    [edgeTo] edgeTo(905,283);
    [fieldColor] fieldColor(14325050);
    [contour] contour(903,284);
    [edgeTo] edgeTo(1066,275);
    [edgeTo] edgeTo(897,294);
    [fieldColor] fieldColor(1582393);
    [contour] contour(908,277);
    [edgeTo] edgeTo(1010,275);
    [printPath] printPath(16774093,1,91);
    [roundel] roundel(882,281,7,1254969);
    [roundel] roundel(882,281,4,16168010);
    [roundel] roundel(882,281,2,1254969);
    [] return 1;
}

unverified proc nearWing() uses [contour,cubic,fieldColor,printPath,craneState,vectorSelected] {
    // Swept primary feathers meet the pale leading edge.
    [contour] contour(523,302);
    [cubic] cubic(382,244,238,308,144,273);
    [cubic] cubic(180,313,272,313,342,309);
    [cubic] cubic(266,326,241,321,205,317);
    [cubic] cubic(267,371,404,322,523,387);
    [fieldColor] fieldColor(1850963);
    [] var j = 0;
    [j] while (j<8) {
        [j] var x = 84+3*(j-3)*(j-3)+8*j;
        [j] var y = 265-27*j;
        [j] var b = 355-23*j;
        [contour,b] contour(480,b);
        [cubic,x,y,b] cubic(327,b-67,x+74,y+60,x,y);
        [cubic,x,y,b] cubic(x+90,y+14,389,b-105,512,b+13);
        [cubic,b] cubic(515,b+22,506,b+25,480,b);
        [fieldColor,j] fieldColor(j%2 ? 1387073 : 2046288);
        [contour,x,y] contour(x+23,y+11);
        [cubic,x,y,b] cubic(x+92,y+39,293,b-80,421,b-16);
        [printPath] printPath(9482931,1,75);
        [j] j = j+1;
    }
    [contour] contour(583,344);
    [cubic] cubic(475,362,388,333,309,301);
    [cubic] cubic(334,299,374,302,388,298);
    [cubic] cubic(346,282,294,282,270,265);
    [cubic] cubic(319,266,376,260,392,266);
    [cubic] cubic(362,250,309,242,264,222);
    [cubic] cubic(334,230,354,218,391,239);
    [cubic] cubic(388,211,352,183,325,172);
    [cubic] cubic(411,177,491,186,583,344);
    [fieldColor] fieldColor(9416372);
    [contour] contour(551,392);
    [cubic] cubic(488,386,390,334,329,300);
    [cubic] cubic(367,307,384,308,408,301);
    [cubic] cubic(375,279,343,270,296,266);
    [cubic] cubic(332,258,367,256,397,265);
    [cubic] cubic(374,238,307,223,264,222);
    [cubic] cubic(315,210,362,216,385,222);
    [cubic] cubic(354,190,294,168,256,162);
    [cubic] cubic(310,156,331,164,370,175);
    [cubic] cubic(337,155,263,120,229,93);
    [cubic] cubic(329,120,412,122,471,174);
    [cubic] cubic(516,214,552,295,630,353);
    [cubic] cubic(613,379,588,395,551,392);
    [fieldColor] fieldColor(16776169);
    [contour] contour(282,124);
    [cubic] cubic(414,142,448,216,472,244);
    [cubic] cubic(421,214,423,177,282,124);
    [fieldColor] fieldColor(13621968);
    [] j = 0;
    [j] while (j<4) {
        [j] var d = j*34;
        [contour,d] contour(376+d/3,184+d);
        [cubic,d] cubic(417+d/2,198+d,436+d/2,219+d,453+d,276+d);
        [cubic,d] cubic(428+d,230+d,442+d/3,226+d,376+d/3,184+d);
        [fieldColor] fieldColor(14016467);
        [j] j = j+1;
    }
    [contour] contour(347,126);
    [cubic] cubic(478,124,531,222,597,307);
    [cubic] cubic(621,336,657,342,692,340);
    [cubic] cubic(631,363,577,332,542,287);
    [cubic] cubic(471,197,418,139,347,126);
    [fieldColor] fieldColor(16776948);
    [craneState,vectorSelected] craneState[1] = vectorSelected();
    [] return 1;
}

unverified proc craneExample(resource) uses [vectorReset,createCanvas,msg1,classOf,ns,craneSky,craneHills,distantBird,craneTail,farWing,craneBody,nearWing,craneState,saveSVG,loadSVG,enterVectorEdit,curveFocus,renderLandscapePreview,uiLanguage,vectorSelected,vectorCount,pathCount] {
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/crane.svg"));
    [vectorReset] vectorReset();
    [createCanvas] if (createCanvas(1200,800,1)!=1) { [] return 0; }
    [resource] if (resource) {
        [craneSky] craneSky();
        [craneHills] craneHills();
        [distantBird] distantBird(1024,111,5);
        [distantBird] distantBird(1084,84,3);
        [distantBird] distantBird(1106,120,2);
        [craneTail] craneTail();
        [farWing] farWing();
        [craneBody] craneBody();
        [nearWing] nearWing();
        [craneState,vectorSelected,url,saveSVG] return !craneState[0] && craneState[1]==vectorSelected() && saveSVG(url);
    }
    [loadSVG,url,vectorCount] if (!loadSVG(url) || vectorCount()<60) { [] return 0; }
    [enterVectorEdit] enterVectorEdit();
    [pathCount,vectorSelected] if (pathCount(vectorSelected())!=4) { [] return 0; }
    [curveFocus] curveFocus(1);
    [renderLandscapePreview] if (!renderLandscapePreview(1440,848,"build/curves.png")) { [] return 0; }
    [uiLanguage] uiLanguage[0] = 1;
    [renderLandscapePreview] return renderLandscapePreview(900,580,"build/curves-small.png");
}
