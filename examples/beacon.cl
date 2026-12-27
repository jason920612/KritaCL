// Last Light, 1152 x 768. The scene is built on transparent editable
// paint layers. The lantern projects a wider fan than the finished view
// so turning off the aperture, cloud or haze mask reveals real artwork.
// The project opens on Beacon. Toggle its Aperture to widen the beam,
// Cloud shadows to fill the dark streaks, or Distance haze on Lantern
// to bring the far left edge into view. Load Moon to paint inside it.
buffer beaconPoint[6];
buffer beaconSeed[1];
unverified proc beaconRand(n) uses [beaconSeed] {
    [beaconSeed] beaconSeed[0] = beaconSeed[0]*48271%2147483647;
    [beaconSeed,n] return beaconSeed[0]%n;
}
unverified proc beaconAlpha(a) uses [cg,qvec] {
    [cg,qvec,a] return cg(21,qvec(a,0,0,0));
}

// Each outline starts with an absolute point, followed by line endpoints
// or a cubic C with two control points and an endpoint. The final edge closes.
unverified proc beaconShape(ink,path) uses [ns,msg,msg1,beaconPoint,abiCurve,gfx,surface,cg,qvec,rgba,abiCall] {
    [ns,path] var text = ns(path);
    [msg,text] var n = msg(text,"length");
    [] var i = 0;
    [] var count = 0;
    [] var cubic = 0;
    [] var first = 1;
    [i,n] while (i<n) {
        [msg1,text,i] var c = msg1(text,"characterAtIndex:",i);
        [c] if (c==67) { [] cubic = 1; }
        [c] if (c>=48 && c<=57) {
            [] var value = 0;
            [c] while (c>=48 && c<=57) {
                [value,c] value = value*10+c-48;
                [i] i = i+1;
                [i,n,msg1,text] c = i<n ? msg1(text,"characterAtIndex:",i) : 32;
            }
            [beaconPoint,count,value] beaconPoint[count] = (count%2 ? 768-value : value)*256;
            [count] count = count+1;
            [count,cubic] if (count==(cubic ? 6 : 2)) {
                [cubic] if (cubic) {
                    [abiCurve,gfx,surface,beaconPoint] abiCurve(gfx[25],surface[0],beaconPoint[0],beaconPoint[1],beaconPoint[2],beaconPoint[3],beaconPoint[4],beaconPoint[5]);
                } else {
                    [cg,first,qvec,beaconPoint] cg(first ? 10 : 11,qvec(beaconPoint[0],beaconPoint[1],0,0));
                }
                [] first = 0;
                [] cubic = 0;
                [] count = 0;
            }
        } else { [i] i = i+1; }
    }
    [cg,rgba,ink] cg(5,rgba(ink));
    [abiCall,gfx,surface] abiCall(gfx[26],surface[0],0,0,0,0,0,0);
    [abiCall,gfx,surface] return abiCall(gfx[27],surface[0],0,0,0,0,0,0);
}
unverified proc beaconGlow(x,y,r,ink,a) uses [beaconAlpha,disk] {
    [] var j = 16;
    [beaconAlpha,a] beaconAlpha(a);
    [j] while (j>0) {
        [disk,x,y,j,r,ink] disk(x,y,j*r/16,ink);
        [j] j = j-1;
    }
    [beaconAlpha] return beaconAlpha(256);
}
unverified proc beaconBand(top,bottom,start,end) uses [rect,brushMix] {
    [top] var y = top;
    [y,bottom] while (y<bottom) {
        [rect,y,brushMix,start,end,top,bottom] rect(0,y,1152,1,brushMix(start,end,(y-top)*255/(bottom-top))%16777216);
        [y] y = y+1;
    }
    [] return 1;
}
unverified proc beaconStar(x,y,r,ink) uses [beaconGlow,line,disk] {
    [beaconGlow,x,y,r,ink] beaconGlow(x,y,r*3,ink,4);
    [line,x,r,y,ink] line(x-r,y,x+r,y,1,ink);
    [line,x,y,r,ink] line(x,y-r-2,x,y+r+2,1,ink);
    [disk,x,y,ink] return disk(x,y,2,ink);
}

unverified proc beaconNight() uses [beaconBand,beaconSeed,beaconRand,beaconAlpha,cg,rgba,vec,beaconStar,beaconShape,beaconGlow,disk] {
    [beaconBand] beaconBand(0,188,1054262,3360636);
    [beaconBand] beaconBand(188,321,3360636,10054040);
    [beaconBand] beaconBand(321,407,10054040,15631228);
    [beaconBand] beaconBand(407,768,15631228,16764801);
    [beaconSeed] beaconSeed[0] = 92843;
    [] var i = 0;
    [i] while (i<640) {
        [beaconRand] var x = beaconRand(1152);
        [beaconRand] var y = beaconRand(307);
        [beaconAlpha,beaconRand,y] beaconAlpha((54+beaconRand(186))*(358-y)/358);
        [i] var d = 1+(i%6==0);
        [cg,rgba,i] cg(5,rgba(i%5 ? 14609141 : 16769448));
        [cg,vec,x,y,d] cg(7,vec(x,768-y,d,d));
        [i] i = i+1;
    }
    [beaconAlpha] beaconAlpha(256);
    [beaconStar] beaconStar(96,124,5,16708556);
    [beaconStar] beaconStar(210,59,3,16762242);
    [beaconStar] beaconStar(556,78,4,16777198);
    [beaconStar] beaconStar(672,155,3,16772300);
    [beaconStar] beaconStar(981,83,5,16772300);
    [beaconStar] beaconStar(1062,217,3,16765839);
    [beaconStar] beaconStar(442,214,3,16763071);
    [beaconAlpha] beaconAlpha(153);
    [beaconShape] beaconShape(16774364,"400 55 225 129 229 126");
    [beaconAlpha] beaconAlpha(256);
    [beaconGlow] beaconGlow(228,127,12,16768664,9);
    [disk] disk(228,127,2,16776157);
    [] return 1;
}

unverified proc beaconMoon() uses [beaconGlow,beaconAlpha,disk,beaconShape] {
    [beaconGlow] beaconGlow(313,295,268,16755816,10);
    [beaconAlpha] beaconAlpha(30);
    [disk] disk(313,295,119,16764301);
    [beaconAlpha] beaconAlpha(256);
    [disk] disk(313,295,103,16773818);
    [beaconShape] beaconShape(16766612,"211 309 C245 356 366 351 415 311 C398 428 228 429 211 309");
    [beaconAlpha] beaconAlpha(145);
    [beaconShape] beaconShape(16686200,"30 345 157 333 204 334 252 328 268 330 332 329 281 337 201 341 145 347");
    [beaconShape] beaconShape(16757638,"290 360 334 356 389 349 433 350 509 344 493 349 400 356 379 361");
    [beaconAlpha] beaconAlpha(255);
    [beaconShape] beaconShape(10511242,"0 282 47 292 73 292 135 313 169 317 99 317 0 308");
    [beaconShape] beaconShape(13529478,"0 306 86 312 105 316 149 316 198 321 122 320 83 316 0 315");
    [beaconShape] beaconShape(14186631,"448 326 530 313 560 314 634 304 723 303 621 315 587 316 514 326");
    [beaconShape] beaconShape(16685181,"526 340 682 325 754 327 665 329 655 333");
    [beaconShape] beaconShape(15699073,"559 365 749 358 734 355 836 344 768 361");
    [beaconShape] beaconShape(8739205,"933 306 1047 272 1089 274 1152 243 1152 290 1052 295");
    [beaconShape] beaconShape(7689096,"1032 263 1110 237 1140 236 1152 228 1152 252 1107 249");
    [beaconAlpha] return beaconAlpha(256);
}

unverified proc beaconSea() uses [beaconShape,beaconBand,beaconSeed,beaconRand,beaconAlpha,line] {
    // The last two capes share only the horizon line.
    [beaconShape] beaconShape(9982586,"0 341 50 342 115 363 143 361 221 388 284 405 328 420 460 426 480 455 0 455");
    [beaconShape] beaconShape(9130875,"331 438 395 417 438 412 521 382 554 378 583 384 619 379 647 370 725 353 753 363 787 351 889 385 889 451");
    [beaconShape] beaconShape(7621238,"0 363 51 367 78 386 122 393 162 409 194 411 237 425 340 443 0 460");
    [beaconShape] beaconShape(6374509,"430 446 502 425 521 425 591 401 629 396 702 388 740 373 844 383 906 358 1047 430 770 461");
    [beaconShape] beaconShape(4208740,"0 380 46 393 65 411 96 420 126 438 206 448 0 455");
    [beaconShape] beaconShape(4735090,"554 453 609 438 650 434 687 420 757 407 796 399 846 435 836 459");
    [beaconBand] beaconBand(445,475,16756095,10904713);
    [beaconBand] beaconBand(475,565,10904713,3690103);
    [beaconBand] beaconBand(565,697,3690103,1258065);
    [beaconBand] beaconBand(697,768,1258065,727606);
    [beaconSeed] beaconSeed[0] = 415062;
    [] var j = 0;
    [j] while (j<1540) {
        [beaconRand] var t = beaconRand(317);
        [beaconRand] var x = beaconRand(1152);
        [beaconRand,t] var w = 4+beaconRand(20+t/4);
        [t] var y = 446+t;
        [beaconAlpha,beaconRand] beaconAlpha(18+beaconRand(72));
        [j,t] var tint = j%3 ? 1583433 : t<81 ? 16758918 : 8236233;
        [line,x,y,w,beaconRand,t,tint] line(x,y,x+w,y+beaconRand(3)-1,1+beaconRand(2+t/67),tint);
        [j] j = j+1;
    }
    [beaconAlpha] beaconAlpha(256);
    [] return 1;
}

unverified proc beaconWake() uses [beaconSeed,beaconRand,beaconAlpha,line,beaconShape] {
    [beaconSeed] beaconSeed[0] = 51386;
    [] var j = 0;
    [j] while (j<535) {
        [beaconRand] var d = beaconRand(260);
        [d] var y = 446+d;
        [d] var spread = 114+d/4;
        [beaconRand,spread,d] var x = 314+(beaconRand(spread)-beaconRand(spread))*(80+d)/360;
        [beaconRand,d] var length = 2+beaconRand(7+d/8);
        [d] var color = d<80 ? 16775097 : d<155 ? 16756841 : 16417650;
        [beaconAlpha,beaconRand,d] beaconAlpha((240-beaconRand(90))*(290-d)/290);
        [line,x,length,y,beaconRand,d,color] line(x-length,y,x+length,y,1+beaconRand(1+d/68),color);
        [j] j = j+1;
    }
    [beaconAlpha] beaconAlpha(256);
    [beaconShape] beaconShape(2633804,"393 460 444 456 462 457 485 448 504 450 520 448 547 447 577 443 608 450 607 455");
    [beaconShape] beaconShape(2368579,"0 435 26 430 38 434 75 436 116 452 153 459 174 459 209 465 0 471");
    // Sail, rigging and its broken reflection.
    [beaconAlpha] beaconAlpha(89);
    [line] line(411,553,459,555,3,1383219);
    [line] line(414,563,453,562,4,2105147);
    [line] line(423,570,464,570,2,1514546);
    [line] line(435,584,449,585,2,1514546);
    [beaconAlpha] beaconAlpha(256);
    [line] line(435,473,435,544,2,1778751);
    [beaconShape] beaconShape(16768418,"431 480 C427 506 424 517 399 535 431 531");
    [beaconShape] beaconShape(16092260,"438 484 463 528 438 532");
    [beaconShape] beaconShape(1580343,"396 539 473 535 455 550 410 551");
    [line] line(404,540,461,538,2,15632741);
    [line] line(392,551,443,552,1,16437904);
    [line] line(450,552,478,551,1,16497290);
    [] return 1;
}


unverified proc beaconLamp() uses [beaconAlpha,beaconShape] {
    [beaconAlpha] beaconAlpha(124);
    [beaconShape] beaconShape(16767363,"856 168 0 1 0 401 856 184");
    [beaconAlpha] beaconAlpha(75);
    [beaconShape] beaconShape(16766609,"856 168 0 75 0 352 856 179");
    [beaconAlpha] beaconAlpha(70);
    [beaconShape] beaconShape(16772780,"856 169 0 104 0 231 856 178");
    [beaconAlpha] beaconAlpha(74);
    [beaconShape] beaconShape(16768620,"856 171 0 171 0 193");
    [beaconAlpha] beaconAlpha(110);
    [beaconShape] beaconShape(16775118,"856 168 0 221 0 229 856 174");
    [beaconAlpha] beaconAlpha(117);
    [beaconShape] beaconShape(16773819,"856 178 0 294 0 300 856 182");
    [beaconAlpha] return beaconAlpha(256);
}

unverified proc beaconDust() uses [beaconSeed,beaconRand,beaconAlpha,disk,beaconGlow] {
    [beaconSeed] beaconSeed[0] = 4341;
    [] var i = 0;
    [i] while (i<174) {
        [beaconRand] var x = 100+beaconRand(730);
        [beaconRand,x] var y = 170+(beaconRand(170)-40)*(850-x)/820;
        [beaconAlpha,beaconRand] beaconAlpha(74+beaconRand(128));
        [disk,x,y] disk(x,y,1,16775630);
        [i] i = i+1;
    }
    [beaconAlpha] beaconAlpha(256);
    [beaconGlow] beaconGlow(852,174,120,16758882,21);
    [beaconGlow] beaconGlow(852,174,59,16767601,36);
    [] return 1;
}

unverified proc beaconPine(x,y,h,ink) uses [line,beaconRand] {
    [line,x,y,h,ink] line(x,y,x,y-h,2,ink);
    [] var i = 1;
    [i] while (i<35) {
        [h,i] var dy = h*i/38;
        [h,dy,beaconRand] var w = (h+dy)*(6+beaconRand(8))/100;
        [y,h,dy] var py = y-h+dy;
        [line,x,py,w,h,ink] line(x,py,x-w,py+w/2,1+h/34,ink);
        [line,x,py,w,h,ink] line(x,py,x+w*4/5,py+w/3,1+h/34,ink);
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc beaconTower() uses [beaconShape,disk,rect,line,beaconGlow,beaconPine,beaconRand] {
    // Keep the storm side of the tower cool. The west rim picks up
    // the final light across each stripe, sill and stone course.
    [beaconShape] beaconShape(2565192,"795 434 826 207 890 207 919 435");
    [beaconShape] beaconShape(8423082,"799 419 827 216 886 216 911 428");
    [beaconShape] beaconShape(14070432,"799 417 827 216 865 214 878 419");
    [beaconShape] beaconShape(16770471,"799 417 827 216 838 216 820 417");
    [beaconShape] beaconShape(9583444,"818 277 894 277 900 326 811 326");
    [beaconShape] beaconShape(15029316,"818 277 869 277 872 326 811 326");
    [beaconShape] beaconShape(16749918,"818 277 833 277 828 326 811 326");
    [beaconShape] beaconShape(9189447,"804 378 905 378 912 426 797 426");
    [beaconShape] beaconShape(15160641,"804 378 875 378 878 426 797 426");
    [beaconShape] beaconShape(16289107,"804 378 824 378 819 426 797 426");
    [beaconShape] beaconShape(6439259,"826 216 886 216 888 233 827 226");
    [] var i = 0;
    [i] while (i<3) {
        [i] var x = 849-i*3;
        [i] var y = 244+48*i;
        [disk,x,y] disk(x+5,y,5,2302525);
        [rect,x,y] rect(x,y,10,16,2302525);
        [rect,x,y] rect(x+1,y,3,13,16758109);
        [line,x,y] line(x,y+16,x+13,y+16,2,4468552);
        [i] i = i+1;
    }
    [beaconShape] beaconShape(1711158,"808 199 906 199 888 218 825 218");
    [beaconShape] beaconShape(11486289,"810 200 877 200 864 211 825 211");
    [rect] rect(830,151,54,45,2761789);
    [rect] rect(832,151,48,37,16760402);
    [rect] rect(832,152,31,36,16773291);
    [beaconGlow] beaconGlow(849,171,35,16768116,11);
    [disk] disk(848,171,15,16776133);
    [] i = 0;
    [i] while (i<4) {
        [line,i] line(831+i*17,151,831+i*17,190,3,3743801);
        [i] i = i+1;
    }
    [rect] rect(827,188,60,8,5056060);
    [line] line(857,94,857,135,3,2302781);
    [disk] disk(857,102,4,16750947);
    [beaconShape] beaconShape(3154750,"816 151 850 118 864 118 899 151");
    [beaconShape] beaconShape(12010312,"816 151 850 118 858 118 848 151");
    [beaconShape] beaconShape(16743486,"816 151 850 118 853 118 830 151");
    [line] line(816,151,898,151,5,1972788);
    [line] line(814,151,836,151,2,16762230);
    [line] line(807,182,907,182,2,2170423);
    [line] line(807,189,907,189,1,2170423);
    [] i = 0;
    [i] while (i<=10) {
        [line,i] line(807+10*i,182,807+10*i,197,2,2170164);
        [i] i = i+1;
    }
    [line] line(802,198,912,198,6,2170423);
    [line] line(802,197,874,197,2,16095586);
    [beaconGlow] beaconGlow(839,170,32,16759622,9);
    [beaconGlow] beaconGlow(839,170,18,16774061,22);
    [disk] disk(839,170,6,16776921);
    // Lantern keeper's cottage.
    [beaconShape] beaconShape(4729157,"885 384 916 351 961 379 1028 381 1028 427 885 427");
    [beaconShape] beaconShape(16166503,"885 385 916 351 947 384 947 423 885 423");
    [beaconShape] beaconShape(9385808,"914 344 992 344 1032 383 952 384");
    [rect] rect(982,329,12,27,6499652);
    [rect] rect(979,326,17,6,2302525);
    [line] line(875,389,916,345,6,4531004);
    [line] line(916,345,955,385,8,3153212);
    [line] line(955,385,1035,385,7,2694715);
    [line] line(914,344,991,344,3,16751961);
    [disk] disk(916,378,6,9254721);
    [rect] rect(908,392,16,26,7353162);
    [rect] rect(909,394,4,23,16768127);
    [] i = 0;
    [i] while (i<3) {
        [rect,i] rect(963+i*20,394,10,15,16758878);
        [line,i] line(968+i*20,394,968+i*20,410,2,6631497);
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<11) {
        [beaconPine,i,beaconRand] beaconPine(1019+i*15,436,40+beaconRand(86),i%2 ? 2302527 : 1580343);
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc beaconCliff() uses [beaconShape,line,beaconAlpha] {
    [beaconShape] beaconShape(1776953,"496 625 527 597 575 582 595 549 621 542 634 508 659 476 694 470 709 448 763 440 781 422 806 420 840 406 930 408 964 401 1016 409 1063 383 1152 393 1152 768 505 768");
    [beaconShape] beaconShape(5517902,"515 622 539 595 580 586 595 550 634 540 641 487 689 486 651 567 677 548 657 610");
    [beaconShape] beaconShape(4206672,"652 537 678 475 703 454 754 454 734 479 724 529 689 545 716 488");
    [beaconShape] beaconShape(7877708,"717 482 732 459 773 437 782 422 809 419 840 407 875 413 847 431 762 445");
    [beaconShape] beaconShape(16747087,"655 484 725 454 730 447 785 432 803 426 781 440 728 454 704 471");
    [beaconShape] beaconShape(2368580,"712 508 822 440 934 423 852 471 818 467 783 542 743 523 699 588");
    [beaconShape] beaconShape(12935247,"788 424 850 405 932 407 954 413 880 411 838 418");
    [beaconShape] beaconShape(989492,"445 665 526 617 606 610 651 574 696 587 749 568 823 537 920 455 988 445 1021 410 1128 383 1152 379 1152 768 441 768");
    [beaconShape] beaconShape(3420237,"861 495 935 441 990 430 1063 387 1054 411 993 455 990 484 941 466 892 518");
    [beaconShape] beaconShape(4598339,"621 548 648 489 671 471 657 507");
    [beaconShape] beaconShape(1647685,"802 622 877 552 918 543 1022 458 1084 447 1152 416 1152 573 934 606");
    [line] line(668,464,748,439,2,2236476);
    [line] line(665,472,748,449,2,2236476);
    [] var i = 0;
    [i] while (i<7) {
        [line,i] line(670+13*i,460-4*i,669+13*i,476-4*i,3,2105661);
        [i] i = i+1;
    }
    // A line of white water breaks at the base of the headland.
    [beaconShape] beaconShape(2237252,"388 638 418 627 445 627 463 611 486 610 508 589 548 582 633 635");
    [beaconShape] beaconShape(1646396,"45 588 87 571 106 568 118 573 145 561 166 562 203 586");
    [beaconShape] beaconShape(3158094,"128 569 143 559 179 569 163 564 150 565");
    [beaconAlpha] beaconAlpha(145);
    [beaconShape] beaconShape(9352387,"381 646 485 638 511 627 513 616 533 629 551 623 602 630 504 640 475 648");
    [line] line(54,591,154,590,3,12884398);
    [line] line(141,596,188,595,1,14399391);
    [line] line(355,649,443,649,2,13411755);
    [beaconAlpha] return beaconAlpha(256);
}

// Wind bends each stem into a separate curved, tapering silhouette.
unverified proc beaconBlade(x,y,dx,h,w,ink) uses [cg,vec,abiCurve,gfx,surface,rgba,abiCall] {
    [y] var bottom = 768-y;
    [cg,vec,x,bottom] cg(10,vec(x,bottom,0,0));
    [abiCurve,gfx,surface,x,w,bottom,h,dx] abiCurve(gfx[25],surface[0],(x-w)*256,(bottom+h/3)*256,
        (x-dx/3-w)*256,(bottom+h*4/5)*256,(x-dx)*256,(bottom+h)*256);
    [abiCurve,gfx,surface,x,dx,w,bottom,h] abiCurve(gfx[25],surface[0],(x-dx/3+w)*256,(bottom+h*4/5)*256,
        (x+w)*256,(bottom+h/3)*256,(x+w)*256,bottom*256);
    [cg,rgba,ink] cg(5,rgba(ink));
    [abiCall,gfx,surface] abiCall(gfx[26],surface[0],0,0,0,0,0,0);
    [abiCall,gfx,surface] return abiCall(gfx[27],surface[0],0,0,0,0,0,0);
}

unverified proc beaconWind() uses [beaconShape,beaconSeed,beaconRand,beaconBlade,disk] {
    [beaconShape] beaconShape(1775928,"445 258 C453 255 468 258 471 262 C475 253 489 247 500 248 C485 251 479 258 472 269 C464 261 458 258 445 258");
    [beaconShape] beaconShape(1645111,"529 285 C541 281 550 283 554 289 C560 280 572 276 582 278 C565 281 561 287 554 295 C546 285 544 284 529 285");
    [beaconShape] beaconShape(1579835,"501 307 C509 304 515 307 516 309 C521 303 530 302 536 303 C526 305 522 307 516 313 C511 308 506 307 501 307");
    [beaconShape] beaconShape(725545,"0 576 86 635 156 647 222 683 308 706 370 710 432 673 510 667 545 652 615 613 756 585 945 562 1073 508 1152 464 1152 768 0 768");
    [beaconSeed] beaconSeed[0] = 5811;
    [] var i = 0;
    [i] while (i<1700) {
        [beaconRand] var x = beaconRand(1200);
        [x,beaconRand] var y = (x<352 ? 608+x*36/100 : 738-(x-352)*29/100)+beaconRand(129);
        [beaconRand,x] var h = 13+beaconRand(79)*(x<352 ? 514-x : x-215)/800;
        [h,beaconRand] var dx = h*(28+beaconRand(100))/100;
        [i] var ink = i%3 ? 659496 : i%4 ? 2629697 : 4596803;
        [beaconBlade,x,y,dx,h,beaconRand,ink] beaconBlade(x,y,dx,h,1+beaconRand(4),ink);
        [i] if (i%7==0) {
            [beaconBlade,x,dx,y,h,i] beaconBlade(x-dx/2,y-h*4/5,dx/2,h/5,3,i%5 ? 10044755 : 15033687);
        }
        [i] if (i%22==0) {
            [beaconRand] var size = 2+beaconRand(4);
            [x,dx] var px = x-dx;
            [y,h] var py = y-h;
            [disk,px,size,py] disk(px-size,py,size,16409409);
            [disk,px,size,py] disk(px+size,py,size,14632525);
            [disk,px,py,size] disk(px,py+size/2,size,16741952);
            [disk,px,py,size] disk(px,py-size/2,size/2,16764794);
            [disk,px,size,py] disk(px+2*size,py-size,size/2,16750668);
        }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc beaconLayer(i,title) uses [layerAdd,editablePlane,editBegin,surface,newBitmap,planeAt,abiCall,gfx,beaconNight,beaconMoon,beaconSea,beaconWake,beaconLamp,beaconDust,beaconTower,beaconCliff,beaconWind,docTiles,putSlotTag,editTiles,editCommit,installLayerName,ns] {
    [i,layerAdd] if (i && !layerAdd()) { [] return 0; }
    [editablePlane] var p = editablePlane();
    [p] if (p<0) { [] return 0; }
    [editBegin,p] editBegin(p);
    [surface,newBitmap,planeAt,p] surface[0] = newBitmap(planeAt(p),1152,768);
    [surface] if (!surface[0]) { [] return 0; }
    [surface] surface[1] = 768;
    [abiCall,gfx,surface] abiCall(gfx[15],surface[0],1,0,0,0,0,0);
    [i] if (i==0) { [beaconNight] beaconNight(); }
    [i] if (i==1) { [beaconMoon] beaconMoon(); }
    [i] if (i==2) { [beaconSea] beaconSea(); }
    [i] if (i==3) { [beaconWake] beaconWake(); }
    [i] if (i==4) { [beaconLamp] beaconLamp(); }
    [i] if (i==5) { [beaconDust] beaconDust(); }
    [i] if (i==6) { [beaconTower] beaconTower(); }
    [i] if (i==7) { [beaconCliff] beaconCliff(); }
    [i] if (i==8) { [beaconWind] beaconWind(); }
    [abiCall,gfx,surface] abiCall(gfx[2],surface[0],0,0,0,0,0,0);
    [surface] surface[0] = 0;
    [docTiles] var t = docTiles();
    [t] while (t) {
        [t] t = t-1;
        [putSlotTag,p,t] putSlotTag(p,t,1);
        [editTiles,t] editTiles[t] = 1;
    }
    [editCommit,installLayerName,i,ns,title] return editCommit(0) && installLayerName(i,ns(title));
}

// Each gray map is first made a selection, then saved as a separate
// editable mask by the same action as “From Selection” in the panel.
unverified proc beaconMask(owner,kind,title) uses [memAlloc,uiClamp,maskByte,applyMask,matteAction,ns,resetSelection] {
    [memAlloc] var ptr = memAlloc(1152*768+4);
    [ptr] if (!ptr) { [] return 0; }
    [] var y = 0;
    [y] while (y<768) {
        [] var x = 0;
        [x] while (x<1152) {
            [] var value = 255;
            [kind] if (kind==0) {
                [x] var d = 856-x;
                [y,d] var high = (y-168)*856+d*56;
                [y,d] var low = (183-y)*856+d*108;
                [uiClamp,high,low] value = uiClamp((high<low ? high : low)*70/856+70,0,255);
            }
            [kind] if (kind==1) {
                [y,x] var dy = (y-199)*14+x-506;
                [x,dy] var a = (x-506)*(x-506)/50+dy*dy*3/196;
                [y,x] dy = (y-227)*19+x-325;
                [x,dy] var b = (x-325)*(x-325)/96+dy*dy*4/361;
                [uiClamp,a,b] value = uiClamp((a<b ? a : b)/2+42,42,255);
            }
            [kind] if (kind==2) { [uiClamp,x] value = uiClamp((x-64)*255/720,12,255); }
            [maskByte,ptr,y,x,value] maskByte(ptr,y*1152+x,value);
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [applyMask,ptr] if (!applyMask(ptr,0)) { [] return 0; }
    [matteAction,owner,ns,title] var ok = matteAction(owner,-1,2,ns(title));
    [resetSelection] resetSelection();
    [ok] return ok;
}

unverified proc beaconBuild() uses [createCanvas,beaconLayer,folderInstall,ns,folderConnect,layerSelect,beaconMask,layerSlot,selectEllipse,matteAction,resetSelection,docTiles,layerTile] {
    [createCanvas] if (!createCanvas(1152,768,1)) { [] return 0; }
    [beaconLayer] if (!beaconLayer(0,"星夜 · Dusk") || !beaconLayer(1,"月升 · Moonrise") ||
        !beaconLayer(2,"海灣 · Harbour") || !beaconLayer(3,"波光 · Reflection") ||
        !beaconLayer(4,"燈束 · Beacon") || !beaconLayer(5,"燈霧 · Radiance") ||
        !beaconLayer(6,"燈塔 · Lighthouse") || !beaconLayer(7,"礁岸 · Headland") ||
        !beaconLayer(8,"晚風 · Wildflowers")) { [] return 0; }
    [folderInstall,ns,folderConnect,layerSelect] if (!folderInstall(1,0,100,0,1,0,ns("航標 · Lantern")) ||
        !folderConnect(4,1) || !folderConnect(5,1) || !layerSelect(4)) { [] return 0; }
    [beaconMask,layerSlot] if (!beaconMask(layerSlot(4),0,"光圈 · Aperture") ||
        !beaconMask(layerSlot(4),1,"雲影 · Cloud shadows") ||
        !beaconMask(-1,2,"遠霧 · Distance haze")) { [] return 0; }
    [selectEllipse,matteAction,ns] if (!selectEllipse(210,192,415,397) ||
        !matteAction(-1000000,-1,2,ns("月輪 · Moon"))) { [] return 0; }
    [resetSelection] resetSelection();
    [docTiles] var t = docTiles();
    [t] while (t) { [t] t = t-1; [layerTile,t] layerTile(t); }
    [] return 1;
}

unverified proc beaconVerifyMask(owner,i,title,x,y,expected) uses [mattePixels,matteEnabled,msg1,matteTitle,ns,load32] {
    [mattePixels,owner,i] var map = mattePixels(owner,i);
    [map,matteEnabled,owner,i,msg1,matteTitle,ns,title,load32,y,x,expected] return map && matteEnabled(owner,i) &&
        msg1(matteTitle(owner,i),"isEqualToString:",ns(title)) &&
        load32(map,y*1152+x)%256==expected;
}

unverified proc beaconCheck(merged) uses [docWidth,docHeight,layerCount,layerActive,folderCount,folderOf,matteCount,layerSlot,beaconVerifyMask,abiCall,symbol,paper,msg,docBytes] {
    [docWidth,docHeight,layerCount,layerActive,folderCount,folderOf,matteCount,layerSlot,beaconVerifyMask,abiCall,symbol,paper,msg,merged,docBytes] return docWidth()==1152 && docHeight()==768 && layerCount()==9 && layerActive()==4 &&
        folderCount()==1 && folderOf(4)>0 && folderOf(4)==folderOf(5) &&
        matteCount(layerSlot(4))==2 && matteCount(-folderOf(4))==1 &&
        matteCount(-1000000)==1 &&
        beaconVerifyMask(layerSlot(4),0,"光圈 · Aperture",601,122,0) &&
        beaconVerifyMask(layerSlot(4),1,"雲影 · Cloud shadows",506,199,42) &&
        beaconVerifyMask(-folderOf(4),0,"遠霧 · Distance haze",304,200,85) &&
        beaconVerifyMask(-1000000,0,"月輪 · Moon",313,295,255) &&
        !abiCall(symbol("memcmp"),paper[0],msg(merged,"bytes"),docBytes(),0,0,0,0);
}

unverified proc beaconExample() uses [cocoaInit,msg,classOf,graphicsInit,paintInit,controlInit,beaconBuild,msg1,ns,snapshot,paper,savePNG,releaseImage,msg2,docBytes,saveORA,saveKRA,createCanvas,loadORA,beaconCheck,loadKRA] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1340,816);
    [beaconBuild] if (!beaconBuild()) { [] return 3; }
    [msg1,classOf,ns] var png = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/beacon.png"));
    [msg1,classOf,ns] var ora = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/beacon.ora"));
    [msg1,classOf,ns] var kra = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/beacon.kra"));
    [snapshot,paper] var image = snapshot(paper[0],1152,768);
    [image] if (!image) { [] return 4; }
    [savePNG,image,png] var ok = savePNG(image,png);
    [releaseImage,image] releaseImage(image);
    [ok] if (!ok) { [] return 5; }
    [msg2,classOf,paper,docBytes] var merged = msg2(classOf("NSData"),"dataWithBytes:length:",paper[0],docBytes());
    [saveORA,ora] if (!saveORA(ora)) { [] return 6; }
    [saveKRA,kra] if (!saveKRA(kra)) { [] return 7; }
    [createCanvas,loadORA,ora,beaconCheck,merged] if (!createCanvas(4,4,1) || !loadORA(ora) || !beaconCheck(merged)) { [] return 8; }
    [createCanvas,loadKRA,kra,beaconCheck,merged] if (!createCanvas(4,4,1) || !loadKRA(kra) || !beaconCheck(merged)) { [] return 9; }
    [msg,pool] msg(pool,"drain");
    [] return 0;
}
