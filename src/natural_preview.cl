// Emit the same deposits as the canvas into a small standalone coverage
// plane. No changes to paint/undo state, preferences or the active brush.
unverified proc artPreviewPixels(kind,a,b,c) uses [pen,art,artValid,msg1,classOf,msg,affineSin,artRender,artInterval,artFinish,store32,brushMix,load32,artPrecision,brushSample] {
    [pen,art,artValid,kind,a,b,c] if (pen[0] || art[1] || !artValid(kind,0,a) || !artValid(kind,1,b) || !artValid(kind,2,c)) { [] return 0; }
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",204288);
    [msg,data] var ptr = msg(data,"mutableBytes");
    [ptr] if (!ptr) { [] return 0; }
    [art,kind] art[1] = kind;
    [art] art[2] = 0;
    [art,ptr] art[3] = ptr;
    [art] art[4] = 336;
    [art] art[5] = 152;
    [art] art[6] = 255;
    [art] art[10] = 0;
    [art] art[12] = 0;
    [art,a] art[16] = a;
    [art,b] art[17] = b;
    [art,c] art[18] = c;
    [art,kind,b] art[25] = kind==8 ? (256*b+50)/100 : 256;
    [] var i = 0;
    [] var left = 0;
    [] var px = 0;
    [] var py = 0;
    [] var prevPressure = 0;
    [i] while (i<=256) {
        [i] var theta = i*360/256;
        [i] var x = 34+268*i/256;
        [affineSin,theta] var y = 77-affineSin(theta)*34/16777216;
        [kind] if (kind==3 || kind==4 || kind==7) {
            [affineSin,theta] x = 168-affineSin(theta+90)*122/16777216;
            [kind,affineSin,theta] y = kind==7 ? 76+affineSin(theta)*42/16777216+affineSin(theta*3)*10/16777216 :
                76-affineSin(theta*2)*46/16777216;
        }
        [affineSin,theta] var pressure = 84+(16777216-affineSin(theta+90))*86/16777216;
        [kind,pressure] var radius = kind==6 ? 15 : 6+pressure*15/256;
        [i] if (!i) {
            [artRender,x,y,radius,pressure] artRender(x,y,radius,pressure);
            [artInterval,radius] left = artInterval(2*radius)*256;
        } else {
            [artPrecision,x,px,y,py] var distance = artPrecision(x-px,y-py);
            [left,distance] while (left<=distance) {
                [brushSample,prevPressure,pressure,left,distance] var force = brushSample(prevPressure,pressure,left,distance);
                [kind,force] var size = kind==6 ? 15 : 6+force*15/256;
                [artRender,brushSample,px,x,left,distance,py,y,size,force] artRender(brushSample(px,x,left,distance),brushSample(py,y,left,distance),size,force);
                [left,artInterval,size] left = left+artInterval(2*size)*256;
            }
            [left,distance] left = left-distance;
            [i,kind,x,art,y] if (i==256 && kind!=8 && (x!=art[7] || y!=art[8])) { [artRender,x,y,radius,pressure] artRender(x,y,radius,pressure); }
        }
        [pressure] prevPressure = pressure;
        [x] px = x;
        [y] py = y;
        [i] i = i+1;
    }
    [artFinish] artFinish();
    [art] art[3] = 0;
    [] i = 0;
    [i] while (i<204288) {
        [store32,ptr,i,brushMix,load32] store32(ptr,i,brushMix(4294505712,4280497759,load32(ptr,i)));
        [i] i = i+4;
    }
    [data] return data;
}
unverified proc artPreview(kind,a,b,c) uses [artPreviewPixels,snapshot,msg,msgV,classOf,vec,releaseImage] {
    [artPreviewPixels,kind,a,b,c] var data = artPreviewPixels(kind,a,b,c);
    [data] if (!data) { [] return 0; }
    [snapshot,msg,data] var ref = snapshot(msg(data,"bytes"),336,152);
    [ref] if (!ref) { [] return 0; }
    [msgV,msg,classOf,ref,vec] var image = msgV(msg(classOf("NSImage"),"alloc"),"initWithCGImage:size:",ref,0,0,0,vec(336,152,0,0));
    [releaseImage,ref] releaseImage(ref);
    [msg,image] return msg(image,"autorelease");
}
