// No modal windows. Cover the exact placement sent to canvasChange and
// the resolved aspect ratios, including conflicting user input.
unverified proc checkCanvasPanel() uses [canvasPlacement,canvasSizeToken] {
    [] var anchor = 0;
    [anchor] while (anchor<9) {
        // Grow by five columns but trim seven rows. The extra pixel goes
        // to the trailing edge when either dimension is centered.
        [canvasPlacement,anchor] var code = canvasPlacement(7,13,12,6,anchor);
        [anchor] var dx = anchor%3==0 ? 0 : anchor%3==1 ? 2 : 5;
        [anchor] var dy = anchor<3 ? 0 : anchor<6 ? -3 : -7;
        [code,dx,dy] if (code/16384-8192!=dx || code%16384-8192!=dy) { [] return 241; }
        [canvasPlacement,anchor] code = canvasPlacement(12,6,7,13,anchor);
        [code,dx,dy] if (code/16384-8192!=-dx || code%16384-8192!=-dy) { [] return 242; }
        [anchor] anchor = anchor+1;
    }
    [canvasPlacement] if (canvasPlacement(4096,1,1,4096,8)!=(8192-4095)*16384+8192+4095 ||
        canvasPlacement(1,1,1,1,-1) || canvasPlacement(1,1,1,1,9) ||
        canvasPlacement(1,1,4096,1025,4) || canvasPlacement(0,1,1,1,0)) { [] return 243; }
    [canvasSizeToken] if (canvasSizeToken(1200,800,601,800,1)!=601*8192+401 ||
        canvasSizeToken(1200,800,1200,333,1)!=500*8192+333 ||
        canvasSizeToken(1200,800,400,267,1)!=400*8192+267 ||
        canvasSizeToken(1200,800,400,400,1)!=-1 ||
        canvasSizeToken(1200,800,400,400,0)!=400*8192+400) { [] return 244; }
    // Narrow originals must retain at least one pixel. Check the final
    // area, since the unchanged side may still contain its original value.
    [canvasSizeToken] if (canvasSizeToken(4096,1,1,1,1)!=8193 ||
        canvasSizeToken(1,4096,1,1,1)!=8193 ||
        canvasSizeToken(1024,4096,2048,4096,1) ||
        canvasSizeToken(4096,1024,4096,2048,1) ||
        canvasSizeToken(2048,2048,2049,2048,1) ||
        canvasSizeToken(2048,2048,2048,2048,1)!=2048*8192+2048) { [] return 245; }
    [canvasSizeToken] if (canvasSizeToken(1,1,0,1,0) || canvasSizeToken(1,1,10000,7,1) ||
        canvasSizeToken(1,1,4097,2,0) || canvasSizeToken(1,1,4096,1025,0) ||
        canvasSizeToken(1,1,4096,1024,0)!=4096*8192+1024 ||
        canvasSizeToken(1,1,2048,1,1)!=2048*8192+2048) { [] return 246; }
    [] return 0;
}
