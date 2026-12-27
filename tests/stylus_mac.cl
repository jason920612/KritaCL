// Local CGEvents exercise the AppKit selectors and the real Darwin ABI.
// They are never posted to the event queue or delivered to other apps.
unverified proc stylusTestField(event,key,value) uses [abiVec,symbol,qvec] {
    [abiVec,symbol,event,key,qvec,value] return abiVec(symbol("CGEventSetDoubleValueField"),
        event,key,0,0,0,0,qvec(value,0,0,0));
}
unverified proc stylusTestEvent(kind,subtype,device,p,x,y,angle) uses [abiVec,abiCall,symbol,vec,stylusTestField,msg1,classOf] {
    [abiVec,symbol,kind,vec] var e = abiVec(symbol("CGEventCreateMouseEvent"),0,
        kind==24 ? 1 : kind,0,0,0,0,vec(10,10,0,0));
    [e] if (!e) { [] return 0; }
    [symbol] var field = symbol("CGEventSetIntegerValueField");
    [abiCall,symbol,e,kind] abiCall(symbol("CGEventSetTimestamp"),e,1234567890123000+kind*10000000,0,0,0,0,0);
    [abiCall,field,e,subtype] abiCall(field,e,7,subtype,0,0,0,0);
    [kind,subtype] if (kind==24 || subtype==2) {
        // Use p for the capability mask and x for the enter flag.
        [kind] if (kind==24) { [abiCall,symbol,e] abiCall(symbol("CGEventSetType"),e,24,0,0,0,0,0); }
        [abiCall,field,e,device] abiCall(field,e,31,device,0,0,0,0);
        [abiCall,field,e,p] abiCall(field,e,36,p,0,0,0,0);
        [abiCall,field,e] abiCall(field,e,37,1,0,0,0,0);
        [abiCall,field,e,x] abiCall(field,e,38,x,0,0,0,0);
    } else {
        [stylusTestField,e,p] stylusTestField(e,2,p);
        [subtype] if (subtype==1) {
            [stylusTestField,e,p] stylusTestField(e,19,p);
            [stylusTestField,e,x] stylusTestField(e,20,x);
            [stylusTestField,e,y] stylusTestField(e,21,y);
            [stylusTestField,e,angle] stylusTestField(e,22,angle*256);
            [abiCall,field,e,device] abiCall(field,e,24,device,0,0,0,0);
        }
    }
    [msg1,classOf,e] var event = msg1(classOf("NSEvent"),"eventWithCGEvent:",e);
    [abiCall,symbol,e] abiCall(symbol("CFRelease"),e,0,0,0,0,0,0);
    [event] return event;
}

unverified proc checkStylusMac() uses [stylusTestEvent,stylusInput,stylusProximity,stylusCaps,stylusDegrees,stylusTilt,dynSample,msg] {
    [stylusDegrees,stylusTilt] if (stylusDegrees(-23*256)!=337 || stylusDegrees(359*256+128)!=0 ||
        stylusDegrees(721*256)!=1 || stylusTilt(-75000)!= -256 || stylusTilt(72000)!=256) { [] return 3901; }
    // Open the app while the pen is already near the tablet. An initial
    // neutral position cannot establish tilt or rotation support.
    [stylusTestEvent] var e = stylusTestEvent(1,1,7,128,0,0,0);
    [stylusInput,e] var p = stylusInput(e,1);
    [p,dynSample] if (p<127 || p>128 || dynSample[0]!=p || dynSample[1] || dynSample[2] ||
        dynSample[3] || dynSample[4]!=1234567900123 || dynSample[5]!=1) { [] return 3902; }
    // Detect axes on their first nonzero reading, including signed
    // fractional NSPoint lanes and a rotation that exceeds one turn.
    [stylusTestEvent] e = stylusTestEvent(6,1,7,192,-169,211,397);
    [stylusInput,e] p = stylusInput(e,6);
    [p,dynSample] if (p<191 || p>192 || dynSample[0]!=p || dynSample[1]!= -169 || dynSample[2]!=211 ||
        dynSample[3]!=37 || dynSample[4]!=1234567950123 || dynSample[5]!=7) { [] return 3903; }
    [stylusTestEvent] e = stylusTestEvent(2,1,7,0,0,0,0);
    [stylusInput,e,p,dynSample] if (stylusInput(e,2)!=p || dynSample[0]!=p || dynSample[1]!= -169 ||
        dynSample[2]!=211 || dynSample[3]!=37 || dynSample[4]!=1234567910123 || dynSample[5]!=7) { [] return 3904; }
    [stylusTestEvent] e = stylusTestEvent(1,1,7,256,0,0,0);
    [stylusInput,e,dynSample] if (stylusInput(e,1)!=256 || dynSample[1] || dynSample[2] ||
        dynSample[3] || dynSample[5]!=7) { [] return 3905; }
    // Native proximity and mouse-subtype proximity can describe distinct
    // devices. An orientation or tangential-pressure bit is not rotation.
    [stylusTestEvent] e = stylusTestEvent(24,0,7,9600,1,0,0);
    [msg,e,stylusProximity,stylusCaps] if (msg(e,"type")!=24 || !stylusProximity(e) || stylusCaps[7]!=7) { [] return 3906; }
    [stylusTestEvent] e = stylusTestEvent(1,2,8,6400,1,0,0);
    [msg,e,stylusProximity,stylusCaps] if (msg(e,"subtype")!=2 || !stylusProximity(e) ||
        stylusCaps[8]!=2 || stylusCaps[7]!=7) { [] return 3907; }
    [stylusTestEvent] e = stylusTestEvent(1,1,8,0,0,0,0);
    [stylusInput,e,dynSample] if (stylusInput(e,1)!=256 || dynSample[5]!=2) { [] return 3908; }
    [stylusTestEvent] e = stylusTestEvent(1,1,7,0,256,-256,0);
    [stylusInput,e,dynSample] if (stylusInput(e,1)!=0 || dynSample[1]!=256 ||
        dynSample[2]!= -256 || dynSample[5]!=7) { [] return 3909; }
    [stylusTestEvent] e = stylusTestEvent(24,0,7,9600,0,0,0);
    [stylusProximity,e,stylusCaps] if (!stylusProximity(e) || stylusCaps[7] || stylusCaps[8]!=2) { [] return 3910; }
    [stylusTestEvent] e = stylusTestEvent(1,2,8,0,0,0,0);
    [stylusProximity,e,stylusCaps] if (!stylusProximity(e) || stylusCaps[8]) { [] return 3911; }
    [stylusTestEvent] e = stylusTestEvent(1,0,0,64,0,0,0);
    [stylusInput,e,dynSample] if (stylusInput(e,1)!=256 || dynSample[0]!=256 || dynSample[1] ||
        dynSample[2] || dynSample[3] || dynSample[4]!=1234567900123 || dynSample[5]) { [] return 3912; }
    [dynSample] dynSample[11] = 0;
    [] return 0;
}
