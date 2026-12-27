// Krita stores each mask in a separate ALPHA8 device. This includes
// paint and folder transparency masks and document selection masks.
unverified proc kraMaskMember(i,defaults) uses [capture,put,num,finish] {
    [capture] capture();
    [put] put("KritaCL/layers/mask");
    [num,i] num(i+1);
    [put,defaults] put(defaults ? ".pixelselection.defaultpixel" : ".pixelselection");
    [finish] return finish();
}

// Device numbering is independent of physical slots. Rows 0..11 are
// logical layers, 12..23 are folders in XML preorder, 24 is the selection
// library. IDs 1..12 remain reserved for legacy one-mask layers.
unverified proc kraGroupOrder(value,byIndex) uses [layerCount,folderOf,folderCommon,folderNext] {
    [] var prev = 0;
    [] var rank = 0;
    [layerCount] var i = layerCount();
    [i] while (i) {
        [i] i = i-1;
        [folderOf,i] var target = folderOf(i);
        [folderCommon,prev,target] prev = folderCommon(prev,target);
        [prev,target] while (prev!=target) {
            [folderNext,prev,target] prev = folderNext(prev,target);
            [prev] if (!prev) { [] return 0; }
            [rank] rank = rank+1;
            [value,byIndex,rank,prev] if (value==(byIndex ? rank : prev)) { [byIndex,prev,rank] return byIndex ? prev : rank; }
        }
    }
    [] return 0;
}
unverified proc kraRowOwner(row) uses [layerCount,layerSlot,kraGroupOrder] {
    [row] if (row==24) { [] return -1000000; }
    [row] if (row<12) { [row,layerCount,layerSlot] return row<layerCount() ? layerSlot(row) : -1000001; }
    [kraGroupOrder,row] var id = kraGroupOrder(row-11,1);
    [id] return id ? -id : -1000001;
}
unverified proc kraMaskIndex(row,i,advanced) uses [] {
    [advanced,row,i] return advanced ? 12+256*row+i : row;
}

// XML is top first. Keep the chosen row as private metadata, independent
// of layer selection and Krita's active selection. A named selection is
// dormant on load. Its weights must never affect layer compositing.
unverified proc kraMatteXML(xml,owner,row) uses [matteList,matteCount,put,msg1,ns,finish,appendXMLTitleText,matteTitle,num,kraMaskIndex,matteEnabled,matteActive] {
    [matteList,owner] if (!matteList(owner)) { [] return 1; }
    [matteCount,owner] var i = matteCount(owner);
    [i] while (i>0) {
        [i] i = i-1;
        [put,row] put(row==24 ? "<mask nodetype='selectionmask' active='0' name='" :
            "<mask nodetype='transparencymask' name='");
        [msg1,xml,ns,finish] msg1(xml,"appendString:",ns(finish()));
        [appendXMLTitleText,xml,matteTitle,owner,i] if (!appendXMLTitleText(xml,matteTitle(owner,i))) { [] return 0; }
        [put] put("' filename='mask");
        [num,kraMaskIndex,row,i] num(kraMaskIndex(row,i,1)+1);
        [put] put("' x='0' y='0' visible='");
        [num,row,matteEnabled,owner,i] num(row==24 ? 0 : matteEnabled(owner,i));
        [put] put("' locked='0'");
        [row,matteEnabled,owner,i] if (row==24 && !matteEnabled(owner,i)) { [put] put(" kritacl:disabled='1'"); }
        [i,matteActive,owner] if (i==matteActive(owner)) { [put] put(" kritacl:current='1'"); }
        [put] put("/>\n");
    }
    [] return 1;
}

// Called during XML capture after all paint attributes except selection.
// Keep the older KCM1 layout available for compatibility fixtures only.
unverified proc kraLayerEnd(xml,i,selected,format) uses [layerSlot,oraMaskAttribute,put,num,slotMap,slotDisabled,matteList,kraMatteXML,finish] {
    [layerSlot,i] var p = layerSlot(i);
    [p] if (p<0) { [finish] finish(); [] return 0; }
    [format] if (format!=2) { [oraMaskAttribute,i] oraMaskAttribute(i); }
    [selected] if (selected) { [put] put(" selected='true'"); }
    [format,matteList,p] if (format==2 && matteList(p)) {
        [put] put(">\n<masks>\n");
        [kraMatteXML,xml,p,i] if (!kraMatteXML(xml,p,i)) { [] return 0; }
        [put] put("</masks>\n</layer>\n");
        [] return 1;
    }
    [format,slotMap,p] if (format!=2 || !slotMap(p)) {
        [put] put("/>\n");
        [] return 1;
    }
    [put] put(">\n<masks><mask nodetype='transparencymask' name='透明度遮罩' filename='mask");
    [num,i] num(i+1);
    [put] put("' x='0' y='0' visible='");
    [num,p,slotDisabled] num(!slotDisabled(p));
    [put] put("' locked='0'/></masks>\n</layer>\n");
    [] return 1;
}

// The scratch buffer starts with a zero raw-tile flag and ends with an
// immutable 4096-byte default tile. Pad partial tiles by copying that tile.
// Selection masks use zero padding. Transparency masks use white.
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

// A single enumeration drives ZIP entry counts, encoding and the exact
// source check. A selection expands with zero, a transparency mask with
// white. Each device owns its own autorelease pool during these passes.
unverified proc kraMaskDevice(outData,dir,row,owner,i) uses [mattePixels,kraMaskIndex,matteList,msg1,classOf,msg,abiCall,symbol,kraDevice,ns,kraMaskMember,zipEntry] {
    [mattePixels,owner,i] var map = mattePixels(owner,i);
    [kraMaskIndex,row,i,matteList,owner] var id = kraMaskIndex(row,i,matteList(owner)!=0);
    [msg1,classOf] var fallback = msg1(classOf("NSMutableData"),"dataWithLength:",1);
    [msg,fallback] var pixel = msg(fallback,"mutableBytes");
    [map,pixel] if (!map || !pixel) { [] return 0; }
    [row] if (row!=24) { [abiCall,symbol,pixel] abiCall(symbol("memset"),pixel,255,1,0,0,0,0); }
    [kraDevice,map,row] var device = kraDevice(map,row==24 ? 2 : 1);
    [device] if (!device) { [] return 0; }
    [dir] if (!dir) {
        [msg1,outData,ns,kraMaskMember,id,device,fallback] return msg1(msg1(outData,"objectForKey:",ns(kraMaskMember(id,0))),"isEqualToData:",device) &&
            msg1(msg1(outData,"objectForKey:",ns(kraMaskMember(id,1))),"isEqualToData:",fallback);
    }
    [zipEntry,outData,dir,kraMaskMember,id,device,fallback] return zipEntry(outData,dir,kraMaskMember(id,0),device) &&
        zipEntry(outData,dir,kraMaskMember(id,1),fallback);
}

// Negative results distinguish unrepresentable filter/transform masks
// (-2) from archive limits or invalid devices (-1). Never encode an
// effect as a transparency mask, even when the row is disabled.
unverified proc kraMaskDevices(outData,dir) uses [kraRowOwner,matteCount,docWidth,docHeight,msg,classOf,kraMaskDevice,matteHasEffects,matteList] {
    [] var row = 0;
    [] var total = 0;
    [row] while (row<25) {
        [kraRowOwner,row] var owner = kraRowOwner(row);
        [owner,matteCount] var n = owner== -1000001 ? 0 : matteCount(owner);
        [n,matteHasEffects,matteList,owner] if (n && matteHasEffects(matteList(owner))) { [] return -2; }
        [total,n] total = total+n;
        [total,docWidth,docHeight] if (total>256 || total*docWidth()*docHeight()>503316480) { [] return -1; }
        [] var i = 0;
        [outData,i,n] while (outData && i<n) {
            [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
            [kraMaskDevice,outData,dir,row,owner,i] var ok = kraMaskDevice(outData,dir,row,owner,i);
            [msg,pool] msg(pool,"drain");
            [ok] if (!ok) { [] return -1; }
            [i] i = i+1;
        }
        [row] row = row+1;
    }
    [total] return total;
}
