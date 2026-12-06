*! askdo 0.8.2 06dec2026
program define askdo, rclass
    version 19.0
    gettoken subcommand rest : 0, parse(" ,") quotes
    if inlist(`"`macval(subcommand)'"', "doctor", "profile", "local") {
        _askdo_`subcommand' `macval(rest)'
        return add
        exit
    }
    if `"`macval(subcommand)'"' == "setup" {
        _askdo_setup `macval(rest)'
        return add
        exit
    }
    if `"`macval(subcommand)'"' == "report" {
        capture noisily _askdo_report_dispatch `macval(rest)'
        local rc = _rc
        if `rc' {
            capture noisily _askdo_quote_hint `rc' `macval(0)'
            exit `rc'
        }
        return add
        exit
    }
    foreach command in dashboard graph map table undo privacy pii compare harmonize example bundle listen clean lookup reviews {
        if `"`macval(subcommand)'"' == "`command'" {
            capture noisily _askdo_`command' `macval(rest)'
            local rc = _rc
            if `rc' {
                // A question typed without quotation marks lands here when its first word is a subcommand.
                if !inlist("`command'", "undo", "privacy", "pii", "listen") capture noisily _askdo_quote_hint `rc' `macval(0)'
                exit `rc'
            }
            return add
            exit
        }
    }
    if inlist(`"`macval(subcommand)'"', "enrich", "translate", "classify") {
        _askdo_text_cells `subcommand' `macval(rest)'
        return add
        exit
    }
    if `"`macval(subcommand)'"' == "draft" {
        _askdo_draft `macval(rest)'
        return add
        exit
    }
    capture noisily syntax [anything(name=request id="question")] [, VARS(string) MODEL(string) PROVider(name) KEYFile(string) PRIVacy(name) REPair(string) RUN FOLLOWUP RESET HISTORY REPLACE]
    if _rc {
        // syntax reads if, in, using, = and a comma as Stata grammar. A question needs quotation marks.
        local rc = _rc
        local typed = strtrim(`"`macval(0)'"')
        if !inlist(substr(`"`macval(typed)'"', 1, 1), char(34), char(96), ",") {
            display as error "Put the question in quotation marks: " as text "askdo " char(34) "your question" char(34)
        }
        exit `rc'
    }
    if `: length local vars' _askdo_expand_vars `macval(vars)'
    if "`reset'`history'" != "" & (`: length local request' > 0 | "`run'`followup'`vars'`model'`provider'`privacy'`repair'" != "" | ("`reset'" != "" & "`history'" != "")) {
        display as error "use reset or history on its own"
        exit 198
    }
    if `: length local request' == 0 & "`followup'`vars'`model'`provider'`privacy'" != "" {
        display as error "followup, vars(), model(), provider(), and privacy() require a question"
        exit 198
    }
    if "`repair'" != "" & (`: length local request' == 0 & "`run'" == "") {
        display as error "repair() applies when something runs: add it to a question, or to askdo, run"
        exit 198
    }
    if !inlist("`repair'", "", "0", "1", "2") {
        di as error "repair() accepts 0, 1, or 2"
        exit 198
    }
    if "`repair'" == "" local repair -1
    if `: length local keyfile' {
        if !`: length local request' | "`history'`reset'" != "" {
            display as error "keyfile() requires a new question or follow-up."
            exit 198
        }
        javacall askdo.StataBridge checkKeyFiles, jars(askdo.jar askdo-gson-2.13.2.jar)
    }
    local active_frame "`c(frame)'"
    local active_file `"`c(filename)'"'
    local dashboard_cwd `"`c(pwd)'"'
    local stata_version "`c(stata_version)'"
    local desktop = ("`c(mode)'" != "batch" & "`c(console)'" != "console")
    local bridge_method live
    if "`dashboard_all'" == "1" local bridge_method liveWithAllVariables
    javacall askdo.StataBridge `bridge_method', jars(askdo.jar askdo-gson-2.13.2.jar)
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

// Preserve an explicit _all before Stata expands it into individual variable names.
program define _askdo_expand_vars
    version 19.0
    local all = strtrim(`"`macval(0)'"') == "_all"
    syntax varlist
    c_local dashboard_all `all'
    c_local vars `varlist'
end

// After an error from a subcommand: if the line reads like a question, say how to ask it.
program define _askdo_quote_hint
    version 19.0
    gettoken rc 0 : 0
    if !inlist(`rc', 100, 101, 102, 111, 198) exit
    local typed = strtrim(`"`macval(0)'"')
    if strpos(`"`macval(typed)'"', char(34)) | strpos(`"`macval(typed)'"', ",") exit
    capture local words : word count `macval(typed)'
    if _rc exit
    if `words' < 5 exit
    display as text "If that was a question for the AI, put it in quotation marks: " as result "askdo " char(34) `"`macval(typed)'"' char(34)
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
    return local allowed "`pii_allowed'"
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
    syntax [name(name=provider)] [, STATUS TEST FORGET KEYFile(string) PERM TRUST(name) STORE(name)]
    local action "configure"
    local options "`status' `test' `forget'"
    local noptions : word count `options'
    if "`perm'" != "" {
        if "`provider'" == "" | `: length local keyfile' == 0 | `noptions' | "`trust'`store'" != "" {
            display as error "Use perm with a named provider and keyfile() only, for example: askdo setup openai, keyfile(openai.key) perm"
            exit 198
        }
        local action "rememberpath"
    }
    if `noptions' > 1 {
        display as error "Choose one setup action: status, test, or forget."
        exit 198
    }
    if `noptions' == 1 local action "`status'`test'`forget'"
    if "`store'" != "" {
        if "`provider'" != "openai" | `noptions' | "`trust'" != "" | `: length local keyfile' {
            display as error "Use store() by itself with askdo setup openai."
            exit 198
        }
        local store = lower("`store'")
        if !inlist("`store'", "on", "off") {
            display as error "Choose store(on) or store(off)."
            exit 198
        }
        local action "store"
    }
    if "`trust'" != "" {
        if "`provider'" != "" | `noptions' | `: length local keyfile' {
            display as error "Use trust() by itself, for example: askdo setup, trust(auto)"
            exit 198
        }
        local trust = lower("`trust'")
        if !inlist("`trust'", "auto", "java", "windows") {
            display as error "Choose trust(auto), trust(java), or trust(windows)."
            exit 198
        }
        local action "trust"
    }
    if `: length local keyfile' {
        if "`provider'" == "" | !inlist("`action'", "configure", "test", "rememberpath") {
            display as error "With keyfile(), name a provider and choose setup or test."
            exit 198
        }
        javacall askdo.StataBridge checkKeyFiles, jars(askdo.jar askdo-gson-2.13.2.jar)
    }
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
    return local trust "`setup_trust'"
    return local trust_mode "`setup_trust_mode'"
    return local openai_store "`setup_openai_store'"
end

program define _askdo_clean, rclass
    version 19.0
    syntax varname(string) [if] [in], GENerate(name) [CASE(name)]
    confirm new variable `generate'
    if "`case'" == "" local case preserve
    if !inlist("`case'","preserve","lower","upper","proper") {
        display as error "case() accepts preserve, lower, upper or proper"
        exit 198
    }
    javacall askdo.StataBridge checkpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
    capture noisily {
        marksample touse, novarlist
        tempvar cleaned
        javacall askdo.TextInput validate, jars(askdo.jar askdo-gson-2.13.2.jar)
        quietly generate strL `cleaned' = ustrtrim(ustrregexra(ustrnormalize(`varlist',"nfc"), "\s+", " ")) if `touse'
        if "`case'" == "proper" quietly replace `cleaned' = ustrtitle(`cleaned') if `touse'
        if inlist("`case'","lower","upper") quietly replace `cleaned' = ustr`case'(`cleaned') if `touse'
        quietly count if `touse' & `varlist' != `cleaned'
        local changed = r(N)
        quietly count if `touse'
        local selected = r(N)
        label variable `cleaned' "Cleaned from `varlist'"
        char `cleaned'[askdo_clean_case] "`case'"
        drop `touse'
        rename `cleaned' `generate'
        javacall askdo.StataBridge commitCheckpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
    }
    local rc = _rc
    if `rc' {
        javacall askdo.StataBridge discardCheckpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
        exit `rc'
    }
    display as text "Wrote `generate'. Changed `changed' of `selected' selected strings."
    return local generated "`generate'"
    return scalar N = `selected'
    return scalar changed = `changed'
    return scalar requests = 0
end

program define _askdo_text_cells, rclass
    version 19.0
    gettoken operation 0 : 0
    if "`operation'" == "enrich" {
        syntax varname(string) [if] [in], GENerate(namelist) ///
            [INStruction(string) PATtern(string) GROUP(integer 0) NUMeric CHOices(string) REASon(name) ///
             MODEL(string) PROVider(name) KEYFile(string) BATCH(integer 12) PRIVacy(name) ALLOWText]
    }
    else if "`operation'" == "translate" {
        syntax varname(string) [if] [in], GENerate(name) TO(string) ///
            [FROM(string) REASon(name) MODEL(string) PROVider(name) KEYFile(string) BATCH(integer 12) PRIVacy(name) ALLOWText]
        foreach lang in to from {
            local `lang' = ustrtrim(`"`macval(`lang')'"')
            if ("`lang'" == "to" | `: length local `lang'' > 0) & ///
                !ustrregexm(`"`macval(`lang')'"', "^[\p{L}][\p{L}\p{M}\p{N} ()'.-]{0,79}$") {
                display as error "Supply a language name or language tag in `lang'()."
                exit 198
            }
        }
        if `: length local from' == 0 local from "the source language (detect it for each entry)"
        local instruction "Translate from `macval(from)' into `macval(to)'. Return the full translation only. Preserve meaning, negation, numbers, names and units. If already in the target language, return the original wording."
        local group 0
    }
    else {
        syntax varname(string) [if] [in], GENerate(name) SCHEME(name) ///
            [REView(name) REASon(name) MODEL(string) PROVider(name) KEYFile(string) BATCH(integer 12) PRIVacy(name) ALLOWText]
        local scheme = lower("`scheme'")
        if !inlist("`scheme'", "isic4", "oslo", "oslo2005", "oslo2018") {
            display as error "scheme() accepts isic4, oslo2005 (or oslo), or oslo2018."
            exit 198
        }
        if "`scheme'" == "oslo" local scheme oslo2005
        local instruction "Classify each survey description using `scheme'."
        local group 0
    }
    if `: length local pattern' {
        if `: length local instruction' | `: length local choices' | `: length local model' | `: length local keyfile' | ///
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
            local unconverted 0
            if "`numeric'" != "" {
                local results
                foreach match of local match_columns {
                    tempvar value
                    quietly generate double `value' = real(`match')
                    // real() returns missing for text it cannot read, such as 1,234 or 7.5%. Count those.
                    quietly count if `match' != "" & missing(`value')
                    local unconverted = `unconverted' + r(N)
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
        if `unconverted' {
            display as text "Note: " as result `unconverted' as text " matched value(s) could not be read as numbers and are missing. Check for commas, signs or symbols in the matched text."
        }
        return scalar N = `matched'
        return scalar unconverted = `unconverted'
        return scalar requests = 0
        return local generated "`generate'"
        exit
    }
    if `: length local instruction' == 0 | `: word count `generate'' != 1 | `group' != 0 | "`numeric'" != "" {
        display as error "text coding requires instruction() and one output name in generate()"
        exit 198
    }
    confirm new variable `generate'
    if "`review'" != "" {
        confirm new variable `review'
        if inlist("`review'", "`generate'", "`reason'") {
            display as error "generate(), reason() and review() require distinct variable names"
            exit 198
        }
    }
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
    if `: length local keyfile' {
        javacall askdo.StataBridge checkKeyFiles, jars(askdo.jar askdo-gson-2.13.2.jar)
    }
    javacall askdo.StataBridge checkpoint, jars(askdo.jar askdo-gson-2.13.2.jar)
    capture noisily {
        marksample touse, novarlist
        local source "`varlist'"
        if "`operation'" != "enrich" {
            javacall askdo.TextInput validate, jars(askdo.jar askdo-gson-2.13.2.jar)
        }
        tempvar temp_output
        quietly generate strL `temp_output' = ""
        if "`reason'" != "" {
            tempvar temp_reason
            quietly generate strL `temp_reason' = ""
        }
        if "`review'" != "" {
            tempvar temp_review
            quietly generate byte `temp_review' = .
        }
        local desktop = ("`c(mode)'" != "batch" & "`c(console)'" != "console")
        if "`operation'" == "enrich" javacall askdo.StataBridge enrich, jars(askdo.jar askdo-gson-2.13.2.jar)
        else javacall askdo.StataBridge surveyText, jars(askdo.jar askdo-gson-2.13.2.jar)
        if "`setup_cancelled'" != "1" {
            rename (`temp_output' `temp_reason' `temp_review') (`generate' `reason' `review')
            drop `touse'
            // Record how the variable was made, so the dataset can answer that question later.
            char `generate'[askdo_enrich_source] "`source'"
            char `generate'[askdo_enrich_provider] "`used_provider'"
            char `generate'[askdo_enrich_model] `"`macval(used_model)'"'
            char `generate'[askdo_enrich_instruction] `"`macval(instruction)'"'
            char `generate'[askdo_enrich_choices] `"`macval(choices)'"'
            char `generate'[askdo_enrich_date] "`c(current_date)' `c(current_time)'"
            label variable `generate' "AI-coded from `source'"
            if "`operation'" == "translate" label variable `generate' "Translation of `source'"
            if "`operation'" == "classify" {
                char `generate'[askdo_classification] "`scheme'"
                label variable `generate' "`scheme' classification of `source'"
                if "`review'" != "" label variable `review' "Needs review (1=yes)"
            }
            if "`reason'" != "" {
                char `reason'[askdo_enrich_reason_for] "`generate'"
                label variable `reason' "AI reason for `generate'"
            }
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
    display as text "Wrote `generate' for `nonblank' observations. Completed `calls' API batch(es) in `attempts' batch attempt(s)."
    return scalar N = `nonblank'
    return scalar distinct = `distinct'
    return scalar requests = `calls'
    return scalar attempts = `attempts'
    return scalar withheld = `withheld'
    return scalar N_withheld = `withheld_obs'
    return local generated "`generate'"
    return local provider "`used_provider'"
    return local model `"`macval(used_model)'"'
end

program define _askdo_draft, rclass
    version 19.0
    syntax [anything(name=request id="request")] [using/] [, VARS(string) MODEL(string) PROVider(name) ///
        REVISE RUN SAVing(string) REPLACE PRIVacy(name) REPair(string) ALLOWFile TRANSCRIPT(string) KEYFile(string)]

    if `: length local vars' _askdo_expand_vars `macval(vars)'
    if `: length local using' == 0 & ("`allowfile'" != "" | `: length local transcript' > 0) {
        display as error "allowfile and transcript() apply to a file specified with using."
        exit 198
    }
    if `: length local using' > 0 {
        confirm file `"`macval(using)'"'
        if "`revise'" != "" {
            display as error "A revision uses the file from the current draft. Omit using to revise, or omit revise to start a new draft."
            exit 198
        }
        if `: length local request' == 0 {
            local request "Write one editable Stata do-file for the attached instructions. Organize it by question, preserving dependencies between parts. Make required input files, variable mappings and choices that need the user visible in the do-file. Use Stata to calculate results."
        }
    }

    local action recall
    if `: length local request' > 0 local action generate
    if "`action'" == "recall" & `: length local keyfile' {
        display as error "For a saved draft, use askdo setup with keyfile() first, or supply keyfile() on a new request or revision."
        exit 198
    }
    if "`action'" == "recall" & ("`vars'`provider'`privacy'" != "" | "`revise'" != "" | `: length local model' > 0) {
        display as error "vars(), model(), provider(), privacy(), and revise require a new request"
        exit 198
    }
    if "`repair'" != "" & "`action'" == "recall" & "`run'" == "" {
        display as error "repair() applies when something runs: add it to a new request, or to askdo draft, run"
        exit 198
    }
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

    if `: length local using' > 0 | `: length local keyfile' > 0 {
        local askdo_attachment_source `"`macval(using)'"'
        local askdo_attachment_transcript `"`macval(transcript)'"'
        javacall askdo.StataBridge checkKeyFiles, jars(askdo.jar askdo-gson-2.13.2.jar)
    }
    if `: length local using' > 0 {
        if `: length local saving' > 0 {
            mata: st_local("same_input", strofreal(any(strlower(pathresolve(pwd(),st_local("saving"))) :== ///
                strlower((pathresolve(pwd(),st_local("using")),pathresolve(pwd(),st_local("transcript")))))))
            if "`same_input'" == "1" {
                display as error "Choose a do-file name different from the input file and transcript."
                exit 198
            }
        }
        tempfile askdo_attachment_manifest
        tempname before_attachment
        _return hold `before_attachment'
        if `: length local transcript' > 0 {
            capture noisily _askdo_prepare_attachment using `"`macval(using)'"', ///
                manifest(`"`askdo_attachment_manifest'"') transcript(`"`macval(transcript)'"')
        }
        else {
            capture noisily _askdo_prepare_attachment using `"`macval(using)'"', ///
                manifest(`"`askdo_attachment_manifest'"')
        }
        local preparation_rc = _rc
        _return restore `before_attachment'
        if `preparation_rc' exit `preparation_rc'
    }

    tempname prior_results
    tempfile draft_file
    _return hold `prior_results'
    local dashboard_cwd `"`c(pwd)'"'
    local stata_version "`c(stata_version)'"
    local desktop = ("`c(mode)'" != "batch" & "`c(console)'" != "console")
    local bridge_method prepare
    if "`dashboard_all'" == "1" local bridge_method prepareWithAllVariables
    if `: length local using' > 0 local bridge_method prepareAttachment
    capture noisily javacall askdo.StataBridge `bridge_method', jars(askdo.jar askdo-gson-2.13.2.jar)
    local rc = _rc
    _return restore `prior_results', hold
    if `rc' {
        // A draft that was generated before the stop is kept. Honour saving() for it as well.
        if "`draft_kept'" == "1" & `: length local saving' > 0 {
            capture quietly copy "`draft_file'" `"`macval(saving)'"', `replace'
            if !_rc display as text "The draft was saved to " as result `"`macval(saving)'"'
        }
        exit `rc'
    }
    if "`setup_cancelled'" == "1" {
        _return restore `prior_results'
        return local status "cancelled"
        exit
    }
    // run on a new request executes code nobody has read. When the code reaches outside Stata,
    // show it instead; askdo draft, run then executes exactly what was shown.
    local reviewing 0
    if `"`macval(review_required)'"' != "" {
        display as text "Not run automatically: this draft " as result `"`macval(review_required)'"' as text ". Read it first."
        local run
        local reviewing 1
    }

    if `: length local saving' > 0 & ("`is_dashboard'" == "" | "`run'" == "") {
        quietly copy "`draft_file'" `"`macval(saving)'"', `replace'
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
            quietly copy "`draft_file'" `"`macval(saving)'"', `replace'
        }
        else if "`source_changed'" == "1" & `: length local saving' > 0 {
            capture noisily quietly copy "`draft_file'" `"`macval(saving)'"', replace
            if _rc & !`run_rc' local run_rc = _rc
        }
        if `run_rc' exit `run_rc'
    }
    return add
    if `: length local dashboard_path' > 0 return local dashboard `"`macval(dashboard_path)'"'
    if "`repair_count'" != "" return scalar repairs = `repair_count'
    if "`execution_status'" != "" return local status "`execution_status'"
    if `reviewing' return local status "review"
    return local provider "`used_provider'"
    return local model `"`macval(used_model)'"'
end
