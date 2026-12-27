// The optional KritaCL/selection.bin is workspace state, never a layer.
// Eight little-endian words encode KCS1, width, height, kind, left,
// top, right and bottom (inclusive). Kind 2 follows these with one weight
// byte per canvas pixel, row-major. A final CRC32 covers header and data.
// Rectangles and ellipses preserve their original marquee coordinates,
// even when an ellipse has empty rows inside those coordinates.
unverified proc oraSelectionCRC(p,n) uses [zipCrc,library,symbol,abiCall] {
    // On an initial Open there need not have been a ZIP write yet.
    [zipCrc] if (!zipCrc[0]) {
        [library] if (!library("/usr/lib/libz.1.dylib")) { [] return -1; }
        [zipCrc,symbol] zipCrc[0] = symbol("crc32");
    }
    [abiCall,zipCrc,p,n] return abiCall(zipCrc[0],0,p,n,0,0,0,0);
}

// Require a nonempty mask with exactly the declared bounds. Checking
// both ends of each row suffices and avoids scanning the interior of
// wide filled regions. The trailing checksum pads the last 32-bit read.
unverified proc oraSelectionBounds(p) uses [load32,docWidth,docHeight] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [load32,p] var left = load32(p,16);
    [load32,p] var top = load32(p,20);
    [load32,p] var right = load32(p,24);
    [load32,p] var bottom = load32(p,28);
    [left,top,right,bottom,w,h] if (left>right || top>bottom || right>=w || bottom>=h) { [] return 0; }
    [load32,p] if (load32(p,12)!=2) { [] return 1; }
    [] var hitsLeft = 0;
    [] var hitsRight = 0;
    [] var y = 0;
    [y,h] while (y<h) {
        [w,y] var row = 32+w*y;
        [] var x = 0;
        [x,w,load32,p,row] while (x<w && !(load32(p,row+x)%256)) { [x] x = x+1; }
        [x,w] if (x<w) {
            [x,left,y,top,bottom] if (x<left || y<top || y>bottom) { [] return 0; }
            [x,left] if (x==left) { [] hitsLeft = 1; }
            [w] x = w-1;
            [load32,p,row,x] while (!(load32(p,row+x)%256)) { [x] x = x-1; }
            [x,right] if (x>right) { [] return 0; }
            [x,right] if (x==right) { [] hitsRight = 1; }
        } else {
            [y,top,bottom] if (y==top || y==bottom) { [] return 0; }
        }
        [y] y = y+1;
    }
    [hitsLeft,hitsRight] return hitsLeft && hitsRight;
}

// Return the number of extra ZIP members, or -1 on any encoding error.
unverified proc oraSelectionEntry(archive,directory) uses [selection,selectMap,docWidth,docHeight,msg1,classOf,msg,store32,copyMem,oraSelectionBounds,oraSelectionCRC,zipEntry] {
    [selection] if (!selection[0]) { [] return 0; }
    [selection] var kind = selection[5];
    [kind,selectMap] if (kind<0 || kind>2 || (kind==2 && !selectMap[0])) { [] return -1; }
    [kind,docWidth,docHeight] var size = kind==2 ? docWidth()*docHeight() : 0;
    [msg1,classOf,size] var data = msg1(classOf("NSMutableData"),"dataWithLength:",36+size);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return -1; }
    [store32,p] store32(p,0,827540299);
    [store32,p,docWidth] store32(p,4,docWidth());
    [store32,p,docHeight] store32(p,8,docHeight());
    [store32,p,kind] store32(p,12,kind);
    [store32,p,selection] store32(p,16,selection[1]);
    [store32,p,selection] store32(p,20,selection[2]);
    [store32,p,selection] store32(p,24,selection[3]);
    [store32,p,selection] store32(p,28,selection[4]);
    [size] if (size) { [copyMem,p,selectMap,size] copyMem(p+32,selectMap[0],size); }
    [oraSelectionBounds,p] if (!oraSelectionBounds(p)) { [] return -1; }
    [oraSelectionCRC,p,size] var crc = oraSelectionCRC(p,32+size);
    [crc] if (crc<0) { [] return -1; }
    [store32,p,size,crc] store32(p,32+size,crc);
    [zipEntry,archive,directory,data] return zipEntry(archive,directory,"KritaCL/selection.bin",data) ? 1 : -1;
}

// The first two words of the staging allocation hold a borrowed record
// (retained by members) and an owned, padded map. Neither points at the
// current document. Do not follow arbitrary paths supplied by stack.xml.
unverified proc oraSelectionStage(root,members,stage) uses [msg1,ns,oraIs,msg,load32,docWidth,docHeight,oraSelectionCRC,oraSelectionBounds,memAlloc,copyMem,store64] {
    [msg1,root,ns] var attr = msg1(root,"attributeForName:",ns("kritacl:selection"));
    [msg1,members,ns] var data = msg1(members,"objectForKey:",ns("KritaCL/selection.bin"));
    [attr] if (!attr) { [data] return !data; }
    [data,oraIs,msg,attr] if (!data || !oraIs(msg(attr,"URI"),"urn:kritacl:document:1") ||
        !oraIs(msg(attr,"stringValue"),"KritaCL/selection.bin")) { [] return 0; }
    [msg,data] var n = msg(data,"length");
    [msg,data] var p = msg(data,"bytes");
    [n,p,load32,docWidth,docHeight] if (n<36 || !p || load32(p,0)!=827540299 ||
        load32(p,4)!=docWidth() || load32(p,8)!=docHeight()) { [] return 0; }
    [load32,p] var kind = load32(p,12);
    [kind,docWidth,docHeight] var size = kind==2 ? docWidth()*docHeight() : 0;
    [kind,n,size,oraSelectionCRC,p,load32,oraSelectionBounds] if (kind>2 || n!=36+size ||
        oraSelectionCRC(p,32+size)!=load32(p,32+size) || !oraSelectionBounds(p)) { [] return 0; }
    [size] if (size) {
        [memAlloc,size] var weights = memAlloc(size+4);
        [weights] if (!weights) { [] return 0; }
        [copyMem,weights,p,size] copyMem(weights,p+32,size);
        [store64,stage,weights] store64(stage+8,weights);
    }
    [store64,stage,p] store64(stage,p);
    [] return 1;
}

// After a successful install the selection is empty and all validation
// and allocation are complete. Transfer ownership only at this point.
unverified proc oraSelectionFinish(stage,installed) uses [load64,memFree,applyMask,selectMarquee,load32,clearSelectionSteps] {
    [load64,stage] var p = load64(stage);
    [p] if (!p) { [] return 0; }
    [load64,stage] var weights = load64(stage+8);
    [installed] if (!installed) {
        [weights] if (weights) { [memFree,weights] memFree(weights); }
        [] return 0;
    }
    [weights] if (weights) { [applyMask,weights] applyMask(weights,0); }
    else {
        [selectMarquee,load32,p] selectMarquee(load32(p,16),load32(p,20),load32(p,24),load32(p,28),load32(p,12));
    }
    [clearSelectionSteps] clearSelectionSteps();
    [] return 1;
}
