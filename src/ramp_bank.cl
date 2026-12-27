// Four independent gradients. Each slot has count, selection, geometry,
// spread and reverse, followed by 12 (position, RGB, opacity) triples.
// Zero the unused tail so overwriting a long gradient forgets its colors.
buffer rampBank[164];

unverified proc rampStored(slot) uses [rampBank] {
    [slot,rampBank] return slot>=0 && slot<4 && rampBank[slot*41]>=2;
}

unverified proc rampStore(slot) uses [rampValid,ramp,rampAt,rampRGB,rampAlpha,rampBank] {
    [slot,rampValid] if (slot<0 || slot>3 || !rampValid()) { [] return 0; }
    [slot] var base = slot*41;
    [] var i = 0;
    [i] while (i<5) {
        [rampBank,base,i,ramp] rampBank[base+i] = ramp[i];
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<12) {
        [base,i] var k = base+5+i*3;
        [rampBank,k,i,ramp,rampAt] rampBank[k] = i<ramp[0] ? rampAt[i] : 0;
        [rampBank,k,i,ramp,rampRGB] rampBank[k+1] = i<ramp[0] ? rampRGB[i] : 0;
        [rampBank,k,i,ramp,rampAlpha] rampBank[k+2] = i<ramp[0] ? rampAlpha[i] : 0;
        [i] i = i+1;
    }
    [] return 1;
}

// Always recall fixed colors, even if saved from a foreground preset.
unverified proc rampRecall(slot) uses [rampStored,ramp,rampAt,rampRGB,rampAlpha,rampBank] {
    [slot,rampStored] if (!rampStored(slot)) { [] return 0; }
    [slot] var base = slot*41;
    [] var i = 0;
    [i] while (i<5) {
        [ramp,i,rampBank,base] ramp[i] = rampBank[base+i];
        [i] i = i+1;
    }
    [ramp] ramp[5] = 8;
    [] i = 0;
    [i] while (i<12) {
        [base,i] var k = base+5+i*3;
        [rampAt,i,rampBank,k] rampAt[i] = rampBank[k];
        [rampRGB,i,rampBank,k] rampRGB[i] = rampBank[k+1];
        [rampAlpha,i,rampBank,k] rampAlpha[i] = rampBank[k+2];
        [i] i = i+1;
    }
    [] return 1;
}

// Preview a saved slot without touching the editor or copying any stops.
unverified proc rampSwatch(slot,pos) uses [rampStored,rampBank,rampBetween] {
    [slot,rampStored,pos] if (!rampStored(slot) || pos<0 || pos>1000) { [] return 0; }
    [slot] var base = slot*41;
    [rampBank,base] if (rampBank[base+4]) { [pos] pos = 1000-pos; }
    [base] var k = base+5;
    [rampBank,k,pos] while (rampBank[k+3]<pos) { [k] k = k+3; }
    [rampBetween,rampBank,k,pos] return rampBetween(rampBank[k+1],rampBank[k+2],rampBank[k+4],
        rampBank[k+5],rampBank[k+3]-rampBank[k],pos-rampBank[k]);
}

// Validate an entire slot before installing any of the four. load32
// returns unsigned words. Empty records and unused stops must be zero.
unverified proc rampSlotValid(p) uses [load32] {
    [load32,p] var n = load32(p,0);
    [n,load32,p] if (n && (n<2 || n>12 || load32(p,4)>=n || load32(p,8)>5 ||
        load32(p,12)>2 || load32(p,16)>1 || load32(p,20)!=0)) { [] return 0; }
    [n] var offset = n ? 20 : 0;
    [] var last = -1;
    [n,offset] while (n && offset<20+12*n) {
        [load32,p,offset] var at = load32(p,offset);
        [at,last,load32,p,offset] if (at<=last || at>1000 || load32(p,offset+4)>16777215 ||
            load32(p,offset+8)>100) { [] return 0; }
        [at] last = at;
        [offset] offset = offset+12;
    }
    [n,last] if (n && last!=1000) { [] return 0; }
    [offset] while (offset<164) {
        [load32,p,offset] if (load32(p,offset)) { [] return 0; }
        [offset] offset = offset+4;
    }
    [] return 1;
}

// RMP1 + 4 * 41 little-endian words in one defaults object. Reading a
// damaged preference must leave previously loaded favorites intact.
unverified proc rampLoadBank(defaults) uses [msg1,ns,classOf,msg,load32,rampSlotValid,rampBank] {
    [msg1,defaults,ns] var data = msg1(defaults,"objectForKey:",ns("KritaCL.Ramps.v1"));
    [data,msg1,classOf,msg] if (!data || !msg1(data,"isKindOfClass:",classOf("NSData")) ||
        msg(data,"length")!=660) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [p,load32] if (!p || load32(p,0)!=827346258) { [] return 0; }
    [] var i = 0;
    [] var occupied = 0;
    [i] while (i<4) {
        [rampSlotValid,p,i] if (!rampSlotValid(p+4+164*i)) { [] return 0; }
        [load32,p,i] if (load32(p,4+164*i)) { [] occupied = 1; }
        [i] i = i+1;
    }
    [occupied] if (!occupied) { [] return 0; }
    [] i = 0;
    [i] while (i<164) {
        [rampBank,i,load32,p] rampBank[i] = load32(p,4+4*i);
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc rampSaveBank(defaults) uses [rampStored,msg1,classOf,msg,store32,rampBank,msg2,ns] {
    [defaults] if (!defaults) { [] return 0; }
    [rampStored] if (!rampStored(0) && !rampStored(1) && !rampStored(2) && !rampStored(3)) { [] return 1; }
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",660);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [store32,p] store32(p,0,827346258);
    [] var i = 0;
    [i] while (i<164) {
        [store32,p,i,rampBank] store32(p,4+4*i,rampBank[i]);
        [i] i = i+1;
    }
    [msg2,defaults,data,ns] msg2(defaults,"setObject:forKey:",data,ns("KritaCL.Ramps.v1"));
    [] return 1;
}
