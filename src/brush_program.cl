// Compiler for a closed subset of Codelang expressions. Programs have
// two integer inputs and no effects, calls, loops, pointers or arrays.
// Forward branches preserve lazy &&, || and ?: evaluation. Both the
// contract and the implementation must produce identical instructions.
// [0] source offset, [1] instruction count, [2] declared inputs in use,
// [3] diagnostic, [4,5] expression bounds, [6] code bank, [7,8] bad point.
buffer brushScan[10]; // [9] height of most recently parsed subtree
buffer brushInput[8194];
buffer brushOp[512];
buffer brushArg[512];
buffer brushValues[257];

unverified proc brushSkip() uses [brushInput,brushScan] {
    [brushScan] var i = brushScan[0];
    [brushInput,i] while (brushInput[i]==32 || brushInput[i]==9 || brushInput[i]==10 || brushInput[i]==13) { [i] i = i+1; }
    [brushScan,i] brushScan[0] = i;
    [brushInput,i] return brushInput[i];
}

// A space in a pattern separates two words. Whitespace is optional
// around punctuation but cannot split an identifier or operator.
unverified proc brushMatch(pattern) uses [brushScan,brushInput,brushSkip,len,byte] {
    [] var k = 0;
    [k,len,pattern] while (k<len(pattern)) {
        [byte,pattern,k] var c = byte(pattern,k);
        [brushScan] var at = brushScan[0];
        [brushSkip] var ch = brushSkip();
        [c] if (c==32) {
            [at,brushScan] if (at==brushScan[0]) { [] return 0; }
        } else {
            [ch,c] if (ch!=c) { [] return 0; }
            [brushScan] brushScan[0] = brushScan[0]+1;
            [c] var word = (c>=48 && c<=57) || (c>=65 && c<=90) || (c>=97 && c<=122);
            [k,len,pattern] if (k+1<len(pattern)) {
                [byte,pattern,k] var next = byte(pattern,k+1);
                [word,next,c] if ((word && ((next>=48 && next<=57) || (next>=65 && next<=90) || (next>=97 && next<=122))) ||
                    (c==46 && next==46) || (c==45 && next==62) || (c==61 && next==61)) {
                    [brushInput,brushScan] var following = brushInput[brushScan[0]];
                    [following,next] if (following!=next) { [] return 0; }
                }
            }
        }
        [k] k = k+1;
    }
    [] return 1;
}

unverified proc brushEmit(code,operand) uses [brushOp,brushArg,brushScan] {
    [brushScan] if (brushScan[1]>=256) { [brushScan] brushScan[3] = 2; [] return 0; }
    [brushScan] var i = brushScan[1]+brushScan[6];
    [brushOp,i,code] brushOp[i] = code;
    [brushArg,i,operand] brushArg[i] = operand;
    [brushScan] brushScan[1] = brushScan[1]+1;
    [i] return i+1;
}

// The precedence and left associativity follow Codelang's prec table.
// Codes 160/162 stand for <= and >=. Other binary opcodes are ASCII.
unverified proc brushOperator(a,b) uses [] {
    [a,b] return a==63 ? 1 : a==124 && b==124 ? 2 : a==38 && b==38 ? 3 :
        (a==61 || a==33) && b==61 ? 4 : a==60 || a==62 ? 5 :
        a==43 || a==45 ? 6 : a==42 || a==47 || a==37 ? 7 : 0;
}
unverified proc brushExpression(floor,depth) uses [brushScan,brushInput,brushArg,brushSkip,brushExpression,brushEmit,brushMatch,brushOperator] {
    [depth] if (depth>=32) { [brushScan] brushScan[3] = 2; [] return 0; }
    [brushSkip] var ch = brushSkip();
    [ch] if (!ch) { [] return 0; }
    [brushScan] brushScan[0] = brushScan[0]+1;
    [] var height = 1;
    [] var negative = 0;
    [ch] if (ch==45) {
        [brushSkip] var look = brushSkip();
        [look] if (look>=48 && look<=57) {
            [] negative = 1;
            [look] ch = look;
            [brushScan] brushScan[0] = brushScan[0]+1;
        }
    }
    [ch] if (ch==40) {
        [brushExpression,depth,brushMatch] if (!brushExpression(1,depth+1) || !brushMatch(")")) { [] return 0; }
        [brushScan] height = brushScan[9];
    } else {
        [ch] if (ch==45 || ch==33) {
            [brushExpression,depth,brushEmit,ch] if (!brushExpression(8,depth+1) || !brushEmit(ch==45 ? 1 : 2,0)) { [] return 0; }
            [brushScan] height = brushScan[9]+1;
        } else {
            [ch] if (ch==120 || ch==121) {
                [brushScan,ch] if (ch==120 && !(brushScan[2]%2)) { [brushScan] brushScan[2] = brushScan[2]+1; }
                [brushScan,ch] if (ch==121 && brushScan[2]<2) { [brushScan] brushScan[2] = brushScan[2]+2; }
                [brushEmit,ch] if (!brushEmit(ch,0)) { [] return 0; }
            } else {
                [ch] if (ch<48 || ch>57) { [] return 0; }
                [ch] var value = ch-48;
                [brushInput,brushScan] var digit = brushInput[brushScan[0]];
                [digit] while (digit>=48 && digit<=57) {
                    [value,digit] value = value*10+digit-48;
                    [value,negative] if (value>2147483647+negative) { [brushScan] brushScan[3] = 6; [] return 0; }
                    [brushScan] brushScan[0] = brushScan[0]+1;
                    [brushInput,brushScan] digit = brushInput[brushScan[0]];
                }
                [brushEmit,value,negative] if (!brushEmit(0,negative ? -value : value)) { [] return 0; }
            }
        }
    }
    [] while (1) {
        [brushSkip] var a = brushSkip();
        [brushInput,brushScan] var b = brushInput[brushScan[0]+1];
        [brushOperator,a,b] var priority = brushOperator(a,b);
        // A long left-associated expression can be tall even when the
        // recursive descent itself stays shallow.
        [height] if (height>32) { [brushScan] brushScan[3] = 2; [] return 0; }
        [priority,floor] if (priority<floor) { [brushScan,height] brushScan[9] = height; [] return 1; }
        [priority,b] var pair = (priority>=2 && priority<=4) || (priority==5 && b==61);
        [brushScan,pair] brushScan[0] = brushScan[0]+1+pair;
        [priority] if (priority==1) {
            [brushEmit] var test = brushEmit(63,0);
            [test,brushExpression,depth,brushMatch] if (!test || !brushExpression(1,depth+1) || !brushMatch(":")) { [] return 0; }
            [height,brushScan] if (height<brushScan[9]) { [brushScan] height = brushScan[9]; }
            [brushEmit] var otherwise = brushEmit(58,0);
            [otherwise] if (!otherwise) { [] return 0; }
            [brushArg,test,brushScan] brushArg[test-1] = brushScan[1];
            [brushExpression,depth] if (!brushExpression(1,depth+1)) { [] return 0; }
            [brushArg,otherwise,brushScan] brushArg[otherwise-1] = brushScan[1];
            [height,brushScan] brushScan[9] = 1+(height>brushScan[9] ? height : brushScan[9]);
            [brushScan] if (brushScan[9]>32) { [brushScan] brushScan[3] = 2; [] return 0; }
            [] return 1;
        }
        [priority] if (priority<4) {
            [brushEmit,a] var jump = brushEmit(a,0);
            [jump,brushExpression,priority,depth,brushEmit] if (!jump || !brushExpression(priority+1,depth+1) || !brushEmit(3,0)) { [] return 0; }
            [brushArg,jump,brushScan] brushArg[jump-1] = brushScan[1];
        } else {
            [brushExpression,priority,depth] if (!brushExpression(priority+1,depth+1)) { [] return 0; }
            [brushEmit,a,priority,pair] if (!brushEmit(priority==5 && pair ? a+100 : a,0)) { [] return 0; }
        }
        [height,brushScan] height = 1+(height>brushScan[9] ? height : brushScan[9]);
    }
    [] return 0;
}

// All operands are signed i32. Arithmetic uses wide intermediates, then
// checks the result before allowing it to become another operand.
unverified proc brushEval(x,y) uses [brushScan,brushOp,brushArg,brushValues] {
    [] var pc = 0;
    [] var n = 0;
    [pc,brushScan] while (pc<brushScan[1]) {
        [brushOp,pc] var op = brushOp[pc];
        [brushArg,pc] var argValue = brushArg[pc];
        [pc] pc = pc+1;
        [op] if (op==0 || op==120 || op==121) {
            [brushValues,n,op,argValue,x,y] brushValues[n] = op==0 ? argValue : op==120 ? x : y;
            [n] n = n+1;
        } else {
            [n] if (n<1) { [] return -1; }
            [brushValues,n] var rhs = brushValues[n-1];
            [op] if (op==63 || op==58 || op==38 || op==124) {
                [op,rhs] if (op==58 || (op==63 && !rhs) || (op==38 && !rhs) || (op==124 && rhs)) {
                    [argValue] pc = argValue;
                    [op] if (op==38 || op==124) { [brushValues,n,op] brushValues[n-1] = op==124; }
                    [op] if (op==63) { [n] n = n-1; }
                } else { [n] n = n-1; }
            } else {
                [] var result = 0;
                [op] if (op<4) {
                    [op,rhs] result = op==1 ? -rhs : op==2 ? !rhs : rhs!=0;
                } else {
                    [n] if (n<2) { [] return -1; }
                    [n] n = n-1;
                    [brushValues,n] var lhs = brushValues[n-1];
                    [op,rhs,lhs] if ((op==47 || op==37) && (!rhs || (lhs== -2147483648 && rhs== -1))) { [] return -1; }
                    [op,lhs,rhs] result = op==43 ? lhs+rhs : op==45 ? lhs-rhs : op==42 ? lhs*rhs :
                        op==47 ? lhs/rhs : op==37 ? lhs%rhs : op==60 ? lhs<rhs : op==62 ? lhs>rhs :
                        op==160 ? lhs<=rhs : op==162 ? lhs>=rhs : op==61 ? lhs==rhs : lhs!=rhs;
                }
                [result] if (result< -2147483648 || result>2147483647) { [] return -1; }
                [brushValues,n,result] brushValues[n-1] = result;
            }
        }
    }
    [n,brushValues] return n==1 ? brushValues[0] : -1;
}

// Either parse the editor expression or require the complete BrushTip
// contract, including uses [], matching dependencies and one return.
unverified proc brushParse(input,full) uses [msg,msg1,classOf,brushScan,brushInput,brushOp,brushArg,brushSkip,brushMatch,brushExpression] {
    [brushScan] brushScan[0] = 0;
    [brushScan] brushScan[1] = 0;
    [brushScan] brushScan[2] = 0;
    [brushScan] brushScan[3] = 1;
    [brushScan] brushScan[6] = 0;
    [input,msg1,classOf] if (!input || !msg1(input,"isKindOfClass:",classOf("NSString"))) { [] return 0; }
    [msg,input] var n = msg(input,"length");
    [n,full] if (n<1 || n>(full ? 8192 : 4000)) { [brushScan] brushScan[3] = 2; [] return 0; }
    [] var i = 0;
    [i,n] while (i<n) {
        [msg1,input,i] var c = msg1(input,"characterAtIndex:",i);
        [c] if (!c || c>127) { [brushScan,i] brushScan[0] = i; [] return 0; }
        [brushInput,i,c] brushInput[i] = c;
        [i] i = i+1;
    }
    [brushInput,n] brushInput[n] = 0;
    [brushInput,n] brushInput[n+1] = 0;
    [full,brushMatch] if (full && !brushMatch("intent BrushTip(x:-100..100,y:-100..100)->0..255{uses[];ensures result==(")) { [] return 0; }
    [brushSkip] brushSkip();
    [brushScan] brushScan[4] = brushScan[0];
    [brushExpression] if (!brushExpression(1,0)) { [] return 0; }
    [brushScan] brushScan[5] = brushScan[0];
    [brushScan] if (brushScan[5]-brushScan[4]>4000) { [brushScan] brushScan[3] = 2; [] return 0; }
    [full] if (full) {
        [brushScan] var inputs = brushScan[2];
        [brushScan] var size = brushScan[1];
        [brushMatch] if (!brushMatch(");}fn brushTip implements BrushTip{return[")) { [] return 0; }
        [brushMatch,inputs] if (!brushMatch(inputs==3 ? "x,y]=" : inputs==2 ? "y]=" : inputs==1 ? "x]=" : "]=")) { [] return 0; }
        [brushScan] brushScan[6] = 256;
        [brushScan] brushScan[1] = 0;
        [brushScan] brushScan[2] = 0;
        [brushExpression,brushMatch] if (!brushExpression(1,0) || !brushMatch(";}")) { [] return 0; }
        [brushScan,size,inputs] if (size!=brushScan[1] || inputs!=brushScan[2]) { [brushScan] brushScan[3] = 4; [] return 0; }
        [] i = 0;
        [i,size] while (i<size) {
            [brushOp,brushArg,i] if (brushOp[i]!=brushOp[256+i] || brushArg[i]!=brushArg[256+i]) {
                [brushScan] brushScan[3] = 4;
                [] return 0;
            }
            [i] i = i+1;
        }
    }
    [brushSkip] return !brushSkip();
}

// Finite-domain verification: execute every valid pair once. The generated
// table is the only artifact read by the painting path. Invalid programs
// never replace the installed mask, even on failure at the last pixel.
unverified proc brushCompile(input,full) uses [brushParse,brushScan,brushEval,customPending] {
    [brushParse,input,full] if (!brushParse(input,full)) { [] return 0; }
    [] var ink = 0;
    [] var y = -100;
    [y] while (y<=100) {
        [] var x = -100;
        [x] while (x<=100) {
            [brushEval,x,y] var value = brushEval(x,y);
            [value] if (value<0 || value>255) {
                [brushScan] brushScan[3] = 3;
                [brushScan,x] brushScan[7] = x;
                [brushScan,y] brushScan[8] = y;
                [] return 0;
            }
            [value] if (value) { [] ink = 1; }
            [customPending,x,y,value] customPending[(y+100)*201+x+100] = value;
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [brushScan,ink] brushScan[3] = ink ? 0 : 5;
    [ink] return ink;
}
