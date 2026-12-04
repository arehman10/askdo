*! Compare definitions from two survey codebooks
program define _askdo_harmonize, rclass
    version 19.0
    syntax using/, AGAINST(string) SAVING(string) [REPLACE]
    if lower(substr(`"`macval(saving)'"',-4,.)) != ".csv" {
        display as error "saving() needs a .csv filename for the review sheet"
        exit 198
    }
    // Resolve aliases (including relative paths) before allowing any overwrite.
    mata: st_local("same", strofreal(any(strlower(pathresolve(pwd(),st_local("saving"))) :== ///
        strlower((pathresolve(pwd(),st_local("using")), pathresolve(pwd(),st_local("against")))))))
    if `same' {
        display as error "choose a review filename different from both input dictionaries"
        exit 198
    }
    confirm file `"`macval(using)'"'
    confirm file `"`macval(against)'"'
    if "`replace'" == "" {
        confirm new file `"`macval(saving)'"'
    }
    tempname review
    frame create `review'
    capture noisily frame `review': _askdo_harmonize_review using `"`macval(using)'"', ///
        against(`"`macval(against)'"') saving(`"`macval(saving)'"') `replace'
    local rc = _rc
    if !`rc' return add
    frame drop `review'
    if `rc' exit `rc'
end

program define _askdo_harmonize_review, rclass
    version 19.0
    syntax using/, AGAINST(string) SAVING(string) [REPLACE]
    tempfile wave2 stage
    _askdo_harmonize_read using `"`macval(against)'"', wave(2)
    quietly save "`wave2'"
    _askdo_harmonize_read using `"`macval(using)'"', wave(1)
    quietly merge 1:1 indicator using "`wave2'"

    // Keep the original wording in the output. Ignore spacing when comparing text.
    quietly generate byte incomplete = 0 if _merge == 3
    quietly generate byte differences = 0 if _merge == 3
    foreach field in question universe codes unit {
        quietly generate byte changed_`field' = ///
            ustrregexra(ustrtrim(`field'_1),"\s+"," ") != ///
            ustrregexra(ustrtrim(`field'_2),"\s+"," ") if _merge == 3
        quietly replace differences = differences + changed_`field' if _merge == 3
        quietly replace incomplete = 1 if _merge == 3 & ///
            (ustrtrim(`field'_1) == "" | ustrtrim(`field'_2) == "")
    }
    quietly generate str26 status = "same recorded definition"
    quietly replace status = "review changes" if differences > 0 & _merge == 3
    quietly replace status = "incomplete definition" if incomplete == 1
    quietly replace status = "only in wave 1" if _merge == 1
    quietly replace status = "only in wave 2" if _merge == 2
    quietly generate str1 decision = ""
    quietly generate str1 notes = ""
    order indicator status differences incomplete source_1 source_2
    foreach field in unit codes universe question {
        order `field'_1 `field'_2 changed_`field', after(source_2)
    }
    drop _merge
    sort indicator
    quietly export delimited using "`stage'", replace
    copy "`stage'" `"`macval(saving)'"', `replace'
    quietly count if status == "same recorded definition"
    local identical = r(N)
    quietly count if status == "review changes"
    local changes = r(N)
    quietly count if status == "incomplete definition"
    local missing = r(N)
    quietly count if status == "only in wave 1"
    local only1 = r(N)
    quietly count if status == "only in wave 2"
    local only2 = r(N)
    display as text "Indicators reviewed        " as result %8.0fc _N
    display as text "Same recorded definition   " as result %8.0fc `identical'
    display as text "Changed definition         " as result %8.0fc `changes'
    display as text "Incomplete definition      " as result %8.0fc `missing'
    display as text "Only in wave 1 / wave 2    " as result %8.0fc `only1' " / " `only2'
    display as text "Open the review sheet to record your pooling decisions."
    return scalar N = _N
    return scalar N_same = `identical'
    return scalar N_changed = `changes'
    return scalar N_incomplete = `missing'
    return scalar N_only1 = `only1'
    return scalar N_only2 = `only2'
    return local file `"`macval(saving)'"'
end

program define _askdo_harmonize_read
    version 19.0
    syntax using/, WAVE(integer)
    local suffix = lower(substr(`"`macval(using)'"',-4,.))
    if lower(substr(`"`macval(using)'"', -5, .)) == ".docx" {
        tempfile csvfile
        javacall askdo.WaveDictionary read, jars(askdo.jar)
        quietly import delimited using "`csvfile'", clear varnames(1) stringcols(_all) bindquote(strict) encoding(utf8) case(preserve)
    }
    else if lower(substr(`"`macval(using)'"', -5, .)) == ".xlsx" {
        quietly import excel using `"`macval(using)'"', firstrow allstring clear
    }
    else if "`suffix'" == ".csv" {
        // Read all columns as strings so IDs such as 001 survive.
        quietly import delimited using `"`macval(using)'"', clear varnames(1) ///
            stringcols(_all) bindquote(strict) case(preserve)
    }
    else if "`suffix'" == ".dta" {
        quietly use `"`macval(using)'"', clear
    }
    else {
        display as error "wave `wave' needs a .csv, .dta, .xlsx or .docx codebook"
        exit 198
    }
    if _N == 0 {
        display as error "wave `wave' has no indicators"
        exit 2000
    }
    foreach field in indicator question universe codes unit {
        capture confirm string variable `field', exact
        if _rc {
            display as error "wave `wave' needs a text column named `field'"
            exit 198
        }
    }
    capture confirm variable source, exact
    if _rc quietly generate str1 source = ""
    else confirm string variable source
    quietly replace indicator = ustrtrim(indicator)
    quietly count if missing(indicator) | strlen(indicator) > 244
    if r(N) {
        display as error "wave `wave' has missing indicator IDs or IDs longer than 244 bytes"
        exit 459
    }
    recast str244 indicator
    capture isid indicator
    if _rc {
        display as error "wave `wave' has duplicate indicator IDs; use one common ID per definition"
        exit 459
    }
    keep indicator question universe codes unit source
    foreach field in question universe codes unit source {
        rename `field' `field'_`wave'
    }
end
