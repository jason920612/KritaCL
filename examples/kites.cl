// Carp in the Wind. A single painted fish flies twice. The lower one
// has its own gradient map, but every scale comes from the red streamer.
// The sun and clouds are a linked, transparent PNG. Sky, mist and lake
// are three editable fills. Coordinates use the 1152 x 768 Beacon grid.
unverified proc kiteSky() uses [beaconGlow,disk,beaconShape,line] {
    [beaconGlow] beaconGlow(989,217,198,16768916,10);
    [disk] disk(989,217,113,16768144);
    [disk] disk(989,217,109,16773045);
    [disk] disk(989,217,103,16775906);
    [beaconShape] beaconShape(16773582,"719 250 C782 234 833 249 888 233 C892 223 909 217 924 220 C936 191 969 199 970 217 C984 209 1000 215 1005 229 C1053 238 1108 219 1152 216 1152 244 989 245 863 258");
    [beaconShape] beaconShape(16764321,"748 251 1014 233 1057 236 991 242 881 252 934 251 831 262");
    [beaconShape] beaconShape(16773839,"1002 268 C1053 260 1078 269 1112 247 1152 242 1152 266");
    [beaconShape] beaconShape(16774882,"0 109 50 106 C67 103 90 91 102 98 C126 49 189 72 195 90 C214 73 255 84 263 97 397 101 271 108 290 109 120 113 0 122");
    [beaconShape] beaconShape(16764817,"0 122 222 106 327 111 59 122");
    [beaconShape] beaconShape(16775392,"0 363 C24 361 61 353 77 353 C99 311 145 320 167 339 C191 300 257 315 263 346 C324 353 403 327 486 336 434 346 524 351 104 380 0 377");
    [beaconShape] beaconShape(16764311,"0 376 266 355 333 355 240 366 489 353 486 359 0 393");
    [beaconShape] beaconShape(16774106,"376 69 447 60 C455 48 472 46 484 52 C495 23 537 33 537 51 C549 40 568 44 574 52 683 52 560 63");
    [line] line(0,130,201,124,2,16774349);
    [line] line(307,84,406,81,2,16774349);
    [line] line(822,272,976,262,3,16775389);
    [line] line(1033,181,1152,175,4,16775389);
    [line] line(11,401,398,375,3,16772028);
    [line] line(995,300,1126,291,2,16772028);
    [beaconShape] beaconShape(1790824,"501 74 C511 72 517 72 525 80 C533 66 549 63 557 65 C541 67 532 76 526 85 519 80");
    [beaconShape] beaconShape(1790824,"442 93 C450 90 459 90 463 96 C468 90 478 86 482 87 C474 90 468 94 464 100");
    [beaconShape] beaconShape(1790824,"607 27 622 30 636 22 623 34");
    [] return 1;
}
unverified proc kiteHills() uses [beaconShape,beaconRand,beaconPine] {
    [beaconShape] beaconShape(8492977,"0 528 117 466 187 482 320 461 423 508 537 477 593 502 764 454 828 465 1060 411 1152 455 1152 646 0 646");
    [beaconShape] beaconShape(6388640,"223 628 C439 594 675 538 775 448 791 448 800 446 821 447 841 445 C922 518 1039 557 1152 578 1152 644 223 644");
    [beaconShape] beaconShape(14522784,"818 453 841 445 C922 518 1039 557 1152 578 1152 615 987 561 1044 589 911 530 963 567 853 499 879 534");
    [beaconShape] beaconShape(10859969,"412 603 690 509 653 535 726 500 665 546 782 470 695 550 734 533 649 586 607 589 646 554 536 596 604 557");
    [beaconShape] beaconShape(16772559,"635 528 C684 507 747 473 775 448 791 448 800 446 821 447 841 445 C873 477 936 508 972 522 919 506 943 524 871 489 894 522 842 482 855 502 814 469 819 489 799 476 748 526 777 485 704 530 732 504 671 527 720 495");
    [beaconShape] beaconShape(14933986,"635 528 C684 507 747 473 775 448 792 453 829 449 782 459 753 487 790 465 754 502 777 485 704 530 732 504 671 527 720 495");
    [beaconShape] beaconShape(16703931,"748 537 889 514 1152 504 1152 509 938 521 1044 522 820 538");
    [beaconShape] beaconShape(5335441,"0 468 61 479 147 493 279 542 351 530 429 562 538 586 634 563 707 566 831 518 876 523 949 503 1027 518 1152 465 1152 647 0 647");
    [beaconShape] beaconShape(3364470,"0 557 186 529 315 565 397 564 566 607 643 596 761 578 802 566 856 573 900 562 994 571 1152 523 1152 647 0 647");
    [beaconShape] beaconShape(2114399,"0 517 143 562 226 602 329 614 419 637 706 636 756 617 929 611 1023 594 1152 538 1152 654 0 654");
    [] var i = 0;
    [i] while (i<170) {
        [beaconRand] var x = beaconRand(1152);
        [x] var y = x<350 ? 538+x*3/10 : x<905 ? 649 : 643-(x-905)*3/10;
        [beaconPine,x,y,beaconRand] beaconPine(x,y,12+beaconRand(23),2114399);
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc kiteShore() uses [beaconRand,beaconAlpha,rect,beaconShape,line,beaconPine,disk] {
    [] var i = 0;
    [i] while (i<440) {
        [beaconRand] var x = beaconRand(1152);
        [beaconRand] var y = 635+beaconRand(133);
        [beaconAlpha,beaconRand] beaconAlpha(80+beaconRand(145));
        [rect,x,y,beaconRand,i] rect(x,y,4+beaconRand(59),1+beaconRand(2),i%3 ? 9095878 : 2451846);
        [i] if (i<170) {
            [y] var span = 38+(y-635);
            [rect,beaconRand,span,y,i] rect(965+beaconRand(2*span)-span,y,8+beaconRand(52),1+beaconRand(3),i%3 ? 16770720 : 16775643);
        }
        [i] i = i+1;
    }
    [beaconAlpha] beaconAlpha(256);
    [beaconShape] beaconShape(1588052,"557 684 643 684 628 691 573 691");
    [beaconShape] beaconShape(16774094,"606 679 604 619 C601 642 587 664 574 678");
    [beaconShape] beaconShape(15562323,"609 679 608 632 632 677");
    [line] line(606,619,608,685,2,1654100);
    [line] line(582,696,632,696,2,16766860);
    [line] line(608,702,619,702,1,16773564);
    [beaconShape] beaconShape(1193547,"0 592 80 606 74 618 214 672 203 679 290 707 275 714 365 743 441 768 0 768");
    [beaconShape] beaconShape(2119274,"0 651 72 660 56 670 125 691 224 705 176 714 314 746 324 768 0 768");
    [beaconShape] beaconShape(1191748,"1152 699 1089 718 1016 753 948 768 1152 768");
    [] i = 0;
    [i] while (i<39) {
        [i] var left = i%2;
        [left,beaconRand] var px = left ? beaconRand(286) : 1037+beaconRand(115);
        [left,px] var py = left ? 634+px*2/5 : 745-(px-1050)/3;
        [beaconPine,px,py,left,beaconRand] beaconPine(px,py,(left ? 81-px/5 : 54)+beaconRand(42),1193547);
        [i] i = i+1;
    }
    [line] line(140,60,140,789,17,1124928);
    [line] line(140,60,140,789,11,8207673);
    [line] line(144,60,144,789,3,16766609);
    [rect] rect(126,56,28,10,2241866);
    [rect] rect(126,56,28,4,16764007);
    [disk] disk(140,39,19,12870451);
    [disk] disk(141,36,17,16760657);
    [disk] disk(146,31,9,16772510);
    [disk] disk(149,28,5,16775631);
    [line] line(142,179,246,126,3,1585737);
    [line] line(142,179,246,285,3,1585737);
    [line] line(142,418,311,363,3,1585737);
    [line] line(142,418,311,522,3,1585737);
    [] i = 0;
    [i] while (i<2) {
        [i] var cy = 179+i*239;
        [rect,cy] rect(125,cy-11,30,22,1453381);
        [rect,cy] rect(125,cy-9,30,6,15490617);
        [rect,cy] rect(125,cy+5,30,3,16764792);
        [disk,cy] disk(151,cy,7,16773830);
        [disk,cy] disk(151,cy,4,11420721);
        [i] i = i+1;
    }
    [beaconShape] beaconShape(13514024,"149 71 C212 38 259 87 346 32 C303 78 207 59 149 81");
    [beaconShape] beaconShape(16759880,"149 82 C201 50 248 99 337 75 C272 109 218 73 149 87");
    [beaconShape] beaconShape(1263203,"149 77 C190 59 279 75 304 22 C293 81 208 64 149 82");
    [] return 1;
}

// Each half-drop column is positioned on the curved spine. Smaller
// scales toward the fork of the tail give the impression of taper.
unverified proc kiteScales() uses [disk] {
    [] var col = 0;
    [col] while (col<15) {
        [col] var x = 783-19*col-col*col/2;
        [col] var mid = col<4 ? 141+(4-col)*(4-col)/2 : col<11 ? 143+10*(col-4) : 211;
        [col] var r = 13+col;
        [] var row = 0;
        [row,col] while (row<5-col%2) {
            [mid,row,col,r] var y = mid+(row*2-4+col%2)*(r+1)*5/10;
            [col,row] var c = (col+row*2)%7;
            [disk,x,y,r] disk(x,y,r,16366420);
            [disk,x,y,r,c] disk(x-1,y,r-2,c==3 || c==4 ? 1454921 : c==5 ? 15685165 : 12067118);
            [disk,x,y,r,c] disk(x-5,y,r-6,c==3 || c==4 ? 3563642 : c==5 ? 16750657 : 15945000);
            [disk,x,y,r,c] disk(x-7,y,r-8,c==3 || c==4 ? 1060427 : c==5 ? 16608813 : 13837348);
            [disk,x,r,y] disk(x+r/3,y,r/7,16769178);
            [row] row = row+1;
        }
        [col] col = col+1;
    }
    [] return 1;
}
unverified proc kiteFish() uses [beaconShape,kiteScales,disk] {
    // Split tail, dorsal fin and a long lower pennant.
    [beaconShape] beaconShape(11018029,"764 106 C843 102 888 150 1004 65 C979 110 955 144 911 165 C928 194 975 219 1010 227 C908 260 861 197 768 191");
    [beaconShape] beaconShape(16336933,"765 109 C869 117 887 154 1004 65 C953 133 907 152 865 156 C933 163 925 205 1010 227 C919 236 864 180 768 180");
    [beaconShape] beaconShape(16760387,"791 122 C900 147 904 141 986 86 C938 134 875 160 790 137");
    [beaconShape] beaconShape(16768637,"792 165 C902 161 918 228 1008 227 C926 241 909 191 792 174");
    [beaconShape] beaconShape(16776154,"797 145 870 150 C930 147 964 117 974 108 C928 155 899 155 851 157 802 157");
    [beaconShape] beaconShape(1454923,"794 154 C876 147 927 202 965 216 C891 201 887 170 794 167");
    [beaconShape] beaconShape(12459308,"365 130 C512 130 554 26 703 61 C625 61 617 105 607 124 398 170");
    [beaconShape] beaconShape(16409382,"392 131 C489 130 558 42 692 60 C586 60 546 130 525 146");
    [beaconShape] beaconShape(16762958,"424 126 C516 113 576 52 657 60 C570 67 565 109 424 138");
    [beaconShape] beaconShape(10232112,"458 276 C523 275 588 316 678 251 C595 277 547 231 501 222");
    [beaconShape] beaconShape(15948071,"466 269 C569 249 559 312 677 251 C591 292 556 237 518 236");
    [beaconShape] beaconShape(16764508,"486 267 C601 268 577 300 678 251 C605 296 562 261 499 258");
    // Silk outline, trailing bands and rows of gilded scales.
    [beaconShape] beaconShape(11016497,"245 118 C358 88 386 145 501 112 C655 65 691 68 826 114 815 194 C710 156 678 208 525 271 C427 310 343 321 247 286");
    [beaconShape] beaconShape(16010021,"245 118 C358 88 386 145 501 112 C655 65 691 68 826 114 814 184 C692 147 561 301 395 300 245 278");
    [beaconShape] beaconShape(16760897,"280 125 C402 109 389 155 535 111 C678 60 735 97 828 119 824 130 C693 77 653 80 528 132 383 177");
    [beaconShape] beaconShape(16768375,"312 278 C502 325 674 133 818 178 819 186 C662 149 516 348 312 285");
    [kiteScales] kiteScales();
    [beaconShape] beaconShape(1322823,"785 102 C812 133 796 169 788 189 827 195 C846 172 851 131 828 114");
    [beaconShape] beaconShape(16764239,"791 104 C819 135 806 171 794 190 801 191 C817 168 825 137 800 106");
    [beaconShape] beaconShape(16772523,"816 110 C836 139 831 177 816 193 822 194 C842 169 845 147 824 112");
    // Gill crescent, eyes and rolled mouth.
    [beaconShape] beaconShape(1716296,"248 120 C318 99 393 120 417 124 C504 149 494 258 423 295 C371 317 292 302 243 286");
    [beaconShape] beaconShape(16760387,"248 120 C304 100 377 116 403 120 C496 149 464 271 390 303 C347 310 267 297 241 284");
    [beaconShape] beaconShape(13115688,"247 120 C320 97 402 110 429 152 C465 217 410 291 370 305 C302 307 272 295 241 284");
    [beaconShape] beaconShape(16733488,"247 120 C327 94 415 111 432 171 C428 199 411 232 378 251 C343 274 290 266 244 249");
    [beaconShape] beaconShape(16773308,"243 153 C328 106 399 122 419 184 C411 253 301 250 244 265");
    [beaconShape] beaconShape(15677734,"241 204 C284 192 312 253 389 232 C325 276 297 223 241 244");
    [beaconShape] beaconShape(16758072,"239 250 C295 210 339 294 401 238 C345 310 308 238 240 263");
    [beaconShape] beaconShape(1256772,"244 273 C282 249 331 308 384 266 C345 308 296 269 244 287");
    [disk] disk(332,187,62,13181990);
    [disk] disk(332,187,56,16764240);
    [disk] disk(332,187,50,1256259);
    [disk] disk(332,187,43,16775381);
    [disk] disk(329,186,33,15571760);
    [disk] disk(324,184,28,1123133);
    [disk] disk(313,171,10,16776945);
    [disk] disk(333,183,4,16776945);
    [disk] disk(276,147,6,16760398);
    [disk] disk(280,222,5,16776690);
    [disk] disk(292,230,3,16776690);
    [beaconShape] beaconShape(1388617,"242 117 264 114 C285 167 280 244 258 291 235 286 C220 226 221 162 242 117");
    [beaconShape] beaconShape(16758575,"236 119 257 114 C273 166 273 241 251 291 233 286 C217 242 222 168 236 119");
    [beaconShape] beaconShape(16774333,"236 119 248 114 C233 172 229 220 240 288 233 286 C217 242 222 168 236 119");
    // Flared side fin.
    [beaconShape] beaconShape(10166323,"400 246 C476 180 506 242 572 170 C556 235 478 297 400 246");
    [beaconShape] beaconShape(16760128,"396 244 C466 186 499 245 572 170 C546 236 462 271 396 244");
    [beaconShape] beaconShape(15545895,"404 241 C452 208 514 246 562 187 C521 248 462 222 404 241");
    [beaconShape] beaconShape(15682084,"407 245 C470 235 501 257 561 191 C526 241 478 263 407 245");
    [] return 1;
}

unverified proc kiteURL(path) uses [msg,classOf,msg1,ns] {
    [msg,classOf] var cwd = msg(msg(classOf("NSFileManager"),"defaultManager"),"currentDirectoryPath");
    [msg1,classOf,cwd,ns,path] return msg1(classOf("NSURL"),"fileURLWithPath:",msg1(cwd,"stringByAppendingPathComponent:",ns(path)));
}
unverified proc kitePNG(p,url) uses [snapshot,savePNG,releaseImage] {
    [snapshot,p] var image = snapshot(p,1152,768);
    [image] if (!image) { [] return 0; }
    [savePNG,image,url] var ok = savePNG(image,url);
    [releaseImage,image] releaseImage(image);
    [ok] return ok;
}
unverified proc kiteArt(index,name) uses [memAlloc,docBytes,surface,newBitmap,memFree,abiCall,gfx,kiteSky,kiteHills,kiteShore,kiteFish,kiteURL,kitePNG,sourceReplace,layerAdd,layerImport,installLayerName,ns] {
    [memAlloc,docBytes] var ptr = memAlloc(docBytes());
    [ptr] if (!ptr) { [] return 0; }
    [surface,newBitmap,ptr] surface[0] = newBitmap(ptr,1152,768);
    [surface] if (!surface[0]) { [memFree,ptr] memFree(ptr); [] return 0; }
    [surface] surface[1] = 768;
    [abiCall,gfx,surface] abiCall(gfx[15],surface[0],1,0,0,0,0,0);
    [index] if (index==2) { [kiteSky] kiteSky(); }
    [index] if (index==3) { [kiteHills] kiteHills(); }
    [index] if (index==5) { [kiteShore] kiteShore(); }
    [index] if (index==6) { [kiteFish] kiteFish(); }
    [abiCall,gfx,surface] abiCall(gfx[2],surface[0],0,0,0,0,0,0);
    [surface] surface[0] = 0;
    [kiteURL] var url = kiteURL("build/clouds.png");
    [index,kitePNG,ptr,url,sourceReplace,layerAdd,layerImport] var ok = index==2 ? kitePNG(ptr,url) && sourceReplace(-1,url)==1 : layerAdd() && layerImport(ptr);
    [memFree,ptr] memFree(ptr);
    [ok,installLayerName,index,ns,name] return ok && installLayerName(index,ns(name));
}
unverified proc kiteFill(index,spec,title) uses [sourceFill,memFree,layerSelect,layerDelete,layerActive,installLayerName,ns] {
    [spec,sourceFill] var ok = spec && sourceFill(-1,spec);
    [memFree,spec] memFree(spec);
    [ok] if (!ok) { [] return 0; }
    [index,layerSelect,layerDelete] if (!index && (!layerSelect(0) || !layerDelete())) { [] return 0; }
    [layerActive,index,installLayerName,ns,title] return layerActive()==index && installLayerName(index,ns(title));
}
unverified proc kiteBuild() uses [beaconSeed,fillNew,fillAxis,kiteFill,fillColor,fillPattern,kiteArt,fillBox,cloneLayerAdd,installLayerName,ns,memAlloc,store64,matteEffectCommit,layerSlot,memFree,docTiles,layerTile] {
    [beaconSeed] beaconSeed[0] = 596;
    [fillNew] var sky = fillNew(2,1474216,16770478);
    [fillAxis,sky,kiteFill] if (!fillAxis(sky,0,0,0,524) || !kiteFill(0,sky,"晨空 · Sky")) { [] return 4; }
    [fillNew] var dots = fillNew(3,16775646,16777215);
    [fillColor,dots,fillPattern,kiteFill] if (!fillColor(dots,0,16775390,14) || !fillColor(dots,1,16777215,0) ||
        !fillPattern(dots,2,0,0,7,7,25,27) || !kiteFill(1,dots,"網點 · Dots")) { [] return 5; }
    [kiteArt] if (!kiteArt(2,"日出 · Sunrise")) { [] return 6; }
    [kiteArt] if (!kiteArt(3,"遠山 · Summit")) { [] return 7; }
    [fillNew] var sea = fillNew(1,4427168,0);
    [fillBox,sea,kiteFill] if (!fillBox(sea,0,635,1152,133) || !kiteFill(4,sea,"湖水 · Lake")) { [] return 8; }
    [kiteArt] if (!kiteArt(5,"湖畔 · Shore") || !kiteArt(6,"朱鯉 · Scarlet")) { [] return 9; }
    [cloneLayerAdd,installLayerName,ns] if (!cloneLayerAdd(6,65,237,0) || !installLayerName(7,ns("青鯉 · Indigo"))) { [] return 10; }
    [memAlloc] var spec = memAlloc(96);
    [spec] if (!spec) { [] return 11; }
    [store64,spec] store64(spec,1);
    [store64,spec] store64(spec+8,8);
    [store64,spec] store64(spec+16,4930);
    [store64,spec] store64(spec+24,10878955);
    [store64,spec] store64(spec+80,100);
    [matteEffectCommit,layerSlot,spec,ns] var ok = matteEffectCommit(layerSlot(7),-1,spec,ns("青瓷 · Celadon"),1);
    [memFree,spec] memFree(spec);
    [ok] if (!ok) { [] return 12; }
    [docTiles] var t = docTiles();
    [t] while (t) {
        [t] t = t-1;
        [layerTile,t] layerTile(t);
    }
    [] return 0;
}
unverified proc kitesExample() uses [cocoaInit,msg,classOf,graphicsInit,paintInit,controlInit,createCanvas,kiteBuild,kiteURL,msg2,paper,docBytes,kitePNG,saveORA,loadORA,layerCount,layerActive,cloneLayerSource,matteCount,layerSlot,abiCall,symbol,layerSelect,sourceReload,sourceReplace,paintUndo,linkedTrusted,sourceSpec,put] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1340,816);
    [createCanvas] if (!createCanvas(1152,768,1)) { [] return 3; }
    [kiteBuild] var error = kiteBuild();
    [error] if (error) { [error] return error; }
    [kiteURL] var ora = kiteURL("build/kites.ora");
    [msg2,classOf,paper,docBytes] var merged = msg2(classOf("NSData"),"dataWithBytes:length:",paper[0],docBytes());
    [kitePNG,paper,kiteURL,saveORA,ora] if (!kitePNG(paper[0],kiteURL("build/kites.png")) || !saveORA(ora)) { [] return 13; }
    [createCanvas,loadORA,ora,layerCount,layerActive,cloneLayerSource,matteCount,layerSlot,abiCall,symbol,paper,msg,merged,docBytes] if (!createCanvas(4,4,1) || !loadORA(ora) || layerCount()!=8 || layerActive()!=7 ||
        cloneLayerSource(7)!=6 || matteCount(layerSlot(7))!=1 ||
        abiCall(symbol("memcmp"),paper[0],msg(merged,"bytes"),docBytes(),0,0,0,0)) { [] return 14; }
    [layerSelect,sourceReload,sourceReplace,kiteURL,abiCall,symbol,paper,msg,merged,docBytes,paintUndo,linkedTrusted,sourceSpec,layerSlot] if (!layerSelect(2) || sourceReload(2)!= -7 || sourceReplace(2,kiteURL("build/clouds.png"))!=1 ||
        abiCall(symbol("memcmp"),paper[0],msg(merged,"bytes"),docBytes(),0,0,0,0) ||
        !paintUndo() || linkedTrusted(sourceSpec(layerSlot(2),2))) { [] return 15; }
    [msg,pool] msg(pool,"drain");
    [put] put("Carp in the Wind, eight layers, relink and pixel comparison OK\n");
    [] return 0;
}
