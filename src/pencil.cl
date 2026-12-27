// Two modular scrambles separate neighboring paper cells. All arithmetic
// fits in 64 bits, even after many strokes. The returned sample is 0..255.
unverified proc pencilNoise(x,y,paperSeed) uses [] {
    [x,y,paperSeed] var n = (23767*x+75773*y+7613*(paperSeed%65521)+947)%16777199;
    [n] n = (n*n+557*n+739)%16777199;
    [n] return (n*n+39989*n+179)%16777199/65536;
}

// Most variation is fixed to the paper. A fine grain and slightly longer
// fibers share the same position on every pass. Only a small part of the
// deposited graphite varies between strokes, never between pointer events.
unverified proc pencilTooth(x,y,stroke,size,grain) uses [pencilNoise] {
    [pencilNoise,x,y] var fine = pencilNoise(x,y,0);
    [pencilNoise,x,y] var fiber = pencilNoise((x+y/2)/3,y/2,193);
    [pencilNoise,x,y,stroke] var deposit = pencilNoise(x,y,stroke+1);
    [fine,fiber,deposit] var relief = 6*fine+2*fiber+deposit-1148;
    // A sharp point compresses the tooth, keeping thin lines continuous.
    [relief,grain,size] return relief*grain*(100-64/size)/90000;
}

// dist is four times squared distance to the swept path. The incoming
// alpha already includes the edge antialiasing and user opacity.
unverified proc pencilAlpha(size,dist,x,y,stroke,alpha,pressure,grain) uses [pencilTooth] {
    [size] var limit = (2*size+1)*(2*size+1);
    [dist,limit,alpha,pressure] if (dist>=limit || !alpha || !pressure) { [] return 0; }
    [pressure,dist,limit] var force = (pressure*(limit-dist)+limit/2)/limit;
    [force] if (!force) { [] return 0; }
    [size,force] var density = force*(144+72/size);
    [grain] if (grain) {
        // At light pressure only paper peaks pick up graphite. Fade the
        // variation to zero with force, keeping every cell monotonic.
        [pencilTooth,x,y,stroke,size,grain] var tooth = pencilTooth(x,y,stroke,size,grain);
        [density,tooth,force] density = density+tooth*(force<64 ? 4*force : 256);
    }
    [density] if (density<=0) { [] return 0; }
    // Leave room for another pass, even on the darkest paper peaks.
    [density] if (density>238*256) { [] density = 238*256; }
    [alpha,density] return (alpha*density+32640)/65280;
}
