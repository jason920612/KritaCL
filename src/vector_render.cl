// Identical geometry for the live sheet, drag preview and final transparent
// plane. Never draw into the source, the editor composite or its history.
buffer vectorSurface[1];

// Core Graphics clips intersecting paths to the destination bitmap.
unverified proc vectorDraw(ctx,i,x0,y0,x1,y1) uses [pathDraw,vectorGet,abiVec,abiCall,gfx,qvec,vec,rgba,docHeight,vectorOutside] {
    [docHeight] var last = docHeight()-1;
    [vectorGet,i] var kind = vectorGet(i,0);
    [vectorGet,i] var radius = vectorGet(i,5);
    [vectorOutside,x0,y0,x1,y1,radius] if (vectorOutside(x0,y0,x1,y1,radius+1)) { [] return 0; }
    [vectorGet,i] var rgb = vectorGet(i,6);
    [vectorGet,i] var opacity = vectorGet(i,7);
    [kind] if (kind>=20) { [pathDraw,ctx,i,kind,radius,rgb,opacity] return pathDraw(ctx,i,kind,radius,rgb,opacity); }
    [abiVec,gfx,ctx,qvec,opacity] abiVec(gfx[21],ctx,0,0,0,0,0,qvec((opacity*256+50)/100,0,0,0));
    [abiVec,gfx,ctx,rgba,rgb] abiVec(gfx[5],ctx,0,0,0,0,0,rgba(rgb));
    [radius] if (radius) {
        [abiVec,gfx,ctx,rgba,rgb] abiVec(gfx[8],ctx,0,0,0,0,0,rgba(rgb));
        [abiVec,gfx,ctx,vec,radius] abiVec(gfx[9],ctx,0,0,0,0,0,vec(radius*2,0,0,0));
    }
    [kind] if (kind==7) {
        [x0] var x = x0*256+128;
        [last,y0] var y = (last-y0)*256+128;
        [x0,x1,y0,y1] if (x0==x1 && y0==y1) {
            [radius] var r = radius*256;
            [abiVec,gfx,ctx,qvec,x,y,r] return abiVec(gfx[7],ctx,0,0,0,0,0,qvec(x-r,y-r,2*r,2*r));
        }
        [abiVec,gfx,ctx,qvec,x,y] abiVec(gfx[10],ctx,0,0,0,0,0,qvec(x,y,0,0));
        [abiVec,gfx,ctx,qvec,x1,last,y1] abiVec(gfx[11],ctx,0,0,0,0,0,qvec(x1*256+128,(last-y1)*256+128,0,0));
        [abiCall,gfx,ctx] return abiCall(gfx[12],ctx,0,0,0,0,0,0);
    }
    [x0,x1] var left = x0<x1 ? x0 : x1;
    [last,y0,y1] var bottom = last-(y0>y1 ? y0 : y1);
    [x0,x1] var w = (x0<x1 ? x1-x0 : x0-x1)+1;
    [y0,y1] var h = (y0<y1 ? y1-y0 : y0-y1)+1;
    [radius,kind] var path = (radius ? 22 : 6)+(kind==9);
    [abiVec,gfx,path,ctx,vec,left,bottom,w,h] abiVec(gfx[path],ctx,0,0,0,0,0,vec(left,bottom,w,h));
    [radius] if (radius) { [abiCall,gfx,ctx] abiCall(gfx[12],ctx,0,0,0,0,0,0); }
    [] return 1;
}

// Draw directly in the destination context. Export can therefore use
// the final pixel density and bit depth without rasterizing the sheet.
unverified proc vectorToContext(ctx,overrideIndex,x0,y0,x1,y1) uses [vectorCount,abiCall,gfx,vectorDraw,vectorGet] {
    [vectorCount] var n = vectorCount();
    [abiCall,gfx,ctx] abiCall(gfx[15],ctx,1,0,0,0,0,0);
    [] var i = 0;
    [i,n] while (i<n) {
        [i,overrideIndex] if (i==overrideIndex) {
            [vectorDraw,ctx,i,x0,y0,x1,y1] vectorDraw(ctx,i,x0,y0,x1,y1);
        } else {
            [vectorDraw,ctx,i,vectorGet] vectorDraw(ctx,i,vectorGet(i,1),vectorGet(i,2),vectorGet(i,3),vectorGet(i,4));
        }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc vectorBitmap(base) uses [vectorSurface,memAlloc,copyMem,newBitmap,docBytes,docWidth,docHeight] {
    [vectorSurface] if (!vectorSurface[0]) { [vectorSurface,memAlloc] vectorSurface[0] = memAlloc(16777216); }
    [vectorSurface] var dst = vectorSurface[0];
    [dst,base] if (!dst || base==dst) { [] return 0; }
    [copyMem,dst,base,docBytes] copyMem(dst,base,docBytes());
    [newBitmap,dst,docWidth,docHeight] return newBitmap(dst,docWidth(),docHeight());
}

unverified proc vectorRender(base,overrideIndex,x0,y0,x1,y1) uses [vectorCount,vectorSurface,vectorBitmap,abiCall,gfx,vectorToContext] {
    [base,vectorCount] if (!base || !vectorCount()) { [base] return base; }
    [vectorBitmap,base] var ctx = vectorBitmap(base);
    [ctx] if (!ctx) { [] return 0; }
    [vectorToContext,ctx,overrideIndex,x0,y0,x1,y1] vectorToContext(ctx,overrideIndex,x0,y0,x1,y1);
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [vectorSurface] return vectorSurface[0];
}

unverified proc vectorPixels(base) uses [vectorRender] {
    [vectorRender,base] var ptr = vectorRender(base,-1,0,0,0,0);
    [ptr,base] return ptr ? ptr : base;
}
unverified proc vectorPreview(base,x0,y0,x1,y1) uses [vectorRender,vectorPixels,vectorSelected,vectorBounded] {
    [vectorBounded,x0,y0,x1,y1] if (!vectorBounded(8,x0,y0,x1,y1,0,0,100)) {
        [vectorPixels,base] return vectorPixels(base);
    }
    [vectorRender,base,vectorSelected,x0,y0,x1,y1] var ptr = vectorRender(base,vectorSelected(),x0,y0,x1,y1);
    [ptr,base] return ptr ? ptr : base;
}

// Mark only tiles within the stroke bounds. Conservative tag 1 includes
// anti-aliased edges and holes inside closed outlines.
unverified proc vectorMark(p,i) uses [vectorGet,stackInfo,editTiles,docColumns,docHeight,vectorOutside] {
    [docColumns] var columns = docColumns();
    [docHeight] var rows = (docHeight()+63)/64;
    [vectorGet,i] var x0 = vectorGet(i,1);
    [vectorGet,i] var y0 = vectorGet(i,2);
    [vectorGet,i] var x1 = vectorGet(i,3);
    [vectorGet,i] var y1 = vectorGet(i,4);
    [vectorGet,i] var pad = vectorGet(i,5)+1;
    [vectorOutside,x0,y0,x1,y1,pad] if (vectorOutside(x0,y0,x1,y1,pad)) { [] return 0; }
    [x0,x1,pad] var left = (x0<x1 ? x0 : x1)-pad;
    [x0,x1,pad] var right = (x0>x1 ? x0 : x1)+pad;
    [y0,y1,pad] var top = (y0<y1 ? y0 : y1)-pad;
    [y0,y1,pad] var bottom = (y0>y1 ? y0 : y1)+pad;
    [top] var row = top<0 ? 0 : top/64;
    [row,bottom,rows] while (row<=bottom/64 && row<rows) {
        [left] var col = left<0 ? 0 : left/64;
        [col,right,columns] while (col<=right/64 && col<columns) {
            [row,col,columns] var tile = row*columns+col;
            [stackInfo,p,tile] stackInfo[3050+p*1152+tile] = 1;
            [editTiles,tile] editTiles[tile] = 1;
            [col] col = col+1;
        }
        [row] row = row+1;
    }
    [] return 1;
}

// One paint undo transaction, independent of the vector undo ring. The
// source sheet stays editable after making a raster copy.
unverified proc vectorRasterize() uses [vectorCount,layerCount,vectorRender,blankPlanes,layerInsert,copyMem,planes,vectorMark,editCommit,docBytes] {
    [vectorCount,layerCount] if (!vectorCount() || layerCount()>=12) { [] return 0; }
    [vectorRender,blankPlanes] var raw = vectorRender(blankPlanes[0],-1,0,0,0,0);
    [raw] if (!raw) { [] return 0; }
    [layerInsert] var p = layerInsert();
    [p] if (p<0) { [] return 0; }
    [copyMem,planes,p,raw,docBytes] copyMem(planes[p],raw,docBytes());
    [] var i = 0;
    [i,vectorCount] while (i<vectorCount()) {
        [vectorMark,p,i] vectorMark(p,i);
        [i] i = i+1;
    }
    [editCommit] return editCommit(1);
}
