// Use period-separated decimal text in XML and in the PPI field. Keep
// the caller's capture open so resolution can appear inline in a tag.
unverified proc putResolution(value) uses [validResolution,put,num] {
    [validResolution,value] if (!validResolution(value)) { [] return 0; }
    [num,value] num(value/1000);
    [value] var tail = value%1000;
    [tail] if (tail) {
        [put] put(".");
        [num,tail] num(tail/100);
        [tail] if (tail%100) { [num,tail] num(tail/10%10); }
        [tail] if (tail%10) { [num,tail] num(tail%10); }
    }
    [] return 1;
}

unverified proc resolutionText(value) uses [capture,putResolution,finish] {
    [capture] capture();
    [putResolution,value] putResolution(value);
    [finish] return finish();
}

// Accept a positive decimal in the range 1 to 1,000,000 ppi. Native
// files may spell 300 as 299.9999999999. Round once, at the fourth
// fractional digit, while still checking all trailing characters.
unverified proc parseResolution(text) uses [msg,msg1] {
    [text] if (!text) { [] return 0; }
    [msg,text] var n = msg(text,"length");
    [n] if (n<1 || n>64) { [] return 0; }
    [] var i = 0;
    [] var whole = 0;
    [] var point = 0;
    [] var tail = 0;
    [i,n] while (i<n) {
        [msg1,text,i] var c = msg1(text,"characterAtIndex:",i);
        [c,point,i,n] if (c==46 && !point && i>0 && i+1<n) {
            [i] point = i+1;
        } else {
            [c] if (c<48 || c>57) { [] return 0; }
            [point] if (!point) {
                [whole,c] whole = whole*10+c-48;
                [whole] if (whole>1000000) { [] return 0; }
            } else {
                [whole,c] if (whole==1000000 && c!=48) { [] return 0; }
                [i,point] if (i-point<4) { [tail,c] tail = tail*10+c-48; }
            }
        }
        [i] i = i+1;
    }
    [whole] if (!whole) { [] return 0; }
    [point] if (point) {
        [n,point] var digits = n-point;
        [digits] while (digits<4) {
            [tail] tail = tail*10;
            [digits] digits = digits+1;
        }
    }
    [whole,tail] return whole*1000+(tail+5)/10;
}
