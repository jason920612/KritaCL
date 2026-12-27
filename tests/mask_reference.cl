// One RGBA8 channel at a time. Apply this step to the current alpha,
// starting with the layer alpha. Do not combine the masks up front.
intent MaskAlphaStep(alpha:0..255,coverage:0..255) -> 0..255 {
    uses [];
    ensures result==(alpha*coverage+127)/255;
}
fn maskAlphaStep implements MaskAlphaStep {
    return [alpha,coverage] = (alpha*coverage+127)/255;
}

// Reproduce the first scanline of each 256 by 64 reference document.
// The first mask in the XML appears above the other one in the docker.
unverified proc maskReference() uses [put,num,maskAlphaStep] {
    [put] put("x,base,ramp,two,reverse,inner,outer,disabled,reopened\n");
    [] var x=0;
    [x] while (x<256) {
        [maskAlphaStep,x] var ramp=maskAlphaStep(203,x);
        [maskAlphaStep,x] var pair=maskAlphaStep(maskAlphaStep(203,127),x);
        [maskAlphaStep,ramp] var reverse=maskAlphaStep(ramp,127);
        [maskAlphaStep,pair] var inner=maskAlphaStep(pair,190);
        [maskAlphaStep,inner] var outer=maskAlphaStep(inner,181);
        [maskAlphaStep,ramp] var disabled=maskAlphaStep(maskAlphaStep(ramp,190),181);
        [num,x] num(x);
        [put] put(",203,");
        [num,ramp] num(ramp);
        [put] put(",");
        [num,pair] num(pair);
        [put] put(",");
        [num,reverse] num(reverse);
        [put] put(",");
        [num,inner] num(inner);
        [put] put(",");
        [num,outer] num(outer);
        [put] put(",");
        [num,disabled] num(disabled);
        [put] put(",");
        [num,outer] num(outer);
        [put] put("\n");
        [x] x=x+1;
    }
    [] return 0;
}
