unverified proc checkCloneBrush() uses [cloneClear,newCanvas,cloneAlign,clonePixel,cloneSample,layerPointer,store32,rasterOffset,layerAdd] {
    [cloneClear] cloneClear();
    [newCanvas,cloneAlign,clonePixel,cloneSample] if (!newCanvas(128,96) || cloneAlign(26,32) || clonePixel(26,32) ||
        cloneSample(-1,0,0) || cloneSample(0,128,0)) { [] return 3901; }
    [layerPointer] var src = layerPointer(0);
    [store32,src,rasterOffset] store32(src,rasterOffset(10,20),4281541137);
    [store32,src,rasterOffset] store32(src,rasterOffset(12,21),2147483776);
    [layerAdd,cloneSample,cloneAlign] if (!layerAdd() || !cloneSample(0,10,20) || !cloneAlign(26,32)) { [] return 3902; }
    [clonePixel] if (clonePixel(26,32)!=4281541137 || clonePixel(27,32) || clonePixel(15,32) || clonePixel(26,108)) { [] return 3903; }
    [store32,src,rasterOffset] store32(src,rasterOffset(10,20),0);
    [cloneAlign,clonePixel,cloneSample] if (!cloneAlign(28,33) || clonePixel(28,33)!=2147483776 || clonePixel(26,32)!=4281541137 ||
        cloneSample(3,4,5) || clonePixel(26,32)!=4281541137) { [] return 3904; }
    [cloneSample,clonePixel,cloneAlign] if (!cloneSample(0,10,20) || clonePixel(28,33) || !cloneAlign(4,5) ||
        clonePixel(4,5) || clonePixel(6,6)!=2147483776) { [] return 3905; }
    [cloneClear] cloneClear();
    [clonePixel,cloneAlign] if (clonePixel(6,6) || cloneAlign(5,5)) { [] return 3906; }
    [] return 0;
}
