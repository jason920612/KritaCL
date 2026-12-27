// A second editable sample made entirely by the editor. Stars, planets
// and dust use the same deterministic integer math on every build.
unverified proc haloDepth(n) uses [] {
    [] var lo = 0;
    [] var hi = 1024;
    [hi,lo] while (hi>lo+1) {
        [hi,lo] var mid = (hi+lo)/2;
        [mid,n] if (mid*mid>n) { [mid] hi = mid; }
        else { [mid] lo = mid; }
    }
    [lo] return lo;
}

unverified proc starField() uses [layerAdd,editablePlane,editBegin,toolWrite,editCommit,brushMix] {
    [layerAdd] if (!layerAdd()) { [] return 0; }
    [editablePlane] var p = editablePlane();
    [editBegin,p] editBegin(p);
    [] var i = 0;
    [] var seed = 7982;
    [i] while (i<1550) {
        [seed] seed = seed*48271%2147483647;
        [seed] var x = 12+seed%1176;
        [seed] seed = seed*48271%2147483647;
        [seed] var y = 12+seed%776;
        [i] var radius = i<14 ? 5+i%6 : i<80 ? 2 : 0;
        [i,seed] var a = i<80 ? 255 : 23+seed%177;
        [i] var c = 4278190080+(i%3 ? 13299455 : 16768683);
        [radius] var d = -radius;
        [d,radius] while (d<=radius) {
            [d] var distance = d<0 ? -d : d;
            [brushMix,c,a,distance,radius] var color = brushMix(0,c,distance ? 170*(radius+1-distance)/(radius+3) : a);
            [toolWrite,p,y,x,d,color] toolWrite(p,y*1200+x+d,color);
            [toolWrite,p,y,x,d,color] toolWrite(p,(y+d)*1200+x,color);
            [d] d = d+1;
        }
        [i] i = i+1;
    }
    [editCommit] return editCommit(1);
}

// Use a tilted coordinate frame for latitude and the projected rings.
// The bands curve at the limb because latitude depends on depth.
unverified proc haloPlanet(cx,cy,r,moon) uses [editablePlane,editBegin,haloDepth,haze,brushMix,toolWrite,editCommit] {
    [editablePlane] var p = editablePlane();
    [editBegin,p] editBegin(p);
    [r] var y = -r;
    [r,y] while (y<=r) {
        [haloDepth,r,y] var span = haloDepth(r*r-y*y);
        [span] var x = -span;
        [x,span] while (x<=span) {
            [r,x,y,haloDepth] var z = haloDepth(r*r-x*x-y*y);
            [x,y,z,r] var lat = 300+(x*37+y*93-z*27)*2/r;
            [lat,haze] var stripes = haze(lat,0,21,2)/4+haze(lat,0,6,4)/5+haze(lat,0,2,7)/8;
            [x,y,z,r] var light = 120+(47*z-134*x-130*y)/r;
            [light] if (light<0) { [] light = 0; }
            [light] if (light>255) { [] light = 255; }
            [lat,stripes] var warmth = 215-lat/2+stripes;
            [warmth] if (warmth<0) { [] warmth = 0; }
            [warmth] if (warmth>255) { [] warmth = 255; }
            [brushMix,warmth,moon] var day = brushMix(4278190080+12677546,4278190080+(moon ? 10878975 : 16771235),warmth);
            [brushMix,z,r,moon] var night = brushMix(4278190080+1184049,4278190080+(moon ? 3244991 : 7357088),185-180*z/r);
            [brushMix,light,day,night] var color = brushMix(night,day,light);
            [z,r] if (z*3<r) {
                [brushMix,color,light,z,r] color = brushMix(color,4278190080+16776414,light*(r-z*3)/r);
            }
            [toolWrite,p,cy,y,cx,x,color] toolWrite(p,(cy+y)*1200+cx+x,color);
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [editCommit] return editCommit(1);
}

unverified proc haloRing(front) uses [layerAdd,editablePlane,editBegin,haloDepth,brushMix,haze,toolWrite,editCommit] {
    [layerAdd] if (!layerAdd()) { [] return 0; }
    [editablePlane] var p = editablePlane();
    [editBegin,p] editBegin(p);
    [] var y = -240;
    [y] while (y<=240) {
        [] var x = -480;
        [x] while (x<=480) {
            [x,y] var u = (93*x-37*y)/10;
            [x,y] var v = (37*x+93*y)/2;
            [u,v] var d = u*u+v*v;
            [d,front,v] if (front==(v>=0) && d>=8702500 && d<=23040000) {
                [d,haloDepth] var r = haloDepth(d/100);
                [r] var inBand = (r>=315 && r<=389) || (r>=404 && r<=434);
                [r,inBand] if (inBand || r==295 || r==299 || r==397 || r==444 || r==479) {
                    [u,r] var warmth = 120-u/49+(r-380)/3;
                    [brushMix,warmth] var color = brushMix(4278190080+7588351,4278190080+16769437,warmth);
                    [haze,r,inBand] var alpha = inBand ? 151+haze(r,1,7,4)/2+haze(r,0,1,1)/4 : 154;
                    [r] if (r==318 || r==379 || r==404 || r==418) {
                        [] color = 4278190080+16775904;
                        [] alpha = 251;
                    }
                    [toolWrite,p,x,y,brushMix,color,alpha] toolWrite(p,480600+y*1200+x,brushMix(0,color,alpha));
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [editCommit] return editCommit(1);
}

unverified proc haloArt(resource) uses [gradient,starField,layerAdd,selectEllipse,selectCombine,selectFeather,deselect,haloRing,haloPlanet,installLayerName,ns,setPaperTransparent,state,saveORA,msg1,classOf,selectionCommand,dockCommand,renderLandscapePreview] {
    [gradient,starField] if (!gradient(480,40,720,799,526370,3155045,100) || !starField()) { [] return 0; }
    [layerAdd,selectEllipse,selectFeather,gradient] if (!layerAdd() || !selectEllipse(319,131,841,653) ||
        !selectFeather(127) || !gradient(442,173,760,615,15165069,4608978,83)) { [] return 0; }
    [deselect] deselect();
    [haloRing,layerAdd,haloPlanet] if (!haloRing(0) || !layerAdd() || !haloPlanet(600,400,224,0) || !haloRing(1) ||
        !layerAdd() || !haloPlanet(212,262,41,1) || !haloPlanet(926,639,67,1) || !haloPlanet(858,684,11,1)) { [] return 0; }
    // Leave the feathered crescent on its own layer for recoloring.
    [layerAdd,selectEllipse,selectCombine,selectFeather,gradient] if (!layerAdd() || !selectEllipse(375,175,825,625) ||
        !selectCombine(425,228,875,678,1,2) || !selectFeather(39) ||
        !gradient(374,382,744,181,16745622,16774335,75)) { [] return 0; }
    [installLayerName,ns] installLayerName(0,ns("深空"));
    [installLayerName,ns] installLayerName(1,ns("星光"));
    [installLayerName,ns] installLayerName(2,ns("外暈"));
    [installLayerName,ns] installLayerName(3,ns("遠側星環"));
    [installLayerName,ns] installLayerName(4,ns("行星"));
    [installLayerName,ns] installLayerName(5,ns("近側星環"));
    [installLayerName,ns] installLayerName(6,ns("衛星"));
    [installLayerName,ns] installLayerName(7,ns("晨光 · 羽化 39 px"));
    [setPaperTransparent] setPaperTransparent(0);
    [state] state[1] = 16763794;
    [resource] if (resource==2) { [] return 1; }
    [resource] if (resource) {
        [saveORA,msg1,classOf,ns] return saveORA(msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/halo.ora")));
    }
    [dockCommand] dockCommand(335,1440,760);
    [selectionCommand,renderLandscapePreview] return selectionCommand(371,1440,760) &&
        renderLandscapePreview(1440,760,"build/feather.png");
}

// Reposition the pair of moons without moving either half of the rings.
// Generate the illustration with the same transform and viewport used
// by the app. Applying and undoing must match the uncommitted preview.
unverified proc warpExample() uses [loadORA,msg1,classOf,ns,layerSelect,selectBox,dockCommand,menuCommand,warpSetPose,renderLandscapePreview,warpPreview,warpApply,memAlloc,copyMem,docBytes,state,abiCall,symbol,memFree,paintUndo,paintRedo,uiLanguage,nameBundledLayers,warp] {
    [loadORA,msg1,classOf,ns,layerSelect,selectBox,dockCommand,menuCommand,warp] if (!loadORA(
        msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/halo.ora"))) ||
        !layerSelect(6) || !selectBox(833,548,1017,732) || !dockCommand(335,1440,760) ||
        !menuCommand(420,1440,760) || !warp[0]) { [] return 0; }
    [state] state[1] = 16763794;
    [warpSetPose] warpSetPose(1890,979,346,346,-21);
    [renderLandscapePreview] if (!renderLandscapePreview(1440,760,"build/transform.png")) { [] return 0; }
    [memAlloc,docBytes] var before = memAlloc(docBytes());
    [warpPreview] var pixels = warpPreview();
    [pixels,before] if (!before || !pixels) { [] return 0; }
    [copyMem,before,pixels,docBytes] copyMem(before,pixels,docBytes());
    [warpApply,abiCall,symbol,before,state,docBytes,paintUndo,paintRedo] var exact = warpApply() &&
        !abiCall(symbol("memcmp"),before,state[9],docBytes(),0,0,0,0) && paintUndo() &&
        abiCall(symbol("memcmp"),before,state[9],docBytes(),0,0,0,0) && paintRedo() &&
        !abiCall(symbol("memcmp"),before,state[9],docBytes(),0,0,0,0);
    [memFree,before] memFree(before);
    [uiLanguage] uiLanguage[0] = 1;
    [exact,paintUndo,nameBundledLayers,menuCommand,warp] if (!exact || !paintUndo() ||
        !nameBundledLayers(42) || !menuCommand(420,900,580) || !warp[0]) { [] return 0; }
    [warpSetPose] warpSetPose(1890,979,346,346,-21);
    [renderLandscapePreview] return renderLandscapePreview(900,580,"build/transform-small.png");
}
