* Compare an OLS slope before and after adjusting for a second predictor.
* This example uses six invented observations and runs entirely in Stata.

version 19
clear
set more off

* The outcome increases by two units per additional hour at a fixed shift.
set obs 6
generate byte hours = _n
generate byte shift = inlist(_n, 1, 4, 5)
generate int output = 2 * hours + 3 * shift

askdo compare output hours, add(shift)
local adjusted = r(b_expanded)
local common   = r(N_common)
assert abs(`adjusted' - 2) < 1e-10
assert `common' == 6
display "Adjusted slope = " `adjusted' " on " `common' " observations."
