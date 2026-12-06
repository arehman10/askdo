program define _askdo_lookup, rclass
    version 19.0
    syntax varname(string) [if] [in], GENerate(name) FIELDs(string) ///
        [ ADDress(varname) ALLOWText PROVider(name) MODEL(string) KEYFile(string) PRIVacy(name) ]
    if "`allowtext'" == "" {
        display as error "Review the public business identifiers, then specify allowtext to send the selected name and address to a web search."
        exit 198
    }
    if "`address'" != "" confirm string variable `address'
    local fields = lower(strtrim("`fields'"))
    local unique : list uniq fields
    if "`unique'" == "" | `: word count `unique'' != `: word count `fields'' {
        display as error "Specify one or more distinct fields in fields()."
        exit 198
    }
    local names `generate'_match `generate'_match_source `generate'_match_evidence `generate'_date
    foreach field of local fields {
        if !inlist("`field'", "website", "phone", "email", "owner", "reviews", "google") {
            display as error "Choose from website phone email owner reviews google in fields()."
            exit 198
        }
        local names `names' `generate'_`field' `generate'_`field'_status `generate'_`field'_source `generate'_`field'_evidence
    }
    foreach name of local names {
        confirm name `name'
        confirm new variable `name'
    }
    if `: length local keyfile' {
        javacall askdo.StataBridge checkKeyFiles, jars(askdo.jar askdo-gson-2.13.2.jar)
    }
    javacall askdo.StataBridge checkpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
    capture noisily {
        marksample touse, novarlist
        foreach name of local names {
            tempvar item
            quietly generate strL `item' = ""
            local targets `targets' `item'
        }
        local desktop = ("`c(mode)'" != "batch" & "`c(console)'" != "console")
        javacall askdo.StataBridge lookup, jars(askdo.jar askdo-gson-2.13.2.jar)
        if "`setup_cancelled'" != "1" {
            rename (`targets') (`names')
            drop `touse'
            label variable `generate'_match "Public business match status"
            label variable `generate'_date "UTC date of web search"
            javacall askdo.StataBridge commitCheckpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
        }
    }
    local rc = _rc
    if `rc' | "`setup_cancelled'" == "1" {
        javacall askdo.StataBridge discardCheckpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
        if `rc' exit `rc'
        return scalar requests = 0
        return local status "cancelled"
        exit
    }
    display as text "Checked `rows' selected observations. Sent `calls' web-search request(s) for `distinct' distinct eligible businesses."
    return scalar N = `rows'
    return scalar distinct = `distinct'
    return scalar requests = `calls'
    return local status "`lookup_status'"
    return local provider "`used_provider'"
    return local model `"`macval(used_model)'"'
    return local generated "`names'"
end
