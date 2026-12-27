// Decoding 2*R-alpha and 2*G-alpha introduces at most one unit of
// rounding error on each signed axis. Z is B with at most half a unit
// of error. Thus the decoded vector length differs by at most 1.5.
unverified proc checkNormalUnit(pixel,alpha) uses [] {
    [pixel] var r = pixel/65536%256;
    [pixel] var g = pixel/256%256;
    [pixel] var z = pixel%256;
    [pixel,alpha,r,g,z] if (pixel/16777216!=alpha || r>alpha || g>alpha || z>alpha) { [] return 0; }
    [r,alpha] var x = 2*r-alpha;
    [g,alpha] var y = 2*g-alpha;
    [x,y,z,alpha] var error = x*x+y*y+z*z-alpha*alpha;
    [error,alpha] return error>= -3*alpha-3 && error<=3*alpha+3;
}

unverified proc checkNormalBrush() uses [normalInk,normalMix,checkNormalUnit] {
    // A horizontal normal has B=0 in every direction. An upright
    // normal has B=255, including under both reflections.
    [normalInk] var right = normalInk(0,0,0);
    [normalInk] var up = normalInk(270,0,0);
    [normalInk] var flat = normalInk(31,90,0);
    [normalInk,right,up,flat] if (right!=4294934528 || normalInk(90,0,0)!=4286578688 ||
        normalInk(180,0,0)!=4278222848 || up!=4286643968 || flat!=4286611711) { [] return 3950; }
    [normalInk,right,up,flat] if (normalInk(-810,0,0)!=up || normalInk(720,-1,0)!=right ||
        normalInk(230,91,3)!=flat || normalInk(45,0,0)!=4292486400) { [] return 3951; }
    // At 45° elevation B=180. Mirroring changes only the requested axes.
    [normalInk] if (normalInk(45,45,0)!=4290724020 || normalInk(45,45,1)!=4282400948 ||
        normalInk(45,45,2)!=4290756532 || normalInk(45,45,3)!=4282433460 ||
        normalInk(0,30,0)%256!=128 || normalInk(0,60,0)%256!=221) { [] return 3952; }
    // Hidden RGB never contributes to a new surface. Alpha lock leaves
    // its original bytes untouched, even with full brush coverage.
    [normalMix,right,up] if (normalMix(8421504,right,64,0)!=1077944320 || normalMix(8421504,right,255,1)!=8421504 ||
        normalMix(0,up,255,0)!=up || normalMix(right,up,0,0)!=right || normalMix(right,0,255,0)!=right) { [] return 3953; }
    // Orthogonal normals at half coverage must be renormalized. A
    // semitransparent base carries less weight unless alpha is locked.
    [] var half = 2155888640;
    [normalMix,right,up,half] if (normalMix(right,up,128,0)!=4292467200 || normalMix(half,up,128,0)!=3230381568 ||
        normalMix(half,up,128,1)!=2154654976 || normalMix(half,up,255,1)!=2151710720) { [] return 3954; }
    [normalMix,right,flat,half] if (normalMix(right,flat,128,0)!=4292444341 ||
        normalMix(half,flat,128,0)!=3230359724 || normalMix(half,flat,128,1)!=2154643547) { [] return 3957; }
    // Equal and opposite contributions resolve to a flat normal.
    [normalMix] if (normalMix(2863289600,4278222848,102,0)!=3429263052) { [] return 3955; }
    [] var elevation = 0;
    [] var previous = 0;
    [elevation] while (elevation<=90) {
        [normalInk,elevation] var depth = normalInk(0,elevation,0)%256;
        [depth,previous] if (depth<previous) { [] return 3958; }
        [depth] previous = depth;
        [] var i = 0;
        [i] while (i<1440) {
            [normalInk,i,elevation] var ink = normalInk(i/4,elevation,i%4);
            [i,elevation] var t = (i*17+elevation)%256;
            [checkNormalUnit,ink,depth,normalMix,t,right,half] if (ink%256!=depth || !checkNormalUnit(ink,255) ||
                !checkNormalUnit(normalMix(right,ink,t,0),255) || !checkNormalUnit(normalMix(0,ink,t,0),t) ||
                !checkNormalUnit(normalMix(half,ink,t,1),128) ||
                !checkNormalUnit(normalMix(half,ink,t,0),(128*(255-t)+255*t+127)/255)) { [] return 3956; }
            [i] i = i+1;
        }
        [elevation] elevation = elevation+1;
    }
    [] return 0;
}
