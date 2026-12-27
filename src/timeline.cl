// The timeline uses one paint layer per cel. While playing, the preview is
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
// Selecting a filter keeps the inspector on that layer. The paused
// preview uses the nearest lower cel it can affect, or the first paint
// layer if no such cel exists. Empty timelines show the stack composite.
unverified proc displayedFrame() uses [timeline,celCount,layerActive,playbackCel,celLayer,adjustKind,folderOf,folderContains] {
    [timeline] if (timeline[1]) {
        [celLayer,playbackCel,celCount,timeline] return celLayer(playbackCel(celCount(),timeline[7],timeline[3]));
    }
    [layerActive] var index = layerActive();
    [adjustKind,index] if (!adjustKind(index)) { [index] return index; }
    [folderOf,index] var id = folderOf(index);
    [index] while (index>0) {
        [index] index = index-1;
        [adjustKind,index,folderContains,id] if (!adjustKind(index) && folderContains(id,index)) { [index] return index; }
    }
    [celLayer] return celLayer(0);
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
unverified proc advanceFrame(now) uses [timeline,frameRate,celCount,playbackPeriod,playbackStep,playbackCel,layerSelect,celHold,celLayer] {
    [timeline,now] if (!timeline[1] || now<timeline[4]) { [] return 0; }
    [frameRate] var interval = 1000000000/frameRate();
    [celCount] var count = celCount();
    [count] if (count<2) { [timeline] timeline[1] = 0; [] return 1; }
    [timeline] var mode = timeline[7];
    // A long suspend can span thousands of frames. Skip full cycles
    // before walking the remaining variable-length exposures.
    [timeline] if (!timeline[8]) {
        [playbackPeriod,count,mode] var phases = playbackPeriod(count,mode);
        [now,timeline,interval,phases] if (now-timeline[4]>=interval*phases) {
            [] var duration = 0;
            [] var i = 0;
            [i,phases] while (i<phases) {
                [duration,interval,celHold,celLayer,playbackCel,count,mode,i] duration = duration+interval*celHold(celLayer(playbackCel(count,mode,i)));
                [i] i = i+1;
            }
            [timeline,now,duration] timeline[4] = timeline[4]+(now-timeline[4])/duration*duration;
        }
    }
    [now,timeline] while (now>=timeline[4]) {
        [timeline,count,mode,playbackStep] var phase = playbackStep(count,mode,timeline[8],timeline[3],1);
        [phase] if (phase<0) {
            [timeline] timeline[1] = 0;
            [timeline] timeline[3] = 0;
            [layerSelect,celLayer,mode,count] layerSelect(celLayer(mode==0 ? count-1 : 0));
            [] return 1;
        }
        [timeline,phase] timeline[3] = phase;
        [timeline,interval,celHold,celLayer,playbackCel,count,mode,phase] timeline[4] = timeline[4]+interval*celHold(celLayer(playbackCel(count,mode,phase)));
    }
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
unverified proc startFrames() uses [timeline,celCount,celOrdinal,displayedFrame,playbackCel,clockNow,frameRate,celHold,celLayer] {
    [celCount] var count = celCount();
    [count] if (count<2) { [] return 1; }
    [celOrdinal,displayedFrame] var index = celOrdinal(displayedFrame());
    [timeline] var mode = timeline[7];
    [mode,count,index] var phase = mode==1 ? count-1-index : index;
    // Pausing midway through the return leg must preserve its direction.
    [mode,timeline,playbackCel,count,index] if (mode==2 && timeline[3]<2*(count-1) &&
        playbackCel(count,mode,timeline[3])==index) { [timeline] phase = timeline[3]; }
    // Replay from the beginning when a single pass already ended.
    [timeline,mode,phase,count] if (timeline[8] && mode!=2 && phase==count-1) { [] phase = 0; }
    [timeline,phase] timeline[3] = phase;
    [timeline] timeline[1] = 1;
    [timeline,clockNow,frameRate,celHold,celLayer,playbackCel,count,mode,phase] timeline[4] = clockNow()+1000000000/frameRate()*celHold(celLayer(playbackCel(count,mode,phase)));
    [] return 1;
}
// 0 toggles the strip, 1 play/pause, 2/3 step, 4 cycles speed, 5..7
// select a speed, 8 onion skin, 9 direction, -1 looping.
// IDs at and above 10 always represent dense cel ordinals.
unverified proc timelineCommand(id) uses [timeline,finishStroke,state,dismissPickers,pauseFrames,celOrdinal,displayedFrame,celLayer,layerSelect,celCount,startFrames,frameRate] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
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
        [celCount] var count = celCount();
        [count] if (!count) { [] return 1; }
        [celOrdinal,displayedFrame] var rank = celOrdinal(displayedFrame());
        [rank,count,layerSelect,celLayer,id] layerSelect(celLayer((rank+count+(id==2 ? -1 : 1))%count));
    }
    [id] if (id==4) { [timeline,frameRate] timeline[2] = frameRate()==24 ? 6 : frameRate()*2; }
    [id] if (id>=5 && id<=7) { [id,timeline] timeline[2] = id==5 ? 6 : id==6 ? 12 : 24; }
    [id] if (id==8) { [timeline] timeline[6] = !timeline[6]; }
    [id] if (id==9) {
        [timeline] timeline[3] = 0;
        [timeline] timeline[7] = (timeline[7]+1)%3;
    }
    [id,celCount] if (id>=10 && id-10<celCount()) {
        [timeline] timeline[3] = 0;
        [layerSelect,celLayer,id] layerSelect(celLayer(id-10));
    }
    [id] if (id== -1) { [timeline] timeline[8] = !timeline[8]; }
    [] return 1;
}

unverified proc stripX(w) uses [state,dockPivot,stripWidth] {
    [state,w,dockPivot,stripWidth] return (dockPivot(w,1-state[14])-stripWidth(w))/2;
}
unverified proc stripY(h) uses [state] { [state,h] return h-(state[14] ? 51 : 77); }
unverified proc stripWidth(w) uses [state,dockSpan] {
    [state,w,dockSpan] var span = dockSpan(w,1-state[14]);
    [span] return span<640 ? span : 640;
}
// Short animations retain the twelve-card strip. Longer sequences get
// page arrows and wider cards for larger numbers. The page always follows
// the selected (or playing) cel, including after edits and window resizes.
unverified proc stripDigits(n) uses [] {
    [] var digits = 1;
    [n] while (n>=10) {
        [n] n = n/10;
        [digits] digits = digits+1;
    }
    [digits] return digits;
}
unverified proc stripSpan(width) uses [] {
    [width] return width-(width<579 ? 52 : 339);
}
unverified proc stripColumns(width) uses [celCount,stripSpan,stripDigits,uiClamp] {
    [celCount] var count = celCount();
    [count] if (count<=12) { [] return 12; }
    [stripDigits,count] var digits = stripDigits(count);
    [stripSpan,width,uiClamp,digits] return uiClamp((stripSpan(width)-44)/(10+8*digits),1,12);
}
unverified proc stripPitch(width) uses [stripSpan,celCount,stripColumns] {
    [width,stripSpan,celCount,stripColumns] return (stripSpan(width)-(celCount()>12 ? 44 : 0))/stripColumns(width);
}
unverified proc stripPage(columns) uses [celOrdinal,displayedFrame] {
    [celOrdinal,displayedFrame,columns] return celOrdinal(displayedFrame())/columns*columns;
}
unverified proc stripArrow(x,y,forward,enabled) uses [uiRound,line] {
    [enabled] var ink = enabled ? 16053750 : 6448746;
    [forward] var dx = forward ? 3 : -3;
    [uiRound,x,y,enabled] uiRound(x+1,y+8,19,32,enabled ? 3619389 : 2434600);
    [line,x,y,dx,ink] line(x+10-dx,y+18,x+10+dx,y+24,2,ink);
    [line,x,y,dx,ink] return line(x+10+dx,y+24,x+10-dx,y+30,2,ink);
}
unverified proc stripClick(x,y,w,h) uses [timeline,stripX,stripY,stripTop,stripWidth,stripPitch,stripSpan,stripColumns,stripPage,celCount,timelineCommand] {
    [timeline] if (!timeline[0]) { [] return 0; }
    [x,stripX,w] x = x-stripX(w);
    [stripWidth,w] var width = stripWidth(w);
    [x,y,width,stripTop,w,h,stripY] if (x<0 || x>=width || y<stripTop(w,h) || y>=stripY(h)+51) { [] return 0; }
    [celCount] if (!celCount()) { [x,width,timelineCommand] return x>=width-36 ? timelineCommand(0) : 1; }
    [width,stripY,h,y,x] if (width<579 ? y<stripY(h)+5 : x>=151 && x<width-188) {
        [width,stripPitch] var pitch = stripPitch(width);
        [x,width] var offset = x-(width<579 ? 44 : 151);
        [stripColumns,width] var columns = stripColumns(width);
        [stripPage,columns] var first = stripPage(columns);
        [celCount] var count = celCount();
        [offset,stripSpan,width] if (offset<0 || offset>=stripSpan(width)) { [] return 1; }
        [count] if (count>12) {
            [offset] if (offset<22) {
                [timelineCommand,first] return first ? timelineCommand(10+first-1) : 1;
            }
            [offset,stripSpan,width] if (offset>=stripSpan(width)-22) {
                [timelineCommand,first,columns,count] return first+columns<count ? timelineCommand(10+first+columns) : 1;
            }
            [offset] offset = offset-22;
        }
        [offset,pitch,columns,first,count] if (pitch>0 && offset<pitch*columns && first+offset/pitch<count) {
            [timelineCommand,first,offset,pitch] return timelineCommand(10+first+offset/pitch);
        }
        [] return 1;
    }
    [x] if (x<72) { [timelineCommand] return timelineCommand(1); }
    [x] if (x<151) { [timelineCommand] return timelineCommand(4); }
    [x,width] if (x>=width-36) { [timelineCommand] return timelineCommand(0); }
    [x,width] if (x>=width-83) { [timelineCommand] return timelineCommand(-1); }
    [x,width] if (x>=width-130) { [timelineCommand] return timelineCommand(9); }
    [x,width] if (x>=width-188) { [timelineCommand] return timelineCommand(8); }
    [] return 1;
}
unverified proc drawTimeline(w,h) uses [stripDigits,stripColumns,stripSpan,stripArrow,stripPage,layerCount,adjustKind,timeline,stripX,stripY,stripTop,stripWidth,stripPitch,uiRound,label,uiValue,frameRate,displayedFrame,celOrdinal,celLayer,celCount,line,rect,celHold,tr,english] {
    [stripX,w] var x = stripX(w);
    [stripY,h] var y = stripY(h);
    [stripWidth,w] var width = stripWidth(w);
    [stripTop,w,h] var top = stripTop(w,h);
    [top,y] var narrow = top!=y;
    [uiRound,x,y,top,width] uiRound(x,top,width,y-top+49,2434600);
    [celCount] if (!celCount()) {
        [label,x,y,tr] label(x+16,y+14,13,16053750,tr("新增繪圖層以建立動畫畫格","Add a paint layer to create a cel"));
        [line,x,width,y] line(x+width-24,y+19,x+width-13,y+30,2,12041670);
        [line,x,width,y] return line(x+width-13,y+19,x+width-24,y+30,2,12041670);
    }
    [uiRound,x,y] uiRound(x+8,y+8,60,32,2773364);
    [label,x,y,timeline,tr,english] label(x+(english() && timeline[1] ? 19 : 25),y+14,14,16777215,timeline[1] ? tr("暫停","Pause") : tr("播放","Play"));
    [stripPitch,width] var pitch = stripPitch(width);
    [celOrdinal,displayedFrame] var selected = celOrdinal(displayedFrame());
    [] var i = 0;
    // Keep a single row for a normal sequence. Once any cel is held,
    // align both rows throughout and identify their units at the left.
    [i,layerCount,adjustKind,celHold] while (i<layerCount() && (adjustKind(i) || celHold(i)==1)) { [i] i = i+1; }
    [i,layerCount] var durations = i<layerCount();
    [durations] if (durations) {
        [label,x,y,uiValue,frameRate] label(x+76,y+15,12,16053750,uiValue(frameRate()," fps"));
        [x,narrow] var legend = x+(narrow ? 12 : 123);
        [narrow] if (!narrow) { [rect,x,y] rect(x+116,y+10,1,28,4605773); }
        [label,legend,top,tr] label(legend,top+8,10,14935786,tr("序號","Cel"));
        [label,legend,top,tr] label(legend,top+23,10,10807039,tr("格數","Hold"));
    } else {
        [label,x,y,uiValue,frameRate] label(x+84,y+15,13,16053750,uiValue(frameRate()," fps"));
    }
    [pitch,durations] var card = pitch-(durations ? 2 : 3);
    [stripColumns,width] var columns = stripColumns(width);
    [stripPage,columns] var first = stripPage(columns);
    [x,narrow] var start = x+(narrow ? 44 : 151);
    [celCount] if (celCount()>12) {
        [stripArrow,start,top,first] stripArrow(start,top,0,first>0);
        [stripArrow,start,stripSpan,width,top,first,columns,celCount] stripArrow(start+stripSpan(width)-22,top,1,first+columns<celCount());
        [start] start = start+22;
    }
    [first] i = first;
    [i,first,columns] while (i<first+columns) {
        [start,i,first,pitch] var pos = start+(i-first)*pitch;
        [celCount,i] var valid = i<celCount();
        [uiRound,pos,top,card,selected,i,valid,durations] uiRound(pos,top+(durations ? 5 : 8),card,durations ? 38 : 32,
            selected==i ? 2641348 : valid ? 4605773 : 1710877);
        [valid] if (valid) {
            [pos,card] var center = pos+card/2;
            [label,center,i,top,uiValue,durations,stripDigits] label(center-stripDigits(i+1)*7/2,top+(durations ? 7 : 15),12,16777215,uiValue(i+1,""));
            [durations] if (durations) {
                [celHold,celLayer,i] var hold = celHold(celLayer(i));
                [card,hold] var small = card<21 && hold>=100;
                [label,center,top,uiValue,hold,small,selected,i] label(center-(hold<10 ? 3 : hold<100 ? 6 : small ? 8 : 9),
                    top+23,small ? 9 : 10,hold>1 || selected==i ? 10807039 : 12041670,uiValue(hold,""));
            }
            [timeline,i,selected] if (timeline[6] && !timeline[1] && (i==selected-1 || i==selected+1)) {
                [rect,pos,top,card,i,selected,durations] rect(pos+3,top+(durations ? 38 : 35),card-6,2,i<selected ? 16743792 : 6470655);
            }
        }
        [i] i = i+1;
    }
    [x,width] var end = x+width;
    [uiRound,end,y,timeline] uiRound(end-186,y+8,54,32,timeline[6] && !timeline[1] ? 2641348 : 3619389);
    [label,end,y,tr] label(end-177,y+15,12,16053750,tr("洋蔥皮","Onion"));
    [uiRound,end,y] uiRound(end-128,y+8,43,32,3619389);
    [label,end,y,timeline,tr,english] label(end-(english() && timeline[7]==2 ? 126 : 118),y+15,english() ? 11 : 12,16053750,timeline[7]==0 ? tr("正向","Fwd") : timeline[7]==1 ? tr("反向","Rev") : tr("來回","Bounce"));
    [uiRound,end,y] uiRound(end-81,y+8,43,32,3619389);
    [label,end,y,timeline,tr,english] label(end-(english() ? 74 : 71),y+15,12,16053750,timeline[8] ? tr("單次","Once") : tr("循環","Loop"));
    [line,end,y] line(end-24,y+19,end-13,y+30,2,12041670);
    [line,end,y] return line(end-13,y+19,end-24,y+30,2,12041670);
}

unverified proc holdPanel() uses [finishStroke,state,msg,msg1,msgV,vec,ns,classOf,transformField,transformNumber,uiValue,celHold,layerActive,changeCelHold,celOrdinal,timeline,capture,put,num,finish,frameRate,tr] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [state] state[10] = 0;
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [celOrdinal,layerActive] var rank = celOrdinal(layerActive());
    [rank] if (rank<0) {
        [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("請先選取繪圖層","Select a paint layer first")));
        [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("濾鏡圖層會調整下方畫格，沒有獨立的停留時間。",
            "Filter layers affect the cels below them and have no hold duration of their own.")));
        [msg,alert] msg(alert,"runModal");
        [] return 0;
    }
    [capture] capture();
    [put,tr] put(tr("動畫停留時間 · 序號 ","Hold Duration · Cel "));
    [num,rank] num(rank+1);
    [msg1,alert,ns,finish] msg1(alert,"setMessageText:",ns(finish()));
    [capture] capture();
    [put,tr] put(tr("目前每秒播放 ","Playback is set to "));
    [num,frameRate] num(frameRate());
    [put,tr] put(tr(" 格。設定此圖層在預覽與匯出時持續顯示的格數。"," fps. Choose how many frames this cel stays on screen during playback and export."));
    [msg1,alert,ns,finish] msg1(alert,"setInformativeText:",ns(finish()));
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,36)),"autorelease");
    [transformField,view,uiValue,celHold,layerActive,tr] var field = transformField(view,5,tr("持續格數（1–240）","Hold in frames (1–240)"),uiValue(celHold(layerActive()),""));
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,msg,alert,field] msg1(msg(alert,"window"),"setInitialFirstResponder:",field);
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [transformNumber,field] var hold = transformNumber(field,1,240);
        [hold] if (hold<=240) {
            [timeline] timeline[0] = 1;
            [changeCelHold,hold] return changeCelHold(hold);
        }
        [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("格數必須是 1 到 240 的整數。","Enter a whole number from 1 to 240 frames.")));
    }
    [] return 0;
}
