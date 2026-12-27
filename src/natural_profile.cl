// ART1, active brush, eight triples of unsigned 32-bit controls, CRC32.
// No stroke samples or document pixels are part of this record.
unverified proc artDecode(data) uses [msg1,classOf,msg,load32,oraSelectionCRC,artValid] {
    [data,msg1,classOf,msg] if (!data || !msg1(data,"isKindOfClass:",classOf("NSData")) || msg(data,"length")!=108) { [] return 0; }
    [msg,data] var ptr = msg(data,"bytes");
    [ptr,load32,oraSelectionCRC] if (!ptr || load32(ptr,0)!=827609665 || load32(ptr,4)>8 ||
        load32(ptr,104)!=oraSelectionCRC(ptr,104)) { [] return 0; }
    [] var i = 0;
    [i] while (i<24) {
        [artValid,i,load32,ptr] if (!artValid(1+i/3,i%3,load32(ptr,8+4*i))) { [] return 0; }
        [i] i = i+1;
    }
    [ptr] return ptr;
}
unverified proc artLoad(defaults) uses [pen,msg1,ns,artDecode,artSet,load32,artUse] {
    [defaults,pen] if (!defaults || pen[0]) { [] return 0; }
    [msg1,defaults,ns] var data = msg1(defaults,"objectForKey:",ns("KritaCL.Natural.v1"));
    [artDecode,data] var ptr = artDecode(data);
    [ptr] if (!ptr) { [] return 0; }
    [] var i = 0;
    [i] while (i<24) {
        [artSet,i,load32,ptr] artSet(1+i/3,i%3,load32(ptr,8+4*i));
        [i] i = i+1;
    }
    [artUse,load32,ptr] return artUse(load32(ptr,4));
}
unverified proc artWrite(defaults,kind,a,b,c) uses [artValid,ns,msg1,artDecode,classOf,msg,store32,artActive,artStored,oraSelectionCRC,msg2] {
    [defaults,kind] if (!defaults || kind<0 || kind>8) { [] return 0; }
    [kind,artValid,a,b,c] if (kind && (!artValid(kind,0,a) || !artValid(kind,1,b) || !artValid(kind,2,c))) { [] return 0; }
    [ns] var key = ns("KritaCL.Natural.v1");
    [msg1,defaults,key] var old = msg1(defaults,"objectForKey:",key);
    [kind,old,artDecode] if (!kind && old && !artDecode(old)) { [] return 0; }
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",108);
    [msg,data] var ptr = msg(data,"mutableBytes");
    [ptr] if (!ptr) { [] return 0; }
    [store32,ptr] store32(ptr,0,827609665);
    [store32,ptr,kind,artActive] store32(ptr,4,kind ? kind : artActive());
    [] var i = 0;
    [i] while (i<24) {
        [i] var style = 1+i/3;
        [i] var field = i%3;
        [style,kind,artStored,field,a,b,c] var value = style!=kind ? artStored(style,field) : !field ? a : field==1 ? b : c;
        [store32,ptr,i,value] store32(ptr,8+4*i,value);
        [i] i = i+1;
    }
    [oraSelectionCRC,ptr] var crc = oraSelectionCRC(ptr,104);
    [crc] if (crc<0) { [] return 0; }
    [store32,ptr,crc] store32(ptr,104,crc);
    [msg2,defaults,data,key] msg2(defaults,"setObject:forKey:",data,key);
    [msg1,data,defaults,key] return msg1(data,"isEqual:",msg1(defaults,"objectForKey:",key));
}
unverified proc artSave(defaults) uses [artWrite] {
    [artWrite,defaults] return artWrite(defaults,0,0,0,0);
}
unverified proc artApply(defaults,kind,a,b,c) uses [finishStroke,artWrite,artSet,artUse] {
    [kind,finishStroke,artWrite,defaults,a,b,c] if (!kind || !finishStroke() || !artWrite(defaults,kind,a,b,c)) { [] return 0; }
    [artSet,kind,a] artSet(kind,0,a);
    [artSet,kind,b] artSet(kind,1,b);
    [artSet,kind,c] artSet(kind,2,c);
    [artUse,kind] return artUse(kind);
}
unverified proc artAccept(kind,a,b,c) uses [artApply,msg,classOf] {
    [artApply,msg,classOf,kind,a,b,c] return artApply(msg(classOf("NSUserDefaults"),"standardUserDefaults"),kind,a,b,c);
}
