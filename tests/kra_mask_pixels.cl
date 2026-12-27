// Build byte streams independently of the KRA writer. One LZF literal
// emits 1,64,128,255. Runs at distance four emit 15*264+132 more bytes.
unverified proc alphaFixture(records) uses [classOf,msg1,ns,msg2,utf,len] {
    [] var header = "VERSION 2\nTILEWIDTH 64\nTILEHEIGHT 64\nPIXELSIZE 1\nDATA ";
    [msg1,classOf,ns,header] var data = msg1(classOf("NSMutableData"),"dataWithData:",msg1(ns(header),"dataUsingEncoding:",4));
    [msg2,data,utf,records,len] msg2(data,"appendBytes:length:",utf(records),len(records));
    [data] return data;
}

unverified proc alphaLzfFixture(data,variant) uses [msg,msg1,store32] {
    [msg,data] var start = msg(data,"length");
    [msg1,data] msg1(data,"increaseLengthBy:",55);
    [msg,data,start] var p = msg(data,"mutableBytes")+start;
    [store32,p] store32(p,0,1+256*3);
    [store32,p] store32(p,2,1+64*256+128*65536+255*16777216);
    [] var j = 0;
    [j] while (j<16) {
        [store32,p,j] store32(p,6+j*3,224+(j==15 ? 123 : 255)*256+3*65536);
        [j] j = j+1;
    }
    [variant] if (variant==1) { [store32,p] store32(p,0,2); }
    [variant] if (variant==2) { [store32,p] store32(p,0,0); }
    [variant] if (variant==3) { [store32,p] store32(p,1,32); }
    [variant] if (variant==4) { [store32,p] store32(p,51,224+124*256+3*65536); }
    [variant] if (variant==5) { [store32,p] store32(p,51,224+122*256+3*65536); }
    [msg1,data,start,variant] msg1(data,"setLength:",start+(variant==6 ? 53 : variant==7 ? 55 : 54));
    [data] return data;
}

// Raw byte i is i % 256. Each row therefore starts 64 higher.
unverified proc alphaRawFixture(data) uses [msg,msg1,store32] {
    [msg,data] var start = msg(data,"length");
    [msg1,data] msg1(data,"increaseLengthBy:",4097);
    [msg,data,start] var p = msg(data,"mutableBytes")+start;
    [] var i = 0;
    [i] while (i<4096) {
        [store32,p,i] store32(p,1+i,50462976+i%256*16843009);
        [i] i = i+4;
    }
    [data] return data;
}

unverified proc alphaInvalidFixtures(dst) uses [alphaFixture,alphaLzfFixture,kraMaskPixels,store32,load32,msg,msg1,classOf,ns] {
    // Failure even in a fully off-canvas tile must not change any pixels.
    [store32,dst] store32(dst,0,4294967295);
    [] var i = 1;
    [i] while (i<=7) {
        [alphaLzfFixture,alphaFixture,i] var broken = alphaLzfFixture(alphaFixture("1\n64,0,LZF,54\n"),i);
        [kraMaskPixels,broken,dst,load32] if (kraMaskPixels(broken,0,0,0,dst,4,1) ||
            load32(dst,0)!=4294967295) { [i] return 1820+i; }
        [i] i = i+1;
    }
    [alphaLzfFixture,alphaFixture] var duplicate = alphaLzfFixture(alphaFixture("2\n0,0,LZF,54\n"),0);
    [msg1,duplicate,ns] msg1(duplicate,"appendData:",msg1(ns("0,0,LZF,54\n"),"dataUsingEncoding:",4));
    [alphaLzfFixture,duplicate] alphaLzfFixture(duplicate,0);
    [kraMaskPixels,duplicate,dst,load32] if (kraMaskPixels(duplicate,0,0,0,dst,4,1) ||
        load32(dst,0)!=4294967295) { [] return 1828; }
    [kraMaskPixels,alphaLzfFixture,alphaFixture,dst] if (
        kraMaskPixels(alphaLzfFixture(alphaFixture("1\n1,0,LZF,54\n"),0),0,0,0,dst,4,1) ||
        kraMaskPixels(alphaLzfFixture(alphaFixture("1\n0,-4160,LZF,54\n"),0),0,0,0,dst,4,1) ||
        kraMaskPixels(alphaLzfFixture(alphaFixture("1\n0,0,RAW,54\n"),0),0,0,0,dst,4,1) ||
        kraMaskPixels(alphaLzfFixture(alphaFixture("2\n0,0,LZF,54\n"),0),0,0,0,dst,4,1)) { [] return 1829; }
    [alphaFixture] var empty = alphaFixture("0\n");
    [kraMaskPixels,empty,dst,msg,msg1,classOf] if (
        kraMaskPixels(empty,msg(classOf("NSData"),"data"),0,0,dst,4,1) ||
        kraMaskPixels(empty,msg1(classOf("NSMutableData"),"dataWithLength:",2),0,0,dst,4,1) ||
        kraMaskPixels(msg(classOf("NSData"),"data"),0,0,0,dst,4,1)) { [] return 1830; }
    [msg1,ns] var colorDevice = msg1(ns("VERSION 2\nTILEWIDTH 64\nTILEHEIGHT 64\nPIXELSIZE 4\nDATA 0\n"),"dataUsingEncoding:",4);
    [kraMaskPixels,colorDevice,dst,empty] if (kraMaskPixels(colorDevice,0,0,0,dst,4,1) ||
        kraMaskPixels(empty,0,0,0,dst,0,1) || kraMaskPixels(empty,0,0,0,dst,4096,4096) ||
        kraMaskPixels(empty,0,4097,0,dst,1,1) || kraMaskPixels(empty,0,0,-4097,dst,1,1)) { [] return 1831; }
    [load32,dst] return load32(dst,0)==4294967295 ? 0 : 1832;
}

unverified proc testKraMaskPixels() uses [msg,msg1,classOf,store32,load32,alphaFixture,kraMaskPixels,abiCall,symbol,alphaLzfFixture,alphaRawFixture,ns,alphaInvalidFixtures] {
    [msg1,classOf] var pixels = msg1(classOf("NSMutableData"),"dataWithLength:",284);
    [msg,pixels] var dst = msg(pixels,"mutableBytes");
    [alphaFixture] var empty = alphaFixture("0\n");
    [msg1,classOf] var defaults = msg1(classOf("NSMutableData"),"dataWithLength:",1);
    [msg,defaults] var fallback = msg(defaults,"mutableBytes");
    [dst,fallback] if (!dst || !fallback) { [] return 1801; }
    [store32,dst] store32(dst,0,4294967295);
    [kraMaskPixels,empty,dst,load32] if (!kraMaskPixels(empty,0,0,0,dst,1,1) ||
        load32(dst,0)!=4294967040) { [] return 1802; }
    [abiCall,symbol,fallback] abiCall(symbol("memset"),fallback,255,1,0,0,0,0);
    [kraMaskPixels,empty,defaults,dst,load32] if (!kraMaskPixels(empty,defaults,0,0,dst,2,2) ||
        load32(dst,0)!=4294967295) { [] return 1803; }

    // Unsorted, translated neighboring tiles followed by a sparse margin.
    [abiCall,symbol,fallback] abiCall(symbol("memset"),fallback,77,1,0,0,0,0);
    [alphaRawFixture,alphaFixture] var data = alphaRawFixture(alphaFixture("2\n0,0,LZF,4097\n"));
    [msg1,data,ns] msg1(data,"appendData:",msg1(ns("-64,0,LZF,54\n"),"dataUsingEncoding:",4));
    [alphaLzfFixture,data] alphaLzfFixture(data,0);
    [store32,dst] store32(dst,280,123456789);
    [kraMaskPixels,data,defaults,dst] if (!kraMaskPixels(data,defaults,2,-1,dst,70,4)) { [] return 1804; }
    [] var i = 0;
    [i] while (i<280) {
        [i] var x = i%70;
        [x,i] var expected = x==0 ? 128 : x==1 ? 255 : x>=66 ? 77 : ((i/70+1)*64+x-2)%256;
        [load32,dst,i,expected] if (load32(dst,i)%256!=expected) { [] return 1805; }
        [i] i = i+1;
    }
    [load32,dst] if (load32(dst,280)!=123456789) { [] return 1806; }
    [alphaRawFixture,alphaFixture] data = alphaRawFixture(alphaFixture("1\n0,-64,LZF,4097\n"));
    [kraMaskPixels,data,dst,load32] if (!kraMaskPixels(data,0,-63,65,dst,1,4) ||
        load32(dst,0)!=63*256+127*65536+191*16777216) { [] return 1807; }
    [alphaLzfFixture,alphaFixture] data = alphaLzfFixture(alphaFixture("1\n4096,-4096,LZF,54\n"),0);
    [kraMaskPixels,data,dst,load32] if (!kraMaskPixels(data,0,-4096,4096,dst,4,1) ||
        load32(dst,0)!=1+64*256+128*65536+255*16777216) { [] return 1808; }
    [alphaInvalidFixtures,dst] return alphaInvalidFixtures(dst);
}
