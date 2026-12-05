version 19
clear
set obs 60
* Combination frequencies are typed, so the expected numbering is known by hand:
*   North/Retail/Small 14, South/Agri/Large 11, East/Retail/Small 9, North/Agri/Small 9,
*   West/Mining/Large 7, East/Agri/Large 5, South/Retail/Small 4, West/Agri/Small 1
generate str8 region = ""
generate str8 sector = ""
generate str8 size   = ""
local row = 0
foreach spec in "North Retail Small 14" "South Agri Large 11" "East Retail Small 9" ///
                "North Agri Small 9" "West Mining Large 7" "East Agri Large 5" ///
                "South Retail Small 4" "West Agri Small 1" {
    tokenize `spec'
    forvalues i = 1/`4' {
        local ++row
        quietly replace region = "`1'" in `row'
        quietly replace sector = "`2'" in `row'
        quietly replace size   = "`3'" in `row'
    }
}
* Shuffle the rows so that the answer cannot rely on the input order.
set seed 20261204
generate double shuffle = runiform()
sort shuffle
drop shuffle
generate int rowid = _n