// Known PackBits packets independent of our encoder. Six rows span three
// channel planes, mixing a four-byte literal with two pairs and a no-op.
unverified proc psdPacketCases(src,dst) uses [psdPut16,maskByte,psdDecodePlanes,load32,store32] {
    [psdPut16,src] psdPut16(src,0,1);
    [] var row = 0;
    [row] while (row<6) {
        [psdPut16,src,row] psdPut16(src,2+2*row,5);
        [src,row] var p = src+14+row*5;
        [row] if (row%2) {
            [maskByte,p] maskByte(p,0,255);
            [maskByte,p,row] maskByte(p,1,100+row);
            [maskByte,p] maskByte(p,2,128);
            [maskByte,p] maskByte(p,3,255);
            [maskByte,p,row] maskByte(p,4,200+row);
        } else {
            [maskByte,p] maskByte(p,0,3);
            [store32,p,row] store32(p,1,67305985+row);
        }
        [row] row = row+1;
    }
    [store32,dst] store32(dst,24,16909060);
    [psdDecodePlanes,src,dst,load32] if (!psdDecodePlanes(src,44,4,2,3,dst) ||
        load32(dst,24)!=16909060) { [] return 0; }
    [] row = 0;
    [row] while (row<6) {
        [row] var value = row%2 ? (100+row)*257+(200+row)*16842752 : 67305985+row;
        [load32,dst,row,value] if (load32(dst,row*4)!=value) { [] return 0; }
        [row] row = row+1;
    }
    // Every prefix fails. A short row cannot borrow from the next one.
    [] var size = 0;
    [size] while (size<44) {
        [psdDecodePlanes,src,size,dst] if (psdDecodePlanes(src,size,4,2,3,dst)) { [] return 0; }
        [size] size = size+1;
    }
    [psdDecodePlanes,src,dst] if (psdDecodePlanes(src,45,4,2,3,dst)) { [] return 0; }
    [psdPut16,src] psdPut16(src,2,4);
    [psdPut16,src] psdPut16(src,4,6);
    [psdDecodePlanes,src,dst] if (psdDecodePlanes(src,44,4,2,3,dst)) { [] return 0; }
    [psdPut16,src] psdPut16(src,2,2);
    [maskByte,src] maskByte(src,4,129);
    [maskByte,src] maskByte(src,5,214);
    [psdDecodePlanes,src,dst,load32] if (!psdDecodePlanes(src,6,128,1,1,dst) ||
        load32(dst,124)!=214*16843009 || psdDecodePlanes(src,6,127,1,1,dst) ||
        psdDecodePlanes(src,6,129,1,1,dst)) { [] return 0; }
    [psdPut16,src] psdPut16(src,2,1);
    [psdDecodePlanes,src,dst] if (psdDecodePlanes(src,5,128,1,1,dst)) { [] return 0; }
    [psdPut16,src] psdPut16(src,2,129);
    [maskByte,src] maskByte(src,4,127);
    [store32,src] store32(src,129,305419896);
    [psdDecodePlanes,src,dst,load32] return psdDecodePlanes(src,133,128,1,1,dst) &&
        load32(dst,124)==305419896 && !psdDecodePlanes(src,133,127,1,1,dst);
}

// Vary the first byte per row. Subsequent samples cross zero in both
// directions, including the boundaries between channel planes.
unverified proc psdZipCases(src,dst,expected,predict) uses [library,store32,store64,load64,abiCall,symbol,psdPut16,psdDecodePlanes,load32,maskByte] {
    [library] if (!library("/usr/lib/libz.1.dylib")) { [] return 0; }
    [] var i = 0;
    [] var previous = 0;
    [i] while (i<296) {
        [i] var sample = (i*53+245)%256;
        [store32,expected,i,sample] store32(expected,i,sample);
        [store32,dst,i,predict,sample,previous] store32(dst,i,predict && i%37 ? (sample+256-previous)%256 : sample);
        [sample] previous = sample;
        [i] i = i+1;
    }
    [store64,src] store64(src+1024,1022);
    [psdPut16,src,predict] psdPut16(src,0,2+predict);
    [abiCall,symbol,src,dst] if (abiCall(symbol("compress2"),src+2,src+1024,dst,296,6,0,0)) { [] return 0; }
    [load64,src] var n = 2+load64(src+1024);
    [store32,dst] store32(dst,296,305419896);
    [psdDecodePlanes,src,n,dst,abiCall,symbol,expected,load32] if (!psdDecodePlanes(src,n,37,2,4,dst) ||
        abiCall(symbol("memcmp"),dst,expected,296,0,0,0,0) || load32(dst,296)!=305419896 ||
        !psdDecodePlanes(src,n,37,8,1,dst) || abiCall(symbol("memcmp"),dst,expected,296,0,0,0,0) ||
        psdDecodePlanes(src,n-1,37,8,1,dst) || psdDecodePlanes(src,n+1,37,8,1,dst) ||
        psdDecodePlanes(src,n,37,7,1,dst) || psdDecodePlanes(src,n,37,9,1,dst)) { [] return 0; }
    [maskByte,src,n,load32] maskByte(src,n-1,255-load32(src,n-1)%256);
    [psdDecodePlanes,src,n,dst] return !psdDecodePlanes(src,n,37,8,1,dst);
}

// Check every alpha and every premultiplied channel level against the
// straight samples in the PSD, then explicitly repremultiply each byte.
unverified proc psdPlaneCases(pixels,src,dst) uses [store32,load32,psdEncodeChannel,psdDecodePlanes,psdU16] {
    [] var i = 0;
    [i] while (i<65792) {
        [i] var a = i/257;
        [i,a] var r = i%257%(a+1);
        [i,a] var b = i*73%(a+1);
        [store32,pixels,i,a,r,b] store32(pixels,i*4,a*16777216+r*65536+(a-r)*256+b);
        [i] i = i+1;
    }
    [] var id = -1;
    [id] while (id<=2) {
        [store32,src] store32(src,65794,16909060);
        [store32,dst] store32(dst,65792,305419896);
        [psdEncodeChannel,pixels,id,src] var n = psdEncodeChannel(pixels,257,256,id,src,65794);
        [n,id,psdU16,src,psdDecodePlanes,dst,load32] if (!n || n>65794 || (id<0 && psdU16(src,0)!=1) ||
            !psdDecodePlanes(src,n,257,256,1,dst) || load32(src,65794)!=16909060 || load32(dst,65792)!=305419896) { [] return 0; }
        [] i = 0;
        [i] while (i<65792) {
            [load32,pixels,i] var value = load32(pixels,i*4);
            [value] var alpha = value/16777216;
            [id,value] var channel = value/(id==0 ? 65536 : id==1 ? 256 : 1)%256;
            [load32,dst,i] var sample = load32(dst,i)%256;
            [sample,id,alpha,channel] if (sample!=(id<0 ? alpha : alpha ? (255*channel+alpha/2)/alpha : 0) ||
                (id>=0 && (sample*alpha+127)/255!=channel)) { [] return 0; }
            [i] i = i+1;
        }
        [id] id = id+1;
    }
    [] return 1;
}

// Exercise the raw fallback after partial RLE writes, and RLE where
// multi-byte runs begin immediately before and after a literal boundary.
unverified proc psdMaskCases(mask,src,dst) uses [store32,load32,psdEncodeChannel,psdDecodePlanes,psdU16,abiCall,symbol] {
    [] var width = 1;
    [symbol] var compare = symbol("memcmp");
    [width] while (width<=513) {
        [width] var sizeBytes = 4*width;
        [] var i = 0;
        [i,sizeBytes] while (i<sizeBytes) {
            [store32,mask,i,width] store32(mask,i,i<width || i>=2*width && i<2*width+130 ? 194 : i%256);
            [i] i = i+1;
        }
        [psdEncodeChannel,mask,width,src,sizeBytes] var n = psdEncodeChannel(mask,width,4,-2,src,sizeBytes+2);
        [n,sizeBytes,psdDecodePlanes,src,width,dst,abiCall,compare,mask] if (!n || n>sizeBytes+2 ||
            !psdDecodePlanes(src,n,width,4,1,dst) || abiCall(compare,dst,mask,sizeBytes,0,0,0,0)) { [] return 0; }
        [width] width = width+1;
    }
    [] var pos = 0;
    [pos] while (pos<30000) {
        [store32,mask,pos] store32(mask,pos,pos%256);
        [pos] pos = pos+1;
    }
    [psdEncodeChannel,mask,src,psdU16,psdDecodePlanes,dst,abiCall,compare] if (
        psdEncodeChannel(mask,30000,1,-2,src,30002)!=30002 || psdU16(src,0) ||
        !psdDecodePlanes(src,30002,30000,1,1,dst) || abiCall(compare,dst,mask,30000,0,0,0,0) ||
        psdDecodePlanes(src,30001,30000,1,1,dst) || psdDecodePlanes(src,30003,30000,1,1,dst)) { [] return 0; }
    [psdEncodeChannel,src] var size = psdEncodeChannel(0,513,3,0,src,1541);
    [size,psdDecodePlanes,src,dst,load32] return size==38 && psdDecodePlanes(src,size,513,3,1,dst) &&
        load32(dst,0)==4294967295 && load32(dst,1535)==4294967295;
}

unverified proc psdChannelTests() uses [memAlloc,memFree,psdEncodeChannel,psdDecodePlanes,psdPut16,psdPacketCases,psdZipCases,psdPlaneCases,psdMaskCases] {
    [memAlloc] var buf = memAlloc(400000);
    [buf] if (!buf) { [] return 0; }
    [buf] var src = buf+264000;
    [buf] var dst = buf+332000;
    [psdEncodeChannel,src,psdDecodePlanes,buf] var ok =
        psdEncodeChannel(0,0,0,-1,src,2)==2 && psdDecodePlanes(src,2,0,0,1,0) &&
        !psdEncodeChannel(buf,9,3,0,src,28) && !psdEncodeChannel(buf,1,1,3,src,3) &&
        !psdDecodePlanes(src,2,-1,0,1,0) && !psdDecodePlanes(src,2,30001,0,1,0) &&
        !psdDecodePlanes(src,2,0,0,5,0) && !psdDecodePlanes(src,2,0,0,0,0) &&
        !psdDecodePlanes(src,2,4097,4096,1,buf);
    [psdPut16,src] psdPut16(src,0,4);
    [ok,psdDecodePlanes,src,dst,psdPacketCases,psdZipCases,buf,psdPlaneCases,psdMaskCases] ok =
        ok && !psdDecodePlanes(src,4,2,1,1,dst) && psdPacketCases(src,dst) &&
        psdZipCases(src,dst,buf,0) && psdZipCases(src,dst,buf,1) &&
        psdPlaneCases(buf,src,dst) && psdMaskCases(buf,src,dst);
    [memFree,buf] memFree(buf);
    [ok] return ok;
}
