// Integer Q16 inverse sampling, including half-pixel centers and the
// perspective horizon. Exercise the per-axis limits without allocating
// the corresponding canvas.
unverified proc geoDefaults(p) uses [store64] {
    [] var i = 0;
    [i] while (i<8) {
        [store64,p,i] store64(p+8*i,i==2 || i==3 ? 100 : 0);
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc geoAt(p,w,h,x,y,u,v) uses [matteProject] {
    [matteProject,p,w,h,x,y] var got = matteProject(p,w,h,x,y);
    [got,u,v] return got>0 && got%536870912-65536==u && got/536870912-65536==v;
}
unverified proc geoKnown(p) uses [geoDefaults,matteProjectValid,geoAt,matteProject,store64] {
    [geoDefaults,p] geoDefaults(p);
    [matteProjectValid,p,geoAt] if (!matteProjectValid(p) || matteProjectValid(0) ||
        !geoAt(p,1,1,0,0,0,0) || !geoAt(p,7680,4320,7679,4319,7679*65536,4319*65536) ||
        !geoAt(p,4320,7680,4319,7679,4319*65536,7679*65536)) { [] return 10; }
    [matteProject,p] if (matteProject(p,7681,1,0,0) || matteProject(p,1,0,0,0) ||
        matteProject(p,3,9,-1,0) || matteProject(p,9,3,4,3) || matteProject(0,4,3,2,1)) { [] return 11; }
    [store64,p] store64(p,7);
    [store64,p] store64(p+8,-3);
    [geoAt,p,matteProject] if (!geoAt(p,101,99,15,13,8*65536,16*65536) || matteProject(p,101,99,6,7)) { [] return 12; }
    [geoDefaults,p] geoDefaults(p);
    [store64,p] store64(p+16,200);
    [store64,p] store64(p+24,50);
    [geoAt,p] if (!geoAt(p,101,101,56,52,53*65536,54*65536)) { [] return 13; }
    [store64,p] store64(p+16,75);
    [geoAt,p] if (!geoAt(p,4,3,0,1,-32768,65536) || !geoAt(p,4,3,3,1,229376,65536)) { [] return 14; }
    [geoDefaults,p] geoDefaults(p);
    [store64,p] store64(p+32,90);
    [geoAt,p] if (!geoAt(p,101,101,50,57,57*65536,50*65536) || !geoAt(p,8,8,0,0,0,7*65536)) { [] return 15; }
    [store64,p] store64(p+32,-90);
    [geoAt,p] if (!geoAt(p,8,8,0,0,7*65536,0)) { [] return 16; }
    [geoDefaults,p] geoDefaults(p);
    [store64,p] store64(p+40,50);
    [geoAt,p] if (!geoAt(p,101,101,55,60,50*65536,60*65536)) { [] return 17; }
    [geoDefaults,p] geoDefaults(p);
    [store64,p] store64(p+48,50);
    [geoAt,p] if (!geoAt(p,101,101,60,55,4004178,3640489)) { [] return 18; }
    [store64,p] store64(p,-15);
    [matteProject,p] if (matteProject(p,15,17,7,8) || matteProject(p,15,17,8,8)) { [] return 19; }
    [geoDefaults,p] geoDefaults(p);
    [store64,p] store64(p+56,-25);
    [geoAt,p] if (!geoAt(p,101,101,60,40,3966293,2587307)) { [] return 20; }
    [store64,p] store64(p+48,56);
    [matteProjectValid,p,matteProject] if (matteProjectValid(p) || matteProject(p,3,3,1,1)) { [] return 21; }
    [] var j = 0;
    [j] while (j<8) {
        [geoDefaults,p] geoDefaults(p);
        [store64,p,j] store64(p+8*j,-9223372036854775808);
        [matteProjectValid,p,matteProject] if (matteProjectValid(p) || matteProject(p,16,16,0,0)) { [] return 22; }
        [store64,p,j] store64(p+8*j,9223372036854775807);
        [matteProjectValid,p,matteProject] if (matteProjectValid(p) || matteProject(p,16,16,0,0)) { [] return 23; }
        [j] j = j+1;
    }
    [geoDefaults,p] geoDefaults(p);
    [store64,p] store64(p+16,0);
    [matteProjectValid,p] if (matteProjectValid(p)) { [] return 24; }
    [geoDefaults,p] geoDefaults(p);
    [store64,p] store64(p,4);
    [store64,p] store64(p+8,-2);
    [store64,p] store64(p+16,150);
    [store64,p] store64(p+24,200);
    [store64,p] store64(p+32,90);
    [store64,p] store64(p+40,50);
    [geoAt,p] if (!geoAt(p,101,101,48,63,58*65536,53*65536)) { [] return 27; }
    [geoDefaults,p] geoDefaults(p);
    [store64,p] store64(p+32,180);
    [geoAt,p] if (!geoAt(p,7680,4320,0,0,7679*65536,4319*65536)) { [] return 28; }
    [store64,p] store64(p+32,360);
    [geoAt,p] if (!geoAt(p,7680,4320,0,4319,0,4319*65536)) { [] return 29; }
    [store64,p] store64(p+48,40);
    [store64,p] store64(p+56,-40);
    [geoAt,p] if (!geoAt(p,7679,7679,3839,3839,3839*65536,3839*65536)) { [] return 30; }
    [] return 0;
}
unverified proc geoExtremes(p) uses [store64,matteProjectValid,matteProject] {
    [] var n = 0;
    [n] while (n<4096) {
        [n] var w = n%2 ? 1 : 7680;
        [n] var h = n/2%2 ? 1 : 7680;
        [store64,p,n] store64(p,n/4%2 ? 15360 : -15360);
        [store64,p,n] store64(p+8,n/8%2 ? 15360 : -15360);
        [store64,p,n] store64(p+16,n/16%2 ? 10 : 1600);
        [store64,p,n] store64(p+24,n/32%2 ? 10 : 1600);
        [store64,p,n] store64(p+32,n/64%2 ? 45 : -360);
        [store64,p,n] store64(p+40,n/128%2 ? 200 : -200);
        [store64,p,n] store64(p+48,n/256%2 ? 0 : n/512%2 ? 80 : -80);
        [store64,p,n] store64(p+56,n/256%2 ? (n/512%2 ? 80 : -80) : 0);
        [matteProjectValid,p] if (!matteProjectValid(p)) { [] return 25; }
        [matteProject,p,w,h,n] var got = matteProject(p,w,h,n/1024%2 ? w-1 : 0,n/2048%2 ? h-1 : 0);
        [got,w,h] if (got<0 || got%536870912>=(w+1)*65536 || got/536870912>=(h+1)*65536) { [] return 26; }
        [n] n = n+1;
    }
    [] return 0;
}
unverified proc testMatteGeometry() uses [memAlloc,geoKnown,geoExtremes,memFree,put,num] {
    [memAlloc] var p = memAlloc(64);
    [p] if (!p) { [] return 2; }
    [geoKnown,p] var status = geoKnown(p);
    [status] if (!status) { [geoExtremes,p] status = geoExtremes(p); }
    [memFree,p] memFree(p);
    [status] if (!status) { [put] put("Transform inverse geometry, taps, horizon and 4096 extremes OK\n"); }
    else { [put] put("Geometry failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}
