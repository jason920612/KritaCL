// A Krita transparency mask is a child of its paint layer. Krita stores
// the ALPHA8 paint device separately from the parent BGRA8 pixels.
// Numbering uses the same logical layer index as kraMember, regardless
// of physical slots, folder nesting or the optional top vector sheet.
unverified proc kraMaskMember(i,defaults) uses [capture,put,num,finish] {
    [capture] capture();
    [put] put("KritaCL/layers/mask");
    [num,i] num(i+1);
    [put,defaults] put(defaults ? ".pixelselection.defaultpixel" : ".pixelselection");
    [finish] return finish();
}

// Called during XML capture after all paint attributes except selection.
// Keep the older KCM1 layout available for compatibility fixtures only.
unverified proc kraLayerEnd(i,selected,format) uses [layerSlot,stackInfo,oraMaskAttribute,put,num] {
    [layerSlot,i] var p = layerSlot(i);
    [p] if (p<0) { [] return 0; }
    [format] if (format!=2) { [oraMaskAttribute,i] oraMaskAttribute(i); }
    [selected] if (selected) { [put] put(" selected='true'"); }
    [format,stackInfo,p] if (format!=2 || !stackInfo[2468+p]) {
        [put] put("/>\n");
        [] return 1;
    }
    [put] put(">\n<masks><mask nodetype='transparencymask' name='透明度遮罩' filename='mask");
    [num,i] num(i+1);
    [put] put("' x='0' y='0' visible='");
    [num,stackInfo,p] num(!stackInfo[2480+p]);
    [put] put("' locked='0'/></masks>\n</layer>\n");
    [] return 1;
}

// The scratch buffer starts with a zero raw-tile flag and ends with an
// immutable 4096-byte white tile. Pad partial tiles by copying that tile.
// White is also the default for new canvas margins in KritaCL.
unverified proc kraMaskTile(data,src,x,y,compare) uses [docWidth,docHeight,copyMem,abiCall] {
    [docWidth] var width = docWidth();
    [width,x] var cols = width-x;
    [docHeight,y] var rows = docHeight()-y;
    [cols] if (cols>64) { [] cols = 64; }
    [rows] if (rows>64) { [] rows = 64; }
    [cols,rows] if (cols<64 || rows<64) { [copyMem,data] copyMem(data+1,data+4097,4096); }
    [] var row = 0;
    [row,rows] while (row<rows) {
        [copyMem,data,row,src,width,y,x,cols] copyMem(data+1+64*row,src+width*(y+row)+x,cols);
        [row] row = row+1;
    }
    [abiCall,compare,data] return abiCall(compare,data+1,data+4097,4096,0,0,0,0)!=0;
}

unverified proc kraMaskWrite(archive,directory,i) uses [layerSlot,stackInfo,msg,msg1,classOf,abiCall,symbol,zipEntry,kraMaskMember,kraDevice] {
    [layerSlot,i] var p = layerSlot(i);
    [p] if (p<0) { [] return 0; }
    [stackInfo,p] var map = stackInfo[2468+p];
    [map] if (!map) { [] return 1; }
    [msg1,classOf] var fallback = msg1(classOf("NSMutableData"),"dataWithLength:",1);
    [msg,fallback] var pixel = msg(fallback,"mutableBytes");
    [pixel] if (!pixel) { [] return 0; }
    [abiCall,symbol,pixel] abiCall(symbol("memset"),pixel,255,1,0,0,0,0);
    [kraDevice,map] var device = kraDevice(map,1);
    [device,zipEntry,archive,directory,kraMaskMember,i,fallback] return device &&
        zipEntry(archive,directory,kraMaskMember(i,0),device) &&
        zipEntry(archive,directory,kraMaskMember(i,1),fallback);
}
