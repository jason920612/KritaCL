// Premultiplied colors must stay between zero and their pixel's alpha.
intent FilterBound(v:-255..510,alpha:0..255) -> 0..255 {
    uses [];
    ensures result==(v<0 ? 0 : v>alpha ? alpha : v) && result<=alpha;
}
fn filterBound implements FilterBound {
    return [v,alpha] = v<0 ? 0 : v>alpha ? alpha : v;
}

intent FilterLuma(r:0..255,g:0..255,b:0..255) -> 0..255 {
    uses [];
    ensures result==(77*r+150*g+29*b+128)/256;
}
fn filterLuma implements FilterLuma {
    return [r,g,b] = (77*r+150*g+29*b+128)/256;
}

// Each channel has twelve bits. The separable 1-2-1 kernel has total
// weight 16, so even a fully white neighborhood only reaches 4080 in
// each lane, without any carry into the neighboring one.
intent BlurLanes<i64>(pixel:0..4294967295) -> 0..17527745802495 {
    uses [];
    ensures result==pixel%256+pixel/256%256*4096+
        pixel/65536%256*16777216+pixel/16777216*68719476736;
}
fn blurLanes implements BlurLanes {
    return [pixel] = pixel%256+pixel/256%256*4096+
        pixel/65536%256*16777216+pixel/16777216*68719476736;
}

// Outside the selected rectangle, the inverse transform samples
// transparent black and must not attempt a memory read.
intent TransformIndex(x:-7680..15359,y:-7680..15359,
    left:0..7679,top:0..7679,right:0..7679,bottom:0..7679,width:1..7680) -> -1..33177599 {
    uses [];
    requires left<=right && top<=bottom && right<width &&
        (x<left || x>right || y<top || y>bottom || width*y+x<=33177599);
    ensures result==(x<left || x>right || y<top || y>bottom ? -1 : width*y+x);
}
fn transformIndex implements TransformIndex {
    return [x,y,left,right,top,bottom,width] =
        x<left || x>right || y<top || y>bottom ? -1 : width*y+x;
}
