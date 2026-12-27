// Northern Lights. The ten planes are ordinary editable paint layers.
// Render the sky with the same preset and line as the on-canvas tool.
// All other elements use the document's premultiplied pixel format.
unverified proc auroraInk(p,x,y,rgb,alpha) uses [toolWrite,load32,brushMix,planeAt] {
    [x,y,alpha] if (x<0 || x>=1200 || y<0 || y>=800 || alpha<=0) { [] return 0; }
    [x,y] var i = 1200*y+x;
    [rgb] var ink = 4278190080+rgb;
    [alpha] if (alpha<255) {
        [brushMix,load32,p,i,ink,alpha,planeAt] ink = brushMix(load32(planeAt(p),i*4),ink,alpha);
    }
    [toolWrite,p,i,ink] return toolWrite(p,i,ink);
}

unverified proc auroraSky(p) uses [rampPreset,ramp,rampPrepare,rampPixel,toolWrite] {
    [rampPreset] if (!rampPreset(2,0,16777215)) { [] return 0; }
    [ramp] ramp[2] = 0;
    [ramp] ramp[3] = 0;
    [ramp] ramp[4] = 0;
    [rampPrepare] if (!rampPrepare(600,80,600,575)) { [] return 0; }
    [] var y = 0;
    [y] while (y<800) {
        // This gradient is vertical. Every pixel in a row has the same value.
        [rampPixel,y] var color = rampPixel(0,y);
        [] var x = 0;
        [x] while (x<1200) {
            [toolWrite,p,x,y,color] toolWrite(p,1200*y+x,color);
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

// Soft radial bloom. Use the square of the remaining falloff so the edge
// vanishes smoothly. Sparkle tips sit over a much fainter round halo.
unverified proc auroraGlow(p,cx,cy,r,rgb,strength) uses [auroraInk] {
    [r] var y = -r;
    [y,r] while (y<=r) {
        [r] var x = -r;
        [x,r] while (x<=r) {
            [x,y,r] var t = r*r-x*x-y*y;
            [t] if (t>0) {
                [auroraInk,p,cx,x,cy,y,rgb,strength,t,r] auroraInk(p,cx+x,cy+y,rgb,strength*t*t/(r*r*r*r));
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

unverified proc auroraStars(p) uses [auroraInk,auroraGlow,uiClamp] {
    [] var seed = 7263;
    [] var i = 0;
    [i] while (i<1320) {
        [seed] seed = seed*48271%2147483647;
        [seed] var x = seed%1200;
        [seed] seed = seed*48271%2147483647;
        [seed] var y = seed%379;
        [seed] var c = seed%7 ? 13367807 : 16772781;
        [seed,y] var a = (50+seed%200)*(405-y)/405;
        [i] if (i<82) {
            [i] var radius = i<11 ? 4+i%6 : 1;
            [auroraGlow,p,x,y,radius,c] auroraGlow(p,x,y,radius+4,c,39);
            [radius] var k = -radius;
            [k,radius] while (k<=radius) {
                [radius,k] var light = 170*(radius+1-(k<0 ? -k : k))/(radius+1);
                [auroraInk,p,x,y,k,c,light] auroraInk(p,x,y+k,c,light);
                [auroraInk,p,x,y,k,c,light] auroraInk(p,x+k,y,c,light);
                [k] k = k+1;
            }
            [] a = 255;
        }
        [auroraInk,p,x,y,c,a] auroraInk(p,x,y,c,a);
        [i] i = i+1;
    }
    [auroraGlow,p] auroraGlow(p,319,127,128,7783935,27);
    [auroraGlow,p] auroraGlow(p,319,127,78,16776918,33);
    [] var dy = -40;
    [dy] while (dy<=40) {
        [] var dx = -40;
        [dx] while (dx<=40) {
            [uiClamp,dx,dy] var diskAlpha = uiClamp((1519-dx*dx-dy*dy)*3,0,255);
            [uiClamp,dx,dy] var cut = uiClamp(((dx-15)*(dx-15)+(dy+10)*(dy+10)-1392)*3,0,255);
            [auroraInk,p,dx,dy,diskAlpha,cut] auroraInk(p,319+dx,127+dy,16776160,diskAlpha*cut/255);
            [dx] dx = dx+1;
        }
        [dy] dy = dy+1;
    }
    [] return 1;
}

// Sample each monotone cubic once. Heights in Q6 let us keep the
// luminous edge continuous even along the flattest part of the arc.
buffer auroraHeights[1601];
unverified proc auroraArc(x0,y0,a,b,c,d,x1,y1) uses [auroraHeights] {
    [] var v = 0;
    [v] while (v<=2048) {
        [v] var u = 2048-v;
        [u,v,x0,a,c,x1] var x = (u*u*u*x0+3*u*u*v*a+3*u*v*v*c+v*v*v*x1+8589934592*200+4294967296)/8589934592;
        [auroraHeights,x,u,v,y0,b,d,y1] auroraHeights[x] = (u*u*u*y0+3*u*u*v*b+3*u*v*v*d+v*v*v*y1)/134217728;
        [v] v = v+1;
    }
    [] return 1;
}

// Project a luminous curtain toward a vanishing point below the horizon.
// Long filaments fade to blue and rose above the sharp, mint-green hem.
// Noise varies along the fold, not per pixel, to keep the rays coherent.
unverified proc auroraCurtain(p,left,right,side) uses [auroraFold,auroraHeights,uiClamp,haze,brushMix,auroraInk] {
    [auroraFold,side] auroraFold(side);
    [] var y = 0;
    [y] while (y<420) {
        [] var x = 0;
        [x] while (x<1200) {
            [x,y] var i = 200+513+(x-513)*1450/(1790-y);
            [i,left,right] if (i>=left+200 && i<=right+200) {
                [i,auroraHeights,y] var d = auroraHeights[i]-64*y;
                [d] if (d>=-3456) {
                    [i,side,haze] var sheen = haze(i,side,54,19)/3+haze(i,side,7,8)/5+haze(i,side,2,10)/9;
                    [i,side,haze,sheen] var height = 212+sheen+haze(i,side,68,13)/2;
                    [d,uiClamp,height] var t = uiClamp(255-d*4/height,0,255);
                    [side,t,brushMix] var c = side==3 ?
                        brushMix(8474879,16737740,t) :
                        brushMix(6307839,130977,t);
                    [t] if (t>205) { [c,t,brushMix,side] c = brushMix(c,side==3 ? 16756190 : 9633752,(t-205)*3); }
                    [t,sheen] var a = t*t*(179+sheen)/65025;
                    [d] if (d<0) {
                        [d] var fade = 3456+d;
                        [a,fade] a = a*fade*fade/11943936;
                    }
                    [d] var gap = d<0 ? -d : d;
                    [gap] if (gap<684) {
                        [gap,a] a = a+(684-gap)*94/684;
                    }
                    [gap] if (gap<150) {
                        [c,gap,brushMix,side] c = brushMix(c,side==3 ? 16771755 : 15007724,144*(150-gap)/150);
                    }
                    [i,left,right] var taper = i-left-200<right+200-i ? i-left-200 : right+200-i;
                    [taper] if (taper<71) {
                        [gap,taper,uiClamp] var fold = uiClamp((3600-gap)*taper/172,0,380);
                        [taper,a,fold] a = a*(taper*10+fold)/(710+fold);
                    }
                    [side] if (side==3) { [a] a = a*7/10; }
                    [auroraInk,p,x,y,c,a] auroraInk(p,x,y,c,a);
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

unverified proc auroraFold(side) uses [auroraArc] {
    [side] if (side==3) {
        [auroraArc] auroraArc(627,280,819,387,937,111,1070,179);
        [auroraArc] return auroraArc(1070,179,1120,200,1129,218,1210,218);
    }
    [side] if (!side) { [auroraArc] return auroraArc(425,175,425,50,935,269,1120,-47); }
    [side] if (side==1) { [auroraArc] return auroraArc(425,175,425,276,766,89,766,179); }
    [auroraArc] auroraArc(-92,123,45,203,206,310,374,297);
    [auroraArc] return auroraArc(374,297,537,300,766,250,766,179);
}

unverified proc auroraLights(p) uses [auroraCurtain] {
    [auroraCurtain,p] auroraCurtain(p,627,1210,3);
    [auroraCurtain,p] auroraCurtain(p,425,1120,0);
    [auroraCurtain,p] auroraCurtain(p,425,766,1);
    [auroraCurtain,p] return auroraCurtain(p,-92,766,2);
}

// The skyline is laid out as long slopes, then broken up at four
// different scales. The snow follows the same ridges down the face.
unverified proc auroraSlope(x0,y0,x1,y1) uses [auroraHeights] {
    [x0] var x = x0;
    [x,x1] while (x<=x1) {
        [x,x0,y0,x1,y1,auroraHeights] auroraHeights[200+x] = y0+(y1-y0)*(x-x0)/(x1-x0);
        [x] x = x+1;
    }
    [] return 1;
}

unverified proc auroraSnow(p,far) uses [auroraHeights,brushMix,haze,uiClamp,auroraInk] {
    [] var x = 40;
    [x] while (x<1560) {
        [auroraHeights,x,haze,far] auroraHeights[x] = auroraHeights[x]+haze(x,far,15,62)/11+
            haze(x,far,7,43)/20+haze(x,far,3,55)/32+haze(x,far,1,48)/72;
        [x] x = x+1;
    }
    [] x = 0;
    [x] while (x<1200) {
        [auroraHeights,x] var top = auroraHeights[200+x];
        [top] var y = top;
        [y] while (y<550) {
            [y,top] var depth = y-top;
            [x,uiClamp] var pitch = x<430 ? uiClamp(120-x,-164,60) : uiClamp(807-x,-150,167);
            [x,depth,pitch,haze,y] var u = 200+x+depth*pitch/276+haze(1330-x+y,0,42,18)*depth/9600+haze(x+2*y,y/76,13,9)/32+haze(x+y,0,4,11)/43;
            [auroraHeights,u] var incline = auroraHeights[u-13]-auroraHeights[u+13];
            [auroraHeights,u] var rough = auroraHeights[u-3]-auroraHeights[u+4];
            [incline,rough] var light = incline+rough;
            [light] var c = light>24 ? 4880286 : light>3 ? 3298693 : light> -15 ? 2176870 : 1449542;
            [depth,u,y,far,haze,rough] var ice = (far ? 445 : 409)-y-depth/3+haze(u+y/3,4,11,6)/6+rough;
            [ice] if (ice>0) {
                [light,ice] c = light>18 ? 16775635 : light>0 ? 10218215 :
                    light> -18 ? 7262179 : ice>25 ? 4296120 : 3633062;
            }
            [far] if (far) {
                [brushMix,c,y,uiClamp] c = brushMix(c,16756119,uiClamp((y-254)*3/4,62,179));
            } else {
                [brushMix,c,y,uiClamp] c = brushMix(c,9007014,uiClamp(y-349,0,177));
            }
            [auroraInk,p,x,y,c] auroraInk(p,x,y,c,255);
            [y] y = y+1;
        }
        [x] x = x+1;
    }
    [] return 1;
}

unverified proc auroraPeaks(p) uses [auroraSlope,auroraSnow] {
    [auroraSlope] auroraSlope(-160,400,54,319);
    [auroraSlope] auroraSlope(54,319,127,390);
    [auroraSlope] auroraSlope(127,390,208,347);
    [auroraSlope] auroraSlope(208,347,257,410);
    [auroraSlope] auroraSlope(257,410,305,391);
    [auroraSlope] auroraSlope(305,391,395,473);
    [auroraSlope] auroraSlope(395,473,452,463);
    [auroraSlope] auroraSlope(452,463,500,478);
    [auroraSlope] auroraSlope(500,478,569,377);
    [auroraSlope] auroraSlope(569,377,612,420);
    [auroraSlope] auroraSlope(612,420,713,351);
    [auroraSlope] auroraSlope(713,351,839,423);
    [auroraSlope] auroraSlope(839,423,1012,289);
    [auroraSlope] auroraSlope(1012,289,1093,375);
    [auroraSlope] auroraSlope(1093,375,1180,331);
    [auroraSlope] auroraSlope(1180,331,1360,392);
    [auroraSnow,p] return auroraSnow(p,1);
}

unverified proc auroraRidge(p) uses [auroraSlope,auroraSnow] {
    [auroraSlope] auroraSlope(-160,385,-20,294);
    [auroraSlope] auroraSlope(-20,294,67,383);
    [auroraSlope] auroraSlope(67,383,119,354);
    [auroraSlope] auroraSlope(119,354,238,460);
    [auroraSlope] auroraSlope(238,460,265,442);
    [auroraSlope] auroraSlope(265,442,439,505);
    [auroraSlope] auroraSlope(439,505,594,430);
    [auroraSlope] auroraSlope(594,430,674,344);
    [auroraSlope] auroraSlope(674,344,703,359);
    [auroraSlope] auroraSlope(703,359,821,253);
    [auroraSlope] auroraSlope(821,253,895,351);
    [auroraSlope] auroraSlope(895,351,931,327);
    [auroraSlope] auroraSlope(931,327,996,407);
    [auroraSlope] auroraSlope(996,407,1095,358);
    [auroraSlope] auroraSlope(1095,358,1360,421);
    [auroraSnow,p] return auroraSnow(p,0);
}

// The valley opens beneath the moon. Three successive ridges carry
// denser, taller silhouettes as the shore comes closer.
unverified proc auroraForest(p) uses [haze,uiClamp,brushMix,auroraInk] {
    [] var band = 0;
    [band] while (band<3) {
        [] var x = 0;
        [x] while (x<1200) {
            [x] var dist = x<423 ? 423-x : x-423;
            [band] var reach = 780-103*band;
            [x,dist,reach] var rise = x<423 ? dist*reach/3620 : dist*reach/4520;
            [x,band,haze] var slope = haze(x,band,93,15)/7+haze(x,band,17,22)/31;
            [band,x,haze] var crown = (band+1)*(140+haze(x,band,7,39)+haze(x,band,2,54))/29;
            [band,rise,slope,crown] var start = 515+band*10-rise+slope-crown;
            [start] var y = start;
            [dist,uiClamp,band] var mist = uiClamp(148-dist/2-53*band,0,140);
            [y] while (y<536) {
                [band] var ink = band==0 ? 3492469 : band==1 ? 2177889 : 992576;
                [brushMix,y,uiClamp,ink,band] ink = brushMix(ink,7382984,uiClamp((y-425)*(3-band)/4,0,96));
                [brushMix,mist,ink] ink = brushMix(ink,16755593,mist);
                [auroraInk,p,x,y,ink] auroraInk(p,x,y,ink,255);
                [y] y = y+1;
            }
            [x] x = x+1;
        }
        [band] band = band+1;
    }
    [] return 1;
}

// Sample the visible scene above the far bank. Vertical foreshortening
// lets the entire arc reflect in the lake. The waves widen toward us.
unverified proc auroraLake(p) uses [haze,uiClamp,brushMix,load32,paper,auroraInk] {
    [] var y = 536;
    [y] while (y<800) {
        [y] var depth = y-536;
        [depth] var span = 9+depth/9;
        [depth,y,haze] var wave = (depth+64)*haze(0,y,1,77)/6500;
        [] var x = 0;
        [x] while (x<1200) {
            [x,span,y,haze] var ripple = haze(x,y,span,33)+haze(x,y,7,2)/3;
            [wave,depth,ripple] var swell = wave+ripple*(depth+50)/5600;
            [uiClamp,x,swell] var u = uiClamp(x+2*swell,0,1199);
            [uiClamp,depth,swell] var v = uiClamp(535-depth*7/4+swell,0,535);
            [load32,paper,v,u] var c = load32(paper[0],4*(1200*v+u))%16777216;
            [brushMix,c,depth] c = brushMix(c,598086,62+depth/7);
            [ripple,wave] if (ripple+wave*3>89) {
                [brushMix,c,ripple,wave] c = brushMix(c,12580859,(ripple+wave*3-89)/2);
            }
            [ripple] if (ripple< -75) {
                [brushMix,c,ripple] c = brushMix(c,1057865,-ripple-75);
            }
            [x] var center = x<420 ? 420-x : x-420;
            [ripple,depth,center] if (ripple>24 && depth<62 && center<84+depth+ripple/3) {
                [brushMix,c,ripple,depth] c = brushMix(c,16763821,(ripple-24)*(62-depth)/72);
            }
            [auroraInk,p,x,y,c] auroraInk(p,x,y,c,255);
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

// Evergreen boughs grow down and outward on alternate sides, with
// separate colors for the shaded needles and ridges catching moonlight.
unverified proc auroraTree(p,cx,base,height,ink,snow) uses [auroraInk,haze] {
    [base,height] var top = base-height;
    [] var x = 0;
    [] var k = 0;
    [k,height] while (k<height) {
        [k] x = -k/83;
        [x,k] while (x<=k/83) {
            [auroraInk,p,cx,x,top,k,ink] auroraInk(p,cx+x,top+k,ink,255);
            [x] x = x+1;
        }
        [k] k = k+1;
    }
    [height] var count = 10+height/8;
    [] var i = 1;
    [i,count] while (i<count) {
        [i,height,count] var level = i*height*4/(count*5);
        [i] var side = i%2 ? 1 : -1;
        [level,cx,i,haze] var span = 1+level*(240+haze(cx,i,1,2))/1300;
        [top,level,cx,i,haze,span] var y = top+level+haze(cx,i,1,7)*span/1100;
        [] x = 0;
        [x,span] while (x<=span) {
            [x,span] var leaf = x*4%span;
            [x,y,span,leaf,cx,i,haze] var bough = y+x*(4*span-x)/(6*span)+leaf*(span-leaf)/(3*span)+
                haze(cx+x,i,4,6)*span/1450;
            [x,span,cx,i,haze,bough] var tip = bough+1+(span-x)/3+(128+haze(cx+x,i,2,3))*span/1160;
            [x,span,leaf,cx,i,haze] var cover = (span-x+leaf)*4/43+haze(cx+x,i,3,8)*span/960;
            [bough] var j = bough;
            [j,tip] while (j<=tip) {
                [snow,side,j,bough,cover,i] var glint = snow && j-bough<cover && (side<0 ? i%8!=3 : i%4==0);
                [auroraInk,p,cx,x,side,j,ink,glint,snow] auroraInk(p,cx+x*side,j,glint ? snow : ink,255);
                [j] j = j+1;
            }
            [x] x = x+1;
        }
        [i] i = i+1;
    }
    [] return 1;
}

// Cabin point. Break the bank and its reflection into bands of rock,
// drifting snow, blue shadow and reflected light.
unverified proc auroraPoint(p) uses [auroraTree,haze,auroraInk] {
    [] var x = 674;
    [x] while (x<1200) {
        [x] var d = x-674;
        [x,haze,d] var water = 602+d/24+haze(x,3,44,21)/18;
        [x,haze,d] var top = 602-(d<110 ? d/4 : 27)-(d>256 ? (d-256)/7 : 0)+haze(x,3,105,11)/24+haze(x,3,20,14)/60;
        [top] var y = top;
        [y,water,top] while (y<water+(water-top)/2) {
            [x,y,haze] var rock = haze(x,y/5,14,8)/25;
            [y,top,water,rock] var c = y<top+5+rock ? 10737129 : y<top+14+rock ? 4816037 :
                y>water-3 ? 1454166 : 925754;
            [water,y,haze,x] var opacity = y<water ? 255 : 126+haze(x,y,12,6)/2;
            [auroraInk,p,x,y,c,opacity] auroraInk(p,x,y,c,opacity);
            [y] y = y+1;
        }
        [x] x = x+1;
    }
    [] x = 721;
    [x] while (x<1200) {
        [x,haze] var h = 72+haze(x,9,5,11)/3;
        [x] if (x<821 || x>939) {
            [x] var base = x<928 ? 580 : 580-(x-928)/7;
            [auroraTree,p,x,base,h] auroraTree(p,x,base,h,1324123,5407650);
        }
        [x] x = x+11;
    }
    [auroraTree,p] auroraTree(p,787,579,125,795201,4422304);
    [auroraTree,p] auroraTree(p,811,578,89,1124427,5671339);
    [auroraTree,p] auroraTree(p,1014,566,176,926531,3498890);
    [auroraTree,p] auroraTree(p,974,581,143,663869,5013921);
    [auroraTree,p] auroraTree(p,684,601,28,1454154,0);
    [] return 1;
}

unverified proc auroraPane(p,cx,cy,w,h) uses [auroraInk,auroraGlow] {
    [auroraGlow,p,cx,cy,w] auroraGlow(p,cx,cy,4*w,16740384,135);
    [h] var y = -h;
    [h,y] while (y<=h) {
        [w] var x = -w;
        [x,w] while (x<=w) {
            [x,y] var c = x==0 || y==0 ? 11422744 : y<0 ? 16777132 : 16760384;
            [auroraInk,p,x,y,c,cx,cy] auroraInk(p,cx+x,cy+y,c,255);
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

unverified proc auroraCabin(p) uses [auroraGlow,auroraInk,auroraPane,brushMix,haze,uiClamp] {
    [auroraGlow,p] auroraGlow(p,875,547,126,16742726,38);
    // The wood stove's smoke dissipates as it crosses the tree line.
    [] var wind = 0;
    [wind] while (wind<91) {
        [wind] var trail = 915+wind*wind/132;
        [wind] var r = 6+wind/6;
        [r] var dx = -r;
        [dx,r] while (dx<=r) {
            [r,dx,wind] var density = (r*r-dx*dx)*(91-wind)/(r*r);
            [auroraInk,p,wind,trail,dx,density] auroraInk(p,trail+dx,465-wind,11917812,density);
            [dx] dx = dx+1;
        }
        [wind] wind = wind+1;
    }
    // The flue sits behind the snow-covered roof.
    [] var y = 466;
    [y] while (y<517) {
        [] var cx = 909;
        [cx] while (cx<=921) {
            [cx,y] var chimney = y<469 ? 11266559 : cx<913 ? 7680833 : 3219260;
            [auroraInk,p,cx,y,chimney] auroraInk(p,cx,y,chimney,255);
            [cx] cx = cx+1;
        }
        [y] y = y+1;
    }
    [] var x = 816;
    [x] while (x<961) {
        [x] var d = x<855 ? 855-x : x-855;
        [x] var edge = x>914 ? (x-914)*7/6 : 0;
        [x,d,edge] var roof = 482+(x<855 ? d*4/3 : edge+2);
        [x] var end = x<855 ? 598-x/40 : 577-(x-855)/19;
        [roof] y = roof;
        [y,end] while (y<=end) {
            [d] var front = 482+d*4/3;
            [x,y,front] if (x>=827 && x<947 || y<=front+11 && x<893 || y<545 && x>=893) {
                [x,y] var c = x<885 ? (y%5 ? 8991537 : 5840430) :
                    y%5 ? 5645623 : 3611439;
                [y,front,x] if (y<front+12 && x<893 || y<546 && x>=893) {
                    [brushMix,y,uiClamp] var blue = brushMix(10406890,3432844,uiClamp(5*(y-484),0,255));
                    [y,x] var ridge = (x-(y-482)*4/5)%15;
                    [ridge] if (ridge==1 || ridge==2) { [blue,brushMix] blue = brushMix(blue,12251647,52); }
                    [roof,y,front,blue] c = y<roof+6 ? 14023167 :
                        y<front-1 && y<530 ? blue : y<front+3 && y<535 ? 11525095 : 2105664;
                }
                [y,end,x] if (y>=end-3 || y>547 && (x==828 || x==885 || x==946)) { [] c = 2562096; }
                [auroraInk,p,x,y,c] auroraInk(p,x,y,c,255);
            }
            [y] y = y+1;
        }
        [x] x = x+1;
    }
    [auroraGlow,p] auroraGlow(p,857,575,31,16756568,113);
    [auroraPane,p] auroraPane(p,855,523,7,8);
    [auroraPane,p] auroraPane(p,844,555,8,12);
    [auroraPane,p] auroraPane(p,869,551,5,7);
    [] y = 541;
    [y] while (y<=575) {
        [auroraInk,p,y] auroraInk(p,861,y,4661029,255);
        [auroraInk,p,y] auroraInk(p,877,y,4661029,255);
        [y] if (y==564 || y==565) { [auroraInk,p,y] auroraInk(p,874,y,16771716,255); }
        [y] y = y+1;
    }
    [auroraPane,p] auroraPane(p,902,557,7,8);
    [auroraPane,p] auroraPane(p,927,556,7,8);
    // Wood railings cast narrow shadows over the lit steps.
    [] x = 821;
    [x] while (x<954) {
        [x] if (x<861 || x>877) {
            [x] y = 564-(x-821)/32;
            [auroraInk,p,x,y] auroraInk(p,x,y-1,16766883,255);
            [auroraInk,p,x,y] auroraInk(p,x,y,2692660,255);
            [x] if ((x-821)%8==0) {
                [] var j = 0;
                [j] while (j<13) {
                    [auroraInk,p,x,y,j] auroraInk(p,x,y+j,2824241,255);
                    [j] j = j+1;
                }
            }
        }
        [x] if (x>=856 && x<=882) {
            [auroraInk,p,x] auroraInk(p,x,576,16764805,255);
            [auroraInk,p,x] auroraInk(p,x,578,3021623,255);
            [auroraInk,p,x] auroraInk(p,x,580,16764805,255);
        }
        [x] x = x+1;
    }
    // Interrupt each reflection with the same swell as the lake.
    [] y = 612;
    [y] while (y<759) {
        [y,haze] var wave = haze(0,y,1,77);
        [] x = 780;
        [x] while (x<996) {
            [x,y,haze,wave] var t = haze(x,y,19,33)+wave/2;
            [wave,x] var drift = x-877+wave/9;
            [drift] var dist = drift<0 ? -drift : drift;
            [dist,t] if (dist<74 && t> -23) {
                [y,dist,t] var light = (74-dist)*(759-y)*(t+23)/6100;
                [brushMix,uiClamp,light] var glow = brushMix(16275752,16774279,uiClamp(light,0,255));
                [auroraInk,p,x,y,glow,light] auroraInk(p,x,y,glow,light);
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

// Dark foreground trees and snow banks create a frame on each side.
unverified proc auroraPines(p) uses [auroraTree,auroraInk,haze] {
    [] var x = 0;
    [x] while (x<1200) {
        [x] var dx = x<600 ? x : 1200-x;
        [x,dx,haze] var level = (x<600 ? 638 : 658)+dx*5/8+
            haze(x,9,58,72)/14+haze(x,8,15,21)/27+haze(x,2,1,32)/67;
        [level] var y = level;
        [y] while (y<800) {
            [x,y,haze] var drift = haze(x,y/5,26,5)/11;
            [y,level,drift] var c = y<level+8+drift/2 ? 7124431 :
                y<level+25+drift ? 2909065 : y<level+67+drift ? 928072 : 596014;
            [auroraInk,p,x,y,c] auroraInk(p,x,y,c,255);
            [y] y = y+1;
        }
        [x] x = x+1;
    }
    [auroraTree,p] auroraTree(p,112,706,268,1059396,2646153);
    [auroraTree,p] auroraTree(p,184,764,211,598075,3766683);
    [auroraTree,p] auroraTree(p,222,783,139,730177,3961749);
    [auroraTree,p] auroraTree(p,68,736,480,530992,2180718);
    [auroraTree,p] auroraTree(p,7,760,325,463913,1257043);
    [auroraTree,p] auroraTree(p,1157,748,417,464429,2181745);
    [auroraTree,p] auroraTree(p,1061,773,236,729923,4620461);
    [auroraTree,p] auroraTree(p,1110,824,173,661293,2249594);
    [auroraTree,p] auroraTree(p,1008,795,134,862021,5216692);
    [] return 1;
}

unverified proc auroraBuild() uses [createCanvas,layerAdd,editablePlane,editBegin,editCommit,installLayerName,ns,auroraName,layerSelect,auroraSky,auroraStars,auroraLights,auroraPeaks,auroraRidge,auroraForest,auroraLake,auroraPoint,auroraCabin,auroraPines] {
    [createCanvas] if (createCanvas(1200,800,0)!=1) { [] return 0; }
    [] var i = 0;
    [i] while (i<10) {
        [i,layerAdd] if (i && !layerAdd()) { [] return 0; }
        [editablePlane] var p = editablePlane();
        [p] if (p<0) { [] return 0; }
        [editBegin,p] editBegin(p);
        [i,auroraSky,p] if (i==0 && !auroraSky(p)) { [] return 0; }
        [i,auroraStars,p] if (i==1 && !auroraStars(p)) { [] return 0; }
        [i,auroraLights,p] if (i==2 && !auroraLights(p)) { [] return 0; }
        [i,auroraPeaks,p] if (i==3 && !auroraPeaks(p)) { [] return 0; }
        [i,auroraRidge,p] if (i==4 && !auroraRidge(p)) { [] return 0; }
        [i,auroraForest,p] if (i==5 && !auroraForest(p)) { [] return 0; }
        [i,auroraLake,p] if (i==6 && !auroraLake(p)) { [] return 0; }
        [i,auroraPoint,p] if (i==7 && !auroraPoint(p)) { [] return 0; }
        [i,auroraCabin,p] if (i==8 && !auroraCabin(p)) { [] return 0; }
        [i,auroraPines,p] if (i==9 && !auroraPines(p)) { [] return 0; }
        [editCommit] if (!editCommit(1)) { [] return 0; }
        [installLayerName,i,ns,auroraName] if (!installLayerName(i,ns(auroraName(i,0)))) { [] return 0; }
        [i] i = i+1;
    }
    [layerSelect] return layerSelect(0);
}

unverified proc auroraExample(resource) uses [msg1,classOf,ns,auroraBuild,saveORA,loadORA,layerActive,layerCount,rampBegin,renderLandscapePreview,rampEdit,rampFinish,uiLanguage,installLayerName,auroraName] {
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/aurora.ora"));
    [resource] if (resource) { [auroraBuild,saveORA,url] return auroraBuild() && saveORA(url); }
    [loadORA,url,layerActive,layerCount,rampBegin] if (!loadORA(url) || layerActive() || layerCount()!=10 || !rampBegin(1)) { [] return 0; }
    [renderLandscapePreview,rampEdit] if (!renderLandscapePreview(1440,848,"build/gradient.png") || rampEdit[13]) { [] return 0; }
    [uiLanguage] uiLanguage[0] = 1;
    [] var i = 0;
    [i] while (i<10) {
        [installLayerName,i,ns,auroraName] installLayerName(i,ns(auroraName(i,1)));
        [i] i = i+1;
    }
    [renderLandscapePreview,rampEdit,rampFinish] return renderLandscapePreview(900,580,"build/gradient-small.png") && !rampEdit[13] &&
        rampFinish(1) && renderLandscapePreview(1150,740,"build/gradient-tool.png");
}
