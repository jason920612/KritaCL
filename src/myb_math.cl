// Q16 transforms evaluated once per dab. Reduce the argument before
// expanding exp or ln so a hostile setting cannot overflow an intermediate.
unverified proc mybBound(value,lo,hi) uses [] {
    [value,lo,hi] return value<lo ? lo : value>hi ? hi : value;
}
unverified proc mybExp(q) uses [mybBound] {
    [q] if (q< -770000) { [] return 0; }
    [mybBound,q] q = mybBound(q,-770000,681390);
    [q] var n = q/45426;
    [q,n] var r = q-n*45426;
    [] var term = 1048576;
    [term] var sum = term;
    [] var i = 1;
    [i] while (i<=8) {
        [term,r,i] term = term*r/(65536*i);
        [sum,term] sum = sum+term;
        [i] i = i+1;
    }
    [n] while (n>0) { [sum] sum = sum*2; [n] n = n-1; }
    [n] while (n<0) { [sum] sum = sum/2; [n] n = n+1; }
    [sum] return (sum+8)/16;
}
unverified proc mybLog(q) uses [] {
    [q] if (q<=0) { [] return -786432; }
    [] var bias = 0;
    [q] while (q>=131072) { [q] q = q/2; [bias] bias = bias+45426; }
    [q] while (q<65536) { [q] q = q*2; [bias] bias = bias-45426; }
    [q] var z = (q-65536)*1048576/(q+65536);
    [z] var square = z*z/1048576;
    [z] var sum = z;
    [] var i = 3;
    [i] while (i<=13) {
        [z,square] z = z*square/1048576;
        [sum,z,i] sum = sum+z/i;
        [i] i = i+2;
    }
    [bias,sum] return bias+(sum+4)/8;
}
unverified proc mybSpeedMap(v,gamma) uses [mybExp,mybBound,mybLog] {
    // Calibrate both speed curves to 0.5 at 45 px/s and local slope
    // 0.015. The gamma parameter is the logarithm of the offset.
    [mybExp,mybBound,gamma] var offset = mybExp(mybBound(gamma,-524288,524288));
    [offset] var origin = 2949120+offset;
    [mybLog,offset,v,origin] return 32768+(mybLog(offset+v)-mybLog(origin))*origin*15/65536000;
}
unverified proc mybSpeedStep(axis,travel,us) uses [mybBound,mybParam,mybExp,myb] {
    [mybBound,mybParam,axis] var inertia = mybBound(mybParam[14+axis],0,655360);
    [us,mybBound,travel] var rate = us>0 ? mybBound(travel*1000000/us,0,2147483648) : 0;
    [inertia,mybExp,us] var remain = inertia>0 ? mybExp(-(us*4294967296/(inertia*1000000))) : 0;
    [myb,axis,rate,remain] myb[20+axis] = rate+(myb[20+axis]-rate)*remain/65536;
    [] return 1;
}
// Compensate for repeated source-over deposits along a diameter.
unverified proc mybStrength() uses [mybBound,mybParam,myb,mybExp,mybLog] {
    [mybBound,mybParam] var amount = mybBound(mybParam[1],0,131072)*mybBound(mybParam[2],0,131072)/65536;
    [mybBound,amount,myb] amount = mybBound(amount*myb[9]/100,0,65536);
    [mybParam] var hits = 2*(mybParam[4]+mybParam[5]);
    [amount,hits,mybParam] if (amount && amount<65536 && hits>65536 && mybParam[6]>0) {
        [hits,mybBound,mybParam] var divisor = 65536+(hits-65536)*mybBound(mybParam[6],0,65536)/65536;
        [mybExp,mybLog,amount,divisor] amount = 65536-mybExp(mybLog(65536-amount)*65536/divisor);
    }
    [mybBound,amount] return mybBound((amount*255+32768)/65536,0,255);
}
unverified proc mybNominal() uses [mybBound,mybExp,mybBase] {
    [mybBound,mybExp,mybBase] return mybBound((mybExp(mybBase(0))+32768)/65536,1,100);
}
unverified proc mybRadius() uses [mybExp,mybBound,mybParam,myb,mybNominal] {
    [mybExp,mybBound,mybParam] var factor = mybExp(mybBound(mybParam[0],-196608,393216));
    [mybBound,factor,myb,mybNominal] return mybBound((factor*myb[14]+128*mybNominal())/(256*mybNominal()),51,25600);
}
