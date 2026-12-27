// The active red layer lives inside two folders. Its raw pixels are
// opaque, a hidden source contributes 128 alpha and the outer folder
// contributes another 50%. A disabled mask still moves with its layer.
unverified proc warpJointCheck(raw,map,image,disabled,moved) uses [load32] {
    [raw,map,image] if (!raw || !map || !image) { [] return 0; }
    [] var i = 0;
    [i] while (i<137*69) {
        [i,moved] var x = i%137-65*moved;
        [i,moved] var y = i/137-4*moved;
        [x,y] var painted = x>=0 && y>=0;
        [painted,x,y] var revealed = !painted || (x>=4 && x<=69 && y<=62);
        [load32,raw,i,painted,map,revealed,image,disabled] if (
            load32(raw,4*i)!=(painted ? 4294901760 : 0) ||
            load32(map,i)%256!=revealed*255 ||
            load32(image,4*i)!=(painted && (disabled || revealed) ? 64*16842752 : 0)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc warpJointTrial(disabled) uses [createCanvas,bucket,layerToggle,layerAdd,selectBox,opacityCommand,deselect,opacityExit,bindMask,folderInit,folderConnect,setPaperTransparent,stackInfo,layerSlot,layerPointer,paintSaved,historyCursor,warpJointCheck,paper,warpBegin,warp,warpJob,warpPreview,warpReset,paintDirty,warpCancel,warpApply,layerMask,folderOf,folderParent,paintUndo,paintRedo] {
    [createCanvas,bucket,layerToggle,layerAdd] if (createCanvas(137,69,1)!=1 || !bucket(0,0,255,50) ||
        !layerToggle(0) || !layerAdd() || !bucket(0,0,16711680,100)) { [] return 2300; }
    [selectBox,opacityCommand,deselect,opacityExit,bindMask,disabled] if (!selectBox(4,0,69,62) ||
        !opacityCommand(2) || !deselect() || !opacityExit() || !bindMask(0) ||
        (disabled && !opacityCommand(4))) { [] return 2301; }
    [folderInit,folderConnect,setPaperTransparent,layerToggle] if (!folderInit(1,0,50,0,1,0) ||
        !folderInit(2,1,100,0,1,0) || !folderConnect(1,2) || !setPaperTransparent(1) ||
        !layerToggle(1) || !layerToggle(1)) { [] return 2302; }
    [paintSaved] paintSaved();
    [layerSlot] var p = layerSlot(1);
    [stackInfo,p] var old = stackInfo[2468+p];
    [layerPointer] var raw = layerPointer(1);
    [historyCursor] var steps = historyCursor[1];
    [warpJointCheck,raw,old,paper,disabled] if (!warpJointCheck(raw,old,paper[0],disabled,0)) { [] return 2303; }
    [] var pass = 0;
    [pass] while (pass<2) {
        [warpBegin,warpJob,warp] if (!warpBegin() || warpJob[4]!=1 || warp[3]!=137 || warp[4]!=69) { [] return 2304; }
        [warp] warp[5] = warp[5]+130;
        [warp] warp[6] = warp[6]+8;
        [warpPreview] var image = warpPreview();
        [image,warpPreview,warpJointCheck,warpJob,disabled] if (!image || warpPreview()!=image ||
            !warpJointCheck(warpJob[5],warpJob[9],image,disabled,1)) { [] return 2305; }
        [warpJointCheck,raw,old,paper,disabled,stackInfo,p,paintDirty] if (!warpJointCheck(raw,old,paper[0],disabled,0) ||
            stackInfo[2468+p]!=old || paintDirty()) { [] return 2306; }
        [pass] if (!pass) {
            [warpReset,warpPreview,warpJointCheck,warpJob,disabled] if (!warpReset() || !warpPreview() ||
                !warpJointCheck(warpJob[5],warpJob[9],warpJob[6],disabled,0)) { [] return 2307; }
            [warp] warp[11] = 1;
            [warpPreview,warpCancel,warpJointCheck,raw,old,paper,disabled,historyCursor,steps] if (!warpPreview() ||
                !warpCancel() || !warpJointCheck(raw,old,paper[0],disabled,0) || historyCursor[1]!=steps) { [] return 2308; }
        }
        [pass] pass = pass+1;
    }
    [warpApply,warp,paintDirty,historyCursor,steps,stackInfo,p,disabled,layerMask,folderParent,folderOf] if (
        !warpApply() || warp[0] || !paintDirty() || historyCursor[1]!=steps+1 || stackInfo[2480+p]!=disabled ||
        layerMask(1)!=1 || folderParent(folderOf(1))!=1) { [] return 2309; }
    [stackInfo,p] var moved = stackInfo[2468+p];
    [moved,old,warpJointCheck,raw,paper,disabled] if (moved==old ||
        !warpJointCheck(raw,moved,paper[0],disabled,1)) { [] return 2310; }
    [paintUndo,stackInfo,p,old,warpJointCheck,raw,paper,disabled,paintDirty] if (!paintUndo() ||
        stackInfo[2468+p]!=old || !warpJointCheck(raw,old,paper[0],disabled,0) || paintDirty()) { [] return 2311; }
    [paintRedo,stackInfo,p,moved,layerToggle,warpJointCheck,raw,paper,disabled,setPaperTransparent] if (!paintRedo() ||
        stackInfo[2468+p]!=moved || !layerToggle(1) || !layerToggle(1) ||
        !warpJointCheck(raw,moved,paper[0],disabled,1) || !setPaperTransparent(1) ||
        !warpJointCheck(raw,moved,paper[0],disabled,1)) { [] return 2312; }
    [] return 0;
}

// A radius-two triangular feather over [6,17] spans [4,19]. Its
// horizontal coefficients are [1,2,3,2,1]/9. Independent byte checks
// exercise the fractional hole, transferred mask and moved marquee.
unverified proc warpStencil(x) uses [] {
    [x] var d = x<12 ? x-4 : 19-x;
    [d] return d<0 ? 0 : d==0 ? 28 : d==1 ? 85 : d==2 ? 170 : d==3 ? 227 : 255;
}

unverified proc warpStencilCheck(map,selectionPlane,image,solo,soft,moved) uses [warpStencil,load32,layerPointer] {
    [map,selectionPlane,image,soft] if (!map || !image || (soft && !selectionPlane)) { [] return 0; }
    [layerPointer] var raw = layerPointer(0);
    [] var i = 0;
    [i] while (i<137*5) {
        [i] var x = i%137;
        [x,moved] var from = x-67*moved;
        [from] var v = from>=4 && from<=20 ? 255 : 0;
        [soft] if (soft) {
            [load32,selectionPlane,i,warpStencil,from] if (load32(selectionPlane,i)%256!=warpStencil(from)) { [] return 0; }
            [moved] if (moved) {
                [x,warpStencil,from] v = (x>=4 && x<=20 ? 255 : 0)-warpStencil(x)+warpStencil(from);
            }
        }
        [load32,raw,i,map,v,image,solo] if (load32(raw,4*i)!=4294901760 ||
            load32(map,i)%256!=v || load32(image,4*i)!=(solo ? 4278190080+65793*v : 16842752*v)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc warpLiveStencil(solo,soft,moved) uses [warpStencilCheck,stackInfo,selectMap,paper,opacityPixels,opacitySolo,opacityEditing,layerLock] {
    [warpStencilCheck,stackInfo,selectMap,paper,soft,moved,opacitySolo,opacityEditing,solo,layerLock] if (
        !opacityEditing() || opacitySolo()!=solo || !layerLock(0) ||
        !warpStencilCheck(stackInfo[2468],selectMap[0],paper[0],0,soft,moved)) { [] return 0; }
    [solo,warpStencilCheck,stackInfo,selectMap,opacityPixels,soft,moved] return !solo ||
        warpStencilCheck(stackInfo[2468],selectMap[0],opacityPixels(),1,soft,moved);
}

unverified proc warpStencilTrial(solo,soft) uses [createCanvas,bucket,selectBox,opacityCommand,deselect,layerToggleLock,selectFeather,warpLiveStencil,paintSaved,stackInfo,selectMap,historyCursor,warpBegin,warp,warpJob,warpPreview,warpStencilCheck,warpCancel,paintDirty,warpApply,paintUndo,paintRedo] {
    [createCanvas,bucket,selectBox,opacityCommand,deselect,layerToggleLock] if (createCanvas(137,5,1)!=1 ||
        !bucket(0,0,16711680,100) || !selectBox(4,0,20,4) || !opacityCommand(2) ||
        !deselect() || !layerToggleLock(0)) { [] return 2320; }
    [soft,selectBox,selectFeather,solo,opacityCommand,warpLiveStencil] if (
        (soft && (!selectBox(6,0,17,4) || !selectFeather(2))) ||
        (solo && !opacityCommand(12)) || !warpLiveStencil(solo,soft,0)) { [] return 2321; }
    [paintSaved] paintSaved();
    [stackInfo] var old = stackInfo[2468];
    [selectMap] var oldSelection = selectMap[0];
    [historyCursor] var steps = historyCursor[1];
    [] var pass = 0;
    [pass] while (pass<2) {
        [warpBegin,warpJob] if (!warpBegin() || warpJob[4]!=2 || warpJob[5]) { [] return 2322; }
        [warp] warp[5] = warp[5]+134;
        [warpPreview] var preview = warpPreview();
        [warpPreview,preview,warpStencilCheck,warpJob,solo,soft] if (warpPreview()!=preview ||
            !warpStencilCheck(warpJob[9],warpJob[7],preview,solo,soft,1)) { [] return 2323; }
        [pass,warpCancel,warpLiveStencil,solo,soft,paintDirty,historyCursor,steps] if (
            (!pass && !warpCancel()) || !warpLiveStencil(solo,soft,0) || paintDirty() ||
            historyCursor[1]!=steps) { [] return 2324; }
        [pass] pass = pass+1;
    }
    [warpApply,paintDirty,warpLiveStencil,solo,soft,historyCursor,steps] if (!warpApply() ||
        !paintDirty() || !warpLiveStencil(solo,soft,1) || historyCursor[1]!=steps+1) { [] return 2325; }
    [stackInfo] var moved = stackInfo[2468];
    [selectMap] var movedSelectionMap = selectMap[0];
    [old,moved,paintUndo,paintDirty,stackInfo,selectMap,oldSelection,warpLiveStencil,solo,soft] if (
        old==moved || !paintUndo() || paintDirty() || stackInfo[2468]!=old || selectMap[0]!=oldSelection ||
        !warpLiveStencil(solo,soft,0)) { [] return 2326; }
    [paintRedo,paintDirty,stackInfo,moved,selectMap,movedSelectionMap,warpLiveStencil,solo,soft] if (
        !paintRedo() || !paintDirty() || stackInfo[2468]!=moved || selectMap[0]!=movedSelectionMap ||
        !warpLiveStencil(solo,soft,1)) { [] return 2327; }
    [] return 0;
}

// A selection on the paint plane moves just those pixels. The fixed
// white patch reveals the source, never the translated destination.
unverified proc warpFixedMaskTrial() uses [createCanvas,selectBox,bucket,opacityCommand,opacityExit,stackInfo,warpBegin,warpJob,warp,warpPreview,load32,warpApply,layerPointer,paper,selectionWeight,paintUndo,paintRedo] {
    [createCanvas,selectBox,bucket,opacityCommand,opacityExit] if (createCanvas(133,3,1)!=1 ||
        !selectBox(0,0,8,2) || !bucket(0,0,255,100) || !opacityCommand(2) || !opacityExit()) { [] return 2340; }
    [stackInfo] var fixed = stackInfo[2468];
    [warpBegin,warpJob] if (!warpBegin() || warpJob[4] || warpJob[9]) { [] return 2341; }
    [warp] warp[5] = warp[5]+148;
    [warpPreview] var image = warpPreview();
    [image,load32,warpJob] if (!image || load32(image,0) || load32(image,296) ||
        load32(warpJob[5],296)!=4278190335) { [] return 2342; }
    [warpApply,load32,layerPointer,paper,stackInfo,fixed,selectionWeight] if (!warpApply() ||
        load32(layerPointer(0),0) || load32(layerPointer(0),296)!=4278190335 || load32(paper[0],296) ||
        stackInfo[2468]!=fixed || selectionWeight(0,0) || selectionWeight(74,0)!=255) { [] return 2343; }
    [paintUndo,load32,paper,selectionWeight,paintRedo,layerPointer,stackInfo,fixed] if (
        !paintUndo() || load32(paper[0],0)!=4278190335 || selectionWeight(0,0)!=255 ||
        !paintRedo() || load32(paper[0],0) || load32(layerPointer(0),296)!=4278190335 ||
        stackInfo[2468]!=fixed) { [] return 2344; }
    [] return 0;
}

// The duplicate shares its original's immutable map. Interpolate one
// half-pixel translation and then mirror repeatedly past history capacity.
unverified proc warpMaskRingTrial() uses [createCanvas,bucket,selectBox,opacityCommand,deselect,layerDuplicate,layerToggle,stackInfo,layerSlot,warpBegin,warp,warpPreview,load32,warpApply,paintUndo,paintRedo,paper,opacityState,historyCursor] {
    [createCanvas,bucket,selectBox,opacityCommand,deselect,layerDuplicate,layerToggle] if (
        createCanvas(5,1,1)!=1 || !bucket(0,0,16711680,100) || !selectBox(0,0,0,0) ||
        !opacityCommand(2) || !deselect() || !layerDuplicate() || !layerToggle(0) || !opacityCommand(3)) { [] return 2350; }
    [layerSlot] var p = layerSlot(1);
    [stackInfo] var originalMap = stackInfo[2468];
    [originalMap,stackInfo,p,warpBegin] if (!originalMap || originalMap!=stackInfo[2468+p] || !warpBegin()) { [] return 2351; }
    [warp] warp[5] = warp[5]+1;
    [warpPreview] var image = warpPreview();
    [image,load32] if (!image || load32(image,0)!=128*16842752 ||
        load32(image,4)!=128*16842752 || load32(image,8)) { [] return 2352; }
    [warpApply,load32,paper,stackInfo,p,originalMap,paintUndo,paintRedo] if (!warpApply() ||
        load32(paper[0],4)!=128*16842752 || stackInfo[2468+p]==originalMap ||
        !paintUndo() || stackInfo[2468+p]!=originalMap || !paintRedo()) { [] return 2353; }
    [] var i = 0;
    [i] while (i<26) {
        [warpBegin] if (!warpBegin()) { [] return 2354; }
        [warp] warp[11] = 1;
        [warpApply,load32,paper,i,stackInfo,originalMap] if (!warpApply() ||
            load32(paper[0],i%2 ? 0 : 16)!=128*16842752 || load32(paper[0],i%2 ? 16 : 0) ||
            stackInfo[2468]!=originalMap || load32(originalMap,0)!=255) { [] return 2355; }
        [i] i = i+1;
    }
    [historyCursor,opacityState] if (historyCursor[1]!=12 || opacityState[4]!=14) { [] return 2356; }
    [] i = 0;
    [i] while (i<12) {
        [paintUndo,load32,paper,i] if (!paintUndo() || load32(paper[0],i%2 ? 0 : 16)!=128*16842752) { [] return 2357; }
        [i] i = i+1;
    }
    [paintUndo,paintRedo,warpBegin] if (paintUndo() || !paintRedo() || !warpBegin()) { [] return 2358; }
    [warp] warp[11] = 1;
    [warpApply,paintRedo,opacityState,load32,paper] if (!warpApply() || paintRedo() ||
        opacityState[4]!=4 || load32(paper[0],0)!=128*16842752) { [] return 2359; }
    [] return 0;
}

// The next cel borrows the active raw alpha. The active cel's own
// black map hides its color, leaving just the tinted neighbor on screen.
unverified proc warpGhostTrial() uses [createCanvas,selectBox,bucket,deselect,opacityCommand,opacityExit,layerAdd,bindMask,layerSelect,timeline,onionCache,framePixels,load32,warpBegin,warp,warpPreview,warpCancel,warpApply,paintUndo,paintRedo] {
    [createCanvas,selectBox,bucket,deselect,opacityCommand,opacityExit] if (createCanvas(137,5,1)!=1 ||
        !selectBox(1,0,8,4) || !bucket(1,1,255,100) || !deselect() || !opacityCommand(1) || !opacityExit()) { [] return 2370; }
    [layerAdd,bucket,bindMask,layerSelect] if (!layerAdd() || !bucket(0,0,16711680,100) ||
        !bindMask(0) || !layerSelect(0)) { [] return 2371; }
    [timeline] timeline[0] = 1;
    [timeline] timeline[6] = 1;
    [framePixels] var image = framePixels();
    [image,load32] if (!image || !load32(image,16) || load32(image,336)) { [] return 2372; }
    [load32,image] var tint = load32(image,16);
    [] var pass = 0;
    [pass] while (pass<3) {
        // With a warm cache an old ghost must disappear, with a cold
        // cache the canceled ghost must not replace the committed one.
        [pass] if (pass==1) { [onionCache] onionCache[3] = 0; }
        [warpBegin] if (!warpBegin()) { [] return 2373; }
        [warp] warp[5] = warp[5]+160;
        [warpPreview] image = warpPreview();
        [image,load32,tint] if (!image || load32(image,16) || load32(image,336)!=tint) { [] return 2374; }
        [pass] if (pass<2) {
            [warpCancel,framePixels,load32,tint] if (!warpCancel() || load32(framePixels(),16)!=tint ||
                load32(framePixels(),336)) { [] return 2375; }
        } else {
            [warpApply,framePixels,load32,tint,paintUndo,paintRedo] if (!warpApply() ||
                load32(framePixels(),336)!=tint || !paintUndo() || load32(framePixels(),16)!=tint ||
                !paintRedo() || load32(framePixels(),336)!=tint) { [] return 2376; }
        }
        [pass] pass = pass+1;
    }
    [] return 0;
}

unverified proc testWarpMasks() uses [warpCancel,timeline,controlInit,paintInit,warpJointTrial,warpStencilTrial,warpFixedMaskTrial,warpMaskRingTrial,warpGhostTrial] {
    [warpCancel] warpCancel();
    [timeline] timeline[0] = 0;
    [timeline] timeline[1] = 0;
    [timeline] timeline[6] = 0;
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [warpJointTrial] var status = warpJointTrial(0);
    [status] if (!status) { [warpJointTrial] status = warpJointTrial(1); }
    [] var variant = 0;
    [status,variant] while (!status && variant<4) {
        [warpStencilTrial,variant] status = warpStencilTrial(variant%2,variant/2);
        [variant] variant = variant+1;
    }
    [status] if (!status) { [warpFixedMaskTrial] status = warpFixedMaskTrial(); }
    [status] if (!status) { [warpMaskRingTrial] status = warpMaskRingTrial(); }
    [status] if (!status) { [warpGhostTrial] status = warpGhostTrial(); }
    [warpCancel] warpCancel();
    [timeline] timeline[0] = 0;
    [timeline] timeline[6] = 0;
    [status] return status;
}
