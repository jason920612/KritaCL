// Northern Lights on A4. Reuse the painted landscape from the editable
// study. Give the composition 80 extra pixels of night sky and trim the
// two 46 px bleeds. The moon, stars, curtains, mask and water are rendered
// directly at the 3508 x 2480 print dimensions.
unverified proc auroraLand(dst,near) uses [createCanvas,editablePlane,editBegin,auroraPoint,auroraCabin,auroraPines,auroraPeaks,auroraRidge,auroraForest,editCommit,canvasPlane,layerPointer] {
    [createCanvas] if (createCanvas(1200,800,1)!=1) { [] return 0; }
    [editablePlane] var p = editablePlane();
    [p] if (p<0) { [] return 0; }
    [editBegin,p] editBegin(p);
    [near,auroraPoint,p,auroraCabin,auroraPines,auroraPeaks,auroraRidge,auroraForest] var ok = near ?
        auroraPoint(p) && auroraCabin(p) && auroraPines(p) :
        auroraPeaks(p) && auroraRidge(p) && auroraForest(p);
    [ok,editCommit,canvasPlane,layerPointer,dst] return ok && editCommit(1) &&
        canvasPlane(layerPointer(0),dst,1200,800,3600,2400,2,0);
}

unverified proc auroraMoon(base) uses [store32,load32,brushMix,uiClamp] {
    [] var y = -359;
    [y] while (y<360) {
        [] var x = -359;
        [x] while (x<360) {
            [x,y] var d = x*x+y*y;
            [d] if (d<129600) {
                [y,x] var at = 4*((461+y)*3508+911+x);
                [load32,base,at] var sky = load32(base,at);
                [d] var a = 129600-d;
                [brushMix,sky,a] var c = brushMix(sky,9033727+4278190080,47*a*a/(129600*129600));
                [uiClamp,d] var moonDisc = uiClamp(13815-d,0,255);
                [uiClamp,x,y] var crescent = uiClamp((x-45)*(x-45)+(y+30)*(y+30)-12520,0,255);
                [store32,base,at,brushMix,c,moonDisc,crescent] store32(base,at,brushMix(c,
                    16776160+4278190080,moonDisc*crescent/255));
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

unverified proc auroraNight(base) uses [rampPreset,ramp,rampPrepare,rampPixel,store32,load32,brushMix,auroraMoon] {
    [rampPreset] if (!rampPreset(2,0,16777215)) { [] return 0; }
    [ramp] ramp[2] = 0;
    [ramp] ramp[3] = 0;
    [ramp] ramp[4] = 0;
    [rampPrepare] if (!rampPrepare(1754,320,1754,1805)) { [] return 0; }
    [] var y = 0;
    [y] while (y<1688) {
        [rampPixel,y] var c = rampPixel(0,y);
        [] var x = 0;
        [x] while (x<3508) {
            [store32,base,x,y,c] store32(base,4*(3508*y+x),c);
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] var i = 0;
    [] var seed = 495;
    [i] while (i<5810) {
        [seed] seed = seed*48271%2147483647;
        [seed] var cx = 32+seed%3444;
        [seed] seed = seed*48271%2147483647;
        [seed] var cy = 32+seed%1170;
        [i] var r = i<18 ? 9+i%12 : i<377 ? 4 : i<1650 ? 2 : 0;
        [i] var light = 4278190080+(i%8 ? 14023167 : 16773826);
        [cy,seed,i] var power = i<377 ? 252 : (90+seed%161)*(1370-cy)/1370;
        [r] var dy = -r;
        [r,dy] while (dy<=r) {
            [r] var dx = -r;
            [r,dx] while (dx<=r) {
                [dx,dy] var d = dx*dx+dy*dy;
                [d,r] if (d<=r*r) {
                    [r,d] var fade = 255-255*d/(1+r*r);
                    [power,fade,dx,dy,i] var a = power*fade/(dx && dy ? 925 : i<18 ? 390 : 255);
                    [d] if (d<=1) { [power] a = power; }
                    [cy,dy,cx,dx] var pos = 4*((cy+dy)*3508+cx+dx);
                    [store32,base,pos,brushMix,load32,light,a] store32(base,pos,
                        brushMix(load32(base,pos),light,a));
                }
                [dx] dx = dx+1;
            }
            [dy] dy = dy+1;
        }
        [i] i = i+1;
    }
    [auroraMoon,base] return auroraMoon(base);
}

// Interpolate the folded arcs in Q6. Vary brightness along each ray at
// three scales and add a narrow hot edge. The resulting alpha will be
// separated from the color as a native, paintable transparency mask.
unverified proc auroraSilk(light,left,right,side) uses [auroraFold,auroraHeights,haze,uiClamp,brushMix,load32,store32] {
    [auroraFold,side] auroraFold(side);
    [] var y = 0;
    [y] while (y<1320) {
        [y] var rise = (y-80)*64/3;
        [] var x = 0;
        [x] while (x<3508) {
            [x,y] var u = 713*64+(x-1493)*1450*64/(5450-y);
            [left,right,u] if (u>=(200+left)*64 && u<(200+right)*64) {
                [u] var i = u/64;
                [auroraHeights,i,u,rise] var d = (auroraHeights[i]*(64-u%64)+auroraHeights[i+1]*(u%64))/64-rise;
                [d] if (d> -3456) {
                    [u] var ray = u*3/64;
                    [haze,ray,side] var shimmer = haze(ray,side,146,19)/3+haze(ray,side,22,8)/5+haze(ray,side,4,10)/8;
                    [shimmer,haze,ray,side] var height = 226+shimmer+haze(ray,side,214,13)/2;
                    [d,height,uiClamp] var t = uiClamp(255-d*4/height,0,255);
                    [brushMix,side,t] var tone = side==3 ? brushMix(7883002,16739265,t) : brushMix(5721087,327616,t);
                    [t] if (t>205) { [tone,brushMix,side,t] tone = brushMix(tone,side==3 ? 16762841 : 11468767,(t-205)*3); }
                    [shimmer,t] var a = t*t*(185+shimmer)/65025;
                    [d] if (d<0) { [a,d] a = a*(3456+d)*(3456+d)/11943936; }
                    [d] var gap = d<0 ? -d : d;
                    [gap] if (gap<720) { [gap,a] a = a+(720-gap)*84/720; }
                    [gap] if (gap<104) { [tone,brushMix,gap] tone = brushMix(tone,15532018,(104-gap)*2); }
                    [u,left,right] var fade = u-(200+left)*64<(200+right)*64-u ? u-(200+left)*64 : (200+right)*64-u;
                    [fade] if (fade<4160) {
                        [uiClamp,fade,gap] var rim = uiClamp((3600-gap)*fade/10000,0,360);
                        [a,rim,fade] a = a*(fade+6*rim)/(4160+6*rim);
                    }
                    [side] if (side==3) { [a] a = a*7/10; }
                    [a] if (a>0) {
                        [x,y] var at = 4*(3508*y+x);
                        [store32,light,at,brushMix,load32,tone,a] store32(light,at,brushMix(load32(light,at),
                            4278190080+tone,a>255 ? 255 : a));
                    }
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

// The lake samples the sky and the aurora independently. Reflections
// disappear with their source when the upper layer is hidden.
unverified proc auroraReflection(base,light) uses [haze,load32,store32,uiClamp,brushMix] {
    [] var y = 1688;
    [y] while (y<2480) {
        [y] var depth = y-1688;
        [y,depth,haze] var wave = (depth+160)*haze(0,y,1,77)/5200;
        [] var x = 0;
        [x] while (x<3508) {
            [x,y,depth,haze] var riffle = haze(x,y/2,27+depth/10,33)+haze(x,y,18,2)/3;
            [wave,depth,riffle] var swell = wave+riffle*(depth+100)/5400;
            [uiClamp,x,swell] var u = uiClamp(x+2*swell,0,3507);
            [uiClamp,depth,swell] var v = uiClamp(1687-depth*7/4+swell,0,1687);
            [u,v] var source = (v*3508+u)*4;
            [brushMix,load32,source,base,depth] var color = brushMix(load32(base,source),4278190080+598086,62+depth/22);
            [riffle] if (riffle>87) {
                [brushMix,color,riffle] color = brushMix(color,4278190080+12580859,(riffle-87)/2);
            }
            [riffle] if (riffle< -75) {
                [brushMix,color,riffle] color = brushMix(color,4278190080+1057865,-riffle-75);
            }
            [x] var center = x<1214 ? 1214-x : x-1214;
            [riffle,depth,center] if (riffle>24 && depth<186 && center<252+depth+riffle) {
                [brushMix,color,riffle,depth] color = brushMix(color,4278190080+16763821,(riffle-24)*(186-depth)/216);
            }
            [x,y] var at = 4*(y*3508+x);
            [store32,base,at,color] store32(base,at,color);
            [store32,light,at,brushMix,load32,source,riffle] store32(light,at,
                brushMix(0,load32(light,source),142+riffle/4));
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

// The lower layer contains the whole scene without the aurora. Mountains,
// trees and the cabin block the curtains and their reflection. Continue
// the colors under black parts of the mask so a white brush can add light.
unverified proc auroraSeparate(base,light,mask,land,shore) uses [auroraNight,auroraSilk,load32,store32,clipOver,brushMix,auroraReflection,kraStraight,maskByte,uiClamp] {
    [auroraNight,base,auroraSilk,light] if (!auroraNight(base) ||
        !auroraSilk(light,627,1210,3) || !auroraSilk(light,425,1120,0) ||
        !auroraSilk(light,425,766,1) || !auroraSilk(light,-92,766,2)) { [] return 0; }
    [] var y = 80;
    [y] while (y<1688) {
        [] var x = 0;
        [x] while (x<3508) {
            [load32,land,x,y] var mountain = load32(land,4*((y-80)*3600+x+46));
            [mountain] if (mountain) {
                [x,y] var at = 4*(3508*y+x);
                [store32,base,at,clipOver,load32,mountain] store32(base,at,clipOver(load32(base,at),mountain));
                [store32,light,at,brushMix,load32,mountain] store32(light,at,
                    brushMix(0,load32(light,at),255-mountain/16777216));
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [auroraReflection,base,light] auroraReflection(base,light);
    [] y = 0;
    [y] while (y<2480) {
        [y] var distance = y<1688 ? y : 1687-(y-1688)*7/4;
        [distance,brushMix,uiClamp] var hue = brushMix(4344257,6094817,uiClamp(distance/4,0,255));
        [] var col = 0;
        [col] while (col<3508) {
            [col,y] var idx = y*3508+col;
            [load32,light,idx] var rays = load32(light,idx*4);
            [rays] var a = rays/16777216;
            [y,col,load32,shore] var coast = y<80 ? 0 : load32(shore,4*((y-80)*3600+col+46));
            [coast] if (coast) {
                [store32,base,idx,clipOver,load32,coast] store32(base,idx*4,clipOver(load32(base,idx*4),coast));
            }
            [maskByte,mask,idx,a,coast] maskByte(mask,idx,(a*(255-coast/16777216)+127)/255);
            [brushMix,hue,kraStraight,rays,a] var band = brushMix(hue,kraStraight(rays)%16777216,a<32 ? a*8 : 255);
            [store32,light,idx,band] store32(light,idx*4,4278190080+band);
            [col] col = col+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

unverified proc auroraAttach(map) uses [memAlloc,docBytes,copyMem,editBegin,opacityAdopt,layerSlot,memFree,markStack,editCommit] {
    [docBytes] var n = docBytes()/4;
    [memAlloc,n] var owned = memAlloc(n+4);
    [owned] if (!owned) { [] return 0; }
    [copyMem,owned,map,n] copyMem(owned,map,n);
    [editBegin] editBegin(-1);
    [opacityAdopt,layerSlot,owned] if (!opacityAdopt(layerSlot(1),owned,0)) {
        [memFree,owned] memFree(owned);
        [] return 0;
    }
    [markStack] markStack();
    [editCommit] return editCommit(1);
}

// Reopen the saved file and check both paint layers and the full ALPHA8
// device. The print planes are opaque, making byte comparison exact.
unverified proc auroraCheck(url,base,light,mask) uses [loadKRA,docWidth,docHeight,docTiles,docXRes,docYRes,layerCount,layerName,oraIs,layerSlot,abiCall,symbol,docBytes,layerPointer,slotMap,slotDisabled] {
    [loadKRA,url,docWidth,docHeight,docTiles,docXRes,docYRes,layerCount,oraIs,layerName] if (!loadKRA(url) ||
        docWidth()!=3508 || docHeight()!=2480 || docTiles()!=2145 || docXRes()!=300000 ||
        docYRes()!=300000 || layerCount()!=2 || !oraIs(layerName(0),"雪山與木屋") ||
        !oraIs(layerName(1),"極光與倒影")) { [] return 0; }
    [layerSlot] var slot = layerSlot(1);
    [slot,slotMap] var map = slotMap(slot);
    [symbol] var compare = symbol("memcmp");
    [docBytes] var n = docBytes();
    [map,slot,layerSlot,abiCall,compare,base,light,mask,layerPointer,n,slotMap,slotDisabled] return map &&
        !slotMap(layerSlot(0)) && !slotDisabled(slot) &&
        !abiCall(compare,layerPointer(0),base,n,0,0,0,0) &&
        !abiCall(compare,layerPointer(1),light,n,0,0,0,0) &&
        !abiCall(compare,map,mask,n/4,0,0,0,0);
}

unverified proc auroraPrint() uses [memAlloc,memFree,auroraLand,createA4,auroraSeparate,layerImport,layerAdd,auroraAttach,installLayerName,ns,msg1,classOf,saveKRA,auroraCheck] {
    [] var stride = 3600*2400*4;
    [] var n = 3508*2480*4;
    [memAlloc,stride] var ground = memAlloc(stride*2);
    [memAlloc,n] var base = memAlloc(2*n+n/4+4);
    [base,n] var light = base+n;
    [light,n] var mask = light+n;
    [ground,base,auroraLand,stride,createA4,auroraSeparate,light,mask] var ok = ground && base &&
        auroraLand(ground,0) && auroraLand(ground+stride,1) && createA4(1,1)==1 &&
        auroraSeparate(base,light,mask,ground,ground+stride);
    [memFree,ground] memFree(ground);
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/aurora-300ppi.kra"));
    [ok,layerImport,base,layerAdd,light,auroraAttach,mask,installLayerName,ns,saveKRA,url,auroraCheck] ok =
        ok && layerImport(base) && layerAdd() && layerImport(light) && auroraAttach(mask) &&
        installLayerName(0,ns("雪山與木屋")) && installLayerName(1,ns("極光與倒影")) &&
        saveKRA(url) && auroraCheck(url,base,light,mask);
    [memFree,base] memFree(base);
    [ok] return ok;
}
