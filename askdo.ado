*! askdo 0.6.4 04dec2026
program define askdo, rclass
    version 19.0
    gettoken subcommand rest : 0, parse(" ,") quotes
    if `"`macval(subcommand)'"' == "setup" {
        _askdo_setup `macval(rest)'
        return add
        exit
    }
    if `"`macval(subcommand)'"' == "report" {
        _askdo_report_dispatch `macval(rest)'
        return add
        exit
    }
    foreach command in dashboard graph table undo privacy pii compare harmonize example bundle listen {
        if `"`macval(subcommand)'"' == "`command'" {
            _askdo_`command' `macval(rest)'
            return add
            exit
        }
    }
    if `"`macval(subcommand)'"' == "enrich" {
        _askdo_enrich `macval(rest)'
        return add
        exit
    }
    if `"`macval(subcommand)'"' == "draft" {
        _askdo_draft `macval(rest)'
        return add
        exit
    }
    syntax [anything(name=request id="question")] [, VARS(varlist) MODEL(string) PROVider(name) PRIVacy(name) REPair(string) RUN FOLLOWUP RESET HISTORY REPLACE]
    if "`reset'`history'" != "" & (`: length local request' > 0 | "`run'`followup'`vars'`model'`provider'`privacy'`repair'" != "" | ("`reset'" != "" & "`history'" != "")) {
        display as error "use reset or history on its own"
        exit 198
    }
    if `: length local request' == 0 & "`followup'`vars'`model'`provider'`privacy'" != "" {
        display as error "followup, vars(), model(), provider(), and privacy() require a question"
        exit 198
    }
    if "`repair'" != "" & (`: length local request' == 0 & "`run'" == "") error 198
    if !inlist("`repair'", "", "0", "1", "2") {
        di as error "repair() accepts 0, 1, or 2"
        exit 198
    }
    if "`repair'" == "" local repair -1
    local active_frame "`c(frame)'"
    local active_file `"`c(filename)'"'
    local dashboard_cwd `"`c(pwd)'"'
    local stata_version "`c(stata_version)'"
    local desktop = ("`c(mode)'" != "batch" & "`c(console)'" != "console")
    javacall askdo.StataBridge live, jars(askdo.jar askdo-gson-2.13.2.jar)
    return add
    return local status "`live_status'"
    if `: length local dashboard_path' > 0 return local dashboard `"`macval(dashboard_path)'"'
    if "`repair_count'" != "" return scalar repairs = `repair_count'
    if "`used_provider'" != "" {
        return local provider "`used_provider'"
        return local model `"`macval(used_model)'"'
    }
    return local answer `"`macval(live_answer)'"'
    if "`history'" != "" return local commands `"`macval(live_commands)'"'
end

program define _askdo_privacy, rclass
    version 19.0
    syntax [name(name=level)] [, LAST]
    javacall askdo.StataBridge privacy, jars(askdo.jar askdo-gson-2.13.2.jar)
    return local privacy "`privacy_level'"
end

program define _askdo_pii, rclass
    version 19.0
    syntax [varlist(default=none)] [, OFF CLEAR]
    if ("`off'" != "" & "`varlist'" == "") | ("`clear'" != "" & "`varlist'`off'" != "") error 198
    javacall askdo.StataBridge pii, jars(askdo.jar askdo-gson-2.13.2.jar)
    return local marked "`pii_names'"
    return local detected "`pii_detected'"
end

program define _askdo_undo, rclass
    version 19.0
    syntax [, FORCE]
    javacall askdo.StataBridge undo, jars(askdo.jar askdo-gson-2.13.2.jar)
    return local status "`undo_status'"
end

program define _askdo_report_dispatch, rclass
    version 19.0
    gettoken action tail : 0, parse(" ,") quotes
    local book = inlist(`"`macval(action)'"', "begin", "section", "text", "kpi", "graph", "table", "save", "cancel")
    if `book' {
        // A numeric variable named like a report action can still be used in a brief.
        capture syntax varlist(numeric) [if] [in] using/ [aw fw pw] [, *]
        if !_rc {
            local book = 0
            gettoken next rest : tail, parse(" ,") quotes
            if "`action'" == "save" & `"`macval(next)'"' == "using" {
                javacall askdo.ReportBook status, jars(askdo.jar)
                local book = `book_active'
            }
        }
    }
    if `book' _askdo_book `macval(0)'
    else _askdo_report `macval(0)'
    return add
end

program define _askdo_setup, rclass
    version 19.0
    syntax [name(name=provider)] [, STATUS TEST FORGET]
    local action "configure"
    local options "`status' `test' `forget'"
    local noptions : word count `options'
    if `noptions' > 1 {
        display as error "Choose one setup action: status, test, or forget."
        exit 198
    }
    if `noptions' == 1 local action "`status'`test'`forget'"
    if "`action'" == "forget" & "`provider'" == "" {
        display as error "Name the provider: askdo setup openai, forget or askdo setup claude, forget."
        exit 198
    }
    local desktop = ("`c(mode)'" != "batch" & "`c(console)'" != "console")
    javacall askdo.StataBridge setup, jars(askdo.jar askdo-gson-2.13.2.jar)
    return local status "`setup_status'"
    return local provider "`setup_provider'"
    return local default_provider "`setup_default'"
    return local openai "`setup_openai'"
    return local claude "`setup_claude'"
end

program define _askdo_enrich, rclass
    version 19.0
    syntax varname(string) [if] [in], GENerate(namelist) ///
        [INStruction(string) PATtern(string) GROUP(integer 0) NUMeric CHOices(string) REASon(name) ///
         MODEL(string) PROVider(name) BATCH(integer 12) PRIVacy(name) ALLOWText]
    if `: length local pattern' {
        if `: length local instruction' | `: length local choices' | `: length local model' | ///
            "`reason'`provider'`privacy'`allowtext'" != "" | `batch' != 12 {
            display as error "pattern() uses local matching. Use generate(), group(), and numeric with it."
            exit 198
        }
        local distinct : list uniq generate
        if `: word count `distinct'' != `: word count `generate'' {
            display as error "give each match a different output name in generate()"
            exit 198
        }
        foreach output of local generate {
            confirm new variable `output'
        }
        javacall askdo.StataBridge checkpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
        capture noisily {
            marksample touse, novarlist
            foreach output of local generate {
                tempvar match
                quietly generate strL `match' = ""
                local match_columns `match_columns' `match'
            }
            javacall askdo.TextMatches extract, jars(askdo.jar askdo-gson-2.13.2.jar)
            local results `match_columns'
            if "`numeric'" != "" {
                local results
                foreach match of local match_columns {
                    tempvar value
                    quietly generate double `value' = real(`match')
                    local results `results' `value'
                }
                drop `match_columns'
            }
            drop `touse'
            rename (`results') (`generate')
            javacall askdo.StataBridge commitCheckpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
        }
        local rc = _rc
        if `rc' {
            javacall askdo.StataBridge discardCheckpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
            exit `rc'
        }
        return scalar N = `matched'
        return scalar requests = 0
        return local generated "`generate'"
        exit
    }
    if `: length local instruction' == 0 | `: word count `generate'' != 1 | `group' != 0 | "`numeric'" != "" {
        display as error "text coding requires instruction() and one output name in generate()"
        exit 198
    }
    confirm new variable `generate'
    if "`reason'" != "" {
        confirm new variable `reason'
        if "`generate'" == "`reason'" {
            display as error "generate() and reason() require different variable names"
            exit 198
        }
    }
    if !inrange(`batch', 1, 50) {
        display as error "batch() must be between 1 and 50"
        exit 198
    }
    javacall askdo.StataBridge checkpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
    capture noisily {
        marksample touse, novarlist
        local source "`varlist'"
        tempvar temp_output
        quietly generate strL `temp_output' = ""
        if "`reason'" != "" {
            tempvar temp_reason
            quietly generate strL `temp_reason' = ""
        }
        local desktop = ("`c(mode)'" != "batch" & "`c(console)'" != "console")
        javacall askdo.StataBridge enrich, jars(askdo.jar askdo-gson-2.13.2.jar)
        if "`setup_cancelled'" != "1" {
            rename (`temp_output' `temp_reason') (`generate' `reason')
            drop `touse'
            javacall askdo.StataBridge commitCheckpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
        }
    }
    local rc = _rc
    if `rc' | "`setup_cancelled'" == "1" {
        javacall askdo.StataBridge discardCheckpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
        if `rc' exit `rc'
    }
    if "`setup_cancelled'" == "1" {
        return scalar requests = 0
        return local status "cancelled"
        exit
    }
    display as text "Wrote `generate' for `nonblank' observations using `calls' API request(s)."
    return scalar N = `nonblank'
    return scalar distinct = `distinct'
    return scalar requests = `calls'
    return local generated "`generate'"
    return local provider "`used_provider'"
    return local model `"`macval(used_model)'"'
end

program define _askdo_draft, rclass
    version 19.0
    syntax [anything(name=request id="request")] [, VARS(varlist) MODEL(string) PROVider(name) ///
        REVISE RUN SAVing(string) REPLACE PRIVacy(name) REPair(string)]

    local action recall
    if `: length local request' > 0 local action generate
    if "`action'" == "recall" & ("`vars'`provider'`privacy'" != "" | "`revise'" != "" | `: length local model' > 0) {
        display as error "vars(), model(), provider(), privacy(), and revise require a new request"
        exit 198
    }
    if "`repair'" != "" & "`action'" == "recall" & "`run'" == "" error 198
    if !inlist("`repair'", "", "0", "1", "2") {
        di as error "repair() accepts 0, 1, or 2"
        exit 198
    }
    if "`repair'" == "" local repair -1
    if "`replace'" != "" & `: length local saving' == 0 & "`run'" == "" {
        display as error "specify saving(filename) with replace"
        exit 198
    }
    if `: length local saving' > 0 & "`replace'" == "" {
        confirm new file `"`macval(saving)'"'
    }

    tempname prior_results
    tempfile draft_file
    _return hold `prior_results'
    local dashboard_cwd `"`c(pwd)'"'
    local stata_version "`c(stata_version)'"
    local desktop = ("`c(mode)'" != "batch" & "`c(console)'" != "console")
    capture noisily javacall askdo.StataBridge prepare, jars(askdo.jar askdo-gson-2.13.2.jar)
    local rc = _rc
    _return restore `prior_results', hold
    if `rc' exit `rc'
    if "`setup_cancelled'" == "1" {
        _return restore `prior_results'
        return local status "cancelled"
        exit
    }

    if `: length local saving' > 0 & ("`is_dashboard'" == "" | "`run'" == "") {
        copy "`draft_file'" `"`macval(saving)'"', `replace'
    }
    if "`run'" == "" {
        display as text "Generated do-file"
        type "`draft_file'", asis
        display as text "To execute this exact draft, type {cmd:askdo draft, run}."
    }
    _return restore `prior_results'
    if "`run'" != "" {
        capture noisily javacall askdo.StataBridge runDraft, jars(askdo.jar askdo-gson-2.13.2.jar)
        local run_rc = _rc
        if "`is_dashboard'" == "1" & `run_rc' == 0 & `: length local saving' > 0 {
            copy "`draft_file'" `"`macval(saving)'"', `replace'
        }
        else if "`source_changed'" == "1" & `: length local saving' > 0 {
            capture noisily copy "`draft_file'" `"`macval(saving)'"', replace
            if _rc & !`run_rc' local run_rc = _rc
        }
        if `run_rc' exit `run_rc'
    }
    return add
    if `: length local dashboard_path' > 0 return local dashboard `"`macval(dashboard_path)'"'
    if "`repair_count'" != "" return scalar repairs = `repair_count'
    if "`execution_status'" != "" return local status "`execution_status'"
    return local provider "`used_provider'"
    return local model `"`macval(used_model)'"'
end
