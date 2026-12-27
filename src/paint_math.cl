// Coordinates are integer pixel centres in a top-to-bottom 1200 x 800 raster.
// A four-byte access at the last pixel must end exactly at the byte limit.
intent RasterOffset(x:0..1199,y:0..799) -> 0..3839996 {
    uses [];
    ensures result==(y*1200+x)*4 && result+4<=3840000;
}
fn rasterOffset implements RasterOffset {
    return [x,y] = (y*1200+x)*4;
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
