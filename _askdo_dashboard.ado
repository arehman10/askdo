*! Local aggregate dashboard
program define _askdo_dashboard, rclass
    version 19.0
    syntax varlist(numeric) [if] [in] [aw pw], SAVing(string) ///
        [BY(varname) TITle(string) Source(string) MINCell(integer 2) CI Level(cilevel) REPLACE]

    if `mincell' < 1 {
        display as error "mincell() must be at least 1"
        exit 198
    }
    if !regexm(lower(`"`macval(saving)'"'), "\.html?$") {
        display as error "saving() needs an .html or .htm filename"
        exit 198
    }
    if "`replace'" == "" confirm new file `"`macval(saving)'"'

    // All measures share the same eligible population. Each mean uses its own complete cases.
    tempvar touse w
    mark `touse' `if' `in'
    local total = _N
    quietly count if `touse'
    local selected = r(N)
    local selection = strtrim(`"`macval(if)' `macval(in)'"')
    local by_option
    if "`by'" != "" local by_option "by(`by')"
    local written_weight
    if "`weight'" != "" local written_weight "[`weight'`exp']"
    local interval_option
    if "`ci'" != "" {
        local interval_option "ci level(`level')"
        tempname previous
        _estimates hold `previous', restore nullok
    }
    if "`weight'" != "" {
        quietly generate double `w' `exp' if `touse'
        quietly count if `touse' & `w' < 0
        if r(N) {
            display as error "negative weights in the selected sample"
            exit 402
        }
        quietly replace `touse' = 0 if missing(`w') | `w' == 0
        local weight_spec "[aw=`w']"
    }
    quietly count if `touse'
    local eligible = r(N)
    if !`eligible' error 2000

    preserve
    quietly keep if `touse'
    local weight_description "Unweighted"
    if "`weight'" != "" {
        local weight_description `"`weight' `macval(exp)'"'
    }
    local measures : word count `varlist'
    local keepvars : list uniq varlist
    if "`by'" != "" local keepvars : list keepvars | by
    if "`weight'" != "" local keepvars "`keepvars' `w'"
    quietly keep `keepvars'
    tempvar group group_label cases
    local omitted 0
    if "`by'" != "" {
        local by_label : variable label `by'
        if `: length local by_label' == 0 local by_label "`by'"
        capture confirm string variable `by'
        if !_rc {
            quietly clonevar `group_label' = `by'
            quietly compress `by'
            if "`: type `by''" == "strL" {
                display as error "by() needs a category suitable for sorting; group text exceeding 2,045 bytes cannot be used"
                exit 109
            }
        }
        else {
            local vallabel : value label `by'
            if "`vallabel'" != "" {
                capture quietly label list `vallabel'
                if _rc local vallabel ""
            }
            if "`vallabel'" != "" {
                quietly decode `by', generate(`group_label')
                // decode leaves a value that has no label blank. Show its number, so that
                // partly labelled groups do not all appear without a name.
                quietly replace `group_label' = strtrim(string(`by', "`: format `by''")) ///
                    if `group_label' == "" & !missing(`by')
            }
            else {
                quietly generate strL `group_label' = strtrim(string(`by', "`: format `by''"))
            }
            // System missing is "(Missing)". An extended missing value keeps its own label when
            // it has one, and otherwise shows its code, so .a and .b stay apart.
            quietly replace `group_label' = "(Missing)" if `by' == .
            quietly replace `group_label' = "(Missing " + string(`by') + ")" ///
                if `by' > . & inlist(`group_label', "", string(`by'))
        }
        quietly replace `group_label' = "(Missing)" if missing(`by') & `group_label' == ""
        quietly egen long `group' = group(`by'), missing
        tempvar size tag detail
        quietly bysort `group': generate long `size' = _N
        quietly by `group': generate byte `tag' = _n == 1
        quietly count if `tag' & `size' < `mincell'
        local omitted = r(N)
        quietly count if `tag' & `size' >= `mincell'
        local shown = r(N)
        // For each measure, the number of records in the record's own group that have a value.
        forvalues j = 1/`measures' {
            local measure`j' : word `j' of `varlist'
            tempvar cell`j'
            quietly by `group': egen long `cell`j'' = total(!missing(`measure`j''))
        }
        // Group copies support both the pooled mean and the displayed category means.
        quietly expand 2 if `size' >= `mincell', generate(`detail')
        quietly replace `group' = 0 if !`detail'
        quietly replace `group_label' = "" if !`detail'

        // TODO(human): decide which pooled records the "Overall" row is built from (ledger card FL-020).
        //
        // At this point the data hold two copies of every record of a displayed group:
        //   `detail' == 1   the copy shown under its own group
        //   `detail' == 0   the pooled copy, which feeds the Overall row
        // Records of a hidden group (fewer than `mincell' records) have only the pooled copy.
        //
        // Available here:
        //   `size'                    eligible records in the record's own group
        //   `cell1' ... `cell`measures''   records in that group with a value for measure 1, 2, ...
        //   `measure1' ... `measure`measures''   the measure variables themselves
        //   `mincell'                 the threshold        `shown'   number of groups displayed
        //
        // As shipped, every eligible record feeds Overall. A hidden cell can then be recovered as
        // Overall minus the cells that are shown. Write the lines that settle what Overall is built
        // from, and set overall_rule to "shown" if hidden cells are left out of it, so that the
        // page says so.
        local overall_rule "all"
    }
    else {
        quietly generate byte `group' = 0
        quietly generate str1 `group_label' = ""
    }

    quietly generate double `cases' = 1
    local mean_terms
    local count_terms "`cases'"
    local interval_terms
    if "`ci'" != "" quietly levelsof `group', local(group_ids)
    forvalues j = 1/`measures' {
        local variable`j' : word `j' of `varlist'
        // collapse otherwise stores means from integer or float outcomes in single precision.
        quietly recast double `variable`j''
        local label`j' : variable label `variable`j''
        local definition`j' : char `variable`j''[askdo_definition]
        local source`j' : char `variable`j''[askdo_source]
        tempvar mean`j' count`j'
        quietly generate double `count`j'' = !missing(`variable`j'')
        local mean_terms "`mean_terms' `mean`j''=`variable`j''"
        local count_terms "`count_terms' `count`j''"
        if "`weight'" != "" {
            tempvar denominator`j'
            quietly generate double `denominator`j'' = `w' if !missing(`variable`j'')
            local count_terms "`count_terms' `denominator`j''"
        }
        if "`ci'" != "" {
            tempvar lower`j' upper`j'
            tempname interval
            quietly generate double `lower`j'' = .
            quietly generate double `upper`j'' = .
            local inference_weight
            if "`weight'" != "" local inference_weight "[`weight'=`w']"
            foreach id of local group_ids {
                quietly count if `group' == `id' & !missing(`variable`j'')
                if r(N) < max(`mincell', 2) continue
                quietly mean `variable`j'' if `group' == `id' `inference_weight', level(`level')
                matrix `interval' = r(table)
                quietly replace `lower`j'' = el(`interval',5,1) if `group' == `id'
                quietly replace `upper`j'' = el(`interval',6,1) if `group' == `id'
            }
            local interval_terms "`interval_terms' `lower`j'' `upper`j''"
        }
    }
    quietly collapse (mean) `mean_terms' (rawsum) `count_terms' ///
        (first) `group_label' `interval_terms' `weight_spec', by(`group')
    javacall askdo.Dashboard write, jars(askdo.jar askdo-gson-2.13.2.jar)
    restore

    display as text "Dashboard saved to " as result `"`macval(saving)'"'
    return scalar N = `eligible'
    return scalar measures = `measures'
    return scalar omitted_groups = `omitted'
    return local file `"`macval(saving)'"'
end
