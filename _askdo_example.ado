program define _askdo_example, rclass
    version 19
    syntax [varlist(default=none)], COMmand(string) SAVing(string)
    local stata_version "`c(stata_version)'"
    local os "`c(os)'"
    local current "`c(frame)'"
    local types
    foreach field of local varlist {
        local type : type `field'
        local types "`types' `type'"
    }
    tempname original synthetic prior_est
    tempfile original_log replay_log fixture
    javacall askdo.ForumExample validate, jars(askdo.jar)
    // Both runs use private frames. Restore the caller's estimation results on exit.
    _estimates hold `prior_est', nullok restore
    frame copy `current' `original'
    frame create `synthetic'
    _askdo_example_log `original' "`original_log'" `"`macval(command)'"'
    local original_rc = r(rc)
    if !`original_rc' {
        display as error "The command succeeded on the current data. There is no Stata error to reproduce."
        exit 459
    }
    foreach pattern in balanced duplicates missing constant {
        javacall askdo.ForumExample generate, jars(askdo.jar)
        quietly frame `synthetic': do "`fixture'"
        _askdo_example_log `synthetic' "`replay_log'" `"`macval(command)'"'
        local replay_rc = r(rc)
        if `original_rc' == `replay_rc' {
            javacall askdo.ForumExample publish, jars(askdo.jar)
            if "`matched'" == "1" {
                display as text "Verified the same Stata error on synthetic data."
                display as text "Review example.do and post.txt before sharing. They include your variable names and literal command values."
                return local status "matched"
                return local directory `"`macval(example_path)'"'
                return scalar error = `original_rc'
                exit
            }
        }
    }
    display as error "The synthetic cases did not reproduce the same diagnostic. No example was published."
    exit 459
end

program define _askdo_example_log, rclass
    args selected logfile statement
    tempname channel boundary
    // Write boundaries to the private file, outside the visible Results window.
    quietly file open `boundary' using "`logfile'", write text replace
    file write `boundary' "__ASKDO_DIAGNOSTIC_BEGIN__" _n
    file close `boundary'
    quietly log using "`logfile'", name(`channel') smcl append
    local rngstate = c(rngstate)
    nobreak {
        capture noisily break frame `selected': `macval(statement)'
        local rc = _rc
        quietly set rngstate `rngstate'
        quietly log close `channel'
        quietly file open `boundary' using "`logfile'", write text append
        file write `boundary' _n "__ASKDO_DIAGNOSTIC_END__" _n
        file close `boundary'
    }
    return scalar rc = `rc'
end
