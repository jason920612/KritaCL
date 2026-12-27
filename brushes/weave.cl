intent BrushTip(x:-100..100,y:-100..100) -> 0..255 {
    uses [];
    ensures result==(x*x+y*y<9000 ? ((x+y+200)%35<8 ? 255 :
        (x-y+200)%35<8 ? 130 : 0) : 0);
}
fn brushTip implements BrushTip {
    return [x,y] = x*x+y*y<9000 ? ((x+y+200)%35<8 ? 255 :
        (x-y+200)%35<8 ? 130 : 0) : 0;
}
