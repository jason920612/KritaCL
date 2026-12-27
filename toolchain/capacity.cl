// Emit test sources on stdout. The Makefile redirects each fixture
// into a private directory and runs both successful and rejected cases.

// Reach all 2048 definitions. Checked stub 1 formerly used the same
// ARM label as definition 1465. Exercise the last argument slot as
// well as the high-numbered call inside a checked call.
unverified proc mixedProgram() uses [put,num] {
    [put] put("intent Transfer(x:0..10000) -> 0..10000 { uses []; ensures result==x; }\n");
    [put] put("fn relay implements Transfer { return [x] = x; }\n");
    [] var i = 2;
    [i] while (i<=2046) {
        [put] put("unverified proc item");
        [num,i] num(i);
        [put] put("() uses [] { [] return 1; }\n");
        [i] i = i+1;
    }
    [put] put("unverified proc runProbe() uses [relay,lastItem");
    [] i = 2;
    [i] while (i<=2046) {
        [put] put(",item");
        [num,i] num(i);
        [i] i = i+1;
    }
    [put] put("] {\n    [relay,lastItem] var total = relay(lastItem(1,2,3,4,5,6,7,8));\n");
    [] i = 2;
    [i] while (i<=2046) {
        [put] put("    [total,item");
        [num,i] num(i);
        [put] put("] total = total+item");
        [num,i] num(i);
        [put] put("();\n");
        [i] i = i+1;
    }
    // The eight arguments sum to 36. The 2045 other callees return one each.
    [put] return put("    [total] return total==2081 ? 0 : 1;\n}\n");
}

// Make the aggregate exactly 2 MiB. Whitespace before the final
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

// A raw program may use all 2048 IDs. A checked program keeps the
// original proof tables and their 1024-definition ceiling.
unverified proc declarations(checked) uses [put,num] {
    [] var i = 1;
    [i,checked] while (i<=(checked ? 1024 : 2048)) {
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
unverified proc statementFixture(overflow) uses [put] {
    [put] put("intent Sample(data[1]: 0..11) -> 0..11 { uses []; ensures result==data[0]; }\n");
    [put] put("proc grab implements Sample { [data] return data[0]; }\n");
    [put] put("buffer ink[1];\nunverified proc rowProbe() uses [grab,ink] { [] var v = 0;\n");
    [] var i = 3;
    [i,overflow] while (i<32766+overflow) {
        [i] if (i==16392) { [put] put("[] var shadow = 8;\n"); }
        else {
            [i] if (i==24584) { [put] put("[shadow] if (shadow==8) { [] shadow=9; }\n"); [i] i = i+1; }
            else { [put] put("[] v=0;\n"); }
        }
        [i] i = i+1;
    }
    [put] return put("[ink,shadow] ink[0] = shadow;\n[grab,ink] return grab(ink)==9 ? 0 : 2;\n}\n");
}

unverified proc capacity() uses [statementFixture,nargs,arg,mixedProgram,memberList,padding,len,read,put,num,declarations] {
    [nargs] if (nargs()!=2) { [] return 2; }
    [arg] var key = arg(1);
    [key] if (key=="rows" || key=="overflow") {
        [statementFixture,key] return statementFixture(key=="overflow");
    }
    [key] if (key=="checked-rows") {
        [put] put("intent Check() -> 0..0 { uses []; ensures result==0; }\nproc valid implements Check {\n");
        [] var j = 0;
        [j] while (j<16383) { [put] put("[] assert 1==1;\n"); [j] j = j+1; }
        [put] return put("[] return 0; }\n");
    }
    [key] if (key=="first.cl") { [mixedProgram] return mixedProgram(); }
    [key] if (key=="members") { [memberList] return memberList(1,0); }
    [key] if (key=="limit.clproj" || key=="extra.clproj") {
        [memberList,key] return memberList(0,key=="extra.clproj");
    }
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
