// Independent channel oracle. In particular, lock scales the target
// *before* applying the gradient and feathering is a separate rounding.
unverified proc expectedRampPaint(base,stop,coverage,locked) uses [] {
    [stop] var amount = (stop/16777216*67+50)/100;
    [base,locked] var alpha = locked ? base/16777216 : 255;
    [] var result = 0;
    [] var place = 1;
    [place] while (place<=16777216) {
        [base,place] var old = base/place%256;
        [stop,place,alpha] var target = place==16777216 ? alpha : (stop/place%256*alpha+127)/255;
        [target,old,amount] var raw = (old*(255-amount)+target*amount+127)/255;
        [result,old,raw,coverage,place] result = result+place*((old*(255-coverage)+raw*coverage+127)/255);
        [place] place = place*256;
    }
    [result] return result;
}

unverified proc rampPaintEqual(a,b) uses [abiCall,symbol,docBytes] {
    [a,b,abiCall,symbol,docBytes] return a && b && !abiCall(symbol("memcmp"),a,b,docBytes(),0,0,0,0);
}

unverified proc checkRampPixels(before,after,locked) uses [docWidth,docHeight,selectionWeight,load32,expectedRampPaint,rampPixel] {
    [docWidth] var w = docWidth();
    [docHeight,w] var count = docHeight()*w;
    [] var i = 0;
    [] var partial = 0;
    [] var changed = 0;
    [i,count] while (i<count) {
        [selectionWeight,i,w] var coverage = selectionWeight(i%w,i/w);
        [load32,before,i] var a = load32(before,4*i);
        [load32,after,i] var b = load32(after,4*i);
        [b,expectedRampPaint,a,rampPixel,i,w,coverage,locked] if (
            b!=expectedRampPaint(a,rampPixel(i%w,i/w),coverage,locked)) { [] return 0; }
        [a,b] if (a!=b) {
            [coverage] if (coverage>0 && coverage<255) { [] partial = 1; }
            [coverage] if (coverage==255) { [] changed = 1; }
        }
        [i] i = i+1;
    }
    [changed,partial] return changed && partial;
}

// Keep a real redo branch live through a second proof and cancellation.
// framePixels re-reads any cached onion ghosts using the original plane.
unverified proc checkRampRoundTrip(kind,work) uses [ramp,rampPreset,rampAlpha,docBytes,layerActive,layerPointer,layerLock,copyMem,framePixels,paper,paintSaved,revision,historyCursor,selectMap,rampProof,rampPaintEqual,rampFill,paintDirty,checkRampPixels,paintUndo,paintRedo,rampBegin,rampFinish] {
    [rampPreset] rampPreset(3,0,0);
    [ramp,kind] ramp[2] = kind;
    [ramp,kind] ramp[3] = kind%3;
    [ramp,kind] ramp[4] = kind%2;
    [ramp] ramp[5] = 8;
    [rampAlpha] rampAlpha[0] = 0;
    [rampAlpha] rampAlpha[1] = 27;
    [rampAlpha] rampAlpha[2] = 64;
    [docBytes] var bytes = docBytes();
    [layerActive] var index = layerActive();
    [layerPointer,index] var ptr = layerPointer(index);
    [copyMem,ptr,bytes,work] copyMem(work,ptr,bytes);
    [copyMem,paper,bytes,work] copyMem(work+bytes,paper[0],bytes);
    [copyMem,framePixels,bytes,work] copyMem(work+2*bytes,framePixels(),bytes);
    [paintSaved] paintSaved();
    [revision] var stamp = revision[0];
    [historyCursor] var head = historyCursor[0];
    [selectMap] var map = selectMap[1];
    [rampProof] var proof = rampProof(25,39,63,18,67,0);
    [proof,rampPaintEqual,work,bytes,ptr,paper,framePixels,stamp,revision,historyCursor,head,paintDirty] if (
        !proof || !rampPaintEqual(ptr,work) || !rampPaintEqual(paper[0],work+bytes) ||
        !rampPaintEqual(framePixels(),work+2*bytes) || revision[0]!=stamp ||
        historyCursor[0]!=head || paintDirty() || rampPaintEqual(proof,work+2*bytes)) { [] return 2801; }
    [copyMem,work,proof,bytes] copyMem(work+3*bytes,proof,bytes);
    [rampFill,paintDirty,historyCursor,head,rampPaintEqual,work,bytes,framePixels,layerPointer,index,ptr] if (
        rampFill(25,39,63,18,67)!=2 || !paintDirty() || historyCursor[0]!=(head+1)%100 ||
        historyCursor[2] || layerPointer(index)!=ptr || !rampPaintEqual(framePixels(),work+3*bytes)) { [] return 2802; }
    [checkRampPixels,work,ptr,layerLock,index] if (!checkRampPixels(work,ptr,layerLock(index))) { [] return 2803; }
    [paintUndo,paintDirty,historyCursor,head,rampPaintEqual,framePixels,work,ptr,bytes,paper] if (!paintUndo() ||
        paintDirty() || historyCursor[0]!=head || historyCursor[2]!=1 || !rampPaintEqual(ptr,work) ||
        !rampPaintEqual(paper[0],work+bytes) || !rampPaintEqual(framePixels(),work+2*bytes)) { [] return 2804; }
    [rampBegin,rampPreset,rampProof,rampFinish,ramp,kind] if (!rampBegin(0) || !rampPreset(7,0,0) ||
        !rampProof(0,0,75,48,100,1) || !rampFinish(0) || ramp[5]!=8 || ramp[2]!=kind) { [] return 2805; }
    [rampPaintEqual,ptr,work,paper,bytes,framePixels,historyCursor,head,revision,stamp,selectMap,map] if (
        !rampPaintEqual(ptr,work) || !rampPaintEqual(paper[0],work+bytes) ||
        !rampPaintEqual(framePixels(),work+2*bytes) || revision[0]!=stamp || historyCursor[0]!=head ||
        historyCursor[2]!=1 || selectMap[1]!=map) { [] return 2806; }
    [paintRedo,rampPaintEqual,framePixels,work,bytes,paintUndo,paintDirty] if (!paintRedo() ||
        !rampPaintEqual(framePixels(),work+3*bytes) || !paintUndo() || paintDirty()) { [] return 2807; }
    [] return 0;
}

unverified proc checkRampScene(work) uses [createCanvas,shapeDraw,selectEllipse,selectFeather,checkRampRoundTrip,layerToggleLock,deselect,layerAdd,bucket,folderCreate,folderBindMask,folderOf,layerSetMode,layerSetOpacity,bindMask,opacityCommand,opacityExit,rampFill,rampProof,adjustAdd,layerSelect,layerToggle,timeline,celLinked] {
    [createCanvas,shapeDraw,selectEllipse,selectFeather] if (createCanvas(131,73,1)!=1 ||
        !shapeDraw(9,12,7,117,63,0,683819,57) || !selectEllipse(10,4,121,65) || !selectFeather(5)) { [] return 2808; }
    [] var mode = 0;
    [mode] while (mode<6) {
        [mode,layerToggleLock] if (mode==3 && !layerToggleLock(0)) { [] return 2809; }
        [checkRampRoundTrip,mode,work] var issue = checkRampRoundTrip(mode,work);
        [issue] if (issue) { [issue] return issue; }
        [mode] mode = mode+1;
    }
    // Layer 1 takes its clip from the lower layer and a separate soft mask.
    // Layer 2 takes its clip from 1, affecting its ghost during animation.
    [layerToggleLock,deselect,layerAdd,bucket,folderCreate,folderBindMask,folderOf,layerSetMode,layerSetOpacity,bindMask] if (
        !layerToggleLock(0) || !deselect() || !layerAdd() || !bucket(0,0,1372838,53) ||
        !folderCreate() || !folderBindMask(folderOf(1),0) || !layerSetMode(2) ||
        !layerSetOpacity(74) || !bindMask(0)) { [] return 2810; }
    [selectEllipse,selectFeather,opacityCommand,rampFill,rampProof,opacityExit,deselect] if (
        !selectEllipse(12,5,93,57) || !selectFeather(6) || !opacityCommand(2) ||
        rampFill(0,0,1,2,90) || rampProof(0,0,1,2,90,0) || !opacityExit() || !deselect()) { [] return 2811; }
    [layerAdd,shapeDraw,bindMask,adjustAdd,layerSetOpacity,rampFill,rampProof] if (
        !layerAdd() || !shapeDraw(8,24,6,121,44,0,1564331,68) || !bindMask(1) ||
        !adjustAdd(2,0,0,0) || !layerSetOpacity(56) || rampFill(0,0,1,2,100) ||
        rampProof(0,0,1,2,90,0)) { [] return 2812; }
    [layerSelect,selectEllipse,selectFeather,celLinked] if (!layerSelect(1) || !selectEllipse(4,7,116,64) ||
        !selectFeather(3) || !celLinked(1)) { [] return 2813; }
    [] var k = 0;
    [k] while (k<6) {
        [k,layerToggle] if (k==3 && !layerToggle(3)) { [] return 2814; }
        [timeline,k] timeline[0] = k%3!=0;
        [timeline,k] timeline[6] = k%3==2;
        [checkRampRoundTrip,k,work] var error = checkRampRoundTrip(k,work);
        [error] if (error) { [error] return error+20; }
        [k] k = k+1;
    }
    [timeline] timeline[0] = 0;
    [timeline] timeline[6] = 0;
    [] return 0;
}

unverified proc checkRampNoChange() uses [createCanvas,ramp,rampPreset,rampAlpha,rampFill,rampProof,paintUndo,paintRedo,historyCursor,revision,paintDirty,paintSaved,layerToggleLock,layerPointer,blankPlanes,rampPaintEqual,paper,layerToggle] {
    [createCanvas,rampPreset] if (createCanvas(47,29,1)!=1 || !rampPreset(6,0,0)) { [] return 2830; }
    [ramp] ramp[2] = 0;
    [ramp] ramp[3] = 0;
    [ramp] ramp[4] = 0;
    [paintSaved,rampFill,paintUndo] if (!paintSaved() || rampFill(1,2,3,4,80)!=2 || !paintUndo()) { [] return 2831; }
    [revision] var stamp = revision[0];
    [historyCursor] var head = historyCursor[0];
    [rampFill,rampProof,rampPaintEqual,paper] if (rampFill(1,2,1,2,100) || rampProof(1,2,1,2,100,0) ||
        rampFill(0,0,1,2,101) || rampProof(0,0,1,2,-1,0) || rampFill(1,1,7,6,0)!=1 ||
        !rampPaintEqual(rampProof(1,1,7,6,0,0),paper[0])) { [] return 2832; }
    [rampPreset] rampPreset(1,123456,0);
    [rampAlpha] rampAlpha[0] = 0;
    [rampFill,historyCursor,head,revision,stamp,paintDirty,paintRedo] if (rampFill(1,2,3,4,100)!=1 ||
        historyCursor[0]!=head || historyCursor[2]!=1 || stamp!=revision[0] || paintDirty() || !paintRedo()) { [] return 2833; }
    [paintUndo,rampPreset,layerToggleLock,paintSaved,rampFill,rampProof,rampPaintEqual,layerPointer,blankPlanes,paintDirty] if (
        !paintUndo() || !rampPreset(6,0,0) || !layerToggleLock(0) || !paintSaved() ||
        rampFill(0,0,1,1,100)!=1 || paintDirty() || !rampPaintEqual(layerPointer(0),blankPlanes[0]) ||
        !rampPaintEqual(rampProof(0,0,1,1,100,0),blankPlanes[0])) { [] return 2834; }
    [layerToggle,rampProof,rampFill] if (!layerToggle(0) || rampProof(0,0,2,1,55,0) ||
        rampFill(0,0,2,1,55)) { [] return 2835; }
    [] return 0;
}

// Exercise a downsampled drag on odd dimensions. The alternate visibility
// cache must remain usable after cancel and the samples must correspond
// to the same source pixel centers used for the final full-size composite.
unverified proc checkRampDrag() uses [createCanvas,bucket,layerToggle,rampPreset,alternateMatches,revision,alternate,rampBegin,rampProof,rampBuf,rampFinish,rampPaintEqual,blankPlanes,paintUndo,paintRedo,paper,rampFill,load32] {
    [createCanvas,bucket,layerToggle,rampPreset,alternateMatches,revision] if (createCanvas(509,305,0)!=1 ||
        !bucket(0,0,8421504,100) || !layerToggle(0) || !layerToggle(0) || !rampPreset(4,0,0) ||
        !alternateMatches(revision[0])) { [] return 2840; }
    [revision] var stamp = revision[0];
    [rampBegin] if (!rampBegin(0)) { [] return 2841; }
    [rampProof] var drag = rampProof(1,4,502,300,73,1);
    [rampBuf] var w = rampBuf[4];
    [rampBuf] var h = rampBuf[5];
    [drag,w,h,rampFinish,revision,stamp,alternateMatches,rampPaintEqual,alternate,blankPlanes] if (
        !drag || w<1 || h<1 || w*h>150000 || !rampFinish(0) || revision[0]!=stamp ||
        !alternateMatches(stamp) || !rampPaintEqual(alternate[0],blankPlanes[1])) { [] return 2842; }
    [paintUndo,rampPaintEqual,paper,blankPlanes,paintRedo,load32,rampFill] if (!paintUndo() ||
        !rampPaintEqual(paper[0],blankPlanes[1]) || !paintRedo() || load32(paper[0],0)!=4286611584 ||
        rampFill(1,4,502,300,73)!=2) { [] return 2843; }
    [] var j = 0;
    [j,h] while (j<h) {
        [j,h] var y = (2*j+1)*305/(2*h);
        [] var i = 0;
        [i,w] while (i<w) {
            [i,w] var x = (2*i+1)*509/(2*w);
            [load32,drag,i,j,w,paper,y,x] if (load32(drag,4*(j*w+i))!=load32(paper[0],4*(y*509+x))) { [] return 2844; }
            [i] i = i+1;
        }
        [j] j = j+1;
    }
    [] return 0;
}

unverified proc checkRampDeep() uses [createCanvas,msg1,classOf,msg,store32,deepBind,paintSaved,rampBegin,rampProof,rampFill,paintDirty,load32,layerAdd] {
    [createCanvas] if (createCanvas(7,5,0)!=1) { [] return 2850; }
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",7*5*8);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return 2851; }
    [store32,p] store32(p,0,99999);
    [store32,p] store32(p,4,4294967295);
    [deepBind,data,paintSaved,rampBegin,rampProof,rampFill,paintDirty,load32,p] if (
        !deepBind(data,0,100,100,100) || !paintSaved() || rampBegin(0) || rampProof(0,0,6,4,90,0) ||
        rampFill(0,0,6,4,90) || paintDirty() || load32(p,0)!=99999) { [] return 2852; }
    [layerAdd,rampProof,rampFill,load32,p] if (!layerAdd() || !rampProof(0,0,6,4,90,0) ||
        rampFill(0,0,6,4,90)!=2 || load32(p,0)!=99999) { [] return 2853; }
    [] return 0;
}

unverified proc testRampPainting() uses [memAlloc,memFree,checkRampScene,checkRampNoChange,checkRampDrag,checkRampDeep,timeline,rampPreset,createCanvas] {
    [timeline] timeline[0] = 0;
    [timeline] timeline[1] = 0;
    [timeline] timeline[6] = 0;
    [memAlloc] var work = memAlloc(131*73*16);
    [work] if (!work) { [] return 2854; }
    [checkRampScene,work] var status = checkRampScene(work);
    [memFree,work] memFree(work);
    [status] if (!status) { [checkRampNoChange] status = checkRampNoChange(); }
    [status] if (!status) { [checkRampDrag] status = checkRampDrag(); }
    [status] if (!status) { [checkRampDeep] status = checkRampDeep(); }
    [rampPreset] rampPreset(0,0,16777215);
    [createCanvas] createCanvas(131,73,0);
    [status] return status;
}
