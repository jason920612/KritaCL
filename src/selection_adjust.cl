// Coverage is 0..255. A feather uses two box sums per axis, with an
// inclusive triangular kernel r+1-|distance| and replicated edge pixels.
// Keep horizontal results unrounded. Vertical sums fit in 64 bits even
// for a completely white selection at radius 128.
buffer featherQueue[129];
unverified proc featherLine(src,dst,origin,step,n,r,vertical) uses [load32,store32,maskByte,featherQueue] {
    [r] var span = r+1;
    [span] var norm = span*span*span*span;
    [vertical,load32,src,origin] var first = vertical ? load32(src,4*origin) : load32(src,origin)%256;
    [r,first] var rolling = r*first;
    [] var tent = 0;
    [] var i = 0;
    [i,n,r] while (i<n+r) {
        [origin,i,n,step] var enter = origin+(i<n ? i : n-1)*step;
        [vertical,load32,src,enter] var value = vertical ? load32(src,4*enter) : load32(src,enter)%256;
        [rolling,value] rolling = rolling+value;
        [i] if (i) {
            [i,span] if (i<span) { [rolling,first] rolling = rolling-first; }
            else {
                [origin,i,span,step] var leave = origin+(i-span)*step;
                [rolling,vertical,load32,src,leave] rolling = rolling-(vertical ? load32(src,4*leave) : load32(src,leave)%256);
            }
        }
        [i,span] var pos = i%span;
        [tent,rolling,i,span,featherQueue,pos] tent = tent+rolling-(i>=span ? featherQueue[pos] : 0);
        [featherQueue,pos,rolling] featherQueue[pos] = rolling;
        [i,r] if (i>=r) {
            [origin,i,r,step] var out = origin+(i-r)*step;
            [vertical] if (vertical) { [maskByte,dst,out,tent,norm] maskByte(dst,out,(tent+norm/2)/norm); }
            else { [store32,dst,out,tent] store32(dst,out*4,tent); }
        }
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc featherMap(map,w,h,r) uses [memAlloc,memFree,featherLine] {
    [memAlloc,w,h] var sums = memAlloc(w*h*4);
    [sums] if (!sums) { [] return 0; }
    [] var i = 0;
    [i,h] while (i<h) {
        [featherLine,map,sums,i,w,r] featherLine(map,sums,i*w,1,w,r,0);
        [i] i = i+1;
    }
    [] i = 0;
    [i,w] while (i<w) {
        [featherLine,sums,map,i,w,h,r] featherLine(sums,map,i,w,h,r,1);
        [i] i = i+1;
    }
    [memFree,sums] memFree(sums);
    [] return 1;
}

// A monotone queue keeps a sliding maximum or minimum in linear time.
// Each sample is inserted once. Lines include the two 128 px margins.
buffer morphIndex[4352];
buffer morphValue[4352];
unverified proc morphLine(src,dst,origin,step,n,r,grow) uses [morphIndex,morphValue,load32,maskByte] {
    [] var head = 0;
    [] var tail = 0;
    [] var i = 0;
    [] var j = 0;
    [i,n] while (i<n) {
        [head,tail,morphIndex,i,r] if (head<tail && morphIndex[head]<i-r) { [head] head = head+1; }
        [j,i,r,n] while (j<=i+r && j<n) {
            [load32,src,origin,j,step] var next = load32(src,origin+j*step)%256;
            [tail,head,morphValue,grow,next] while (tail>head && (grow ? morphValue[tail-1]<=next : morphValue[tail-1]>=next)) {
                [tail] tail = tail-1;
            }
            [morphIndex,tail,j] morphIndex[tail] = j;
            [morphValue,tail,next] morphValue[tail] = next;
            [tail] tail = tail+1;
            [j] j = j+1;
        }
        [maskByte,dst,origin,step,i,morphValue,head] maskByte(dst,origin+i*step,morphValue[head]);
        [i] i = i+1;
    }
    [] return 1;
}

// Diagonals begin at the top or side edge, never both at a corner.
unverified proc morphDiagonal(src,dst,w,h,r,grow,reverse) uses [morphLine] {
    [w,reverse] var step = reverse ? w-1 : w+1;
    [] var x = 0;
    [x,w] while (x<w) {
        [reverse,x,w] var cols = reverse ? x+1 : w-x;
        [morphLine,src,dst,x,step,cols,h,r,grow] morphLine(src,dst,x,step,cols<h ? cols : h,r,grow);
        [x] x = x+1;
    }
    [] var y = 1;
    [y,h] while (y<h) {
        [y,w,reverse] var start = y*w+(reverse ? w-1 : 0);
        [morphLine,src,dst,start,step,h,y,w,r,grow] morphLine(src,dst,start,step,h-y<w ? h-y : w,r,grow);
        [y] y = y+1;
    }
    [] return 1;
}

// For radius one use the exact four-connected disk.
unverified proc morphCross(src,dst,w,h,grow) uses [load32,maskByte] {
    [] var y = 0;
    [y,h] while (y<h) {
        [] var x = 0;
        [x,w] while (x<w) {
            [y,w,x] var i = y*w+x;
            [load32,src,i] var extreme = load32(src,i)%256;
            [] var k = 0;
            [k] while (k<4) {
                [k,x,y,w,h] var edge = k==0 ? !x : k==1 ? x+1==w : k==2 ? !y : y+1==h;
                [i,k,w] var at = i+(k==0 ? -1 : k==1 ? 1 : k==2 ? -w : w);
                [edge,load32,src,at] var value = edge ? 0 : load32(src,at)%256;
                [grow,value,extreme] if (grow ? value>extreme : value<extreme) { [value] extreme = value; }
                [k] k = k+1;
            }
            [maskByte,dst,i,extreme] maskByte(dst,i,extreme);
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

// Split an octagonal neighbourhood into two axial and two diagonal
// segments. Padding by the exact total reach prevents clipped intermediate
// passes, even on a one-row canvas. Off-canvas coverage is zero.
unverified proc morphMap(map,out,w,h,r,grow) uses [memAlloc,memFree,copyMem,morphLine,morphDiagonal,morphCross] {
    [r] if (r==1) { [morphCross,map,out,w,h,grow] return morphCross(map,out,w,h,grow); }
    [r] if (r==2) {
        [memAlloc,w,h] var temp = memAlloc(w*h+4);
        [temp] if (!temp) { [] return 0; }
        [morphCross,map,temp,w,h,grow] morphCross(map,temp,w,h,grow);
        [morphCross,temp,out,w,h,grow] morphCross(temp,out,w,h,grow);
        [memFree,temp] memFree(temp);
        [] return 1;
    }
    [w,r] var width = w+2*r;
    [h,r] var height = h+2*r;
    [width,height] var size = width*height+4;
    [memAlloc,size] var a = memAlloc(2*size);
    [a] if (!a) { [] return 0; }
    [a,size] var b = a+size;
    [r] var diag = (r*292893+500000)/1000000;
    [r,diag] var axis = r-2*diag;
    [] var y = 0;
    [y,h] while (y<h) {
        [copyMem,a,y,r,width,map,w] copyMem(a+(y+r)*width+r,map+y*w,w);
        [y] y = y+1;
    }
    [axis] if (axis) {
        [] y = 0;
        [y,height] while (y<height) {
            [morphLine,a,b,y,width,axis,grow] morphLine(a,b,y*width,1,width,axis,grow);
            [y] y = y+1;
        }
        [] var x = 0;
        [x,width] while (x<width) {
            [morphLine,b,a,x,width,height,axis,grow] morphLine(b,a,x,width,height,axis,grow);
            [x] x = x+1;
        }
    }
    [morphDiagonal,a,b,width,height,diag,grow] morphDiagonal(a,b,width,height,diag,grow,0);
    [morphDiagonal,b,a,width,height,diag,grow] morphDiagonal(b,a,width,height,diag,grow,1);
    [] y = 0;
    [y,h] while (y<h) {
        [copyMem,out,y,w,a,r,width] copyMem(out+y*w,a+(y+r)*width+r,w);
        [y] y = y+1;
    }
    [memFree,a] memFree(a);
    [] return 1;
}

// Return a private padded coverage map for the panel or commit path.
// A preview must not touch history, the active map or the rendering cache.
unverified proc selectAdjustedMap(kind,radius) uses [selection,selectMap,docWidth,docHeight,memAlloc,memFree,copyMem,selectionLeft,selectionRight,abiCall,symbol,featherMap,morphMap,maskByte,load32] {
    [selection,kind,radius] if (!selection[0] || kind<0 || kind>3 || radius<1 || radius>128) { [] return 0; }
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [w,h] var count = w*h;
    [memAlloc,count] var map = memAlloc(count+4);
    [map] if (!map) { [] return 0; }
    [selection] if (selection[5]==2) {
        [copyMem,map,selectMap,count] copyMem(map,selectMap[0],count);
    } else {
        [symbol] var fill = symbol("memset");
        [selection] var y = selection[2];
        [selection,y] while (y<=selection[4]) {
            [selectionLeft,y] var x = selectionLeft(y);
            [selectionRight,y,x] var length = selectionRight(y)-x+1;
            [length] if (length>0) { [abiCall,fill,map,y,w,x,length] abiCall(fill,map+y*w+x,255,length,0,0,0,0); }
            [y] y = y+1;
        }
    }
    [kind] if (!kind) {
        [featherMap,map,w,h,radius] if (featherMap(map,w,h,radius)) { [map] return map; }
        [memFree,map] memFree(map);
        [] return 0;
    }
    [memAlloc,count] var out = memAlloc(count+4);
    [out,morphMap,map,w,h,radius,kind] var ok = out && morphMap(map,out,w,h,radius,kind!=2);
    [ok,kind] if (ok && kind==3) {
        [memAlloc,count] var inner = memAlloc(count+4);
        [inner,morphMap,map,w,h,radius] ok = inner && morphMap(map,inner,w,h,radius,0);
        [] var i = 0;
        [ok,i,count] while (ok && i<count) {
            [maskByte,out,i,load32,inner] maskByte(out,i,load32(out,i)%256-load32(inner,i)%256);
            [i] i = i+1;
        }
        [memFree,inner] memFree(inner);
    }
    [memFree,map] memFree(map);
    [ok] if (!ok) { [memFree,out] memFree(out); [] return 0; }
    [out] return out;
}

unverified proc selectAdjust(kind,radius) uses [paintUp,selectAdjustedMap,applyMask] {
    [paintUp] paintUp();
    [applyMask,selectAdjustedMap,kind,radius] return applyMask(selectAdjustedMap(kind,radius),0);
}
unverified proc selectFeather(radius) uses [selectAdjust] {
    [selectAdjust,radius] return selectAdjust(0,radius);
}
