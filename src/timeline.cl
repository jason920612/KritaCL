// The timeline uses one layer per frame. While playing, previewFrame is
// independent of the editor selection and the ordinary composite is intact.
// [visible, playing, fps, current index, next deadline (ns), clock function]
buffer timeline[6];

unverified proc frameRate() uses [timeline] {
    [timeline] return timeline[2] ? timeline[2] : 12;
}
unverified proc clockNow() uses [symbol,timeline,abiCall] {
    [timeline] if (!timeline[5]) { [timeline,symbol] timeline[5] = symbol("clock_gettime_nsec_np"); }
    [abiCall,timeline] return abiCall(timeline[5],6,0,0,0,0,0,0);
}
unverified proc displayedFrame() uses [timeline,layerCount,layerActive] {
    [timeline,layerCount,layerActive] return timeline[1] ? timeline[3]%layerCount() : layerActive();
}
unverified proc framePixels() uses [timeline,animationFrame,displayedFrame,state] {
    [timeline] if (timeline[0]) {
        [animationFrame,displayedFrame] var ptr = animationFrame(displayedFrame());
        [ptr] if (ptr) { [ptr] return ptr; }
    }
    [state] return state[9];
}

// Use one absolute clock for all deadlines. Drop late frames after a modal
// panel or slow redraw. A tick never creates a document history record.
unverified proc advanceFrame(now) uses [timeline,frameRate,layerCount] {
    [timeline,now] if (!timeline[1] || now<timeline[4]) { [] return 0; }
    [frameRate] var interval = 1000000000/frameRate();
    [now,timeline,interval] var count = 1+(now-timeline[4])/interval;
    [timeline,count,interval] timeline[4] = timeline[4]+count*interval;
    [timeline,count,layerCount] timeline[3] = (timeline[3]+count)%layerCount();
    [] return 2;
}
unverified proc nextWake(future) uses [timeline,clockNow,msgV,classOf,qvec] {
    [timeline] if (!timeline[1]) { [future] return future; }
    [timeline,clockNow] var remaining = timeline[4]-clockNow();
    [remaining] if (remaining<=0) { [] return 0; }
    [msgV,classOf,qvec,remaining] return msgV(classOf("NSDate"),"dateWithTimeIntervalSinceNow:",0,0,0,0,
        qvec((remaining*256+999999999)/1000000000,0,0,0));
}

unverified proc pauseFrames() uses [timeline,layerSelect,displayedFrame] {
    [timeline] if (!timeline[1]) { [] return 0; }
    [layerSelect,displayedFrame] layerSelect(displayedFrame());
    [timeline] timeline[1] = 0;
    [] return 1;
}
// 0 toggles the strip, 1 play/pause, 2/3 step, 4 cycles speed, 5..7
// select a speed, 10+ selects a frame. All mutations run on the UI thread.
unverified proc timelineCommand(id) uses [timeline,paintUp,state,dismissPickers,pauseFrames,layerActive,layerSelect,layerCount,clockNow,frameRate] {
    [paintUp] paintUp();
    [state] state[10] = 0;
    [dismissPickers] dismissPickers();
    [id,timeline] if (id==1 && timeline[1]) { [pauseFrames] return pauseFrames(); }
    [pauseFrames] pauseFrames();
    [id] if (!id) {
        [timeline] timeline[0] = !timeline[0];
        [] return 1;
    }
    [timeline] timeline[0] = 1;
    [id,layerCount] if (id==1 && layerCount()>1) {
        [timeline] timeline[1] = 1;
        [timeline,layerActive] timeline[3] = layerActive();
        [timeline,clockNow,frameRate] timeline[4] = clockNow()+1000000000/frameRate();
    }
    [id] if (id==2 || id==3) {
        [layerActive,layerCount,layerSelect,id] layerSelect((layerActive()+layerCount()+(id==2 ? -1 : 1))%layerCount());
    }
    [id] if (id==4) { [timeline,frameRate] timeline[2] = frameRate()==24 ? 6 : frameRate()*2; }
    [id] if (id>=5 && id<=7) { [id,timeline] timeline[2] = id==5 ? 6 : id==6 ? 12 : 24; }
    [id] if (id>=10) { [layerSelect,id] layerSelect(id-10); }
    [] return 1;
}

unverified proc stripX(w) uses [state] { [state,w] return state[14] ? (w-640)/2 : (w-196-(w<940 ? w-300 : 640))/2; }
unverified proc stripY(h) uses [state] { [state,h] return h-(state[14] ? 51 : 77); }
unverified proc stripWidth(w) uses [state] { [state,w] return state[14] || w>=940 ? 640 : w-300; }
unverified proc stripClick(x,y,w,h) uses [timeline,stripX,stripY,stripWidth,layerCount,timelineCommand] {
    [timeline] if (!timeline[0]) { [] return 0; }
    [x,stripX,w] x = x-stripX(w);
    [y,stripY,h] y = y-stripY(h);
    [stripWidth,w] var width = stripWidth(w);
    [x,y,width] if (x<0 || x>=width || y<0 || y>=51) { [] return 0; }
    [x] if (x<72) { [timelineCommand] return timelineCommand(1); }
    [x] if (x<151) { [timelineCommand] return timelineCommand(4); }
    [x,width] if (x>=width-40) { [timelineCommand] return timelineCommand(0); }
    [x,width] var i = (x-151)/((width-191)/12);
    [layerCount,i] if (i<layerCount()) { [timelineCommand,i] return timelineCommand(10+i); }
    [] return 1;
}
unverified proc drawTimeline(w,h) uses [timeline,stripX,stripY,stripWidth,uiRound,label,uiValue,frameRate,displayedFrame,layerCount,line] {
    [stripX,w] var x = stripX(w);
    [stripY,h] var y = stripY(h);
    [stripWidth,w] var width = stripWidth(w);
    [uiRound,x,y,width] uiRound(x,y,width,49,2434600);
    [uiRound,x,y] uiRound(x+8,y+8,60,32,2773364);
    [label,x,y,timeline] label(x+25,y+14,14,16777215,timeline[1] ? "暫停" : "播放");
    [label,x,y,uiValue,frameRate] label(x+84,y+15,13,16053750,uiValue(frameRate()," fps"));
    [width] var pitch = (width-191)/12;
    [displayedFrame] var selected = displayedFrame();
    [] var i = 0;
    [i] while (i<12) {
        [x,i,pitch] var pos = x+151+i*pitch;
        [layerCount,i] var valid = i<layerCount();
        [uiRound,pos,y,pitch,selected,i,valid] uiRound(pos,y+8,pitch-4,32,selected==i ? 2641348 : valid ? 4605773 : 1710877);
        [valid] if (valid) {
            [label,pos,pitch,i,y,uiValue] label(pos+(pitch-4)/2-(i>=9 ? 8 : 4),y+15,13,16777215,uiValue(i+1,""));
        }
        [i] i = i+1;
    }
    [line,x,y,width] line(x+width-27,y+19,x+width-16,y+30,2,12041670);
    [line,x,y,width] return line(x+width-16,y+19,x+width-27,y+30,2,12041670);
}
