// Place this checked declaration in project member 240. Its source
// positions exceed the former token bounds of the heap and move parser.
intent FarHeap(n:0..1048576) -> 0..7 {
    uses [];
    ensures result==(n==0 ? 0 : 7);
}
proc farHeap implements FarHeap {
    [n] var samples[heap n]:0..7 = 0;
    [n] if (n==0) { [] return 0; }
    [samples,n] samples[n-1] = 7;
    [samples,n] var owned[move n]:0..7 = samples;
    [owned,n] var tail:0..7 = owned[n-1];
    [owned] release owned;
    [tail] return tail;
}
