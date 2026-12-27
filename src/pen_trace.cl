// A one-point centerline makes outlines selectable against light and
// dark artwork. Draw into the transient UI context, never into the sheet.
unverified proc curveTrace(closed) uses [pathWork,curveDisplay,abiCurve,gfx,abiCall,cg,vec,rgba,surface,qvec] {
    [pathWork] var n = pathWork[0];
    [surface] var height = surface[1];
    [cg,rgba] cg(8,rgba(5364735));
    [cg,qvec] cg(9,qvec(320,0,0,0));
    [cg,vec,curveDisplay,pathWork,height] cg(10,vec(curveDisplay(pathWork[1],0),height-curveDisplay(pathWork[1],1),0,0));
    [] var j = 0;
    [j,n,closed] while (j<n-1+closed) {
        [pathWork,j] var a = pathWork[3*j+3];
        [j] j = j+1;
        [pathWork,j,n] var b = pathWork[3*(j%n)+2];
        [pathWork,j,n] var c = pathWork[3*(j%n)+1];
        [abiCurve,gfx,surface,curveDisplay,a,b,c,height] abiCurve(gfx[25],surface[0],
            curveDisplay(a,0)*256,(height-curveDisplay(a,1))*256,curveDisplay(b,0)*256,
            (height-curveDisplay(b,1))*256,curveDisplay(c,0)*256,(height-curveDisplay(c,1))*256);
    }
    [abiCall,gfx,surface] return abiCall(gfx[12],surface[0],0,0,0,0,0,0);
}

// Fit the actual cubic contour into the object swatch. The drawing uses
// absolute Q8 coordinates. Very fine strokes stay at least 1.25 pt wide.
buffer thumbBox[5]; // x and y offsets, scale, sums of horizontal and vertical bounds
unverified proc objectPoint(p,y) uses [pathX,pathY,thumbBox] {
    [y,pathX,pathY,p] var value = y ? pathY(p) : pathX(p);
    [thumbBox,y,value] return thumbBox[y]+(2*value-thumbBox[3+y])*thumbBox[2]/512*(y ? -1 : 1);
}
unverified proc objectThumb(i,x,y) uses [beginOverlayClip,endOverlayClip,surface,objectMini] {
    [beginOverlayClip,x,y,surface] beginOverlayClip(x,surface[1]-y-16,28,16);
    [objectMini,i,x,y] objectMini(i,x,y);
    [endOverlayClip] return endOverlayClip();
}
unverified proc objectMini(i,x,y) uses [vectorGet,surface,uiClamp,pathCount,pathGet,objectPoint,thumbBox,cg,rgba,qvec,abiCall,abiCurve,gfx] {
    [vectorGet,i] var kind = vectorGet(i,0);
    [vectorGet,i] var ink = vectorGet(i,6);
    [vectorGet,i] var radius = vectorGet(i,5);
    [vectorGet,i] var w = vectorGet(i,3)-vectorGet(i,1);
    [vectorGet,i] var h = vectorGet(i,4)-vectorGet(i,2);
    [w] if (w<0) { [w] w = -w; }
    [h] if (h<0) { [h] h = -h; }
    [w] var sx = 24*65536/(w+1);
    [h] var sy = 12*65536/(h+1);
    [sx,sy] var z = sx<sy ? sx : sy;
    [z] if (!z) { [] z = 1; }
    [x] var cx = (x+14)*256;
    [surface,y] var cy = (surface[1]-y-8)*256;
    [cg,rgba,ink] cg(5,rgba(ink));
    [cg,rgba,ink] cg(8,rgba(ink));
    [cg,uiClamp,z,radius,qvec] cg(9,qvec(uiClamp(2*radius*z/256,320,960),0,0,0));
    [kind] if (kind<20) {
        [kind] if (kind==7) {
            [cg,qvec,cx,cy] cg(10,qvec(cx-2688,cy-1216,0,0));
            [cg,qvec,cx,cy] cg(11,qvec(cx+2688,cy+1216,0,0));
        } else {
            [cg,radius,kind,qvec,cx,cy] cg((radius ? 22 : 6)+(kind==9),qvec(cx-2304,cy-1536,4608,3072));
            [radius] if (!radius) { [] return 1; }
        }
    } else {
        [thumbBox,cx] thumbBox[0] = cx;
        [thumbBox,cy] thumbBox[1] = cy;
        [thumbBox,z] thumbBox[2] = z;
        [thumbBox,vectorGet,i] thumbBox[3] = vectorGet(i,1)+vectorGet(i,3);
        [thumbBox,vectorGet,i] thumbBox[4] = vectorGet(i,2)+vectorGet(i,4);
        [pathCount,i] var n = pathCount(i);
        [pathGet,i] var first = pathGet(i,0,0);
        [cg,qvec,objectPoint,first] cg(10,qvec(objectPoint(first,0),objectPoint(first,1),0,0));
        [] var j = 0;
        [j,n,kind] while (j<n-1+(kind==21)) {
            [pathGet,i,j] var a = pathGet(i,j,2);
            [j] j = j+1;
            [pathGet,i,j,n] var b = pathGet(i,j%n,1);
            [pathGet,i,j,n] var c = pathGet(i,j%n,0);
            [abiCurve,gfx,surface,objectPoint,a,b,c] abiCurve(gfx[25],surface[0],
                objectPoint(a,0),objectPoint(a,1),objectPoint(b,0),objectPoint(b,1),objectPoint(c,0),objectPoint(c,1));
        }
        [kind] if (kind==21) { [abiCall,gfx,surface] abiCall(gfx[26],surface[0],0,0,0,0,0,0); }
    }
    [abiCall,gfx,surface,radius] return abiCall(gfx[radius ? 12 : 27],surface[0],0,0,0,0,0,0);
}
