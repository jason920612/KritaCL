// Temporary storage for the candidate plane, sampled composite and a
// native-size quick preview. Never put the preview in a document or draft.
buffer rampBuf[6];
unverified proc rampBuffers() uses [rampBuf,docBytes,memAlloc,memFree] {
    [docBytes] var bytes = docBytes();
    [rampBuf,bytes] if (rampBuf[3]>=bytes) { [] return 1; }
    [] var i = 0;
    [rampBuf] rampBuf[3] = 0;
    [i] while (i<3) {
        [memFree,rampBuf,i] memFree(rampBuf[i]);
        [rampBuf,i,memAlloc,bytes] rampBuf[i] = memAlloc(bytes);
        [rampBuf,i] if (!rampBuf[i]) { [] return 0; }
        [i] i = i+1;
    }
    [rampBuf,bytes] rampBuf[3] = bytes;
    [] return 1;
}

// Each sample uses exactly the same integer document coordinates for
// gradient evaluation, selection coverage, attached masks and linked alpha.
// folderSample reads only this position. Populate it before the call,
// then restore the original plane before returning to the event loop.
unverified proc rampSampleSheet(p,opacity,w,h) uses [rampBuf,tileView,folderPlan,docWidth,docHeight,load32,store32,rampInk,folderSample,slotLock,putPlaneAt] {
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [tileView,p] var src = tileView(p);
    [rampBuf] var temp = rampBuf[0];
    [rampBuf] var dst = rampBuf[1];
    [p,slotLock] var lock = slotLock(p);
    [p,temp,putPlaneAt] putPlaneAt(p,temp);
    [folderPlan] var end = folderPlan(-1);
    [] var j = 0;
    [j,h] while (j<h) {
        [j,height,h] var y = (2*j+1)*height/(2*h);
        [] var i = 0;
        [i,w] while (i<w) {
            [i,width,w] var x = (2*i+1)*width/(2*w);
            [x,y,width] var pos = 4*(x+y*width);
            [load32,src,pos] var base = load32(src,pos);
            [store32,temp,pos,rampInk,base,x,y,opacity,lock] store32(temp,pos,rampInk(base,x,y,opacity,lock));
            [store32,dst,j,w,i,folderSample,pos,end] store32(dst,4*(j*w+i),folderSample(pos,end));
            [i] i = i+1;
        }
        [j] j = j+1;
    }
    [p,src,putPlaneAt] putPlaneAt(p,src);
    [dst] return dst;
}

// Animation uses the actual paused cel and onion renderer. Invalidate
// both sides of the temporary substitution if a neighbor uses this alpha.
unverified proc rampSampleCel(p,opacity) uses [rampBuf,tileView,docWidth,docHeight,rampInk,store32,load32,onionCache,animationPixels,timeline,layerActive,copyMem,docBytes,slotLock,putPlaneAt] {
    [tileView,p] var src = tileView(p);
    [p,slotLock] var lock = slotLock(p);
    [rampBuf] var temp = rampBuf[0];
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [] var pos = 0;
    [] var y = 0;
    [y,height] while (y<height) {
        [] var x = 0;
        [x,width] while (x<width) {
            [store32,temp,pos,rampInk,load32,src,x,y,opacity,lock] store32(temp,pos,rampInk(load32(src,pos),x,y,opacity,lock));
            [pos] pos = pos+4;
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [p,temp,putPlaneAt] putPlaneAt(p,temp);
    [onionCache] onionCache[3] = 0;
    [animationPixels,layerActive,timeline] var image = animationPixels(layerActive(),timeline[6]);
    [p,src,putPlaneAt] putPlaneAt(p,src);
    [onionCache] onionCache[3] = 0;
    [image] if (!image) { [] return 0; }
    [copyMem,rampBuf,image,docBytes] copyMem(rampBuf[1],image,docBytes());
    [rampBuf] return rampBuf[1];
}

unverified proc rampProof(x0,y0,x1,y1,opacity,drag) uses [editablePlane,rampPrepare,rampBuffers,rampBuf,docWidth,docHeight,timeline,rampSampleCel,rampSampleSheet] {
    [editablePlane] var p = editablePlane();
    [p,opacity,rampPrepare,x0,y0,x1,y1,rampBuffers] if (p<0 || opacity<0 || opacity>100 ||
        !rampPrepare(x0,y0,x1,y1) || !rampBuffers()) { [] return 0; }
    [rampBuf,docWidth] rampBuf[4] = docWidth();
    [rampBuf,docHeight] rampBuf[5] = docHeight();
    [timeline] if (timeline[0]) { [rampSampleCel,p,opacity] return rampSampleCel(p,opacity); }
    // Cap the transient pass while dragging, then refine after release.
    [drag,rampBuf] if (drag && rampBuf[4]*rampBuf[5]>150000) {
        [] var step = 2;
        [step,rampBuf] while (((rampBuf[4]+step-1)/step)*((rampBuf[5]+step-1)/step)>150000) { [step] step = step+1; }
        [rampBuf,step] rampBuf[4] = (rampBuf[4]+step-1)/step;
        [rampBuf,step] rampBuf[5] = (rampBuf[5]+step-1)/step;
    }
    [rampSampleSheet,p,opacity,rampBuf] return rampSampleSheet(p,opacity,rampBuf[4],rampBuf[5]);
}

// Expand the drag preview before the regular Metal canvas pass so pan,
// fractional zoom, rotated edges and mirror all use the same transform.
unverified proc rampQuick() uses [gesture,rampProof,state,rampBuf,docWidth,docHeight,snapshot,docBytes,abiCall,symbol,newBitmap,abiVec,gfx,vec,releaseImage] {
    [rampProof,gesture,state] var pixels = rampProof(gesture[0],gesture[1],gesture[2],gesture[3],state[2],1);
    [pixels,rampBuf,docWidth,docHeight] if (!pixels || rampBuf[4]==docWidth() && rampBuf[5]==docHeight()) { [pixels] return pixels; }
    [snapshot,pixels,rampBuf] var image = snapshot(pixels,rampBuf[4],rampBuf[5]);
    [image] if (!image) { [] return 0; }
    [rampBuf] var dst = rampBuf[2];
    [abiCall,symbol,dst,docBytes] abiCall(symbol("memset"),dst,0,docBytes(),0,0,0,0);
    [newBitmap,dst,docWidth,docHeight] var context = newBitmap(dst,docWidth(),docHeight());
    [context] if (context) {
        [abiVec,gfx,context,image,vec,docWidth,docHeight] abiVec(gfx[13],context,image,0,0,0,0,vec(0,0,docWidth(),docHeight()));
        [abiCall,gfx,context] abiCall(gfx[2],context,0,0,0,0,0,0);
    }
    [releaseImage,image] releaseImage(image);
    [context,dst] return context ? dst : 0;
}
