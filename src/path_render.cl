// The work buffer is used exclusively for an explicit path preview. The
// normal canvas, raster copy, project and scaled export read the live sheet.
unverified proc pathDrawPoint(i,j,which) uses [pathWork,pathGet] {
    [i,pathWork,j,which,pathGet] return i<0 ? pathWork[1+j*3+which] : pathGet(i,j,which);
}

// All three points stay in document space until Quartz transforms them
// into the destination, including 16-bit and 2x output. A complete contour
// has one stroke or nonzero fill so overlaps do not accumulate opacity.
unverified proc pathDraw(ctx,i,kind,radius,rgb,opacity) uses [pathWork,pathCount,pathDrawPoint,docHeight,pathX,pathY,abiCall,abiVec,abiCurve,gfx,qvec,vec,rgba] {
    [i,pathWork,pathCount] var n = i<0 ? pathWork[0] : pathCount(i);
    [n] if (n<1 || n>64) { [] return 0; }
    [pathDrawPoint,i] var start = pathDrawPoint(i,0,0);
    [docHeight] var top = (docHeight()-1)*256+128;
    [pathX,start] var x = pathX(start)*256+128;
    [top,pathY,start] var y = top-pathY(start)*256;
    [abiCall,gfx,ctx] abiCall(gfx[18],ctx,0,0,0,0,0,0);
    [abiVec,gfx,ctx,qvec,opacity] abiVec(gfx[21],ctx,0,0,0,0,0,qvec((opacity*256+50)/100,0,0,0));
    [abiVec,gfx,ctx,rgba,rgb] abiVec(gfx[5],ctx,0,0,0,0,0,rgba(rgb));
    [radius] if (radius) {
        [abiVec,gfx,ctx,rgba,rgb] abiVec(gfx[8],ctx,0,0,0,0,0,rgba(rgb));
        [abiVec,gfx,ctx,vec,radius] abiVec(gfx[9],ctx,0,0,0,0,0,vec(2*radius,0,0,0));
        [abiCall,gfx,ctx] abiCall(gfx[28],ctx,1,0,0,0,0,0);
    }
    [n,kind] var end = n-1+(kind==21 && n>1);
    [] var j = 0;
    [] var drawing = 0;
    [j,end] while (j<end) {
        [pathDrawPoint,i,j] var a = pathDrawPoint(i,j,2);
        [j] j = j+1;
        [pathDrawPoint,i,j,n] var b = pathDrawPoint(i,j%n,1);
        [pathDrawPoint,i,j,n] var c = pathDrawPoint(i,j%n,0);
        [drawing,start,a,b,c] if (!drawing && (a!=start || b!=start || c!=start)) {
            [abiVec,gfx,ctx,qvec,x,y] abiVec(gfx[10],ctx,0,0,0,0,0,qvec(x,y,0,0));
            [] drawing = 1;
        }
        [drawing] if (drawing) {
            [abiCurve,gfx,ctx,pathX,pathY,a,b,c,top] abiCurve(gfx[25],ctx,
                pathX(a)*256+128,top-pathY(a)*256,pathX(b)*256+128,top-pathY(b)*256,
                pathX(c)*256+128,top-pathY(c)*256);
        }
    }
    [drawing] if (drawing) {
        [kind] if (kind==21) { [abiCall,gfx,ctx] abiCall(gfx[26],ctx,0,0,0,0,0,0); }
        [abiCall,gfx,ctx,radius] abiCall(gfx[radius ? 12 : 27],ctx,0,0,0,0,0,0);
    } else {
        // A sequence of identical points has no tangent. Give it the same
        // circular footprint as a single stylus dab or a zero-length line.
        [radius] if (radius) {
            [radius] var r = radius*256;
            [abiVec,gfx,ctx,qvec,x,y,r] abiVec(gfx[7],ctx,0,0,0,0,0,qvec(x-r,y-r,2*r,2*r));
        }
    }
    [abiCall,gfx,ctx] abiCall(gfx[20],ctx,0,0,0,0,0,0);
    [] return 1;
}

// Paint above all live objects for a new path, or in place of just the
// selected object for a handle drag. History and the live sheet stay put.
unverified proc pathPreview(base,i,kind,radius,rgb,opacity) uses [vectorCount,pathWork,pathValid,vectorPixels,vectorBitmap,abiCall,gfx,vectorDraw,vectorGet,pathDraw,vectorSurface] {
    [vectorCount] var n = vectorCount();
    [base,i,n,pathWork,pathValid,kind,radius,rgb,opacity] if (!base || i< -1 || i>=n ||
        pathWork[0]<1 || pathWork[0]>64 || !pathValid(kind,0,0,0,0,radius,rgb,opacity)) {
        [vectorPixels,base] return vectorPixels(base);
    }
    [vectorBitmap,base] var ctx = vectorBitmap(base);
    [ctx] if (!ctx) { [base] return base; }
    [abiCall,gfx,ctx] abiCall(gfx[15],ctx,1,0,0,0,0,0);
    [] var j = 0;
    [j,n,i] while (j<n+(i<0)) {
        [i,j,n] if (j==i || j==n) {
            [pathDraw,ctx,kind,radius,rgb,opacity] pathDraw(ctx,-1,kind,radius,rgb,opacity);
        } else {
            [vectorDraw,ctx,j,vectorGet] vectorDraw(ctx,j,vectorGet(j,1),vectorGet(j,2),vectorGet(j,3),vectorGet(j,4));
        }
        [j] j = j+1;
    }
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [vectorSurface] return vectorSurface[0];
}
