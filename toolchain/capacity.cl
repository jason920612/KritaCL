// Emit test sources on stdout. The Makefile redirects each fixture
// into a private directory and runs both successful and rejected cases.

// Reach all 4096 definitions. Checked stub 1 formerly used the same
// ARM label as definition 2465. Exercise the last argument slot as
// well as the high-numbered call inside a checked call.
unverified proc mixedProgram(text) uses [put,num] {
    [text] if (text) {
        [put] put("intent Echo(x:string) -> string { uses []; ensures result==x; }\n");
        [put] put("fn relay implements Echo { return [x] = x; }\n");
    } else {
        [put] put("intent Transfer(x:0..10000) -> 0..10000 { uses []; ensures result==x; }\n");
        [put] put("fn relay implements Transfer { return [x] = x; }\n");
    }
    [] var i = 2;
    [i,text] while (i<=4094+text) {
        [put] put("unverified proc item");
        [num,i] num(i);
        [put] put("() uses [] { [] return 1; }\n");
        [i] i = i+1;
    }
    // Both text boundaries used to alias definition IDs 2465 and 3665.
    // Reach both colliding IDs and local index 4096 * 64 + 63.
    [text] if (text) {
        [put] put("unverified proc textProbe() uses [relay,put,item2465,item3665] {\n");
        [put] put("    [relay,put] stream put(relay(\"ok\"));\n");
        [] i = 0;
        [i] while (i<64) {
            [put] put("    [] var v");
            [num,i] num(i);
            [put] put(" = ");
            [num,i] num(i);
            [put] put(";\n");
            [i] i = i+1;
        }
        [put] return put("    [v63,relay,item2465,item3665] return v63==63 && relay(\"x\")==\"x\" && item2465()+item3665()==2 ? 0 : 1;\n}\n");
    }
    [put] put("unverified proc runProbe() uses [relay,lastItem");
    [] i = 2;
    [i] while (i<=4094) {
        [put] put(",item");
        [num,i] num(i);
        [i] i = i+1;
    }
    [put] put("] {\n    [relay,lastItem] var total = relay(lastItem(1,2,3,4,5,6,7,8));\n");
    [] i = 2;
    [i] while (i<=4094) {
        [put] put("    [total,item");
        [num,i] num(i);
        [put] put("] total = total+item");
        [num,i] num(i);
        [put] put("();\n");
        [i] i = i+1;
    }
    // The eight arguments sum to 36. The 4093 other callees return one each.
    [put] return put("    [total] return total==4129 ? 0 : 1;\n}\n");
}

// Make the aggregate exactly 4 MiB. Whitespace before the final
// procedure pushes its diagnostic near the largest possible location.
unverified proc padding(ch,n) uses [capture,put,finish,part] {
    [capture] capture();
    [] var i = 0;
    [i] while (i<1024) {
        [put,ch] put(ch);
        [i] i = i+1;
    }
    [finish] var block = finish();
    [n] while (n>=1024) {
        [put,block] put(block);
        [n] n = n-1024;
    }
    [put,part,block,n] return put(part(block,0,n));
}

// List the empty files for creation, or emit a 240/241-member project.
unverified proc memberList(names,extra) uses [put,num] {
    [names] if (!names) { [put] put("project [\"first.cl\",\"member2.cl\""); }
    [] var i = 3;
    [i] while (i<=239) {
        [names] if (!names) { [put] put(",\""); }
        [put] put("member");
        [num,i] num(i);
        [put,names] put(names ? ".cl\n" : ".cl\"");
        [i] i = i+1;
    }
    [names] if (!names) {
        [extra] if (extra) { [put] put(",\"extra.cl\""); }
        [put] put(",\"last.cl\"];\n");
    }
    [] return 0;
}

// A raw program may use all 4096 IDs. A checked program keeps the
// original proof tables and their 1024-definition ceiling.
unverified proc declarations(checked) uses [put,num] {
    [] var i = 1;
    [i,checked] while (i<=(checked ? 1024 : 4096)) {
        [checked] if (checked) {
            [put] put("intent Check");
            [num,i] num(i);
            [put] put("() -> 0..0 { uses []; ensures result==0; }\nfn checked");
            [num,i] num(i);
            [put] put(" implements Check");
            [num,i] num(i);
            [put] put(" { return [] = 0; }\n");
        } else {
            [put] put("unverified proc raw");
            [num,i] num(i);
            [put] put("() uses [] { [] return 0; }\n");
        }
        [i] i = i+1;
    }
    [] return 0;
}

// The first checked array parameter is descriptor 16392. Give a raw
// local that exact row number, then cross the end of the descriptor
// table with a branch. Compiling both graph and source must agree.
unverified proc statementFixture() uses [put] {
    [put] put("intent Sample(data[1]: 0..11) -> 0..11 { uses []; ensures result==data[0]; }\n");
    [put] put("proc grab implements Sample { [data] return data[0]; }\n");
    [put] put("buffer ink[1];\nunverified proc rowProbe() uses [grab,ink] { [] var v = 0;\n");
    [] var i = 3;
    [i] while (i<59999) {
        [i] if (i==16392) { [put] put("[] var shadow = 8;\n"); }
        else {
            [i] if (i==24584) { [put] put("[shadow] if (shadow==8) { [] shadow=9; }\n"); [i] i = i+1; }
            else {
                [i] if (i==32768) { [put] put("[shadow] var upper = shadow+1;\n"); }
                else { [put] put("[] v=0;\n"); }
            }
        }
        [i] i = i+1;
    }
    [put] return put("[ink,upper] ink[0] = upper;\n[grab,ink] return grab(ink)==10 ? 0 : 2;\n}\n");
}

// Leave enough bytes for the 60000-row graph above to fit in one
// source file. Exercise row 65535 separately: a writable checked call
// needs the last guard slot, and the exclusive body end must be 65536.
unverified proc lastStatement(mode) uses [put] {
    [put] put("intent Transfer(a[1]:0..7,b[1]:0..7) -> 0..7 { uses []; updates a[0]=b[0]; ensures result==b[0]; }\n");
    [put] put("proc send implements Transfer { [a,b] a[0]=b[0]; [b] return b[0]; }\n");
    [put] put("buffer pair[2];\nunverified proc lastRow() uses [pair,nargs,send] {\n[] var v=0;\n");
    [] var i = 4;
    [i] while (i<65530) {
        [put] put("[] v=0;\n");
        [i] i = i+1;
    }
    [put] put("[nargs] var side=nargs()==1;\n[] var x=0;\n");
    [put] put("[x] while (x<1) { [x] x=x+1; }\n");
    [put] put("[x,pair] pair[0]=x;\n");
    [mode] if (mode==1) { [put] put("[] v=0;\n"); }
    [mode] if (mode==2) { [put] return put("[pair,send] return send(pair[0,1],pair[0,1]);\n}\n"); }
    [mode] if (mode==3) { [put] return put("[pair,send,side] return send(pair[0,1],pair[side,1])+0;\n}\n"); }
    [put] return put("[pair,send,side] return send(pair[0,1],pair[side,1]);\n}\n");
}

// A dense series of nine-name statements crosses the old boundary and
// forces both the owner's ordered index and each statement index to be
// used in the high half. The last legal entry is a sentinel. Make the
// probe read every buffer and write one to check the effect table too.
unverified proc dependencyFixture(overflow,missing) uses [put] {
    // Three slots in sink. Two for dense's uses, eight initializers,
    // two padding assignments, 13103 ten-slot calls and one return.
    [put] put("unverified proc sink(a,b,c,d,e,f,g,h) uses [] { [h] return h; }\n");
    [put] put("unverified proc dense() uses [sink] { [] var a=0; [] var b=1; [] var c=2; [] var d=3; [] var e=4; [] var f=5; [] var g=6; [] var h=7;\n");
    [put] put("[] a=0; [] a=0;\n");
    [] var i = 0;
    [i] while (i<13103) {
        [put] put("[a,b,c,d,e,f,g,h,sink] sink(a,b,c,d,e,f,g,h);\n");
        [i] i = i+1;
    }
    [overflow] if (overflow) { [put] put("[] a=0;\n"); }
    [put] put("[] return 0; }\n");
    // Another 11+2+2+10 slots make 131071. Names are looked up out of
    // order, including accesses to the last buffer and the ninth name.
    [put] put("buffer q0[1]; buffer q1[1]; buffer q2[1]; buffer q3[1]; buffer q4[1]; buffer q5[1]; buffer q6[1]; buffer q7[1];\n");
    [put] put("unverified proc edgeProbe() uses [q0,q1,q2,q3,q4,q5,q6,q7,sink,dense] {\n");
    [put] put("[dense] dense(); [q7] q7[0]=9;\n");
    [put] put("[q0,q1,q2,q3,q4,q5,q6,");
    [missing] if (missing!=1) { [put,missing] put(missing==2 ? "q0," : "q7,"); }
    [put] return put("sink] return sink(q0[0],q1[0],q2[0],q3[0],q4[0],q5[0],q6[0],q7[0])==9 ? 0 : 3; }\n");
}

// Checked procedures keep the 65535-slot graph prefix. Each empty uses
// and four-slot return cost five slots together. The 127 bodies with
// 102 assertions cost 515 each, and the last uses the final 130 slots.
unverified proc checkedDependencies(overflow) uses [put,num] {
    [] var i = 0;
    [i] while (i<128) {
        [put] put("intent Checked");
        [num,i] num(i);
        [put] put("(a:0..0,b:0..0,c:0..0,d:0..0) -> 0..0 { uses []; ensures result==0; }\n");
        [put] put("proc testChecked");
        [num,i] num(i);
        [put] put(" implements Checked");
        [num,i] num(i);
        [put] put(" {\n");
        [] var j = 0;
        [j,i] while (j<(i==127 ? 25 : 102)) {
            [put] put("[a,b,c,d] assert a+b+c+d==0;\n");
            [j] j = j+1;
        }
        [put,overflow,i] put(overflow && i==127 ? "[a,b,c,d] return a+b+c+d; }\n" : "[a,b,c] return a+b+c; }\n");
        [i] i = i+1;
    }
    [] return 0;
}

// Each nested call tree costs 25 nodes. Compact source keeps its printed
// and graph forms below the same per-file byte limit. Only the entry,
// bridge and q are reachable, so native code size stays independent.
unverified proc expressionBank() uses [put] {
    [] var i = 0;
    [i] while (i<5242) {
        [put] put("[q] q(q(q(1,2,3,4,5,6,7,8),2,3,4,5,6,7,8),2,3,4,5,6,7,8);\n");
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc expressionFixture(overflow,views) uses [put,expressionBank] {
    [views] if (views) {
            [put] put("intent Transfer(a[1]:0..7,b[1]:0..7) -> 0..7 {\n    uses [];\n    updates a[0]=b[0];\n    ensures result==b[0];\n}\n");
        [put] put("proc send implements Transfer { [a,b] a[0]=b[0]; [b] return b[0]; }\n");
    }
    [put] put("unverified proc q(a,b,c,d,e,f,g,h) uses [] { [h] return h; }\n");
    [put] put("unverified proc lowerBank() uses [q] {\n");
    [expressionBank] expressionBank();
    [put] put("[q] q(q(1+0,2,3,4,5,6,7,8),2,3,4,5,6,7,8); [] return 0; }\n");
    [views] if (views) {
        // The new bank must preserve checked array boundaries and reject
        // overlapping updates before code generation.
        [put] put("buffer pair[2];\nunverified proc transferProbe() uses [pair,send] {\n    [pair] pair[1]=7;\n");
        [put,overflow] put(overflow ? "    [pair,send] send(pair[0,1],pair[0,1]);\n" : "    [pair,send] send(pair[0,1],pair[1,1]);\n");
        [put] return put("    [pair] return pair[0]==7 ? 0 : 2;\n}\n");
    }
    // q + lowerBank occupy 1 + 131070 slots. The next two literals land
    // on the old ARM entry sentinels. The last call (node 262143) reads
    // its eighth argument from the final slot in the upper operand bank.
    [put] put("unverified proc bridge() uses [] { [] return 2+5; }\n");
    [put] put("unverified proc upperBank() uses [q] {\n");
    [expressionBank] expressionBank();
    [put] put("[] return 0; }\nbuffer ink[1];\nunverified proc expressionProbe() uses [ink,q,bridge] {\n");
    [put] put("[ink,bridge] ink[0]=bridge();\n[ink,q] return q(");
    [put,overflow] put(overflow ? "!0" : "1");
    [put] return put(",2,3,4,5,6,7,ink[0]==7 ? 0 : 4); }\n");
}

// 91 four-node contracts and bodies, plus 14523 nine-node assertions.
// Replacing the final zero with !1 adds exactly one checked expression.
unverified proc checkedExpressions(overflow) uses [put,num] {
    [] var i = 0;
    [i] while (i<91) {
        [put] put("intent Check");
        [num,i] num(i);
        [put] put("() -> 0..0 { uses []; ensures result==0; }\nproc test");
        [num,i] num(i);
        [put] put(" implements Check");
        [num,i] num(i);
        [put] put(" {\n");
        [] var j = 0;
        [j,i] while (j<(i==90 ? 123 : 160)) {
            [put] put("[] assert 1+1+1+1==4;\n");
            [j] j = j+1;
        }
        [put,overflow,i] put(overflow && i==90 ? "[] return !1; }\n" : "[] return 0; }\n");
        [i] i = i+1;
    }
    [] return 0;
}

// At 14417 rows __text is exactly 0x3f2ef0 bytes. Including the 4 KiB
// header, one 16 KiB data page and the signature gives 4194176 bytes.
// One more row needs a new text page. The loop exercises both directions
// of a long branch and the per-row buffer references require relocations
// in all four banks.
unverified proc imageFixture(overflow) uses [put,num] {
    [put] put("buffer ink[1];\nunverified proc imageProbe() uses [ink] {\n[] var run=1;\n[run] while(run) {\n");
    [] var i = 0;
    [] var expected = 0;
    [i,overflow] while (i<14417+overflow) {
        [put] put("[ink] ink[0]=(ink[0]+1)%97+(ink[0]+1)%13;\n");
        [expected] expected = (expected+1)%97+(expected+1)%13;
        [i] i = i+1;
    }
    [put] put("[] run=0;\n}\n[ink] return ink[0]==");
    [num,expected] num(expected);
    [put] return put(" ? 0 : 2;\n}\n");
}

unverified proc capacity() uses [imageFixture,expressionFixture,checkedExpressions,dependencyFixture,checkedDependencies,statementFixture,lastStatement,nargs,arg,mixedProgram,memberList,padding,len,read,put,num,declarations] {
    [nargs] if (nargs()!=2) { [] return 2; }
    [arg] var key = arg(1);
    [key] if (key=="image" || key=="image-overflow") {
        [imageFixture,key] return imageFixture(key=="image-overflow");
    }
    [key] if (key=="expressions" || key=="expression-overflow" || key=="high-views" || key=="high-alias") {
        [expressionFixture,key] return expressionFixture(key=="expression-overflow" || key=="high-alias",key=="high-views" || key=="high-alias");
    }
    [key] if (key=="checked-expressions" || key=="checked-expression-overflow") {
        [checkedExpressions,key] return checkedExpressions(key=="checked-expression-overflow");
    }
    [key] if (key=="edges" || key=="overflow-edges" || key=="missing-edge" || key=="duplicate-edge") {
        [dependencyFixture,key] return dependencyFixture(key=="overflow-edges",key=="duplicate-edge" ? 2 : key=="missing-edge");
    }
    [key] if (key=="next-edge") {
        [put] return put("unverified proc beyond() uses [] { [] return 1; }\n");
    }
    [key] if (key=="checked-edges" || key=="checked-edge-overflow") {
        [checkedDependencies,key] return checkedDependencies(key=="checked-edge-overflow");
    }
    [key] if (key=="rows") { [statementFixture] return statementFixture(); }
    [key] if (key=="high-rows" || key=="overflow" || key=="row-alias" || key=="row-context") {
        [lastStatement,key] return lastStatement(key=="overflow" ? 1 : key=="row-alias" ? 2 : key=="row-context" ? 3 : 0);
    }
    [key] if (key=="checked-rows") {
        [put] put("intent Check() -> 0..0 { uses []; ensures result==0; }\nproc valid implements Check {\n");
        [] var j = 0;
        [j] while (j<16383) { [put] put("[] assert 1==1;\n"); [j] j = j+1; }
        [put] return put("[] return 0; }\n");
    }
    [key] if (key=="first.cl" || key=="text.cl") { [mixedProgram,key] return mixedProgram(key=="text.cl"); }
    [key] if (key=="members") { [memberList] return memberList(1,0); }
    [key] if (key=="limit.clproj" || key=="extra.clproj") {
        [memberList,key] return memberList(0,key=="extra.clproj");
    }
    // first.cl plus member2 is the first MiB. Members 3 and 4 add
    // one MiB each. The final file still probes the largest line number.
    [key] if (key=="page") { [padding] return padding(" ",1048576); }
    [key] if (key=="member2.cl") { [padding,len,read] return padding(" ",1048576-len(read("first.cl"))); }
    [] var last = "unverified proc lastItem(a,b,c,d,e,f,g,h) uses [] {\n    [a,b,c,d,e,f,g,h] return a+b+c+d+e+f+g+h;\n}\n";
    [key] if (key=="last.cl") {
        [padding,len,last] padding("\n",1048576-len(last));
        [put,last] return put(last);
    }
    [key] if (key=="diagnostic") {
        [put] put("last.cl:");
        [num,len,last] num(1048577-len(last));
        [put] return put(": limit");
    }
    [key] if (key=="raw.cl" || key=="checked.cl") {
        [declarations,key] return declarations(key=="checked.cl");
    }
    [key] if (key=="byte") { [put] return put(" "); }
    [key] if (key=="procedure") { [put] return put("unverified proc oneMore() uses [] { [] return 1; }\n"); }
    [key] if (key=="function") { [put] return put("fn overflow implements Check1 { return [] = 0; }\n"); }
    [] return 2;
}
