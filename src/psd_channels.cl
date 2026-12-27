// PSD v1 channel streams start with a big-endian compression word. The
// layer record supplies one plane's size. For the merged image, the same
// word and RLE row table cover all the planes in channel-major order.
// Byte buffers have four padding bytes for unaligned load32 and maskByte.
// Neither PackBits packets nor prediction carry across row boundaries.
unverified proc psdUnpackRow(src,n,dst,w,fill) uses [load32,copyMem,abiCall] {
    [] var i = 0;
    [] var x = 0;
    [i,n] while (i<n) {
        [load32,src,i] var op = load32(src,i)%256;
        [i] i = i+1;
        [op] if (op<128) {
            [op] var literal = op+1;
            [i,literal,n,x,w] if (i+literal>n || x+literal>w) { [] return 0; }
            [copyMem,dst,x,src,i,literal] copyMem(dst+x,src+i,literal);
            [i,literal] i = i+literal;
            [x,literal] x = x+literal;
        } else {
            // -128 is a no-op. -1 through -127 repeat the following byte.
            [op] if (op>128) {
                [op] var run = 257-op;
                [i,n,x,run,w] if (i==n || x+run>w) { [] return 0; }
                [abiCall,fill,dst,x,load32,src,i,run] abiCall(fill,dst+x,load32(src,i)%256,run,0,0,0,0);
                [i] i = i+1;
                [x,run] x = x+run;
            }
        }
    }
    [x,w] return x==w;
}

// uncompress2 reports both lengths. Reject trailing compressed bytes,
// truncated streams and payloads of the wrong decompressed size.
buffer psdInflater[1];
unverified proc psdInflate(src,n,dst,w,rows,predict) uses [psdInflater,library,symbol,memAlloc,store64,abiCall,load64,memFree,load32,maskByte] {
    [psdInflater] if (!psdInflater[0]) {
        [library] if (!library("/usr/lib/libz.1.dylib")) { [] return 0; }
        [psdInflater,symbol] psdInflater[0] = symbol("uncompress2");
    }
    [memAlloc] var lengths = memAlloc(16);
    [lengths] if (!lengths) { [] return 0; }
    [store64,lengths,w,rows] store64(lengths,w*rows);
    [store64,lengths,n] store64(lengths+8,n);
    [abiCall,psdInflater,dst,lengths,src,load64,w,rows,n] var ok =
        !abiCall(psdInflater[0],dst,lengths,src,lengths+8,0,0,0) &&
        load64(lengths)==w*rows && load64(lengths+8)==n;
    [memFree,lengths] memFree(lengths);
    [ok,predict] if (!ok || !predict) { [ok] return ok; }
    [] var y = 0;
    [y,rows] while (y<rows) {
        [dst,y,w] var scanBytes = dst+y*w;
        [load32,scanBytes] var sample = load32(scanBytes,0)%256;
        [] var x = 1;
        [x,w] while (x<w) {
            [sample,load32,scanBytes,x] sample = (sample+load32(scanBytes,x))%256;
            [maskByte,scanBytes,x,sample] maskByte(scanBytes,x,sample);
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

unverified proc psdDecodePlanes(src,size,w,h,count,dst) uses [psdU16,copyMem,psdInflate,symbol,psdUnpackRow,maxPlaneBytes,psdFileLimit] {
    [src,size,w,h,count,maxPlaneBytes,psdFileLimit] if (!src || size<2 || size>psdFileLimit() || count<1 || count>4 ||
        w<0 || h<0 || w>30000 || h>30000 || w*h>maxPlaneBytes()/4) { [] return 0; }
    [psdU16,src] var method = psdU16(src,0);
    [w,h] if (!w || !h) { [method,size] return method<=1 && size==2; }
    [method,dst] if (method>3 || !dst) { [] return 0; }
    [h,count] var rows = h*count;
    [method] if (!method) {
        [size,w,rows] if (size!=2+w*rows) { [] return 0; }
        [copyMem,dst,src,size] copyMem(dst,src+2,size-2);
        [] return 1;
    }
    [method] if (method>=2) {
        [psdInflate,src,size,dst,w,rows,method] return psdInflate(src+2,size-2,dst,w,rows,method==3);
    }
    [rows] var pos = 2+2*rows;
    [pos,size] if (pos>size) { [] return 0; }
    [symbol] var fill = symbol("memset");
    [] var y = 0;
    [y,rows] while (y<rows) {
        [psdU16,src,y] var n = psdU16(src,2+y*2);
        [pos,n,size,psdUnpackRow,src,dst,y,w,fill] if (pos+n>size ||
            !psdUnpackRow(src+pos,n,dst+y*w,w,fill)) { [] return 0; }
        [pos,n] pos = pos+n;
        [y] y = y+1;
    }
    [pos,size] return pos==size;
}

// Encode runs of three or more bytes separately. Reserve -128 for the
// no-op. Literal and repeat lengths both top out at 128 bytes.
unverified proc psdPackRow(src,w,dst,limit) uses [load32,maskByte,copyMem] {
    [] var x = 0;
    [] var pos = 0;
    [x,w] while (x<w) {
        [x] var start = x;
        [x,w,start,load32,src] while (x<w && x<start+128 &&
            (x+2>=w || load32(src,x)%16777216!=load32(src,x)%256*65793)) {
            [x] x = x+1;
        }
        [x,start] if (x>start) {
            [x,start] var length = x-start;
            [pos,length,limit] if (pos+1+length>limit) { [] return 0; }
            [maskByte,dst,pos,length] maskByte(dst,pos,length-1);
            [copyMem,dst,pos,src,start,length] copyMem(dst+pos+1,src+start,length);
            [pos,length] pos = pos+length+1;
        } else {
            [pos,limit] if (pos+2>limit) { [] return 0; }
            [load32,src,x] var value = load32(src,x)%256;
            [x] x = x+3;
            [x,w,start,load32,src,value] while (x<w && x<start+128 && load32(src,x)%256==value) { [x] x = x+1; }
            [maskByte,dst,pos,x,start] maskByte(dst,pos,257-(x-start));
            [maskByte,dst,pos,value] maskByte(dst,pos+1,value);
            [pos] pos = pos+2;
        }
    }
    [pos] return pos;
}

// Stop as soon as the compressed channel including the length table
// would be at least as large as the raw channel.
unverified proc psdPackPlane(src,w,h,dst) uses [psdPackRow,psdPut16] {
    [h] var pos = 2+2*h;
    [] var y = 0;
    [y,h] while (y<h) {
        [psdPackRow,src,y,w,dst,h,pos] var n = psdPackRow(src+y*w,w,dst+pos,w*h+1-pos);
        [n] if (!n) { [] return 0; }
        [psdPut16,dst,y,n] psdPut16(dst,2+2*y,n);
        [pos,n] pos = pos+n;
        [y] y = y+1;
    }
    [psdPut16,dst] psdPut16(dst,0,1);
    [pos] return pos;
}

// Stage the unassociated plane once, so a failed compression attempt
// can fall back to the original bytes. A null source represents white
// paper. Mask data (-2) already consists of one byte per pixel.
unverified proc psdEncodeChannel(src,w,h,id,dst,capacity) uses [psdPut16,memAlloc,abiCall,symbol,copyMem,load32,kraStraight,store32,psdPackPlane,memFree,maxPlaneBytes] {
    [w,h,dst,capacity,id,maxPlaneBytes] if (w<0 || h<0 || w>30000 || h>30000 || w*h>maxPlaneBytes()/4 ||
        !dst || capacity<w*h+2 || id< -2 || id>2) { [] return 0; }
    [w,h] var n = w*h;
    [n] if (!n) { [psdPut16,dst] psdPut16(dst,0,0); [] return 2; }
    [memAlloc,n] var raw = memAlloc(n+4);
    [raw] if (!raw) { [] return 0; }
    [src] if (!src) {
        [abiCall,symbol,raw,n] abiCall(symbol("memset"),raw,255,n,0,0,0,0);
    } else {
        [id] if (id== -2) {
            [copyMem,raw,src,n] copyMem(raw,src,n);
        } else {
            [id] var divisor = id== -1 ? 16777216 : id==0 ? 65536 : id==1 ? 256 : 1;
            [] var i = 0;
            [i,n] while (i<n) {
                [load32,src,i] var pixel = load32(src,i*4);
                [pixel,id] if (id>=0 && pixel && pixel<4278190080) { [kraStraight,pixel] pixel = kraStraight(pixel); }
                [store32,raw,i,pixel,divisor] store32(raw,i,pixel/divisor%256);
                [i] i = i+1;
            }
        }
    }
    [w,psdPackPlane,raw,h,dst] var length = w>4 ? psdPackPlane(raw,w,h,dst) : 0;
    [length] if (!length) {
        [psdPut16,dst] psdPut16(dst,0,0);
        [copyMem,dst,raw,n] copyMem(dst+2,raw,n);
        [n] length = n+2;
    }
    [memFree,raw] memFree(raw);
    [length] return length;
}
