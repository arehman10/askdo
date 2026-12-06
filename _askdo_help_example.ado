program define _askdo_help_example
    version 19
    args group example extra
    if !inlist("`group'", "research", "outputs", "live") | ///
        !regexm("`example'", "^[a-z][a-z0-9_]*$") | "`extra'" != "" {
        display as error "Choose a runnable example in help askdo."
        exit 198
    }
    quietly findfile askdo_examples_`group'.do
    local source `"`r(fn)'"'
    if "`group'" == "live" & inlist("`example'", "setup_trust", "setup_store", ///
            "setup_keyfile", "setup_keyfile_perm", "setup_claude_keyfile_perm") {
        * These setup examples need neither a sample dataset nor an output directory.
        do `"`source'"' `example'
        exit
    }
    local prior_frame "`c(frame)'"
    local prior_directory `"`c(pwd)'"'
    tempfile stem
    local folder `"`stem'-askdo-`example'"'
    quietly mkdir `"`folder'"'
    tempname demo prior_est
    _estimates hold `prior_est', nullok restore
    frame create `demo'
    frame change `demo'
    quietly cd `"`folder'"'
    display as text "Example files: " as result `"`folder'"'
    capture noisily do `"`source'"' `example'
    local run_rc = _rc
    quietly cd `"`prior_directory'"'
    frame change `prior_frame'
    frame drop `demo'
    if `run_rc' exit `run_rc'
    display as text "Example files: " as result `"`folder'"'
end
