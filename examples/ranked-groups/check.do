version 19
* Expected numbering worked out by hand from the frequencies typed in setup.do.
confirm numeric variable grp_id
assert _N == 60
isid rowid
assert !missing(grp_id)
assert grp_id == 1 if region == "North" & sector == "Retail" & size == "Small"
assert grp_id == 2 if region == "South" & sector == "Agri"   & size == "Large"
assert grp_id == 3 if region == "East"  & sector == "Retail" & size == "Small"
assert grp_id == 4 if region == "North" & sector == "Agri"   & size == "Small"
assert grp_id == 5 if region == "West"  & sector == "Mining" & size == "Large"
assert grp_id == 6 if region == "East"  & sector == "Agri"   & size == "Large"
assert grp_id == 7 if region == "South" & sector == "Retail" & size == "Small"
assert grp_id == 8 if region == "West"  & sector == "Agri"   & size == "Small"
* The three original variables must be untouched.
count if region == "North" & sector == "Retail" & size == "Small"
assert r(N) == 14