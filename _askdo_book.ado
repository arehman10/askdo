*! Compose reusable reports from a sequence of local Stata results.
program define _askdo_book, rclass
    version 19
    gettoken action 0 : 0, parse(" ,")
    if "`action'" == "begin" {
        syntax, TITLE(string) [SUBTitle(string) AUTHOR(string) REPLACE]
    }
    else if "`action'" == "section" {
        syntax, TITLE(string) [TEXT(string)]
    }
    else if "`action'" == "text" {
        syntax, BODY(string)
    }
    else if "`action'" == "kpi" {
        syntax [varlist(numeric max=1 default=none)] [if] [in] [aw fw pw] [, ///
            LABEL(string) VALUE(string) NOTE(string) FORMAT(string) SVY Level(cilevel)]
        javacall askdo.ReportBook check, jars(askdo.jar)
        if "`varlist'" == "" {
            if `: length local label' == 0 | `: length local value' == 0 {
                display as error "Supply a numeric variable, or enter both label() and value()."
                exit 198
            }
            if `: length local if' | `: length local in' | "`weight'`svy'" != "" {
                display as error "Supply a numeric variable to apply a sample or weights."
                exit 198
            }
        }
        else {
            if `: length local value' {
                display as error "The estimate is calculated from the variable. Omit value()."
                exit 198
            }
            if "`format'" == "" local format "%12.4g"
            confirm numeric format `format'
            if `: length local label' == 0 local label : variable label `varlist'
            if `: length local label' == 0 local label "`varlist'"
            local definition : char `varlist'[askdo_definition]
            local citation : char `varlist'[askdo_source]
            local selection = strtrim(`"`macval(if)' `macval(in)'"')
            tempvar requested
            mark `requested' `if' `in'
            local total = _N
            quietly count if `requested'
            local selected = r(N)
            quietly count if `requested' & missing(`varlist')
            local missing_outcome = r(N)
            if "`weight'" != "" local written_weight "[`weight'`exp']"
            if "`svy'" != "" {
                quietly svyset
                local survey_design `"`r(settings)'"'
            }
            tempname results
            _askdo_means `varlist' `if' `in' `written_weight', frame(`results') `svy' level(`level')
            local method "`r(method)'"
            frame `results': local contributing = N[1]
            frame `results': local value = strtrim(string(estimate[1],"`format'"))
            frame `results': local interval_available = !missing(lower[1],upper[1])
            if `interval_available' {
                frame `results': local lower = strtrim(string(lower[1],"`format'"))
                frame `results': local upper = strtrim(string(upper[1],"`format'"))
            }
        }
        if "`varlist'" == "" & "`format'" != "" {
            confirm numeric format `format'
            confirm number `value'
            local value = strtrim(string(`value',"`format'"))
        }
    }
    else if "`action'" == "graph" {
        syntax [, NAME(name) TITLE(string) NOTE(string) ALT(string)]
        javacall askdo.ReportBook check, jars(askdo.jar)
        if "`name'" != "" local selection "name(`name')"
        tempfile vector bitmap
        capture quietly graph export `"`vector'"', as(svg) `selection' replace
        local rc = _rc
        if `rc' == 693 & "`name'" != "" {
            quietly graph display `name'
            quietly graph export `"`vector'"', as(svg) `selection' replace
        }
        else if `rc' {
            // capture quietly hid Stata's message as well as the error, so say what happened.
            display as error "askdo report graph could not find a graph to add (r(`rc')). Draw one first, or name a graph in memory with name()."
            exit `rc'
        }
        quietly graph export `"`bitmap'"', as(png) `selection' width(1800) replace
    }
    else if "`action'" == "table" {
        syntax [varlist(default=none)] [if] [in] [, MATrix(name) ESTimates(string) ///
            ROWS(integer 20) FORMAT(string) KEEP(string) TITLE(string) NOTE(string)]
        javacall askdo.ReportBook check, jars(askdo.jar)
        local modes = ("`varlist'" != "") + ("`matrix'" != "") + (`"`macval(estimates)'"' != "")
        if `modes' != 1 {
            display as error "Specify one table source: a varlist, matrix(), or estimates()."
            exit 198
        }
        if "`varlist'" == "" & (`"`macval(if)'`in'"' != "" | `rows' != 20) {
            display as error "if, in and rows() apply to a table of observations."
            exit 198
        }
        if "`format'" != "" confirm numeric format `format'
        if "`estimates'" == "" & "`keep'" != "" {
            display as error "keep() selects coefficients in an estimates() table."
            exit 198
        }
        if "`varlist'" != "" {
            if `rows' < 1 error 198
            marksample selected, novarlist
        }
        if "`matrix'" != "" {
            confirm matrix `matrix'
            if "`format'" == "" local format "%10.3g"
        }
        if `"`macval(estimates)'"' != "" {
            if "`format'" != "" {
                display as error "estimates() tables use the formatting of askdo table."
                exit 198
            }
            local models "`estimates'"
            if "`models'" == "." local models ""
            if `"`macval(keep)'"' != "" local select keep(`macval(keep)')
            tempfile modelstub
            local modelhtml "`modelstub'.html"
            quietly _askdo_table `models' using `"`modelhtml'"', `select' replace
            capture noisily javacall askdo.ReportBook append, jars(askdo.jar)
            local rc = _rc
            capture erase `"`modelhtml'"'
            if `rc' exit `rc'
            return scalar blocks = `book_blocks'
            exit
        }
    }
    else if "`action'" == "save" {
        syntax using/ [, REPLACE]
        local ext = lower(substr(`"`macval(using)'"',strrpos(`"`macval(using)'"',"." )+1,.))
        if !inlist("`ext'","html","htm","docx","pdf") {
            display as error "Choose an .html, .docx or .pdf filename."
            exit 198
        }
        if "`replace'" == "" confirm new file `"`macval(using)'"'
        javacall askdo.ReportBook check, jars(askdo.jar)
        tempfile stage picturestub
        local document "`stage'.`ext'"
        local picture "`picturestub'.png"
        tempname copytext colwidths
        if inlist("`ext'","docx","pdf") {
            local writer "put`ext'"
            // Refuse to clobber a document that somebody else already has open.
            if "`ext'" == "docx" putdocx begin, pagesize(letter) font("Calibri",11) margin(left,.8) margin(right,.8) margin(top,.7) margin(bottom,.7)
            else putpdf begin, pagesize(letter) margin(left,.8) margin(right,.8) margin(top,.7) margin(bottom,.7)
        }
        capture noisily javacall askdo.ReportBook render, jars(askdo.jar)
        local rc = _rc
        if !`rc' & "`writer'" != "" {
            capture noisily `writer' save `"`document'"', replace
            local rc = _rc
        }
        if !`rc' & "`ext'" == "docx" {
            capture noisily javacall askdo.ReportBook describeFigures, jars(askdo.jar)
            local rc = _rc
        }
        if `rc' & "`writer'" != "" capture `writer' clear
        if `book_blocks' > 0 {
            forvalues index = 0/`=`book_blocks'-1' {
                capture erase `"`picture'-`index'.png"'
            }
        }
        if !`rc' {
            capture noisily quietly copy `"`document'"' `"`macval(using)'"', `replace'
            local rc = _rc
        }
        capture erase `"`document'"'
        if `rc' exit `rc'
        // The file is in place. A saved report no longer blocks the next begin, so a do-file that
        // builds a report can be run again without begin, replace.
        capture javacall askdo.ReportBook markSaved, jars(askdo.jar)
        di as text "Saved report to " as result `"`macval(using)'"'
        return scalar blocks = `book_blocks'
        return local file `"`macval(using)'"'
        exit
    }
    else if "`action'" == "cancel" {
        syntax
    }
    else error 198
    javacall askdo.ReportBook append, jars(askdo.jar)
    return scalar blocks = `book_blocks'
end
