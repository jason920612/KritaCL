// Pixel coordinates address a tightly packed raster. The maximum plane
// allocation holds 33,177,600 pixels even when a side is 7680 pixels.
intent RasterOffset(x:0..7679,y:0..7679,width:1..7680) -> 0..132710396 {
    uses [];
    requires x<width && y*width+x<=33177599;
    ensures result==(y*width+x)*4 && result+4<=132710400;
}
fn canvasOffset implements RasterOffset {
    return [x,y,width] = (y*width+x)*4;
}

// Clamp a canvas-space position well outside the raster before squaring.
// Even the worst-case cross product squared still fits signed 64 bits.
intent BrushCoord(v:-2147483648..2147483647) -> -8192..8192 {
    uses [];
    ensures result==(v< -8192 ? -8192 : v>8192 ? 8192 : v);
}
fn brushCoord implements BrushCoord {
    return [v] = v< -8192 ? -8192 : v>8192 ? 8192 : v;
}

// Interpolate with round-to-nearest. A single stroke uses its original
// background even when many of its segments hit the same pixel.
intent BrushChannel(base:0..255,ink:0..255,alpha:0..255) -> 0..255 {
    uses [];
    requires base*(255-alpha)+ink*alpha<=65025;
    ensures result==(base*(255-alpha)+ink*alpha+127)/255;
}
fn brushChannel implements BrushChannel {
    return [base,ink,alpha] = (base*(255-alpha)+ink*alpha+127)/255;
}

// Fade over a one-pixel band between (r-0.5)^2 and (r+0.5)^2.
// tail = 4*((r+0.5)^2 - distance^2). Interior pixels saturate.
intent BrushCoverage(radius:1..100,tail:0..40401,opacity:0..100) -> 0..255 {
    uses [];
    ensures result==(((tail*255+4*radius)/(8*radius)>=255 ? 255 : (tail*255+4*radius)/(8*radius))*opacity+50)/100;
}
fn brushCoverage implements BrushCoverage {
    let coverage [tail,radius] = (tail*255+4*radius)/(8*radius)>=255 ? 255 : (tail*255+4*radius)/(8*radius);
    return [coverage,opacity] = (coverage*opacity+50)/100;
}

// Dense 64 px tiles. The document extent bounds the number of columns
// and the last partially occupied tile in each direction.
intent BrushTile(x:0..7679,y:0..7679,columns:1..120) -> 0..8447 {
    uses [];
    requires x/64<columns && y/64*columns+x/64<=8447;
    ensures result==y/64*columns+x/64;
}
fn canvasTile implements BrushTile {
    return [x,y,columns] = y/64*columns+x/64;
}

intent TileEnd(start:0..7679,limit:1..7680) -> 0..7680 {
    uses [];
    requires start<limit;
    ensures result==(start+64>limit ? limit : start+64);
}
fn tileEnd implements TileEnd {
    return [start,limit] = start+64>limit ? limit : start+64;
}

// Source channels are premultiplied. Keep full precision until the final
// division so a layer opacity change does not destroy faint edge details.
intent CompositeChannel(bg:0..255,fg:0..255,alpha:1..255,pct:1..100) -> 0..255 {
    uses [];
    requires fg<=alpha && fg*(255*pct)+bg*(25500-alpha*pct)<=6502500;
    ensures result==(fg*(255*pct)+bg*(25500-alpha*pct)+12750)/25500;
}
fn compositeChannel implements CompositeChannel {
    return [bg,fg,alpha,pct] = (fg*(255*pct)+bg*(25500-alpha*pct)+12750)/25500;
}

// A mouse is always at full pressure. Keep a one-pixel radius for very
// light tablet contact and round before interpolating along the segment.
intent TabletRadius(radius:1..100,pressure:0..256) -> 1..100 {
    uses [];
    ensures result==1+((radius-1)*pressure+128)/256;
}
fn tabletRadius implements TabletRadius {
    return [radius,pressure] = 1+((radius-1)*pressure+128)/256;
}

// Low-pass pen jitter but cap the lag to eight canvas pixels per axis.
intent BrushSmooth(previous:-8192..8192,requested:-8192..8192) -> -8192..8192 {
    uses [];
    ensures result==(requested>previous+16 ? requested-8 :
        previous>requested+16 ? requested+8 : (previous+requested)/2);
}
fn brushSmooth implements BrushSmooth {
    return [previous,requested] = requested>previous+16 ? requested-8 :
        previous>requested+16 ? requested+8 : (previous+requested)/2;
}

// White-paper fast path using straight color for modes 0 normal, 1 multiply,
// 2 screen, 3 overlay, 4 darken and 5 lighten. Other modes and transparent
// paper use the shared premultiplied blend products in layers.cl.
intent BlendColor(base:0..255,ink:0..255,mode:0..5) -> 0..255 {
    uses [];
    ensures result==(mode==0 ? ink :
        mode==1 ? (base*ink+127)/255 :
        mode==2 ? 255-((255-base)*(255-ink)+127)/255 :
        mode==3 ? (base<128 ? (2*base*ink+127)/255 : 255-(2*(255-base)*(255-ink)+127)/255) :
        mode==4 ? (ink<base ? ink : base) : (ink>base ? ink : base));
}
fn blendColor implements BlendColor {
    return [mode,base,ink] = mode==0 ? ink :
        mode==1 ? (base*ink+127)/255 :
        mode==2 ? 255-((255-base)*(255-ink)+127)/255 :
        mode==3 ? (base<128 ? (2*base*ink+127)/255 : 255-(2*(255-base)*(255-ink)+127)/255) :
        mode==4 ? (ink<base ? ink : base) : (ink>base ? ink : base);
}

// One airbrush pulse fills part of the outstanding coverage (in Q16).
// Per-stroke alpha ranges from 0 to 255. Even at maximum pressure and
// flow, the pulse can only move the pixel toward its opacity limit.
intent SprayDeposit(remaining:0..16711680,weight:0..25600) -> 0..6553600 {
    uses [];
    ensures result==(remaining/65536*weight+(remaining%65536*weight+32768)/65536<remaining ?
        remaining/65536*weight+(remaining%65536*weight+32768)/65536 : remaining) && result<=remaining;
}
fn sprayDeposit implements SprayDeposit {
    let dose [remaining,weight] = remaining/65536*weight+(remaining%65536*weight+32768)/65536;
    return [dose,remaining] = dose<remaining ? dose : remaining;
}

// Union and intersection are idempotent for partially covered pixels.
// Subtraction saturates at zero and a double inverse is lossless.
intent MaskCombine(old:0..255,incoming:0..255,operation:1..4) -> 0..255 {
    uses [];
    ensures result==(operation==1 ? (old>incoming ? old : incoming) :
        operation==2 ? (old>incoming ? old-incoming : 0) :
        operation==3 ? (old<incoming ? old : incoming) : 255-old);
}
fn maskCombine implements MaskCombine {
    return [old,incoming,operation] = operation==1 ? (old>incoming ? old : incoming) :
        operation==2 ? (old>incoming ? old-incoming : 0) :
        operation==3 ? (old<incoming ? old : incoming) : 255-old;
}

// The wand compares every component with the initial sample, including
// both endpoints of the tolerance interval.
intent WandChannel(value:0..255,seed:0..255,tolerance:0..255) -> 0..1 {
    uses [];
    ensures result==(value-seed<=tolerance && seed-value<=tolerance ? 1 : 0);
}
fn wandChannel implements WandChannel {
    return [value,seed,tolerance] = value-seed<=tolerance && seed-value<=tolerance ? 1 : 0;
}

// Rec.709 luminance with coefficients summing to 256. Premultiplied
// samples also account for erased coverage without a division by alpha.
intent MaskLuma(red:0..255,green:0..255,blue:0..255) -> 0..255 {
    uses [];
    ensures result==(54*red+183*green+19*blue+128)/256;
}
fn maskLuma implements MaskLuma {
    return [red,green,blue] = (54*red+183*green+19*blue+128)/256;
}
