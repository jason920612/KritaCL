// Accumulate a ramp in place. Each lane needs its left neighbour's new
// value. The second statement sums the samples from left to right.
intent MaskRamp<i64>(step: 0..63) -> 0..630 {
    uses [];
    ensures result == 10 * step;
}
proc maskRamp implements MaskRamp {
    [] var coverage[5]: 0..255 = 0;
    [coverage,step] coverage[1,4] = coverage[0,4] + step;
    [] var sum: 0..1275 = 0;
    [sum,coverage] sum = sum + coverage[0,5];
    [sum] return sum;
}
