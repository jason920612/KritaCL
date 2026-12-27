// Read a complete Core Image graph into a temporary BGRA8 surface. No
// window, drawable, or running application is needed for these checks.
unverified proc readViewGraph(ctx,image,dst,scale) uses [msgV,vec,newBitmap,abiVec,abiCall,gfx,releaseImage] {
    [image] if (!image) { [] return 0; }
    [scale] var width = 400*scale;
    [scale] var height = 280*scale;
    [msgV,ctx,image,vec,width,height] var cgImage = msgV(ctx,"createCGImage:fromRect:",image,0,0,0,vec(0,0,width,height));
    [cgImage] if (!cgImage) { [] return 0; }
    [newBitmap,dst,width,height] var out = newBitmap(dst,width,height);
    [out] if (out) {
        [abiVec,gfx,out,cgImage,vec,width,height] abiVec(gfx[13],out,cgImage,0,0,0,0,vec(0,0,width,height));
        [abiCall,gfx,out] abiCall(gfx[2],out,0,0,0,0,0,0);
    }
    [releaseImage,cgImage] releaseImage(cgImage);
    [out] return out!=0;
}

// Draw identical marks by two independent paths. The overlay starts in
// logical points, while composite() starts with a document bitmap.
unverified proc viewProbe(ctx,dst,scale,overlay) uses [beginUI,rect,state,beginOverlayClip,concatView,endOverlayClip,finishUI,surface,composite,readViewGraph] {
    [beginUI,scale] if (!beginUI(400,280,scale)) { [] return 0; }
    [rect] rect(0,0,400,280,255);
    [overlay] if (overlay) {
        [state] var border = 1-state[14];
        [beginOverlayClip,border] beginOverlayClip(52*border,26*border,400-300*border,280-82*border);
        [concatView] concatView(280);
        [state] if (state[4]==125) {
            [rect] rect(105,105,10,10,16711680);
        } else {
            [rect,state] rect(state[5]+(state[20] ? 132 : 12),state[6]+12,16,16,16711680);
        }
        [endOverlayClip] endOverlayClip();
        // A subsequent screen control must see neither clip nor rotation.
        [rect] rect(8,8,8,8,16711680);
    }
    [finishUI] var image = finishUI();
    [overlay] if (!overlay) {
        [surface] var saved = surface[2];
        [surface,image] surface[2] = image;
        [composite,scale] image = composite(400,280,scale);
        [surface,saved] surface[2] = saved;
    }
    [readViewGraph,ctx,image,dst,scale] return readViewGraph(ctx,image,dst,scale);
}

unverified proc viewProbePixel(dst,x,y,scale) uses [load32] {
    [load32,dst,x,y,scale] return load32(dst,(y*scale*400*scale+x*scale)*4);
}
unverified proc probeRed(p) uses [] {
    [p] return p/16777216==255 && p/65536%256>245 && p/256%256<10 && p%256<10;
}
unverified proc probeBlue(p) uses [] {
    [p] return p/16777216==255 && p/65536%256<10 && p/256%256<10 && p%256>245;
}
unverified proc probeGray(p) uses [] {
    [p] var r = p/65536%256;
    [p,r] return p/16777216==255 && r>130 && r<250 && p/256%256>=r-2 && p/256%256<=r+2 &&
        p%256>=r-2 && p%256<=r+2;
}

unverified proc viewPositions(ctx,dst,overlay) uses [state,viewProbe,viewProbePixel,probeRed,probeBlue,probeGray] {
    // A 160 × 80-point canvas centered at (180,140). The red patch is
    // centered at (120,120). Samples are fixed screen positions, computed
    // independently from the controller's inverse projection.
    [state] state[4] = 200;
    [state] state[5] = 100;
    [state] state[6] = 100;
    [state] state[7] = 160;
    [state] state[8] = 80;
    [state] state[14] = 1;
    [state] state[20] = 0;
    [state] state[21] = 0;
    [viewProbe,ctx,dst,overlay,probeRed,viewProbePixel] if (!viewProbe(ctx,dst,1,overlay) ||
        !probeRed(viewProbePixel(dst,120,120,1))) { [] return 413; }
    [state] state[21] = 90;
    [viewProbe,ctx,dst,overlay,probeRed,probeBlue,viewProbePixel] if (!viewProbe(ctx,dst,2,overlay) ||
        !probeRed(viewProbePixel(dst,200,80,2)) || !probeBlue(viewProbePixel(dst,120,120,2))) { [] return 414; }
    // The bottom-right green edge stays solid despite scaling, with no
    // checker bleed immediately inside the rotated edge.
    [overlay] if (!overlay) {
        [viewProbePixel,dst] var green = viewProbePixel(dst,140,219,2);
        [green] if (green/256%256<245 || green%256>10 || green/65536%256>10) { [] return 415; }
        // A half-transparent magenta mark sits over a gray checker cell.
        [viewProbePixel,dst] var mixed = viewProbePixel(dst,182,135,2);
        [mixed] var g = mixed/256%256;
        [mixed,g] if (mixed/16777216!=255 || g<70 || mixed%256<g+20 || mixed/65536%256<g+20) { [] return 424; }
    }
    [state] state[21] = 45;
    [viewProbe,ctx,dst,overlay,probeRed,viewProbePixel] if (!viewProbe(ctx,dst,1,overlay) ||
        !probeRed(viewProbePixel(dst,152,83,1))) { [] return 416; }
    [overlay] if (!overlay) {
        // Adjacent squares at (155,135) and (165,135) rotate to a
        // diagonal pair that would be the same shade on an upright mat.
        [viewProbePixel,dst] var a = viewProbePixel(dst,165,118,1);
        [viewProbePixel,dst] var b = viewProbePixel(dst,172,125,1);
        [probeGray,a,b] if (!probeGray(a) || !probeGray(b) ||
            (a%256<b%256+15 && b%256<a%256+15)) { [] return 417; }
    }
    [state] state[20] = 1;
    [state] state[21] = -90;
    [viewProbe,ctx,dst,overlay,probeRed,viewProbePixel] if (!viewProbe(ctx,dst,2,overlay) ||
        !probeRed(viewProbePixel(dst,160,80,2))) { [] return 418; }
    [state] state[20] = 0;
    [state] state[21] = 180;
    [viewProbe,ctx,dst,overlay,probeRed,viewProbePixel] if (!viewProbe(ctx,dst,1,overlay) ||
        !probeRed(viewProbePixel(dst,240,160,1))) { [] return 425; }
    // The right and top edges of the viewport remain at x=152 and y=56.
    [state] state[14] = 0;
    [state] state[21] = 90;
    [state] state[5] = 50;
    [state] state[6] = 75;
    [viewProbe,ctx,dst,overlay,probeRed,probeBlue,viewProbePixel] if (!viewProbe(ctx,dst,1,overlay) ||
        !probeRed(viewProbePixel(dst,150,57,1)) || !probeBlue(viewProbePixel(dst,153,57,1)) ||
        !probeBlue(viewProbePixel(dst,150,54,1))) { [] return 419; }
    [overlay,probeRed,viewProbePixel,dst] if (overlay && !probeRed(viewProbePixel(dst,12,12,1))) { [] return 426; }
    [] return 0;
}

unverified proc viewFraction(ctx,dst) uses [state,newCanvas,shapeDraw,viewProbe,viewProbePixel,probeRed,probeBlue,load32] {
    [newCanvas,shapeDraw] if (newCanvas(81,41)!=1 || !shapeDraw(8,4,4,11,11,0,16711680,100)) { [] return 420; }
    [state] state[4] = 125;
    [state] state[5] = 100;
    [state] state[6] = 100;
    [state] state[7] = 102;
    [state] state[8] = 52;
    [state] state[14] = 1;
    [state] state[20] = 0;
    [state] state[21] = 90;
    // Center = (150.625,125.625). At scale 4 the rotated patch spans
    // device pixels [645,685) × [320,360), before image interpolation.
    [viewProbe,ctx,dst,probeRed,viewProbePixel] if (!viewProbe(ctx,dst,4,0) || !probeRed(viewProbePixel(dst,166,85,4))) { [] return 421; }
    [load32,dst] var left = load32(dst,(340*1600+644)*4)/256%256;
    [load32,dst] var right = load32(dst,(340*1600+685)*4)/256%256;
    [left,right] if (left>right+4 || right>left+4 || left<50 || left>250) { [] return 422; }
    [viewProbe,ctx,dst,probeBlue,probeRed,load32] if (!viewProbe(ctx,dst,4,1) ||
        !probeBlue(load32(dst,(340*1600+644)*4)) || !probeRed(load32(dst,(340*1600+645)*4)) ||
        !probeRed(load32(dst,(340*1600+684)*4)) || !probeBlue(load32(dst,(340*1600+685)*4))) { [] return 423; }
    [] return 0;
}

unverified proc checkViewRender() uses [newCanvas,vectorReset,timeline,state,setPaperTransparent,shapeDraw,msg1,classOf,memAlloc,memFree,viewPositions,viewFraction,controlResize] {
    [vectorReset] vectorReset();
    [timeline] timeline[0] = 0;
    [newCanvas,setPaperTransparent,shapeDraw] if (newCanvas(80,40)!=1 || !setPaperTransparent(1) ||
        !shapeDraw(8,6,6,13,13,0,16711680,100) || !shapeDraw(8,70,28,79,39,0,65280,100) ||
        !shapeDraw(8,34,16,41,23,0,16711935,50)) { [] return 411; }
    [msg1,classOf] var ctx = msg1(classOf("CIContext"),"contextWithOptions:",0);
    [memAlloc] var dst = memAlloc(400*280*4*4*4);
    [] var result = 412;
    [ctx,dst] if (ctx && dst) {
        [viewPositions,ctx,dst] result = viewPositions(ctx,dst,0);
        [result] if (!result) { [viewPositions,ctx,dst] result = viewPositions(ctx,dst,1); }
        [result] if (!result) { [viewFraction,ctx,dst] result = viewFraction(ctx,dst); }
    }
    [memFree,dst] memFree(dst);
    [state] state[14] = 0;
    [state] state[20] = 0;
    [state] state[21] = 0;
    [newCanvas] newCanvas(1200,800);
    [controlResize] controlResize(1180,730);
    [result] return result;
}
