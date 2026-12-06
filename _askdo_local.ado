*! askdo local 0.8.0-dev
program define _askdo_local, rclass
    version 19.0
    local raw = strtrim(`"`macval(0)'"')
    gettoken question tail : raw
    if substr(`"`macval(raw)'"', 1, 1) != char(34) | strtrim(`"`macval(tail)'"') != "" | `: length local question' == 0 {
        display as error "Syntax: askdo local " char(34) "average mpg" char(34)
        exit 198
    }
    local question = strtrim(`"`macval(question)'"')
    local lower = strlower(`"`macval(question)'"')
    if regexm(`"`macval(lower)'"', "^(average|mean) +[a-z_][a-z0-9_]*$") {
        gettoken verb name : question
        local name = strtrim(`"`macval(name)'"')
        _askdo_local_exact `name'
        capture confirm numeric variable `name'
        if _rc {
            display as error "Mean requires a numeric variable: `name'"
            exit 109
        }
        quietly summarize `name', meanonly
        local n = r(N)
        tempname result
        scalar `result' = cond(`n' > 0, r(mean), .)
        if `n' == 0 display as text "No nonmissing observations for " as result "`name'"
        else display as text "Mean of " as result "`name'" as text ": " as result %12.8g scalar(`result') as text "   (nonmissing N = " as result `n' as text ")"
        return scalar N = `n'
        return scalar mean = scalar(`result')
        return local variable "`name'"
        return local route "mean"
        return local status "ok"
        return scalar routed = 1
        return scalar sent_remote = 0
        exit
    }
    if regexm(`"`macval(lower)'"', "^profile( +[a-z_][a-z0-9_]*)*$") {
        gettoken verb names : question
        _askdo_local_exact `names'
        _askdo_profile `names'
        return add
        return local route "profile"
        return local status "ok"
        return scalar routed = 1
        return scalar sent_remote = 0
        exit
    }
    display as text "No offline match. Try " as result `"askdo local "average mpg""' as text " or " as result "askdo profile mpg"
    display as text "No data sent and no command run."
    exit 198
end

program define _askdo_local_exact
    version 19.0
    if `: length local 0' == 0 exit
    local actual
    if c(k) > 0 unab actual : _all
    foreach name of local 0 {
        local present : list name in actual
        if !`present' {
            display as error "Variable not found (use the exact name): `name'"
            exit 111
        }
    }
end
