// A private bitmap and a saved curve bank allow browsing without
// changing the current document, undo stack or active tablet mappings.
buffer mybSnapshot[7760];
unverified proc mybTrial(settings,w,h) uses [pen,myb,msg1,classOf,msg,mybSnapshot,mybTable,mybCompile,mybRelease,mybBase,store32,mybBound,mybContact,affineSin,mybAdvance] {
    [pen,myb,w,h] if (pen[0] || myb[1] || w<80 || h<48 || w>1200 || h>600) { [] return 0; }
    [msg1,classOf,w,h] var data = msg1(classOf("NSMutableData"),"dataWithLength:",4*w*h);
    [msg,data] var raw = msg(data,"mutableBytes");
    [raw] if (!raw) { [] return 0; }
    [] var i = 0;
    [i] while (i<7760) { [mybSnapshot,i,mybTable] mybSnapshot[i] = mybTable[i]; [i] i = i+1; }
    [mybCompile,settings] if (!mybCompile(settings)) { [] return 0; }
    [mybRelease] mybRelease();
    [myb] myb[2] = 1;
    [myb,raw] myb[3] = raw;
    [myb,w] myb[4] = w;
    [myb,h] myb[5] = h;
    [myb] myb[8] = 4279777946;
    [myb] myb[9] = 100;
    [] i = 0;
    [i,w,h] while (i<w*h) {
        [i,w] var col = i%w;
        [i,w] var row = i/w;
        [col,row] var band = 10*col+row;
        [mybBase,band,w] var bg = mybBase(10)>32768 ? 4281681512 : band>2*w && band<4*w ? 4294016381 : 4294702063;
        [store32,raw,i,bg] store32(raw,4*i,bg);
        [i] i = i+1;
    }
    [mybBound,h,w] var size = mybBound(h/7,3,w/9);
    [size] var left = size+8;
    [left] var px = left;
    [h] var py = h/2;
    [mybContact,size] mybContact(size,6000,1000000);
    [] i = 1;
    [i] while (i<=192) {
        [i] var theta = 360*i/192;
        [left,w,i] var x = left+(w-left*2)*i/192;
        [h,affineSin,theta] var y = h/2-affineSin(theta)*h/83886080;
        [affineSin,theta] var p = 6000+(16777216-affineSin(90+theta))*29768/16777216;
        [mybAdvance,px,py,x,y,p,i] mybAdvance(px,py,x,y,p,1000000+i*7000,0);
        [x] px = x;
        [y] py = y;
        [i] i = i+1;
    }
    [mybRelease] mybRelease();
    [] i = 0;
    [i] while (i<7760) { [mybTable,i,mybSnapshot] mybTable[i] = mybSnapshot[i]; [i] i = i+1; }
    [data] return data;
}
unverified proc mybThumbnail(settings) uses [mybTrial,snapshot,msg,msgV,classOf,vec,releaseImage] {
    [mybTrial,settings] var data = mybTrial(settings,574,152);
    [data] if (!data) { [] return 0; }
    [snapshot,msg,data] var ref = snapshot(msg(data,"bytes"),574,152);
    [ref] if (!ref) { [] return 0; }
    [msgV,msg,classOf,ref,vec] var img = msgV(msg(classOf("NSImage"),"alloc"),"initWithCGImage:size:",ref,0,0,0,vec(574,152,0,0));
    [releaseImage,ref] releaseImage(ref);
    [msg,img] return msg(img,"autorelease");
}
