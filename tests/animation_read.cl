// A failed open must leave a differently sized document, its selection,
// timing, active layer and undo history untouched.
unverified proc checkAnimationRollback(data,gif) uses [createCanvas,selectBox,bucket,timeline,msg,msg2,classOf,openAnimation,docWidth,docHeight,frameRate,layerCount,layerPointer,load32,paintUndo,paintDirty,selection,transparentPaper,exportSwap,store32,apngFinish] {
    [createCanvas,selectBox,bucket] if (createCanvas(3,4,0)!=1 || !selectBox(0,0,1,1) ||
        !bucket(0,0,65280,100)) { [] return 231; }
    [timeline] timeline[2] = 6;
    [msg,data] var n = msg(data,"length");
    [msg,data] var p = msg(data,"bytes");
    [msg2,classOf,p,n] var shortFile = msg2(classOf("NSData"),"dataWithBytes:length:",p,n-1);
    [openAnimation,shortFile] if (openAnimation(shortFile)!= -1) { [] return 232; }
    [gif] if (!gif) {
        [msg2,classOf,p,n] var changed = msg2(classOf("NSMutableData"),"dataWithBytes:length:",p,n);
        [msg,changed] var q = msg(changed,"mutableBytes");
        [] var at = 33;
        [at,n,load32,q] while (at+20<=n && load32(q,at+4)!=1280598881) {
            [at,exportSwap,load32,q] at = at+exportSwap(load32(q,at))+12;
        }
        [at,n] if (at+20>n) { [] return 233; }
        // Reject both over-capacity and missing frames, even with a correct CRC.
        [store32,q,at,exportSwap] store32(q,at+8,exportSwap(4294967295));
        [apngFinish,q,at] apngFinish(q+at,8);
        [openAnimation,changed] if (openAnimation(changed)!= -1) { [] return 234; }
        [store32,q,at,exportSwap] store32(q,at+8,exportSwap(4));
        [apngFinish,q,at] apngFinish(q+at,8);
        [openAnimation,changed] if (openAnimation(changed)!= -1) { [] return 235; }
        [store32,q,at] store32(q,at+8,0);
        [apngFinish,q,at] apngFinish(q+at,8);
        [openAnimation,changed] if (openAnimation(changed)!= -1) { [] return 250; }
        [store32,q,at,exportSwap] store32(q,at+8,exportSwap(1));
        [apngFinish,q,at] apngFinish(q+at,8);
        [openAnimation,changed] if (openAnimation(changed)!= -1) { [] return 251; }
        [store32,q,at,exportSwap] store32(q,at+8,exportSwap(3));
        [apngFinish,q,at] apngFinish(q+at,8);
        [store32,q] store32(q,24,1552);
        [apngFinish,q] apngFinish(q+8,13);
        [openAnimation,changed] if (openAnimation(changed)!= -1) { [] return 252; }
    }
    [docWidth,docHeight,layerCount,transparentPaper,frameRate,paintDirty,selection] if (
        docWidth()!=3 || docHeight()!=4 || layerCount()!=1 || transparentPaper() ||
        frameRate()!=6 || !paintDirty() || !selection[0] || selection[3]!=1) { [] return 236; }
    [load32,layerPointer,paintUndo,paintDirty] if (load32(layerPointer(0),0)!=4278255360 ||
        !paintUndo() || load32(layerPointer(0),0) || paintDirty()) { [] return 237; }
    [] return 0;
}

// An external encoder can emit a small OVER patch instead of a full
// replacement frame. Assemble one with the same PNG encoder and verify
// that its unmodified surroundings and alpha-blended interior survive.
unverified proc checkAnimationPatch() uses [msg,classOf,createCanvas,bucket,layerAdd,apngFrame,store32,exportSwap,apngChunk,apngFinish,openAnimation,layerPointer,load32,rasterOffset] {
    [msg,classOf] var data = msg(classOf("NSMutableData"),"data");
    [createCanvas,bucket,layerAdd,apngFrame,data] if (createCanvas(8,8,1)!=1 || !bucket(1,1,16711680,100) ||
        !layerAdd() || !apngFrame(data,0,0,12)) { [] return 253; }
    [msg,data] var at = msg(data,"length");
    [createCanvas,layerAdd,bucket,apngFrame,data] if (createCanvas(2,2,1)!=1 || !layerAdd() ||
        !bucket(1,1,255,50) || !apngFrame(data,1,1,12)) { [] return 253; }
    [msg,data,at] var q = msg(data,"mutableBytes")+at;
    [store32,q,exportSwap] store32(q,20,exportSwap(3));
    [store32,q,exportSwap] store32(q,24,exportSwap(2));
    [store32,q] store32(q,32,256);
    [apngFinish,q] apngFinish(q,26);
    [apngFinish,apngChunk,data] apngFinish(apngChunk(data,"IEND",0),0);
    [openAnimation,data,load32,layerPointer,rasterOffset] if (openAnimation(data)!=1 ||
        load32(layerPointer(1),0)!=4294901760 ||
        load32(layerPointer(1),rasterOffset(3,2))!=4286513280) { [] return 254; }
    // Even with a regenerated outer CRC, a corrupt zlib payload on the
    // last frame must leave the already open animation intact.
    [msg,data,at] q = msg(data,"mutableBytes")+at+38;
    [store32,q] store32(q,12,0);
    [apngFinish,q,exportSwap,load32] apngFinish(q,exportSwap(load32(q,0)));
    [openAnimation,data,load32,layerPointer,rasterOffset] if (openAnimation(data)!= -1 ||
        load32(layerPointer(1),rasterOffset(3,2))!=4286513280) { [] return 255; }
    [] return 0;
}

// At the pixel and height limits each inflated RGBA8 frame contains
// 36 MiB of pixels plus exactly 4,096 filter bytes, even for sparse art.
unverified proc checkLargeAPNG(url) uses [createCanvas,paintLineDown,paintUp,layerAdd,saveAPNG,openImageFile,docWidth,docHeight,layerCount,layerPointer,load32,docBytes] {
    [createCanvas,paintLineDown,paintUp,layerAdd,saveAPNG,url] if (createCanvas(2304,4096,1)!=1 ||
        !paintLineDown(2303,4095,3,255,100) || !paintUp() || !layerAdd() ||
        !paintLineDown(0,0,3,16711680,100) || !paintUp() || !saveAPNG(url,12)) { [] return 3234; }
    [createCanvas,openImageFile,url,docWidth,docHeight,layerCount] if (createCanvas(3,2,1)!=1 ||
        openImageFile(url,0)!=2 || docWidth()!=2304 || docHeight()!=4096 || layerCount()!=2) { [] return 3235; }
    [load32,layerPointer,docBytes] return !load32(layerPointer(0),0) && load32(layerPointer(0),docBytes()-4)==4278190335 &&
        load32(layerPointer(1),0)==4294901760 && !load32(layerPointer(1),docBytes()-4) ? 0 : 3236;
}

// The first 12 frames are no longer a complete document. Compare
// every exposure, both boundary pixels and the final cel after loading
// each codec. Every seventh hold and every third color repeat independently.
unverified proc checkCelSequence(data) uses [openAnimation,layerCount,layerActive,frameRate,celHold,layerRead,load32,docBytes] {
    [openAnimation,data,layerCount,layerActive,frameRate] if (openAnimation(data)!=1 ||
        layerCount()!=100 || layerActive()!=0 || frameRate()!=12) { [] return 0; }
    [] var i = 0;
    [i] while (i<100) {
        [layerRead,i] var pixels = layerRead(i);
        [i] var color = i%3==0 ? 4294901760 : i%3==1 ? 4278255360 : 4278190335;
        [pixels,celHold,i,load32,color,docBytes] if (!pixels || celHold(i)!=1+i%7 ||
            load32(pixels,0)!=color || load32(pixels,docBytes()-4)!=color) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc checkManyCels(url) uses [createCanvas,layerAdd,bucket,installCelHold,saveGIF,saveAPNG,readProjectFile,checkCelSequence,layerToggle,layerCount,celCapacity,msg1] {
    [createCanvas] if (createCanvas(13,9,1)!=1) { [] return 3238; }
    [] var i = 0;
    [i] while (i<100) {
        [i,layerAdd,bucket,installCelHold] if ((i && !layerAdd()) ||
            !bucket(0,0,i%3==0 ? 16711680 : i%3==1 ? 65280 : 255,100) ||
            !installCelHold(i,1+i%7)) { [] return 3239; }
        [i] i = i+1;
    }
    [layerToggle,saveGIF,url] if (!layerToggle(31) || !saveGIF(url,12)) { [] return 3240; }
    [readProjectFile,url] var gif = readProjectFile(url);
    [saveAPNG,url] if (!saveAPNG(url,12)) { [] return 3241; }
    [readProjectFile,url] var apng = readProjectFile(url);
    [checkCelSequence,gif] if (!checkCelSequence(gif)) { [] return 3242; }
    [checkCelSequence,apng] if (!checkCelSequence(apng)) { [] return 3243; }
    // A large empty document exceeds the decoded-frame budget even
    // though it would compress very well. Keep the prior file intact.
    [createCanvas,celCapacity] if (createCanvas(2304,4096,1)!=1 || celCapacity()!=12) { [] return 3244; }
    [layerCount] while (layerCount()<13) { [layerAdd] if (!layerAdd()) { [] return 3245; } }
    [saveAPNG,url,msg1,apng,readProjectFile,saveGIF] if (saveAPNG(url,12) ||
        !msg1(apng,"isEqualToData:",readProjectFile(url)) || saveGIF(url,12) ||
        !msg1(apng,"isEqualToData:",readProjectFile(url))) { [] return 3246; }
    [] return 0;
}

unverified proc checkAnimationRead(url) uses [checkManyCels,animationCapacity,createCanvas,bucket,layerAdd,selectBox,layerToggle,layerSetOpacity,installCelHold,saveAPNG,saveGIF,readProjectFile,openAnimation,encodeBitmap,snapshot,releaseImage,layerPointer,checkAnimationRollback,layerCount,layerActive,layerVisible,frameRate,celHold,docWidth,docHeight,load32,rasterOffset,paintDirty,paintUndo,selection,transparentPaper,checkAnimationPatch,checkLargeAPNG,msg,classOf] {
    [animationCapacity] if (animationCapacity(2304,4096)!=12 || animationCapacity(1200,800)!=117 ||
        animationCapacity(1,1)<100 || animationCapacity(1,1)>1638 ||
        animationCapacity(4096,4096) || animationCapacity(0,0)) { [] return 3237; }
    [createCanvas,bucket] if (createCanvas(19,13,1)!=1 || !bucket(0,0,16711680,100)) { [] return 238; }
    // A still PNG follows the existing static decoder. A one-cel APNG
    // exported by KritaCL is readable as an ordinary PNG, too.
    [snapshot,layerPointer] var image = snapshot(layerPointer(0),19,13);
    [encodeBitmap,image] var png = encodeBitmap(image,4);
    [releaseImage,image] releaseImage(image);
    [png,openAnimation,saveAPNG,url,readProjectFile] if (!png || openAnimation(png) ||
        !saveAPNG(url,24) || openAnimation(readProjectFile(url))) { [] return 239; }
    [installCelHold,layerAdd,selectBox,bucket,layerSetOpacity,layerToggle] if (!installCelHold(0,2) ||
        !layerAdd() || !selectBox(4,3,10,7) || !bucket(4,3,255,100) || !layerSetOpacity(50) ||
        !layerToggle(1) || !installCelHold(1,4) || !layerAdd() || !selectBox(14,8,18,12) ||
        !bucket(14,8,65280,100) || !installCelHold(2,240)) { [] return 240; }
    [saveAPNG,url] if (!saveAPNG(url,24)) { [] return 241; }
    [readProjectFile,url] var apng = readProjectFile(url);
    [installCelHold,saveGIF,url] if (!installCelHold(0,1) || !installCelHold(1,3) ||
        !installCelHold(2,7) || !saveGIF(url,12)) { [] return 242; }
    [readProjectFile,url] var gif = readProjectFile(url);
    [apng,gif] if (!apng || !gif) { [] return 243; }
    [checkAnimationRollback,apng] var result = checkAnimationRollback(apng,0);
    [result] if (result) { [result] return result; }
    [openAnimation,apng,layerCount,layerActive,layerVisible,frameRate,celHold] if (openAnimation(apng)!=1 ||
        layerCount()!=3 || layerActive() || !layerVisible(1) || frameRate()!=24 ||
        celHold(0)!=2 || celHold(1)!=4 || celHold(2)!=240) { [] return 244; }
    [docWidth,docHeight,transparentPaper,selection,paintDirty,paintUndo] if (docWidth()!=19 ||
        docHeight()!=13 || !transparentPaper() || selection[0] || paintDirty() || paintUndo()) { [] return 245; }
    [load32,layerPointer,rasterOffset] if (load32(layerPointer(0),0)!=4294901760 ||
        load32(layerPointer(1),0) || load32(layerPointer(1),rasterOffset(5,3))!=2147483776 ||
        load32(layerPointer(2),rasterOffset(5,3)) || load32(layerPointer(2),rasterOffset(18,12))!=4278255360) { [] return 246; }
    [checkAnimationRollback,gif] result = checkAnimationRollback(gif,1);
    [result] if (result) { [result] return result; }
    [openAnimation,gif,layerCount,layerActive,frameRate,celHold] if (openAnimation(gif)!=1 ||
        layerCount()!=3 || layerActive() || frameRate()!=12 || celHold(0)!=1 ||
        celHold(1)!=3 || celHold(2)!=7) { [] return 247; }
    [transparentPaper,paintDirty,paintUndo,selection,docWidth,docHeight] if (transparentPaper() ||
        paintDirty() || paintUndo() || selection[0] || docWidth()!=19 || docHeight()!=13) { [] return 248; }
    [load32,layerPointer,rasterOffset] var blue = load32(layerPointer(1),rasterOffset(5,3));
    [load32,layerPointer,blue,rasterOffset] if (load32(layerPointer(0),0)!=4294901760 ||
        load32(layerPointer(1),0)!=4294967295 || blue%256!=255 || blue/256%256<126 ||
        blue/256%256>129 || load32(layerPointer(2),rasterOffset(18,12))!=4278255360) { [] return 249; }
    [checkAnimationPatch] result = checkAnimationPatch();
    [result] if (result) { [result] return result; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [checkLargeAPNG,url] result = checkLargeAPNG(url);
    [result] if (!result) { [checkManyCels,url] result = checkManyCels(url); }
    [msg,pool] msg(pool,"drain");
    [result] return result;
}
