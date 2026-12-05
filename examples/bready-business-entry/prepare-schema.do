* Build the input for askdo from a Stata file's column names and storage types.
* Run from the example folder, or supply the input and output paths as arguments.
version 19
args input output
if `"`input'"' == "" local input "be_2024_merged.dta"
if `"`output'"' == "" local output "blank-schema.dta"
confirm file `"`input'"'
confirm new file `"`output'"'

tempname dictionary blank
frame create `dictionary'
frame create `blank'
frame `dictionary': quietly use if 0 using `"`input'"'
frame `dictionary': quietly describe, replace
frame `dictionary': local columns = _N

forvalues i = 1/`columns' {
    frame `dictionary': local field = name[`i']
    frame `dictionary': local storage = type[`i']
    if substr("`storage'", 1, 3) == "str" {
        frame `blank': quietly generate `storage' `field' = ""
    }
    else {
        frame `blank': quietly generate `storage' `field' = .
    }
}

frame `blank': quietly save `"`output'"'
frame drop `blank'
frame drop `dictionary'
display as text "Saved `columns' fields with zero observations in " as result `"`output'"'
