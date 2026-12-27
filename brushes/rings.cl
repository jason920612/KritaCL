intent BrushTip(x:-100..100,y:-100..100) -> 0..255 {
    uses [];
    ensures result==(x*x+y*y<9400 && (x*x+y*y)/700%3==0 ? 255 : 0);
}
fn brushTip implements BrushTip {
    return [x,y] = x*x+y*y<9400 && (x*x+y*y)/700%3==0 ? 255 : 0;
}
