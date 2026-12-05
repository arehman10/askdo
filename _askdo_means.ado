*! Shared estimates and interval plot for askdo
program define _askdo_means, rclass
    version 19
    syntax varlist(numeric) [if] [in] [aw fw pw], FRAME(name) [BY(varname) SVY Level(cilevel)]
    if "`svy'" != "" & "`weight'" != "" {
        di as error "Specify weights in svyset when using the svy option."
        exit 198
    }
    tempname previous coefficients
    _estimates hold `previous', restore nullok
    marksample use, novarlist
    tempvar group domain
    if "`by'" != "" {
        markout `use' `by', strok
        quietly egen long `group' = group(`by') if `use', label
        quietly summarize `group', meanonly
        if r(N) == 0 error 2000
        local groups = r(max)
    }
    else local groups 0
    quietly generate byte `domain' = `use'
    if "`weight'" != "" local wspec "[`weight'`exp']"
    frame create `frame' int measure long group strL measure_label strL group_label ///
        double(N estimate se lower upper)
    local method "Unweighted mean"
    if "`weight'" != "" local method "Mean with `weight's"
    if "`svy'" != "" local method "Mean under the declared survey design"
    local k 0
    local usable 0
    foreach v of local varlist {
        local ++k
        local label : variable label `v'
        if `"`macval(label)'"' == "" local label "`v'"
        forvalues g = 0/`groups' {
            local category "Overall"
            quietly replace `domain' = `use'
            if `g' > 0 {
                quietly replace `domain' = `use' & `group' == `g'
                local category : label (`group') `g'
            }
            quietly count if `domain' & !missing(`v')
            local n = r(N)
            if `n' {
                if "`svy'" != "" {
                    capture quietly svy, subpop(`domain') level(`level'): mean `v'
                }
                else {
                    capture quietly mean `v' if `domain' `wspec', level(`level')
                }
                local rc = _rc
                if `rc' == 2000 local n 0
                else if `rc' {
                    if `rc' == 119 & "`svy'" != "" {
                        di as error "The data are not svyset. Declare the survey design with svyset first, or leave out svy."
                    }
                    else di as error "Mean estimation for `v' failed in group `g' (r(`rc'))."
                    exit `rc'
                }
                else {
                    matrix `coefficients' = r(table)
                    quietly count if e(sample) & `domain' & !missing(`v')
                    local n = r(N)
                }
            }
            if `n' {
                frame post `frame' (`k') (`g') (`"`macval(label)'"') (`"`macval(category)'"') ///
                    (`n') (el(`coefficients',1,1)) (el(`coefficients',2,1)) ///
                    (el(`coefficients',5,1)) (el(`coefficients',6,1))
                local usable 1
            }
            else {
                frame post `frame' (`k') (`g') (`"`macval(label)'"') (`"`macval(category)'"') (0) (.) (.) (.) (.)
            }
        }
    }
    if !`usable' error 2000
    return local method "`method'"
    return scalar groups = `groups'
end
