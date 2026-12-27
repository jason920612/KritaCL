// The checker is a Core Image generator, never part of a document bitmap.
// Keep one cropped graph for the current transform. Painting a stroke
// changes the image above it, but needs no new checker texture or filter.
buffer checkerView[6]; // CIImage, left, top, width and height in 1/256 px, scale

unverified proc checkerGray(level) uses [msgV,classOf,qvec] {
    [msgV,classOf,qvec,level] return msgV(classOf("CIColor"),"colorWithRed:green:blue:alpha:",0,0,0,0,
        qvec(level,level,level,256));
}

unverified proc checkerImage(h,scale) uses [checkerView,state,docWidth,docHeight,msg,msg1,msg2,msgV,classOf,ns,vec,qvec,checkerGray] {
    [state,scale] var left = state[5]*scale;
    [h,state,scale] var top = (h-state[6])*scale;
    // Nominal document edges can fall between points at fractional zoom.
    // Do not use the outward-rounded hit box for a visible border.
    [docWidth,state,scale] var width = (docWidth()*state[4]*scale*256+50)/100;
    [docHeight,state,scale] var height = (docHeight()*state[4]*scale*256+50)/100;
    [checkerView,left,top,width,height,scale] if (checkerView[0] && checkerView[1]==left &&
        checkerView[2]==top && checkerView[3]==width && checkerView[4]==height && checkerView[5]==scale) {
        [checkerView] return checkerView[0];
    }
    [msg1,classOf,ns] var filter = msg1(classOf("CIFilter"),"filterWithName:",ns("CICheckerboardGenerator"));
    [filter] if (!filter) { [] return 0; }
    [msgV,classOf,vec,left,top] var center = msgV(classOf("CIVector"),"vectorWithX:Y:",0,0,0,0,vec(left,top,0,0));
    [msg2,filter,center,ns] msg2(filter,"setValue:forKey:",center,ns("inputCenter"));
    [msg2,filter,checkerGray,ns] msg2(filter,"setValue:forKey:",checkerGray(232),ns("inputColor0"));
    [msg2,filter,checkerGray,ns] msg2(filter,"setValue:forKey:",checkerGray(194),ns("inputColor1"));
    [msg2,filter,msg1,classOf,scale,ns] msg2(filter,"setValue:forKey:",msg1(classOf("NSNumber"),"numberWithInteger:",10*scale),ns("inputWidth"));
    [msg2,filter,msg1,classOf,ns] msg2(filter,"setValue:forKey:",msg1(classOf("NSNumber"),"numberWithInteger:",1),ns("inputSharpness"));
    [msgV,msg,filter,qvec,left,top,width,height] var image = msgV(msg(filter,"outputImage"),"imageByCroppingToRect:",0,0,0,0,
        qvec(left*256,top*256-height,width,height));
    [checkerView] if (checkerView[0]) { [msg,checkerView] msg(checkerView[0],"release"); }
    [checkerView,msg,image] checkerView[0] = msg(image,"retain");
    [checkerView,left] checkerView[1] = left;
    [checkerView,top] checkerView[2] = top;
    [checkerView,width] checkerView[3] = width;
    [checkerView,height] checkerView[4] = height;
    [checkerView,scale] checkerView[5] = scale;
    [image] return image;
}

unverified proc transformViewImage(image,transform) uses [msg2,classOf,ns] {
    [msg2,classOf,transform,ns] var params = msg2(classOf("NSDictionary"),"dictionaryWithObject:forKey:",transform,ns("inputTransform"));
    [msg2,image,ns,params] return msg2(image,"imageByApplyingFilter:withInputParameters:",ns("CIAffineTransform"),params);
}

// Crop the clamped artwork and checker as one surface before rotation.
// Their shared edge is sampled once, without a checker-colored halo.
unverified proc rotateViewImage(image,h,scale) uses [state,docWidth,docHeight,msgV,qvec,transformViewImage,viewRotation] {
    [state,scale] var left = state[5]*scale*256;
    [h,state,scale] var top = (h-state[6])*scale*256;
    [docWidth,state,scale] var width = (docWidth()*state[4]*scale*256+50)/100;
    [docHeight,state,scale] var height = (docHeight()*state[4]*scale*256+50)/100;
    [msgV,image,qvec,left,top,width,height] var bounded = msgV(image,"imageByCroppingToRect:",0,0,0,0,
        qvec(left,top-height,width,height));
    [transformViewImage,bounded,viewRotation,h,scale] return transformViewImage(bounded,viewRotation(h,scale));
}

// Canvas pixels stay in document space. Only the composited presentation
// follows pan, zoom and backing scale. The same Metal queue owns both passes.
unverified proc composite(w,h,scale) uses [rampQuick,rampDragging,warp,warpPreview,opacityPixels,timeline,snapshot,state,framePixels,vectorComposite,msg1,classOf,releaseImage,msg,msgV,vec,surface,docWidth,docHeight,transparentPaper,checkerImage,mirroredView,viewAngle,transformViewImage,rotateViewImage,dockLeft,dockSpan,pen,matteRepaint] {
    [pen] if (pen[0]) { [matteRepaint] matteRepaint(0); }
    [warp,warpPreview,opacityPixels,timeline] var pixels = warp[0] ? warpPreview() : timeline[1] ? 0 : opacityPixels();
    [rampDragging] if (rampDragging()) { [rampQuick] pixels = rampQuick(); }
    [pixels,warp] if (!pixels && !warp[0]) { [framePixels,vectorComposite] pixels = vectorComposite(framePixels()); }
    [pixels] if (!pixels) { [] return 0; }
    [snapshot,pixels,docWidth,docHeight] var image = snapshot(pixels,docWidth(),docHeight());
    [image] if (!image) { [] return 0; }
    [msg1,classOf,image] var source = msg1(classOf("CIImage"),"imageWithCGImage:",image);
    [releaseImage,image] releaseImage(image);
    [msg,classOf] var transform = msg(classOf("NSAffineTransform"),"transform");
    // Build scale * zoom / 100 without rounding it to fixed-point steps.
    [msgV,transform,vec] msgV(transform,"scaleBy:",0,0,0,0,vec(100,0,0,0));
    [msg,transform] msg(transform,"invert");
    // A reflected image starts at the exact right edge. Hit box rounding
    // must not move the artwork at fractional zoom or on Retina screens.
    [mirroredView] var flip = mirroredView();
    [state,flip,docWidth] var origin = state[5]*100+flip*docWidth()*state[4];
    [msgV,transform,vec,state,h,scale,docHeight,origin] msgV(transform,"translateXBy:yBy:",0,0,0,0,
        vec(origin*scale,((h-state[6])*100-docHeight()*state[4])*scale,0,0));
    [msgV,transform,vec,state,scale,flip] msgV(transform,"scaleXBy:yBy:",0,0,0,0,
        vec((flip ? -1 : 1)*state[4]*scale,state[4]*scale,0,0));
    [viewAngle] var rotating = viewAngle()!=0;
    [rotating] if (rotating) { [msg,source] source = msg(source,"imageByClampingToExtent"); }
    [transformViewImage,source,transform] var placed = transformViewImage(source,transform);
    [transparentPaper] if (transparentPaper()) {
        [checkerImage,h,scale] var mat = checkerImage(h,scale);
        [mat] if (mat) { [msg1,placed,mat] placed = msg1(placed,"imageByCompositingOverImage:",mat); }
    }
    [rotating] if (rotating) { [rotateViewImage,placed,h,scale] placed = rotateViewImage(placed,h,scale); }
    [state] var border = 1-state[14];
    [msgV,placed,vec,scale,w,h,border,dockLeft,dockSpan] var clipped = msgV(placed,"imageByCroppingToRect:",0,0,0,0,
        vec(dockLeft()*border*scale,26*border*scale,dockSpan(w,border)*scale,(h-82*border)*scale));
    [msg1,clipped,surface] return msg1(clipped,"imageByCompositingOverImage:",surface[2]);
}
unverified proc present(w,h,scale,refresh) uses [pen,tileReleaseViews,layerSlot,layerActive,drawRamp,rampEdit,fxState,drawAdjust,warp,drawWarp,surface,host,msgV,vec,interfaceLayer,composite,msg,gfx,msg1,popupOpen,beginUI,drawPopup,finishUI,toolOverlayOpen,drawToolOverlay,beginOverlayClip,endOverlayClip,state,drawTimeline,timeline,mirrorGuide,mirrorOpen,cursorOpen,drawCursor,concatView,drawViewFeedback,dockLeft,dockSpan,drawDockDrag] {
    [w,h,scale,dockSpan,state] if (dockSpan(w,1-state[14])<1 || h<83 || scale<1 || scale>4 || w*h*scale*scale>67108864) { [] return 0; }
    [pen] if (!pen[0]) { [tileReleaseViews,layerSlot,layerActive] tileReleaseViews(layerSlot(layerActive())); }
    [surface,refresh] if (refresh || !surface[2]) {
        [msgV,host,vec,w,h,scale] msgV(host[3],"setDrawableSize:",0,0,0,0,vec(w*scale,h*scale,0,0));
        [interfaceLayer,w,h,scale] if (!interfaceLayer(w,h,scale)) { [] return 0; }
    }
    [composite,w,h,scale] var result = composite(w,h,scale);
    [state] var feedback = state[10]==7 || state[10]==8 || state[10]==9;
    [rampEdit,fxState,warp,popupOpen,toolOverlayOpen,beginUI,w,h,scale,timeline,mirrorOpen,cursorOpen,feedback] if ((rampEdit[0] || fxState[0] || warp[0] || feedback || cursorOpen(w,h) || popupOpen() || toolOverlayOpen() || timeline[0] || mirrorOpen()) && beginUI(w,h,scale)) {
        [warp,toolOverlayOpen,mirrorOpen] if (!warp[0] && (toolOverlayOpen() || mirrorOpen())) {
            [state] var border = 1-state[14];
            [beginOverlayClip,border,w,h,dockLeft,dockSpan] beginOverlayClip(dockLeft()*border,26*border,dockSpan(w,border),h-82*border);
            [concatView,h] concatView(h);
            [mirrorOpen] if (mirrorOpen()) { [mirrorGuide] mirrorGuide(); }
            [toolOverlayOpen] if (toolOverlayOpen()) { [drawToolOverlay,w,h] drawToolOverlay(w,h); }
            [endOverlayClip] endOverlayClip();
        }
        [warp,cursorOpen,w,h] if (!warp[0] && cursorOpen(w,h)) { [drawCursor,w,h] drawCursor(w,h); }
        [feedback] if (feedback) { [drawViewFeedback,w,h] drawViewFeedback(w,h); }
        [timeline] if (timeline[0]) { [drawTimeline,w,h] drawTimeline(w,h); }
        [popupOpen] if (popupOpen()) { [drawPopup,w,h] drawPopup(w,h); }
        [state] if (state[10]==9) { [drawDockDrag,w,h] drawDockDrag(w,h); }
        [warp] if (warp[0]) { [drawWarp,w,h] drawWarp(w,h); }
        [fxState] if (fxState[0]) { [drawAdjust,w,h] drawAdjust(w,h); }
        [rampEdit] if (rampEdit[0]) { [drawRamp,w,h] drawRamp(w,h); }
        [msg1,finishUI,result] result = msg1(finishUI(),"imageByCompositingOverImage:",result);
    }
    [msg,host] var drawable = msg(host[3],"nextDrawable");
    [msg,host] var bufferRef = msg(host[5],"commandBuffer");
    [result,drawable,bufferRef] if (!result || !drawable || !bufferRef) { [] return 0; }
    [msgV,host,result,msg,drawable,bufferRef,gfx,vec,w,h,scale]
        msgV(host[6],"render:toMTLTexture:commandBuffer:bounds:colorSpace:",result,
            msg(drawable,"texture"),bufferRef,gfx[0],vec(0,0,w*scale,h*scale));
    [msg1,bufferRef,drawable] msg1(bufferRef,"presentDrawable:",drawable);
    [msg,bufferRef] msg(bufferRef,"commit");
    [msg,bufferRef] msg(bufferRef,"waitUntilCompleted");
    [msg,bufferRef] return msg(bufferRef,"status")==4;
}

unverified proc mirrorOpen() uses [brushSymmetry,state,timeline] {
    [brushSymmetry,state,timeline] return brushSymmetry() && state[3]<2 && !timeline[1];
}
unverified proc mirrorGuide() uses [state,brushSymmetry,rect] {
    [state] var x = state[5]+state[7]/2;
    [state] var y = state[6]+state[8]/2;
    [] var offset = 0;
    [brushSymmetry] if (brushSymmetry()%2) {
        [offset,state] while (offset+4<=state[8]) {
            [rect,x,state,offset] rect(x,state[6]+offset,1,4,5235143);
            [offset] offset = offset+10;
        }
    }
    [] offset = 0;
    [brushSymmetry] if (brushSymmetry()/2) {
        [offset,state] while (offset+4<=state[7]) {
            [rect,y,state,offset] rect(state[5]+offset,y,4,1,5235143);
            [offset] offset = offset+10;
        }
    }
    [] return 1;
}
