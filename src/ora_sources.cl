// Standard device PNGs remain useful in other ORA readers. The XML
// counts every live source and marks its kind. Each private record binds
// the logical layer, document dimensions, stack.xml and that device PNG.
// Physical slot IDs, addresses and file access permissions never persist.
unverified proc oraSourcePath(i) uses [capture,put,num,finish] {
    [capture] capture();
    [put] put("KritaCL/generated/");
    [num,i] num(i);
    [put] put(".bin");
    [finish] return finish();
}
unverified proc oraSourceRef(node,root) uses [msg1,ns] {
    [msg1,node,ns,root] return msg1(node,"attributeForName:",ns(root ? "kritacl:generated-layers" : "kritacl:generated"));
}
unverified proc oraSourceAttribute(i) uses [generatedKind,layerSlot,put] {
    [generatedKind,layerSlot,i] var kind = generatedKind(layerSlot(i));
    [kind] if (!kind) { [] return 0; }
    [put,kind] return put(kind==1 ? " kritacl:generated='clone'" : kind==2 ? " kritacl:generated='file'" : " kritacl:generated='fill'");
}
unverified proc oraSourceRoot(total) uses [layerSlot,generatedKind,slotFilter,stackInfo,put,num] {
    [] var count = 0;
    [] var i = 0;
    [i,total] while (i<total) {
        [layerSlot,i] var p = layerSlot(i);
        [generatedKind,p] var kind = generatedKind(p);
        [kind] if (kind) {
            [kind,slotFilter,p,stackInfo] if (kind<1 || kind>3 || slotFilter(p) || stackInfo[2]==p+1) { [] return 0; }
            [count] count = count+1;
        }
        [i] i = i+1;
    }
    [count] if (count) {
        [put] put(" kritacl:generated-layers='");
        [num,count] num(count);
        [put] put("'");
    }
    [] return 1;
}

// Temporary rows: kind, source (ordinal + 1, or an unpublished immutable
// node), packed translation and a visit mark. Zero means an explicitly
// missing clone source. Validate the whole graph including forward edges
// without recursion. Rendered links cannot point at another clone.
unverified proc oraSourceGraph(rows,count,metadata) uses [load64,store64,cloneLayerPack,load32,slotFilter,layerSlot] {
    [] var i = 0;
    [i,count] while (i<count) {
        [i] var k = i+1;
        [k] while (k) {
            [rows,k] var row = rows+32*(k-1);
            [load64,row] if (load64(row)!=1 || load64(row+24)==2) { [] k = 0; }
            else {
                [load64,row] if (load64(row+24)) { [] return 0; }
                [store64,row] store64(row+24,1);
                [load64,row] var d = load64(row+16);
                [d,cloneLayerPack] if (!d || cloneLayerPack(d%32768-16384,d/32768%32768-16384,d/1073741824)!=d) { [] return 0; }
                [load64,row] k = load64(row+8);
                [k,count,d,load64,rows,metadata,load32,slotFilter,layerSlot] if (k<0 || k>count || (k && ((d>=1073741824 && load64(rows+32*(k-1))==1) ||
                    (metadata ? load32(metadata,16*(count+k-1)) : slotFilter(layerSlot(k-1)))))) { [] return 0; }
            }
        }
        [i] k = i+1;
        [k,load64,rows] while (k && load64(rows+32*(k-1)+24)==1) {
            [store64,rows,k] store64(rows+32*(k-1)+24,2);
            [load64,rows,k] k = load64(rows+32*(k-1)+8);
        }
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc oraSourcePlan(count) uses [cloneLayerCount,layerCapacity,msg,msg1,classOf,layerSlot,load32,store32,generatedKind,store64,cloneLayerTarget,recordWord,cloneLayerOffset,oraSourceGraph] {
    // Resolve reordered and duplicated physical slots in one pass.
    [cloneLayerCount,layerCapacity] var capacity = cloneLayerCount() ? layerCapacity() : 0;
    [msg,msg1,classOf,count,capacity] var rows = msg(msg1(classOf("NSMutableData"),"dataWithLength:",32*count+4*capacity),"mutableBytes");
    [rows] if (!rows) { [] return 0; }
    [rows,count] var ranks = rows+32*count;
    [] var i = 0;
    [capacity,i,count] while (capacity && i<count) {
        [layerSlot,i] var slot = layerSlot(i);
        [slot,capacity,load32,ranks] if (slot<0 || slot>=capacity || load32(ranks,4*slot)) { [] return 0; }
        [store32,ranks,slot,i] store32(ranks,4*slot,i+1);
        [i] i = i+1;
    }
    [] i = 0;
    [] var clones = 0;
    [i,count] while (i<count) {
        [layerSlot,i] var p = layerSlot(i);
        [rows,i] var row = rows+32*i;
        [generatedKind,p] var kind = generatedKind(p);
        [store64,row,kind] store64(row,kind);
        [kind] if (kind==1) {
            [cloneLayerTarget,p] var key = cloneLayerTarget(p);
            [key,capacity,load32,ranks] var target = key<0 || key>=capacity ? 0 : load32(ranks,4*key);
            [target,recordWord,p] if (!target && recordWord(224*p+221)) { [] return 0; }
            [store64,row,target] store64(row+8,target);
            [store64,row,cloneLayerOffset,p] store64(row+16,cloneLayerOffset(p));
            [clones] clones = clones+1;
        }
        [i] i = i+1;
    }
    [clones,cloneLayerCount,oraSourceGraph,rows,count] return clones==cloneLayerCount() && oraSourceGraph(rows,count,0) ? rows : 0;
}

// CLON: common 24-byte header, target plus one, packed translation, CRC.
// LINK and FILL: header, geometry byte length, optional transform history,
// FILE record or canonical 208-byte fill definition, then CRC. Geometry
// affects future edits. Loading uses the saved pixels without replaying it.
unverified proc oraSourceTag(kind) uses [] {
    [kind] return kind==1 ? 1313819715 : kind==2 ? 1263421772 : 1280067910;
}
unverified proc oraSourceWrite(archive,dir,row,i,xml,device) uses [load64,oraSelectionCRC,msg,linkedHeaderValid,layerSlot,sourceSpec,recordWord,sourceGeoData,sourceGeoBytes,sourceGeoValid,docWidth,docHeight,linkedRecord,fillValid,msg1,classOf,linkedHeader,oraSourceTag,store32,copyMem,zipEntry,oraSourcePath] {
    [load64,row] var kind = load64(row);
    [oraSelectionCRC,msg,device] var crc = oraSelectionCRC(msg(device,"bytes"),msg(device,"length"));
    [linkedHeaderValid,i,xml,crc] if (!linkedHeaderValid(i,xml,crc)) { [] return 0; }
    [] var geo = 0;
    [] var length = 0;
    [] var payload = 0;
    [] var n = 4;
    [kind] if (kind!=1) {
        [layerSlot,i] var p = layerSlot(i);
        [sourceSpec,p,kind] var spec = sourceSpec(p,kind);
        [spec] if (!spec) { [] return 0; }
        [recordWord,p] var node = recordWord(224*p+221);
        [sourceGeoData,node] geo = sourceGeoData(node);
        [sourceGeoBytes,node] length = sourceGeoBytes(node);
        [sourceGeoValid,geo,length,docWidth,docHeight] if (!sourceGeoValid(geo,length,docWidth(),docHeight())) { [] return 0; }
        [kind] if (kind==2) {
            [linkedRecord,spec,i,xml,crc] var file = linkedRecord(spec,i,xml,crc,0);
            [file] if (!file) { [] return 0; }
            [msg,file] payload = msg(file,"bytes");
            [msg,file] n = msg(file,"length");
        } else {
            [fillValid,spec] if (!fillValid(spec,208)) { [] return 0; }
            [spec] payload = spec;
            [] n = 208;
        }
    }
    [length,n] var size = 28+length+n;
    [msg1,classOf,size] var data = msg1(classOf("NSMutableData"),"dataWithLength:",size+4);
    [msg,data] var q = msg(data,"mutableBytes");
    [q] if (!q) { [] return 0; }
    [linkedHeader,q,oraSourceTag,kind,i,xml,crc] linkedHeader(q,oraSourceTag(kind),i,xml,crc);
    [kind] if (kind==1) {
        [store32,q,load64,row] store32(q,24,load64(row+8));
        [store32,q,load64,row] store32(q,28,load64(row+16));
    } else {
        [store32,q,length] store32(q,24,length);
        [length] if (length) { [copyMem,q,geo,length] copyMem(q+28,geo,length); }
        [copyMem,q,length,payload,n] copyMem(q+28+length,payload,n);
    }
    [oraSelectionCRC,q,size] var sum = oraSelectionCRC(q,size);
    [sum] if (sum<0) { [] return 0; }
    [store32,q,size,sum] store32(q,size,sum);
    [zipEntry,archive,dir,oraSourcePath,i,data] return zipEntry(archive,dir,oraSourcePath(i),data);
}
unverified proc oraSourceDecode(row,kind,data,i,xml,crc) uses [msg,linkedCheck,oraSourceTag,store64,load32,msg2,classOf,linkedRestoreMeta,fillRead,sourceNew,linkedDrop,memFree,sourceGeoSet,docWidth,docHeight] {
    [msg,data] var n = msg(data,"length");
    [msg,data] var q = msg(data,"bytes");
    [n,linkedCheck,q,oraSourceTag,kind,i,xml,crc] if (n<36 || n>4439 || !linkedCheck(q,n,oraSourceTag(kind),i,xml,crc)) { [] return 0; }
    [store64,row,kind] store64(row,kind);
    [kind] if (kind==1) {
        [n] if (n!=36) { [] return 0; }
        [store64,row,load32,q] store64(row+8,load32(q,24));
        [store64,row,load32,q] store64(row+16,load32(q,28));
        [] return 1;
    }
    [load32,q] var length = load32(q,24);
    [length,n] if (length>4104 || length>n-32) { [] return 0; }
    [q,length] var payload = q+28+length;
    [n,length] var bytes = n-32-length;
    [] var ref = 0;
    [kind] if (kind==2) {
        // Only a basename can be stored by this version of the extension.
        [bytes,load32,payload] if (bytes<53 || bytes>303 || load32(payload,24)) { [] return 0; }
        [msg2,classOf,payload,bytes] var file = msg2(classOf("NSData"),"dataWithBytes:length:",payload,bytes);
        [linkedRestoreMeta,file,i,xml,crc] ref = linkedRestoreMeta(file,i,xml,crc);
    } else {
        [fillRead,payload,bytes] ref = fillRead(payload,bytes);
    }
    [ref] if (!ref) { [] return 0; }
    [sourceNew,kind,ref] var source = sourceNew(kind,ref);
    [source] if (!source) {
        [kind] if (kind==2) { [linkedDrop,ref] linkedDrop(ref); }
        else { [memFree,ref] memFree(ref); }
        [] return 0;
    }
    [store64,row,source] store64(row+8,source);
    [sourceGeoSet,source,length,q,docWidth,docHeight] return sourceGeoSet(source,length ? q+28 : 0,length,docWidth(),docHeight());
}
unverified proc oraSourceRead(stack,count,members,metadata,deep,rows,expected) uses [msg1,ns,oraSelectionCRC,msg,oraSourceRef,load32,oraAdjustText,oraIs,oraLayerCRC,oraSourcePath,oraSourceDecode,oraMaskRef,oraMaskPath,xmlFolders,folderStageField,load64,oraSourceGraph] {
    [msg1,members,ns] var data = msg1(members,"objectForKey:",ns("stack.xml"));
    [expected,oraSelectionCRC,msg,data] var xml = expected ? oraSelectionCRC(msg(data,"bytes"),msg(data,"length")) : 0;
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,stack,count,i] var node = msg1(stack,"childAtIndex:",count-1-i);
        [oraSourceRef,node] if (oraSourceRef(node,1)) { [] return 0; }
        [oraSourceRef,node] var attr = oraSourceRef(node,0);
        [attr] if (attr) {
            [expected,deep,i,load32,metadata,count] if (!expected || deep==i+1 || load32(metadata,16*(count+i))) { [] return 0; }
            [oraAdjustText,attr] var text = oraAdjustText(attr);
            [oraIs,text] var kind = oraIs(text,"clone") ? 1 : oraIs(text,"file") ? 2 : oraIs(text,"fill") ? 3 : 0;
            [oraLayerCRC,node,members,i] var crc = oraLayerCRC(node,members,i);
            [msg1,members,ns,oraSourcePath,i] var record = msg1(members,"objectForKey:",ns(oraSourcePath(i)));
            [kind,oraSourceDecode,rows,i,record,xml,crc] if (!kind || !oraSourceDecode(rows+32*i,kind,record,i,xml,crc)) { [] return 0; }
            // Generated devices are never baked into legacy opacity maps.
            [oraMaskRef,node] if (oraMaskRef(node)) {
                [msg1,members,ns,oraMaskPath,i] var mask = msg1(members,"objectForKey:",ns(oraMaskPath(i)));
                [msg,mask,load32] if (msg(mask,"length")<29 || load32(msg(mask,"bytes"),16)>1) { [] return 0; }
            }
            [expected] expected = expected-1;
        }
        [i] i = i+1;
    }
    [expected,rows] if (expected || !rows) { [expected] return !expected; }
    // Clone pixels are virtual and cannot serve as raw alpha devices.
    [] i = 0;
    [i,count,xmlFolders] while (i<count || i<xmlFolders[0]) {
        [i,count,load32,metadata] var link = i<count ? load32(metadata,i*16+12)/8 : 0;
        [i,xmlFolders,folderStageField] var group = i<xmlFolders[0] ? folderStageField(i+1,4) : 0;
        [link,count,group,load64,rows] if (link>count || group>count || (link && load64(rows+32*(link-1))==1) ||
            (group && load64(rows+32*(group-1))==1)) { [] return 0; }
        [i] i = i+1;
    }
    [oraSourceGraph,rows,count,metadata] return oraSourceGraph(rows,count,metadata);
}

// No live records or history entries are changed during decoding. Once
// replacement succeeds, issue fresh identities using the new slot order.
unverified proc oraSourceFinish(rows,count,ok) uses [load64,layerSlot,cloneLayerAssign,cloneLayerIssue,putRecordWord,cloneLayerCount,sourceRegister,sourceDrop,memFree] {
    [] var i = 0;
    [i,count] while (i<count) {
        [rows,i] var row = rows+32*i;
        [load64,row] var kind = load64(row);
        [load64,row] var ref = load64(row+8);
        [ok,kind] if (ok && kind) {
            [layerSlot,i] var p = layerSlot(i);
            [kind,ref] if (kind==1 && ref) {
                [cloneLayerAssign,p,layerSlot,ref,load64,row] cloneLayerAssign(p,layerSlot(ref-1),load64(row+16));
            } else {
                [cloneLayerIssue,p] cloneLayerIssue(p);
                [putRecordWord,p,kind] putRecordWord(224*p+220,kind);
                [putRecordWord,p,ref] putRecordWord(224*p+221,ref);
                [kind] if (kind==1) {
                    [putRecordWord,cloneLayerCount] putRecordWord(113,cloneLayerCount()+1);
                    [putRecordWord,p] putRecordWord(224*p+222,0);
                    [putRecordWord,p,load64,row] putRecordWord(224*p+223,load64(row+16));
                } else { [sourceRegister,ref] sourceRegister(ref); }
            }
        } else {
            [kind,ref] if (kind>1 && ref) { [sourceDrop,ref] sourceDrop(ref); }
        }
        [i] i = i+1;
    }
    [memFree,rows] memFree(rows);
    [ok] return ok;
}
