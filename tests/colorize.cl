// Synthetic line-art silhouette, parted hair and two enclosed eyes.
// The left eye receives a seed. The right eye intentionally has none.
// A three-pixel gap in the hair opens onto the exterior.
unverified proc colorizeFixture(src,hints,mode) uses [store32] {
    [] var i = 0;
    [i] while (i<3072) {
        [i] var x = i%64;
        [i] var y = i/64;
        [x,y] var sides = (x==8 || x==55) && y>=4 && y<=43;
        [x,y] var hair = x>=8 && x<=55 && ((y==4 && (x<26 || x>28)) || y==18 || y==43);
        [x,y] var eye = ((x>=16 && x<=26) || (x>=37 && x<=47)) &&
            (y==25 || y==32 || ((x==16 || x==26 || x==37 || x==47) && y>=25 && y<=32));
        [sides,hair,eye] var line = sides || hair || eye;
        [mode] var paper = mode==1 ? 4294967295 : 0;
        [mode] var ink = mode==2 ? 4294967295 : mode==1 ? 4294967040 : 4278190080;
        [mode] var soft = mode==2 ? 2155905152 : mode==1 ? 4294967167 : 2147483648;
        [y,x] var aa = y==18 && x>12 && x<48;
        [store32,src,i,aa,soft,line,ink,paper] store32(src,i*4,aa ? soft : line ? ink : paper);
        [y,x] var hint = y==8 && x>=25 && x<=29 ? 4280618496 :
            y==38 && x>=25 && x<=29 ? 4294967295 : x==20 && y==28 ? 4278190080 : 0;
        [store32,hints,i,hint] store32(hints,i*4,hint);
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc colorizePortrait(block,mode) uses [colorizeFixture,copyMem,colorizeRaster,load32,abiCall,symbol,store32] {
    [block] var hints = block+12288;
    [hints] var dst = hints+12288;
    [dst] var old = dst+12288;
    [colorizeFixture,block,hints,mode] colorizeFixture(block,hints,mode);
    [copyMem,old,block] copyMem(old,block,24576);
    [] var hair = 4280618496;
    [colorizeRaster,block,hints,dst,load32,hair] if (!colorizeRaster(block,hints,dst,64,48,96,0) || load32(dst,0)!=hair ||
        !colorizeRaster(block,hints,dst,64,48,96,2) || load32(dst,0)!=hair) { [] return 11; }
    [colorizeRaster,block,hints,dst] if (!colorizeRaster(block,hints,dst,64,48,96,3)) { [] return 12; }
    [abiCall,symbol,block,old] if (abiCall(symbol("memcmp"),block,old,24576,0,0,0,0)) { [] return 13; }
    [] var i = 0;
    [i] while (i<3072) {
        [i] var x = i%64;
        [i] var y = i/64;
        [load32,dst,i] var pixel = load32(dst,4*i);
        [x,y] if (x<8 || x>55 || y<4 || y>43) {
            [pixel] if (pixel) { [] return 14; }
        }
        [x,y,pixel,hair] if (x>8 && x<55 && y>4 && y<18 && pixel!=hair) { [] return 15; }
        [x,y,pixel] if (x>16 && x<26 && y>25 && y<32 && pixel!=4278190080) { [] return 16; }
        [x,y,pixel] if (x>37 && x<47 && y>25 && y<32 && pixel) { [] return 17; }
        [x,y,pixel] if (x>8 && x<55 && y>34 && y<43 && pixel!=4294967295) { [] return 18; }
        [i] i = i+1;
    }
    // Half-covered separator has an opaque underpaint and no white halo.
    [load32,dst,hair] if (load32(dst,(18*64+30)*4)<4278190080 || load32(dst,(4*64+27)*4)!=hair) { [] return 19; }
    [store32,hints] store32(hints,0,1);
    [colorizeRaster,block,hints,dst,load32,hair] if (!colorizeRaster(block,hints,dst,64,48,96,3) || load32(dst,0) ||
        load32(dst,(17*64+32)*4)!=hair) { [] return 20; }
    // A stroke in a passage protects it from automatic repair.
    [store32,hints] store32(hints,0,0);
    [store32,hints,hair] store32(hints,(4*64+27)*4,hair);
    [colorizeRaster,block,hints,dst,load32,hair] if (!colorizeRaster(block,hints,dst,64,48,96,3) || load32(dst,0)!=hair) { [] return 21; }
    [] return 0;
}
unverified proc colorizeSeparation(block) uses [abiCall,symbol,store32,colorizeRaster,load32] {
    [block] var hints = block+4096;
    [hints] var dst = hints+4096;
    [abiCall,symbol,block] abiCall(symbol("memset"),block,0,12288,0,0,0,0);
    [store32,hints] store32(hints,4,4278190081);
    [store32,hints] store32(hints,12,4278190082);
    [store32,hints] store32(hints,24,1);
    [colorizeRaster,block,hints,dst,load32] if (!colorizeRaster(block,hints,dst,9,1,96,0) || load32(dst,0)!=4278190081 ||
        load32(dst,8)!=4278190081 || load32(dst,12)!=4278190082 ||
        load32(dst,16)!=4278190082 || load32(dst,20) || load32(dst,32)) { [] return 31; }
    [colorizeRaster,block,hints,dst,load32] if (!colorizeRaster(block,hints,dst,1,9,96,32) || load32(dst,16)!=4278190082 ||
        load32(dst,20) || load32(dst,32)) { [] return 32; }
    [store32,hints] store32(hints,0,4278190080);
    [colorizeRaster,block,hints,dst,load32] if (!colorizeRaster(block,hints,dst,1,1,255,32) || load32(dst,0)!=4278190080) { [] return 33; }
    [store32,hints] store32(hints,0,0);
    [colorizeRaster,block,hints,dst,load32] if (!colorizeRaster(block,hints,dst,1,1,1,0) || load32(dst,0)) { [] return 34; }
    [abiCall,symbol,hints] abiCall(symbol("memset"),hints,0,4096,0,0,0,0);
    // Oblique, single-pixel antialiased line. Two missing pixels.
    [] var i = 0;
    [i] while (i<23) {
        [i] if (i!=10 && i!=11) { [store32,block,i] store32(block,4*24*i,128*16777216); }
        [i] i = i+1;
    }
    [store32,hints] store32(hints,80,4280130227);
    [colorizeRaster,block,hints,dst,load32] if (!colorizeRaster(block,hints,dst,23,23,128,2) || load32(dst,4*23*21) ||
        !colorizeRaster(block,hints,dst,23,23,129,2) || load32(dst,4*23*21)!=4280130227 ||
        !colorizeRaster(block,hints,dst,23,23,128,1) || load32(dst,4*23*21)!=4280130227) { [] return 35; }
    // A 1:2 slope with a three-pixel break cannot close through
    // axis-aligned gap repair alone.
    [abiCall,symbol,block] abiCall(symbol("memset"),block,0,8192,0,0,0,0);
    [] i = 0;
    [i] while (i<23) {
        [i] if (i<9 || i>11) { [store32,block,i] store32(block,4*((5+i/2)*23+i),4278190080); }
        [i] i = i+1;
    }
    [store32,hints] store32(hints,0,4280130227);
    [colorizeRaster,block,hints,dst,load32] if (!colorizeRaster(block,hints,dst,23,23,96,2) || load32(dst,4*23*21)!=4280130227 ||
        !colorizeRaster(block,hints,dst,23,23,96,3) || load32(dst,4*23*21)) { [] return 37; }
    // Enqueue an entire plane with independent hint colors.
    [] i = 0;
    [i] while (i<1024) {
        [store32,block,i] store32(block,4*i,0);
        [store32,hints,i] store32(hints,4*i,4278190080+i);
        [i] i = i+1;
    }
    [colorizeRaster,block,hints,dst,abiCall,symbol] if (!colorizeRaster(block,hints,dst,32,32,1,32) ||
        abiCall(symbol("memcmp"),hints,dst,4096,0,0,0,0)) { [] return 36; }
    [] return 0;
}
unverified proc colorizeSafety(block) uses [store32,colorizeRaster,load32,colorizeWithQueue] {
    [block] var hints = block+4096;
    [hints] var dst = hints+4096;
    [store32,dst] store32(dst,0,12345);
    [colorizeRaster,block,hints,dst] if (colorizeRaster(block,hints,dst,7681,1,120,0) || colorizeRaster(block,hints,dst,7680,7680,120,0) ||
        colorizeRaster(block,hints,dst,0,1,120,0) || colorizeRaster(0,hints,dst,1,1,120,0) ||
        colorizeRaster(block,hints,dst,1,1,0,0) || colorizeRaster(block,hints,dst,1,1,256,0) ||
        colorizeRaster(block,hints,dst,1,1,120,-1) || colorizeRaster(block,hints,dst,1,1,120,33) ||
        colorizeRaster(block,hints,block+4,2,2,120,0) || colorizeRaster(block,hints,hints-4,2,2,120,0)) { [] return 41; }
    [colorizeWithQueue,block,hints,dst] if (colorizeWithQueue(block,hints,dst,2,2,120,0,dst+4) ||
        colorizeWithQueue(block,hints,dst,2,2,120,0,hints-8)) { [] return 43; }
    [store32,hints] store32(hints,0,2);
    [colorizeRaster,block,hints,dst,load32] if (colorizeRaster(block,hints,dst,2,2,120,0) || load32(dst,0)!=12345) { [] return 42; }
    [] return 0;
}
// Independent nearest-seed reference for blank planes. The first hint
// in scan order owns an equal-distance pixel. Also stress small canvases
// and line fragments against output guards and exact seed ownership.
unverified proc colorizeReference(block) uses [store32,load32,colorizeWithQueue] {
    [block] var hints = block+2048;
    [hints] var dst = hints+2052;
    [] var step = 1;
    [] var rng = 91937;
    [step] while (step<=128) {
        [step] var w = step%19+1;
        [step] var h = step%17+1;
        [w,h] var bytes = w*h*4;
        [store32,dst] store32(dst,-4,314159);
        [store32,dst,bytes] store32(dst,bytes,271828);
        [] var i = 0;
        [i,bytes] while (i<bytes) {
            [rng] rng = (rng*16807)%2147483647;
            [step,rng] var ink = step>64 && rng%13<5;
            [store32,block,i,ink] store32(block,i,ink ? 4278190080 : 0);
            [store32,hints,i,rng] store32(hints,i,rng%11 ? 0 : rng%3 ? 4278190080+rng%16777216 : 1);
            [i] i = i+4;
        }
        [block,hints,dst,w,h,step,load32,bytes,colorizeWithQueue] if (!colorizeWithQueue(block,hints,dst,w,h,96,step%33,step%2 ? block+8192 : 0) ||
            load32(dst,-4)!=314159 || load32(dst,bytes)!=271828) { [] return 51; }
        [] i = 0;
        [i,bytes] while (i<bytes) {
            [load32,dst,i] var actual = load32(dst,i);
            [actual] if (actual && actual<4278190080) { [] return 52; }
            [load32,hints,i] var expected = load32(hints,i);
            [step] if (step<=64) {
                [] var j = 0;
                [] var best = 1000;
                [j,bytes] while (j<bytes) {
                    [load32,hints,j] if (load32(hints,j)) {
                        [i,w,j] var dx = i/4%w-j/4%w;
                        [i,w,j] var dy = i/4/w-j/4/w;
                        [dx,dy] var dist = (dx<0 ? -dx : dx)+(dy<0 ? -dy : dy);
                        [dist,best] if (dist<best) {
                            [dist] best = dist;
                            [load32,hints,j] expected = load32(hints,j);
                        }
                    }
                    [j] j = j+4;
                }
            }
            [step,expected,load32,block,i,actual] if ((step<=64 || (expected && !load32(block,i))) && actual!=(expected==1 ? 0 : expected)) { [] return 53; }
            [i] i = i+4;
        }
        [step] step = step+1;
    }
    [] return 0;
}
unverified proc testColorize() uses [nativeInit,memAlloc,colorizePortrait,colorizeSeparation,colorizeSafety,memFree,put,num,colorizeReference] {
    [nativeInit] if (!nativeInit()) { [] return 1; }
    [memAlloc] var block = memAlloc(61440);
    [block] if (!block) { [] return 2; }
    [] var mode = 0;
    [] var error = 0;
    [mode,error] while (mode<3 && !error) {
        [colorizePortrait,block,mode] error = colorizePortrait(block,mode);
        [mode] mode = mode+1;
    }
    [error] if (!error) { [colorizeSeparation,block] error = colorizeSeparation(block); }
    [error] if (!error) { [colorizeSafety,block] error = colorizeSafety(block); }
    [error] if (!error) { [colorizeReference,block] error = colorizeReference(block); }
    [memFree,block] memFree(block);
    [error] if (error) {
        [put] put("Failed mode ");
        [num,mode] num(mode);
        [put] put(" case ");
        [num,error] num(error);
        [put] put("\n");
    } else { [put] put("Broken hair, enclosed eyes, colored and white ink, alpha and paper, close colors, transparency, corners, validation and 128 reference cases OK\n"); }
    [error] return error;
}

unverified proc main() uses [testColorize,testColorizeBrush,testDraft] {
    [testColorize] var status = testColorize();
    [status] if (!status) { [testColorizeBrush] status = testColorizeBrush(); }
    [status] if (!status) { [testDraft] status = testDraft(); }
    [status] return status;
}
