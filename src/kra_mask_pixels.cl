// An ALPHA8 tile has one byte per pixel. The raw and decompressed
// layouts coincide. Validate every tile, including those outside the crop.
unverified proc kraAlphaTile(p,n,tmp,dst,x,y,w,h) uses [load32,kraLzfBytes,copyMem] {
    [n] if (n<5 || n>4097) { [] return 0; }
    [load32,p] var flag = load32(p,0)%256;
    [flag,n,kraLzfBytes,p,tmp] if ((!flag && n!=4097) ||
        (flag && (flag!=1 || !kraLzfBytes(p+1,n-1,tmp,4096)))) { [] return 0; }
    [flag,tmp,p] var src = flag ? tmp : p+1;
    [x] var first = x<0 ? 0-x : 0;
    [w,x] var last = w-x<64 ? w-x : 64;
    [first,last] if (first>=last) { [] return 1; }
    [y] var row = y<0 ? 0-y : 0;
    [row,y,h] while (row<64 && y+row<h) {
        [copyMem,dst,y,row,w,x,first,src,last] copyMem(dst+(y+row)*w+x+first,src+row*64+first,last-first);
        [row] row = row+1;
    }
    [] return 1;
}

// Krita loads a missing default pixel as zero. An explicit default can
// be any single ALPHA8 value. Stage the result until the last record and
// byte count have been checked, leaving the caller's buffer intact on error.
unverified proc kraMaskPixels(data,defaults,left,top,dst,w,h) uses [validExtent,msg,memAlloc,copyMem,load32,abiCall,symbol,kraReadTiles,memFree,maxCanvasSide,kraGridWidth] {
    [maxCanvasSide] var limit = maxCanvasSide();
    [data,dst,validExtent,w,h,left,top,limit] if (!data || !dst || !validExtent(w,h) ||
        left<0-limit || left>limit || top<0-limit || top>limit) { [] return 0; }
    [defaults,msg] if (defaults && msg(defaults,"length")!=1) { [] return 0; }
    [kraGridWidth] var grid = kraGridWidth();
    [grid] var prefix = 16384+grid*grid*4;
    [memAlloc,w,h,prefix] var scratch = memAlloc(prefix+w*h+4);
    [scratch] if (!scratch) { [] return 0; }
    [scratch,prefix] var stage = scratch+prefix;
    [defaults] if (defaults) {
        // Read exactly one byte from the unpadded NSData.
        [copyMem,stage,msg,defaults] copyMem(stage,msg(defaults,"bytes"),1);
        [load32,stage] var value = load32(stage,0)%256;
        [abiCall,symbol,stage,value,w,h] abiCall(symbol("memset"),stage,value,w*h,0,0,0,0);
    }
    [kraReadTiles,data,stage,w,h,left,top,scratch] var ok = kraReadTiles(data,stage,w,h,left,top,scratch,1);
    [ok] if (ok) { [copyMem,dst,stage,w,h] copyMem(dst,stage,w*h); }
    [memFree,scratch] memFree(scratch);
    [ok] return ok;
}
