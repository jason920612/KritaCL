// The timeline uses one layer per frame. While playing, the preview is
// independent of the editor selection and the ordinary composite is intact.
// [visible, playing, fps, phase, next deadline (ns), clock function,
//  onion skin, direction (forward/reverse/ping-pong), single pass]
buffer timeline[9];

unverified proc frameRate() uses [timeline] {
    [timeline] return timeline[2] ? timeline[2] : 12;
}
unverified proc clockNow() uses [symbol,timeline,abiCall] {
    [timeline] if (!timeline[5]) { [timeline,symbol] timeline[5] = symbol("clock_gettime_nsec_np"); }
    [abiCall,timeline] return abiCall(timeline[5],6,0,0,0,0,0,0);
}
unverified proc displayedFrame() uses [timeline,layerCount,layerActive,playbackCel] {
    [timeline,layerCount,layerActive,playbackCel] return timeline[1] ?
        playbackCel(layerCount(),timeline[7],timeline[3]) : layerActive();
}
unverified proc framePixels() uses [timeline,animationPixels,displayedFrame,state] {
    [timeline] if (timeline[0]) {
        [animationPixels,displayedFrame,timeline] var ptr = animationPixels(displayedFrame(),timeline[6] && !timeline[1]);
        [ptr] if (ptr) { [ptr] return ptr; }
    }
    [state] return state[9];
}

// Use one absolute clock for all deadlines. Drop late frames after a modal
// panel or slow redraw. A tick never creates a document history record.
unverified proc advanceFrame(now) uses [timeline,frameRate,layerCount,playbackStep,layerSelect] {
    [timeline,now] if (!timeline[1] || now<timeline[4]) { [] return 0; }
    [frameRate] var interval = 1000000000/frameRate();
    [now,timeline,interval] var count = 1+(now-timeline[4])/interval;
    [timeline,count,interval] timeline[4] = timeline[4]+count*interval;
    [timeline,count,layerCount,playbackStep] var phase = playbackStep(layerCount(),timeline[7],timeline[8],timeline[3],count);
    [phase] if (phase<0) {
        [timeline] timeline[1] = 0;
        [timeline] timeline[3] = 0;
        [layerSelect,timeline,layerCount] layerSelect(timeline[7]==0 ? layerCount()-1 : 0);
        [] return 1;
    }
    [timeline,phase] timeline[3] = phase;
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
unverified proc startFrames() uses [timeline,layerCount,layerActive,playbackCel,clockNow,frameRate] {
    [layerCount] var count = layerCount();
    [count] if (count<2) { [] return 1; }
    [layerActive] var index = layerActive();
    [timeline] var mode = timeline[7];
    [mode,count,index] var phase = mode==1 ? count-1-index : index;
    // Pausing midway through the return leg must preserve its direction.
    [mode,timeline,playbackCel,count,index] if (mode==2 && timeline[3]<2*(count-1) &&
        playbackCel(count,mode,timeline[3])==index) { [timeline] phase = timeline[3]; }
    // Replay from the beginning when a single pass already ended.
    [timeline,mode,phase,count] if (timeline[8] && mode!=2 && phase==count-1) { [] phase = 0; }
    [timeline,phase] timeline[3] = phase;
    [timeline] timeline[1] = 1;
    [timeline,clockNow,frameRate] timeline[4] = clockNow()+1000000000/frameRate();
    [] return 1;
}
// 0 toggles the strip, 1 play/pause, 2/3 step, 4 cycles speed, 5..7
// select a speed, 8 onion skin, 9 direction, 10..21 cel, 22 looping.
unverified proc timelineCommand(id) uses [timeline,paintUp,state,dismissPickers,pauseFrames,layerActive,layerSelect,layerCount,startFrames,frameRate] {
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
    [id] if (id==1) { [startFrames] return startFrames(); }
    [id] if (id==2 || id==3) {
        [timeline] timeline[3] = 0;
        [layerActive,layerCount,layerSelect,id] layerSelect((layerActive()+layerCount()+(id==2 ? -1 : 1))%layerCount());
    }
    [id] if (id==4) { [timeline,frameRate] timeline[2] = frameRate()==24 ? 6 : frameRate()*2; }
    [id] if (id>=5 && id<=7) { [id,timeline] timeline[2] = id==5 ? 6 : id==6 ? 12 : 24; }
    [id] if (id==8) { [timeline] timeline[6] = !timeline[6]; }
    [id] if (id==9) {
        [timeline] timeline[3] = 0;
        [timeline] timeline[7] = (timeline[7]+1)%3;
    }
    [id] if (id>=10 && id<=21) {
        [timeline] timeline[3] = 0;
        [layerSelect,id] layerSelect(id-10);
    }
    [id] if (id==22) { [timeline] timeline[8] = !timeline[8]; }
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
    [x,width] if (x>=width-36) { [timelineCommand] return timelineCommand(0); }
    [x,width] if (x>=width-83) { [timelineCommand] return timelineCommand(22); }
    [x,width] if (x>=width-130) { [timelineCommand] return timelineCommand(9); }
    [x,width] if (x>=width-188) { [timelineCommand] return timelineCommand(8); }
    [width] if (width<351) { [] return 1; }
    [x,width] var i = (x-151)/((width-339)/12);
    [layerCount,i] if (i<layerCount()) { [timelineCommand,i] return timelineCommand(10+i); }
    [] return 1;
}
unverified proc drawTimeline(w,h) uses [timeline,stripX,stripY,stripWidth,uiRound,label,uiValue,frameRate,displayedFrame,layerCount,line,rect] {
    [stripX,w] var x = stripX(w);
    [stripY,h] var y = stripY(h);
    [stripWidth,w] var width = stripWidth(w);
    [uiRound,x,y,width] uiRound(x,y,width,49,2434600);
    [uiRound,x,y] uiRound(x+8,y+8,60,32,2773364);
    [label,x,y,timeline] label(x+25,y+14,14,16777215,timeline[1] ? "暫停" : "播放");
    [label,x,y,uiValue,frameRate] label(x+84,y+15,13,16053750,uiValue(frameRate()," fps"));
    [width] var pitch = (width-339)/12;
    [displayedFrame] var selected = displayedFrame();
    [] var i = 0;
    [i] while (i<12) {
        [x,i,pitch] var pos = x+151+i*pitch;
        [layerCount,i] var valid = i<layerCount();
        [uiRound,pos,y,pitch,selected,i,valid] uiRound(pos,y+8,pitch-3,32,selected==i ? 2641348 : valid ? 4605773 : 1710877);
        [valid] if (valid) {
            [label,pos,pitch,i,y,uiValue] label(pos+(pitch-3)/2-(i>=9 ? 7 : 3),y+15,12,16777215,uiValue(i+1,""));
            [timeline,i,selected] if (timeline[6] && !timeline[1] && (i==selected-1 || i==selected+1)) {
                [rect,pos,y,pitch,i,selected] rect(pos+3,y+35,pitch-9,2,i<selected ? 16743792 : 6470655);
            }
        }
        [i] i = i+1;
    }
    [x,width] var end = x+width;
    [uiRound,end,y,timeline] uiRound(end-186,y+8,54,32,timeline[6] && !timeline[1] ? 2641348 : 3619389);
    [label,end,y] label(end-177,y+15,12,16053750,"洋蔥皮");
    [uiRound,end,y] uiRound(end-128,y+8,43,32,3619389);
    [label,end,y,timeline] label(end-118,y+15,12,16053750,timeline[7]==0 ? "正向" : timeline[7]==1 ? "反向" : "來回");
    [uiRound,end,y] uiRound(end-81,y+8,43,32,3619389);
    [label,end,y,timeline] label(end-71,y+15,12,16053750,timeline[8] ? "單次" : "循環");
    [line,end,y] line(end-24,y+19,end-13,y+30,2,12041670);
    [line,end,y] return line(end-13,y+19,end-24,y+30,2,12041670);
}
