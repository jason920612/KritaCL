// Canvas pixels stay in document space. Only the composited presentation
// follows pan, zoom and backing scale. The same Metal queue owns both passes.
unverified proc composite(w,h,scale) uses [snapshot,state,framePixels,vectorComposite,msg1,classOf,releaseImage,msg,msgV,vec,msg2,ns,surface] {
    [framePixels,vectorComposite] var pixels = vectorComposite(framePixels());
    [pixels] if (!pixels) { [] return 0; }
    [snapshot,pixels] var image = snapshot(pixels,1200,800);
    [image] if (!image) { [] return 0; }
    [msg1,classOf,image] var source = msg1(classOf("CIImage"),"imageWithCGImage:",image);
    [releaseImage,image] releaseImage(image);
    [msg,classOf] var transform = msg(classOf("NSAffineTransform"),"transform");
    // Build scale * zoom / 100 without rounding it to fixed-point steps.
    [msgV,transform,vec] msgV(transform,"scaleBy:",0,0,0,0,vec(100,0,0,0));
    [msg,transform] msg(transform,"invert");
    [msgV,transform,vec,state,h,scale] msgV(transform,"translateXBy:yBy:",0,0,0,0,
        vec(state[5]*scale*100,(h-state[6]-state[8])*scale*100,0,0));
    [msgV,transform,vec,state,scale] msgV(transform,"scaleBy:",0,0,0,0,vec(state[4]*scale,0,0,0));
    [msg2,classOf,transform,ns] var params = msg2(classOf("NSDictionary"),"dictionaryWithObject:forKey:",transform,ns("inputTransform"));
    [msg2,source,ns,params] var placed = msg2(source,"imageByApplyingFilter:withInputParameters:",ns("CIAffineTransform"),params);
    [msgV,placed,vec,scale,w,h,state] var clipped = msgV(placed,"imageByCroppingToRect:",0,0,0,0,
        vec(state[14] ? 0 : 52*scale,state[14] ? 0 : 26*scale,(state[14] ? w : w-300)*scale,(state[14] ? h : h-82)*scale));
    [msg1,clipped,surface] return msg1(clipped,"imageByCompositingOverImage:",surface[2]);
}
unverified proc present(w,h,scale,refresh) uses [surface,host,msgV,vec,interfaceLayer,composite,msg,gfx,msg1,popupOpen,beginUI,drawPopup,finishUI,toolOverlayOpen,drawToolOverlay,beginOverlayClip,endOverlayClip,state,drawTimeline,timeline] {
    [w,h,scale] if (w<301 || h<83 || scale<1 || scale>4 || w*h*scale*scale>67108864) { [] return 0; }
    [surface,refresh] if (refresh || !surface[2]) {
        [msgV,host,vec,w,h,scale] msgV(host[3],"setDrawableSize:",0,0,0,0,vec(w*scale,h*scale,0,0));
        [interfaceLayer,w,h,scale] if (!interfaceLayer(w,h,scale)) { [] return 0; }
    }
    [composite,w,h,scale] var result = composite(w,h,scale);
    [popupOpen,toolOverlayOpen,beginUI,w,h,scale,timeline] if ((popupOpen() || toolOverlayOpen() || timeline[0]) && beginUI(w,h,scale)) {
        [toolOverlayOpen] if (toolOverlayOpen()) {
            [state] var border = 1-state[14];
            [beginOverlayClip,border,w,h] beginOverlayClip(52*border,26*border,w-300*border,h-82*border);
            [drawToolOverlay,w,h] drawToolOverlay(w,h);
            [endOverlayClip] endOverlayClip();
        }
        [timeline] if (timeline[0]) { [drawTimeline,w,h] drawTimeline(w,h); }
        [popupOpen] if (popupOpen()) { [drawPopup,w,h] drawPopup(w,h); }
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
