* See how a change in the estimation sample affects a price regression.
* Requires Stata 19 or later and askdo. Runs locally and prints its results.
version 19.0
preserve
sysuse auto, clear

* Compare the mileage coefficient before and after adding repair record.
* Five cars have no repair record. Refit the base model on the shared sample.
askdo compare price mpg, base(weight) add(i.rep78) id(make)
assert r(N_original) == 74 & r(N_common) == 69 & r(N_dropped) == 5

restore
