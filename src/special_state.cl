// The brush cursor and the paint engine share the selection and its
// source marker. No source pixels go into user preferences or documents.
buffer special[16];
buffer clonePick[9];
unverified proc specialName(kind) uses [tr] {
    [kind,tr] return kind==1 ? tr("仿製","Clone") : kind==2 ? tr("推移","Push") :
        kind==3 ? tr("放大","Magnify") : kind==4 ? tr("模糊","Blur") : tr("法線","Normal Map");
}

unverified proc cloneClear() uses [clonePick,abiCall,symbol,maxPlaneBytes] {
    [clonePick] if (clonePick[0]) {
        [abiCall,symbol,clonePick,maxPlaneBytes] abiCall(symbol("munmap"),clonePick[0],maxPlaneBytes(),0,0,0,0,0);
    }
    [clonePick] clonePick[0] = 0;
    [clonePick] clonePick[5] = 0;
    [] return 1;
}
