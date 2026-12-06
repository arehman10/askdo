*! askdo offline data profile
program define _askdo_profile, rclass
    version 19.0
    syntax [varlist(default=none)] [if] [in]

    if "`varlist'" == "" {
        if c(k) == 0 {
            display as error "No variables in the current frame. Load data first."
            exit 111
        }
        unab varlist : _all
    }
    local k : word count `varlist'
    if `k' > c(max_matdim) {
        display as error "This edition of Stata cannot return that many matrix rows. Specify fewer variables."
        exit 908
    }

    // Mark the qualifiers once. Missing values are counted, not excluded.
    marksample touse, novarlist
    quietly count if `touse'
    local N = r(N)
    tempname summary
    matrix `summary' = J(`k', 3, .)
    matrix rownames `summary' = `varlist'
    matrix colnames `summary' = nonmissing missing mean

    display as text "Local data profile | unweighted | selected observations: " as result %12.0fc `N'
    display as text %-33s "Variable" %-8s "Type" %12s "Nonmissing" %12s "Missing" %13s "Mean"
    local i 0
    local types
    foreach v of local varlist {
        local ++i
        local type : type `v'
        local types "`types' `type'"
        if substr("`type'", 1, 3) == "str" {
            quietly count if `touse' & !missing(`v')
            local n = r(N)
        }
        else {
            quietly summarize `v' if `touse', meanonly
            local n = r(N)
            if `n' > 0 matrix `summary'[`i', 3] = r(mean)
        }
        matrix `summary'[`i', 1] = `n'
        matrix `summary'[`i', 2] = `N' - `n'
        display as result %-33s "`v'" as text %-8s "`type'" as result ///
            %12.0g `n' %12.0g (`N' - `n') %13.7g el(`summary', `i', 3)
    }
    local types : list retokenize types
    display as text "Mean is . for text or when all selected numeric values are missing."
    display as text "No string contents are displayed."

    return scalar N = `N'
    return scalar k = `k'
    return local varlist "`varlist'"
    return local types "`types'"
    return matrix profile = `summary'
end