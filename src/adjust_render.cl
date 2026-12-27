// Filter leaves transform the accumulated premultiplied color of their
// immediate parent. Alpha stays fixed, even when a filter has a non-normal
// blend mode. Both the 8-bit and 16-bit compositors use the same math.
unverified proc toneChannel(c,y,a,gain,contrast,chroma) uses [] {
    // Saturate about the luma, apply gain, contrast about 50%, then clip.
    // The identity transform leaves every bit (including dim colors) intact.
    [c,y,chroma] var sat = y*100+(c-y)*chroma;
    [sat,gain,contrast,a] var value = sat*gain*contrast+a*(100-contrast)*5000;
    [value,a] return value<=0 ? 0 : value>=a*1000000 ? a : (value+500000)/1000000;
}

unverified proc adjustLimit(c,a) uses [] {
    [c,a] return c>a ? a : c;
}
unverified proc adjustLevels(c,a,steps) uses [] {
    [c,a,steps] var level = (c*steps+a/2)/a;
    [level,a,steps] return (level*a+steps/2)/steps;
}

// The two colors have the same alpha. blendProduct returns the product
// a² * B(old/a,new/a). Retain this precision up to the interpolation
// with the original. Even 65535² * (100 * 65535 * 255) fits in i64.
unverified proc adjustMix(old,ink,a,mode,weight,scale) uses [blendProduct] {
    [mode] if (!mode) {
        [ink,old,weight,scale] return (old*(scale-weight)+ink*weight+scale/2)/scale;
    }
    [blendProduct,old,ink,a,mode] var overlap = blendProduct(old,ink,a,a,mode,ink*a,old*a);
    [old,a,scale,weight,overlap] return (old*a*(scale-weight)+overlap*weight+a*scale/2)/(a*scale);
}

// Pack three color lanes in 48 bits. Leave the top lane empty to avoid
// negative values when reading either 8-bit or 16-bit alpha.
// A negative source reads the filter directly from immutable mask
// parameters. The tone and mixing rules are shared at both precisions.
unverified proc adjustRGB(p,r,g,b,a,weight,scale) uses [toneChannel,adjustLimit,adjustLevels,adjustMix,slotFilter,slotFirst,slotSecond,slotThird,slotMode,load64] {
    [a] if (!a) { [] return 0; }
    [p,slotFilter,load64] var kind = p<0 ? load64(-p+8) : slotFilter(p);
    [kind,weight] if (!kind || !weight) { [r,g,b] return r*4294967296+g*65536+b; }
    [p,slotFirst,load64] var first = p<0 ? load64(-p+16) : slotFirst(p);
    [p,slotSecond,load64] var second = p<0 ? load64(-p+24) : slotSecond(p);
    [p,slotThird,load64] var third = p<0 ? load64(-p+32) : slotThird(p);
    [] var red = 0;
    [] var green = 0;
    [] var blue = 0;
    [kind] if (kind==1) {
        [r,g,b] var y = (2126*r+7152*g+722*b+5000)/10000;
        [toneChannel,r,y,a,first,second,third] red = toneChannel(r,y,a,first,second,third);
        [toneChannel,g,y,a,first,second,third] green = toneChannel(g,y,a,first,second,third);
        [toneChannel,b,y,a,first,second,third] blue = toneChannel(b,y,a,first,second,third);
    }
    [kind] if (kind==2) {
        [a,r] red = a-r;
        [a,g] green = a-g;
        [a,b] blue = a-b;
    }
    [kind] if (kind==3 || kind==6 || kind==8) {
        // Keep the fractional luma for the cutoff and duotone. Rounding
        // first would turn a pure red pixel at alpha 1 into pure black.
        [r,g,b] var gray = 77*r+150*g+29*b;
        [kind] if (kind==8) {
            [a,gray] var dark = 256*a-gray;
            [dark,gray,first,second] red = (dark*(first/65536)+gray*(second/65536)+32640)/65280;
            [dark,gray,first,second] green = (dark*(first/256%256)+gray*(second/256%256)+32640)/65280;
            [dark,gray,first,second] blue = (dark*(first%256)+gray*(second%256)+32640)/65280;
        } else {
            [kind,gray,first,a] red = kind==3 ? (gray+128)/256 : gray*255>=first*256*a ? a : 0;
            [red] green = red;
            [red] blue = red;
        }
    }
    [kind] if (kind==4) {
        [adjustLimit,r,g,b,a] red = adjustLimit((393*r+769*g+189*b+500)/1000,a);
        [adjustLimit,r,g,b,a] green = adjustLimit((349*r+686*g+168*b+500)/1000,a);
        [adjustLimit,r,g,b,a] blue = adjustLimit((272*r+534*g+131*b+500)/1000,a);
    }
    [kind] if (kind==5) {
        [adjustLimit,r,first,a] red = adjustLimit((r*first+50)/100,a);
        [adjustLimit,g,second,a] green = adjustLimit((g*second+50)/100,a);
        [adjustLimit,b,third,a] blue = adjustLimit((b*third+50)/100,a);
    }
    [kind] if (kind==7) {
        [adjustLevels,r,a,first] red = adjustLevels(r,a,first-1);
        [adjustLevels,g,a,first] green = adjustLevels(g,a,first-1);
        [adjustLevels,b,a,first] blue = adjustLevels(b,a,first-1);
    }
    [p,slotMode,load64] var mode = p<0 ? load64(-p+72) : slotMode(p);
    [mode,weight,scale] if (mode || weight!=scale) {
        [adjustMix,r,red,a,mode,weight,scale] red = adjustMix(r,red,a,mode,weight,scale);
        [adjustMix,g,green,a,mode,weight,scale] green = adjustMix(g,green,a,mode,weight,scale);
        [adjustMix,b,blue,a,mode,weight,scale] blue = adjustMix(b,blue,a,mode,weight,scale);
    }
    [red,green,blue] return red*4294967296+green*65536+blue;
}

unverified proc adjustPixel(p,pixel,weight,scale) uses [adjustRGB] {
    [pixel,weight] if (!pixel || !weight) { [pixel] return pixel; }
    [pixel] var a = pixel/16777216;
    [adjustRGB,p,pixel,a,weight,scale] var rgb = adjustRGB(p,pixel/65536%256,pixel/256%256,pixel%256,a,weight,scale);
    [a,rgb] return a*16777216+(rgb/4294967296)*65536+(rgb/65536%65536)*256+rgb%65536;
}

// Screen and cel filters share a single interpolation, without rounding
// the product of coverage and linked alpha to an 8-bit intermediate.
unverified proc adjustSample(p,pixel,pos,pct,link,map) uses [load32,adjustPixel,matteScale] {
    [link,load32,pos] var alpha = link ? load32(link,pos)/16777216 : 255;
    [map,load32,pos,matteScale] var coverage = map<0 ? matteScale(255,-map,pos/4) : map ? load32(map,pos/4)%256 : 255;
    [adjustPixel,p,pixel,pct,alpha,coverage] return adjustPixel(p,pixel,pct*alpha*coverage,6502500);
}
