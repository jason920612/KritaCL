// IOKit/hidsystem/IOLLEvent.h stores deviceID as UInt16 in both point
// and proximity events. Keep capabilities separate for the pen, eraser
// and any other concurrent tools. No hardware serial numbers are read.
buffer stylusCaps[65536];
// Only one primary drag can be active. Save its last contact sample so
// a zero-pressure release cannot erase or resize the tail of a stroke.
buffer stylusContact[6]; // deviceID+1, pressure, tilt X, tilt Y, degrees, flags

// Call only for NSEventTypeTabletProximity or a mouse event with
// NSEventSubtypeTabletProximity. Asking the former for subtype throws.
unverified proc stylusProximity(event) uses [msg,stylusCaps] {
    [msg,event] var device = msg(event,"deviceID");
    [device] if (device<0 || device>=65536) { [] return 0; }
    [stylusCaps,device] stylusCaps[device] = 0;
    [msg,event] if (msg(event,"isEnteringProximity")) {
        // NX_TABLET_CAPABILITY_*MASK for pressure, either tilt axis and
        // barrel rotation. Tangential pressure and orientation are distinct.
        [msg,event] var mask = msg(event,"capabilityMask");
        [stylusCaps,device,mask] stylusCaps[device] = mask/1024%2+
            (mask/128%4 ? 2 : 0)+4*(mask/8192%2);
    }
    [] return 1;
}

// Round a Q16 observation once to Q8. Keeping the finer sample for
// capability inference also detects a tilt that rounds to neutral.
unverified proc stylusTilt(value) uses [] {
    [value] return value<= -65536 ? -256 : value>=65536 ? 256 :
        (value+(value<0 ? -128 : 128))/256;
}

// Rotation is Float, like pressure. Reduce modulo one turn before
// rounding the signed Q8 result, including negative angles.
unverified proc stylusDegrees(angle) uses [] {
    [angle] return (360+(angle%92160+(angle<0 ? -128 : 128))/256)%360;
}

// Mouse down, drag and up. This is the only dispatch into dynEvent,
// which owns the paint pressure update. AppKit already uses right/down
// for positive tilt, independently of its bottom-left window origin.
unverified proc stylusInput(event,kind) uses [abiScaled0,abiScaled1,abiPressure,cocoa,sel,msg,stylusCaps,stylusContact,stylusTilt,stylusDegrees,dynEvent] {
    [abiScaled0,cocoa,event,sel] var micros = abiScaled0(cocoa[0],event,sel("timestamp"),1000000);
    [msg,event] if (msg(event,"subtype")!=1) {
        // Some drivers send a plain mouse-up after a tablet drag.
        [kind,stylusContact] if (kind==2 && stylusContact[0]) {
            [stylusContact] stylusContact[0] = 0;
            [dynEvent,stylusContact,micros] dynEvent(stylusContact[1],stylusContact[2],stylusContact[3],stylusContact[4],micros,stylusContact[5]);
            [stylusContact] return stylusContact[1];
        }
        [stylusContact] stylusContact[0] = 0;
        [dynEvent,micros] dynEvent(256,0,0,0,micros,0);
        [] return 256;
    }
    [msg,event] var device = msg(event,"deviceID");
    [abiPressure,cocoa,event,sel] var p = abiPressure(cocoa[0],event,sel("pressure"));
    [p] p = p<0 ? 0 : p>256 ? 256 : p;
    [kind,p,stylusContact,device] if (kind==2 && !p && stylusContact[0]==device+1) {
        [stylusContact] stylusContact[0] = 0;
        [dynEvent,stylusContact,micros] dynEvent(stylusContact[1],stylusContact[2],
            stylusContact[3],stylusContact[4],micros,stylusContact[5]);
        [stylusContact] return stylusContact[1];
    }
    [sel] var tilt = sel("tilt");
    [abiScaled0,cocoa,event,tilt] var x = abiScaled0(cocoa[0],event,tilt,65536);
    [abiScaled1,cocoa,event,tilt] var y = abiScaled1(cocoa[0],event,tilt,65536);
    [abiPressure,cocoa,event,sel] var angle = abiPressure(cocoa[0],event,sel("rotation"));
    [stylusDegrees,angle] var degrees = stylusDegrees(angle);
    // Proximity can predate app launch or carry vendor-defined bits.
    // Remember observed axes through neutral readings. A binary mouse
    // pressure alone is not evidence of a pressure-sensitive device.
    [device] var valid = device>=0 && device<65536;
    [valid,stylusCaps,device] var flags = valid ? stylusCaps[device] : 0;
    [flags,p,x,y,angle] flags = (flags%2 || p>0 && p<256 ? 1 : 0)+
        (flags/2%2 || x || y ? 2 : 0)+(flags/4%2 || angle ? 4 : 0);
    [valid] if (valid) { [stylusCaps,device,flags] stylusCaps[device] = flags; }
    [flags] if (!(flags%2)) { [] p = 256; }
    [stylusTilt,x] x = stylusTilt(x);
    [stylusTilt,y] y = stylusTilt(y);
    [stylusContact,kind,device] stylusContact[0] = kind==2 ? 0 : device+1;
    [stylusContact,p] stylusContact[1] = p;
    [stylusContact,x] stylusContact[2] = x;
    [stylusContact,y] stylusContact[3] = y;
    [stylusContact,degrees] stylusContact[4] = degrees;
    [stylusContact,flags] stylusContact[5] = flags;
    [dynEvent,p,x,y,degrees,micros,flags] dynEvent(p,x,y,degrees,micros,flags);
    [p] return p;
}
