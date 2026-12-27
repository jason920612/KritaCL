// A reproducible sample document. Only draw through the editor's own CPU
// brush, shape, gradient and tiled layer APIs. No bundled image assets.
unverified proc haze(x,y,size,seed) uses [] {
    [x,size] var i = x/size;
    [x,size] var t = x%size;
    [i,y,seed] var a = (i*1907+y*601+seed*271)%32749;
    [a] var b = (a+1907)%32749;
    [a] a = (a*a*31+103*a+47)%257;
    [b] b = (b*b*31+103*b+47)%257;
    [a,b,t,size] return (a*(size-t)+b*t)/size-128;
}

unverified proc hill(x,depth) uses [haze] {
    [x] var d = (x>722 ? x-722 : 722-x);
    [x,depth,haze] var rough = haze(x,0,109,depth)*2/5+haze(x,0,41,depth+6)/6+
        haze(x,0,16,depth+2)/14+haze(x,0,6,depth+11)/24+haze(x,0,2,depth+12)/45;
    [x] var left = x<615 ? 615-x : 0;
    [x] var right = x>793 ? x-793 : 0;
    [depth,rough,d,left,right] return depth==0 ? 423-d/5+rough :
        depth==1 ? 484-left*2/7-right/2+rough*2/3 :
        depth==2 ? 510-left/6-right/4+rough/3 :
        980-left*3/4-right*9/10+rough/2;
}

unverified proc mountains(depth,topColor,baseColor) uses [layerAdd,editablePlane,editBegin,hill,brushMix,toolWrite,editCommit] {
    [layerAdd] if (!layerAdd()) { [] return 0; }
    [editablePlane] var p = editablePlane();
    [editBegin,p] editBegin(p);
    [] var x = 0;
    [depth] var base = depth==3 ? 799 : 523;
    [x] while (x<1200) {
        [hill,x,depth] var top = hill(x,depth);
        [top] var y = top;
        [y,base] while (y<=base) {
            [base,top,y] var k = (y-top)*220/(1+base-top);
            [brushMix,topColor,baseColor,k] var c = brushMix(4278190080+topColor,4278190080+baseColor,k);
            [toolWrite,p,x,y,c] toolWrite(p,y*1200+x,c);
            [y] y = y+1;
        }
        [x] x = x+1;
    }
    [editCommit] return editCommit(1);
}

unverified proc lake() uses [layerAdd,editablePlane,editBegin,haze,load32,state,brushMix,toolWrite,editCommit] {
    [layerAdd] if (!layerAdd()) { [] return 0; }
    [editablePlane] var p = editablePlane();
    [editBegin,p] editBegin(p);
    [] var y = 524;
    [y] while (y<800) {
        [y] var d = y-524;
        [d,y,haze] var wave = haze(0,y,1,9)*(d+50)/1500;
        [d,y,haze] var row = 523-d*5/6+haze(0,y,1,19)*(d+50)/2200;
        [] var x = 0;
        [x] while (x<1200) {
            [haze,x,y,d] var t = haze(x,y,18+d/12,7);
            [x,wave,t,d] var sx = x+wave+t*(d+30)/1500;
            [row,t,d] var sy = row+t*(d+20)/3200;
            [load32,state,sx,sy] var c = load32(state[9],4*((sy>523 ? 523 : sy)*1200+(sx<0 ? 0 : sx>1199 ? 1199 : sx)));
            [c,brushMix,d] c = brushMix(c,4278190080+2314353,65+d/3);
            [x] var offset = x<734 ? 734-x : x-734;
            [d,offset,t] if (t>25 && offset<115-d/4+t/4) {
                [c,brushMix,t] c = brushMix(c,4278190080+16770729,32+t);
            }
            [toolWrite,p,x,y,c] toolWrite(p,y*1200+x,c);
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [editCommit] return editCommit(1);
}

// Tapered triangular boughs break up each silhouette. Repeating groups
// follow the near shore; use layer-space coordinates even at high zoom.
unverified proc pine(p,cx,base,height,ink) uses [toolWrite,haze] {
    [] var k = 0;
    [k,height] while (k<height) {
        [base,height,k] var y = base-height+k;
        [k,height] var tier = (k*9)%height;
        [k,tier,height] var width = 1+k*(height*2+tier*3)/(height*25);
        [height,k] if (k>height*9/10) { [height] width = height/65+1; }
        [haze,cx,y,width] var x = cx-width+haze(cx,y,7,1)*width/480;
        [haze,cx,y,width] var right = cx+width+haze(cx,y,7,4)*width/480;
        [x,right] while (x<=right) {
            [x,y] if (x>=0 && x<1200 && y>=0 && y<800) {
                [toolWrite,p,x,y,ink] toolWrite(p,y*1200+x,4278190080+ink);
            }
            [x] x = x+1;
        }
        [k] k = k+1;
    }
    [] return 1;
}
unverified proc shoreline() uses [mountains,layerAdd,editablePlane,editBegin,hill,haze,pine,editCommit] {
    [mountains,layerAdd] if (!mountains(3,1585998,991288) || !layerAdd()) { [] return 0; }
    [editablePlane] var p = editablePlane();
    [editBegin,p] editBegin(p);
    [] var x = 0;
    [x] while (x<1210) {
        [hill,x] var base = hill(x,3);
        [x] var edge = x<600 ? x : 1200-x;
        [edge,haze,x] var height = 135-edge/3+haze(x,0,8,9)/2;
        [height] if (height>22) {
            [pine,p,x,base,height] pine(p,x,base+16,height,1585998);
        }
        [x] x = x+15;
    }
    [pine,p] pine(p,78,681,404,1322308);
    [pine,p] pine(p,173,760,312,1322308);
    [pine,p] pine(p,1169,819,365,1322308);
    [pine,p] pine(p,1079,812,214,1322308);
    [editCommit] return editCommit(1);
}

unverified proc sampleArt() uses [gradient,selectBox,deselect,layerAdd,shapeDraw,mountains,lake,shoreline,paintDown,paintMove,paintUp,choosePreset,haze,setPenPressure] {
    [gradient] gradient(0,0,0,195,5269671,10980795,100);
    [selectBox] selectBox(0,195,1199,530);
    [gradient] gradient(0,195,0,465,10980795,16764822,100);
    [deselect] deselect();
    [layerAdd] layerAdd();
    [shapeDraw] shapeDraw(9,599,167,869,437,0,16770728,100);
    [] var i = 0;
    [i] while (i<14) {
        [i] var x = (173*i+89)%980;
        [i] var y = 116+(97*i)%217;
        [shapeDraw,x,y,i] shapeDraw(9,x,y,x+107+(71*i)%110,y+3+i%6,0,16764587,20+i%4*9);
        [i] i = i+1;
    }
    [mountains] mountains(0,10973329,16034951);
    [mountains] mountains(1,6512269,12093597);
    [mountains] mountains(2,4150134,4877190);
    [lake] lake();
    [shoreline] shoreline();
    [layerAdd] layerAdd();
    [choosePreset] choosePreset(1);
    [] i = 0;
    [i] while (i<7) {
        [i] var bx = 320+i*34;
        [i,haze] var by = 213-i*8+haze(i,2,1,28)/4;
        [i] var span = 9+(i*13)%12;
        [setPenPressure] setPenPressure(5);
        [paintDown,bx,by,span] paintDown(bx-span,by-span/4,3,2637143,100,0);
        [setPenPressure] setPenPressure(166);
        [paintMove,bx,span,by] paintMove(bx-span/2,by-span/4);
        [paintMove,bx,by,span] paintMove(bx,by+span/8);
        [paintMove,bx,by,span] paintMove(bx+span/2,by-span/3);
        [setPenPressure] setPenPressure(5);
        [paintMove,bx,by,span] paintMove(bx+span,by-span/2);
        [paintUp] paintUp();
        [i] i = i+1;
    }
    [setPenPressure] setPenPressure(256);
    [] return 1;
}

unverified proc example() uses [auroraPrint,auroraExample,craneExample,fxExample,cocoaInit,msg,msg1,classOf,graphicsInit,paintInit,controlInit,sampleArt,folderInstall,folderConnect,setPaperTransparent,state,ns,saveORA,installLayerName,nargs,arg,renderLandscapePreview,dockCommand,useEnginePreset,layerSelect,selectionCommand,beginTool,selectionContains,haloArt,twilightArt,twilightCopy,englishPreview,warpExample] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [nargs,arg] var resource = nargs()==2 && (arg(1)=="--resource" || arg(1)=="--aurora-print" || arg(1)=="--aurora" || arg(1)=="--crane" || arg(1)=="--halo" || arg(1)=="--mask" || (arg(1)=="--mask-kra" || arg(1)=="--mask-psd"));
    [resource] if (!resource) { [msg,classOf] msg(classOf("NSApplication"),"sharedApplication"); }
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [nargs,arg] if (nargs()==2 && (arg(1)=="--halo" || arg(1)=="--halo-preview")) {
        [haloArt,resource] var made = haloArt(resource);
        [msg,pool] msg(pool,"drain");
        [made] return made ? 0 : 7;
    }
    [nargs,arg] if (nargs()==2 && arg(1)=="--aurora-print") {
        [auroraPrint] var printOK = auroraPrint();
        [msg,pool] msg(pool,"drain");
        [printOK] return printOK ? 0 : 15;
    }
    [nargs,arg] if (nargs()==2 && (arg(1)=="--aurora" || arg(1)=="--aurora-preview")) {
        [auroraExample,resource] var northern = auroraExample(resource);
        [msg,pool] msg(pool,"drain");
        [northern] return northern ? 0 : 14;
    }
    [nargs,arg] if (nargs()==2 && (arg(1)=="--crane" || arg(1)=="--crane-preview")) {
        [craneExample,resource] var bird = craneExample(resource);
        [msg,pool] msg(pool,"drain");
        [bird] return bird ? 0 : 13;
    }
    [nargs,arg] if (nargs()==2 && arg(1)=="--filters") {
        [fxExample] var adjusted = fxExample();
        [msg,pool] msg(pool,"drain");
        [adjusted] return adjusted ? 0 : 12;
    }
    [nargs,arg] if (nargs()==2 && arg(1)=="--transform") {
        [warpExample] var transformed = warpExample();
        [msg,pool] msg(pool,"drain");
        [transformed] return transformed ? 0 : 11;
    }
    [nargs,arg] if (nargs()==2 && arg(1)=="--english") {
        [englishPreview] var previewOK = englishPreview();
        [msg,pool] msg(pool,"drain");
        [previewOK] return previewOK ? 0 : 10;
    }
    [nargs,arg] if (nargs()==2 && (arg(1)=="--mask-kra" || arg(1)=="--mask-psd")) {
        [twilightCopy,arg] var exported = twilightCopy(arg(1)=="--mask-psd");
        [msg,pool] msg(pool,"drain");
        [exported] return exported ? 0 : 9;
    }
    [nargs,arg] if (nargs()==2 && (arg(1)=="--mask" || arg(1)=="--mask-preview")) {
        [twilightArt,resource] var masked = twilightArt(resource);
        [msg,pool] msg(pool,"drain");
        [masked] return masked ? 0 : 8;
    }
    [sampleArt] sampleArt();
    [installLayerName,ns] installLayerName(0,ns("暮色"));
    [installLayerName,ns] installLayerName(1,ns("夕陽與流雲"));
    [installLayerName,ns] installLayerName(2,ns("遠山"));
    [installLayerName,ns] installLayerName(3,ns("山嵐"));
    [installLayerName,ns] installLayerName(4,ns("山脊"));
    [installLayerName,ns] installLayerName(5,ns("湖面倒影"));
    [installLayerName,ns] installLayerName(6,ns("近岸"));
    [installLayerName,ns] installLayerName(7,ns("松林"));
    [installLayerName,ns] installLayerName(8,ns("歸鳥"));
    // The nine planes also demonstrate a nested, editable folder tree.
    [folderInstall,ns] if (!folderInstall(1,0,100,0,1,0,ns("山與湖")) ||
        !folderInstall(2,1,100,0,1,0,ns("群山")) ||
        !folderInstall(3,0,100,0,1,0,ns("近景"))) { [] return 6; }
    [folderConnect] if (!folderConnect(2,2) || !folderConnect(3,2) || !folderConnect(4,2) ||
        !folderConnect(5,1) || !folderConnect(6,3) || !folderConnect(7,3) ||
        !folderConnect(8,3)) { [] return 6; }
    [setPaperTransparent] setPaperTransparent(0);
    [state] state[1] = 2637143;
    [msg1,classOf,ns,resource] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns(resource ? "build/sample.ora" : "build/landscape.ora"));
    [saveORA,url] if (!saveORA(url)) { [] return 3; }
    [resource] if (resource) { [msg,pool] msg(pool,"drain"); [] return 0; }
    [renderLandscapePreview] if (!renderLandscapePreview(1180,730,"build/preview.png")) { [] return 4; }
    [dockCommand] dockCommand(335,1440,760);
    [useEnginePreset] useEnginePreset(8);
    [renderLandscapePreview] var ok = renderLandscapePreview(1440,760,"build/workspace.png");
    // Choose Similar Color and click on a foreground pine. Both shores
    // must enter the selection, but the view between them stays untouched.
    [ok,layerSelect,selectionCommand,beginTool,selectionContains,renderLandscapePreview] ok = ok &&
        layerSelect(7) && selectionCommand(374,1440,760) && beginTool(78,424) &&
        selectionContains(78,424) && selectionContains(1169,615) && !selectionContains(720,411) &&
        renderLandscapePreview(1440,760,"build/selection.png");
    [msg,pool] msg(pool,"drain");
    [ok] return ok ? 0 : 5;
}

// Use the same interface and composite graph that go to the Metal drawable.
unverified proc renderLandscapePreview(w,h,path) uses [rampEdit,drawRamp,fxState,drawAdjust,warp,drawWarp,controlResize,interfaceLayer,msg1,classOf,composite,msgV,vec,ns,savePNG,releaseImage,toolOverlayOpen,beginUI,beginOverlayClip,dockLeft,dockSpan,concatView,drawToolOverlay,endOverlayClip,finishUI,timeline,drawTimeline] {
    [controlResize,w,h] controlResize(w,h);
    [interfaceLayer,w,h] if (!interfaceLayer(w,h,1)) { [] return 0; }
    [msg1,classOf] var ctx = msg1(classOf("CIContext"),"contextWithOptions:",0);
    [composite,w,h] var ci = composite(w,h,1);
    [rampEdit,fxState,warp,toolOverlayOpen,timeline] if (rampEdit[0] || fxState[0] || warp[0] || toolOverlayOpen() || timeline[0]) {
        [beginUI,w,h] if (!beginUI(w,h,1)) { [] return 0; }
        [warp,toolOverlayOpen] if (!warp[0] && toolOverlayOpen()) {
            [beginOverlayClip,dockLeft,dockSpan,w,h] beginOverlayClip(dockLeft(),26,dockSpan(w,1),h-82);
            [concatView,h] concatView(h);
            [drawToolOverlay,w,h] drawToolOverlay(w,h);
            [endOverlayClip] endOverlayClip();
        }
        [timeline] if (timeline[0]) { [drawTimeline,w,h] drawTimeline(w,h); }
        [warp] if (warp[0]) { [drawWarp,w,h] drawWarp(w,h); }
        [fxState] if (fxState[0]) { [drawAdjust,w,h] drawAdjust(w,h); }
        [rampEdit] if (rampEdit[0]) { [drawRamp,w,h] drawRamp(w,h); }
        [msg1,finishUI,ci] ci = msg1(finishUI(),"imageByCompositingOverImage:",ci);
    }
    [msgV,ctx,ci,vec,w,h] var image = msgV(ctx,"createCGImage:fromRect:",ci,0,0,0,vec(0,0,w,h));
    [msg1,classOf,ns,path] var dest = msg1(classOf("NSURL"),"fileURLWithPath:",ns(path));
    [savePNG,image,dest] var ok = savePNG(image,dest);
    [releaseImage,image] releaseImage(image);
    [ok] return ok;
}
