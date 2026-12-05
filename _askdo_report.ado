*! Editable summary briefs for askdo
program define _askdo_report, rclass
    version 19
    syntax varlist(numeric) [if] [in] using/ [aw fw pw], [BY(varname) SVY ///
        Level(cilevel) TITLE(string) NOTE(string) FORMAT(string) REPLACE]
    if "`format'" == "" local format "%12.2fc"
    confirm numeric format `format'
    if lower(substr(`"`macval(using)'"',-5,.)) != ".docx" {
        di as error "Specify a .docx destination in using."
        exit 198
    }
    if "`replace'" == "" confirm new file `"`macval(using)'"'
    if "`weight'" != "" local wspec "[`weight'`exp']"
    if "`by'" != "" local byopt "by(`by')"
    tempname estimates results figure
    _askdo_means `varlist' `if' `in' `wspec', frame(`estimates') `byopt' `svy' level(`level')
    local method "`r(method)'"
    local groups = r(groups)
    frame `estimates': local metric = measure_label[1]
    if `"`macval(title)'"' == "" local title `"`macval(metric)' summary"'
    tempfile stage
    local png "`stage'.png"
    local doc "`stage'.docx"
    // Begin first so a user's active, unsaved Word document stays intact on failure.
    putdocx begin, pagesize(letter) margin(top,.65) margin(bottom,.65) ///
        margin(left,.8) margin(right,.8) font("Calibri",11)
    capture noisily frame `estimates': _askdo_report_body, title(`"`macval(title)'"') ///
        note(`"`macval(note)'"') level(`level') method("`method'") figure(`figure') ///
        png(`"`png'"') document(`"`doc'"') groups(`groups') format(`format')
    local rc = _rc
    capture graph drop `figure'
    capture erase `"`png'"'
    if `rc' {
        capture putdocx clear
        capture erase `"`doc'"'
        exit `rc'
    }
    capture noisily quietly copy `"`doc'"' `"`macval(using)'"', `replace'
    local rc = _rc
    capture erase `"`doc'"'
    if `rc' exit `rc'
    display as text "Brief saved to " as result `"`macval(using)'"'
    frame `estimates': quietly mkmat measure group N estimate se lower upper, matrix(`results')
    return matrix table = `results'
    return scalar groups = `groups'
    return local file `"`macval(using)'"'
end

program define _askdo_report_body
    version 19
    syntax, TITLE(string) LEVEL(real) METHOD(string) FIGURE(name) ///
        PNG(string) DOCUMENT(string) GROUPS(integer) FORMAT(string) [NOTE(string)]
    local unit = measure_label[1]
    local value = strtrim(string(estimate[1],"`format'"))
    local n = strtrim(string(N[1],"%12.0fc"))
    local lower = strtrim(string(lower[1],"`format'"))
    local upper = strtrim(string(upper[1],"`format'"))

    putdocx paragraph, style(Title) spacing(after,5 pt)
    putdocx text (`"`macval(title)'"'), font("Calibri",24,black) bold
    putdocx paragraph, spacing(after,6 pt)
    if N[1] {
        putdocx text (measure_label[1] + " averaged "), font("Calibri",12)
        putdocx text ("`value'"), bold font("Calibri",12,"165C68")
        putdocx text (" across `n' contributing observations."), font("Calibri",12)
        if !missing(lower[1],upper[1]) {
            putdocx text (" The `level'% confidence interval runs from `lower' to `upper'."), font("Calibri",12)
        }
    }
    else putdocx text ("No observations contributed to the first measure. See the estimates below.")
    if `"`macval(note)'"' != "" {
        putdocx paragraph, spacing(after,4 pt)
        putdocx text (`"`macval(note)'"'), italic font("Calibri",10,"465862")
    }
    if N[1] > 0 {
        _askdo_meanplot, type(dot) title(`"`macval(unit)'"') metric(`"`macval(unit)'"') ///
            method("`method'") level(`level') name(`figure') compact
        quietly graph export `"`png'"', as(png) name(`figure') width(1750) replace
        putdocx paragraph, halign(center) spacing(after,2 pt)
        putdocx image `"`png'"', width(6.2)
    }
    putdocx paragraph, style(Heading1) spacing(before,5 pt) spacing(after,3 pt)
    putdocx text ("Estimates"), bold font("Calibri",15,"163141")
    local rows = _N + 1
    putdocx table estimates = (`rows',5), width(100%) layout(fixed) border(all,nil) headerrow(1) ///
        cellmargin(left,5pt) cellmargin(right,5pt) cellmargin(top,2pt) cellmargin(bottom,2pt)
    putdocx table estimates(.,1), width(28%)
    putdocx table estimates(.,2), width(23%)
    putdocx table estimates(.,3), width(9%)
    putdocx table estimates(.,4), width(15%)
    putdocx table estimates(.,5), width(25%)
    local headers `""Measure" "Group" "N" "Mean" "`level'% interval""'
    forvalues j=1/5 {
        local header : word `j' of `headers'
        putdocx table estimates(1,`j') = ("`header'")
    }
    putdocx table estimates(1,.), bold shading("EAF2F1") font("Calibri",10,"165C68") border(bottom,single,"ACC7C6",.75)
    forvalues i=1/`=_N' {
        local row = `i' + 1
        local same = `i' > 1 & measure[`i'] == measure[`i'-1]
        if !`same' {
            putdocx table estimates(`row',1) = (measure_label[`i'])
        }
        putdocx table estimates(`row',2) = (group_label[`i'])
        putdocx table estimates(`row',3) = (N[`i']), nformat(%12.0fc)
        if !missing(estimate[`i']) {
            putdocx table estimates(`row',4) = (estimate[`i']), nformat(`format')
        }
        else putdocx table estimates(`row',4) = ("n/a")
        local ci "n/a"
        if !missing(lower[`i'],upper[`i']) {
            local ci = strtrim(string(lower[`i'],"`format'")) + " to " + strtrim(string(upper[`i'],"`format'"))
        }
        putdocx table estimates(`row',5) = ("`ci'")
        putdocx table estimates(`row',.), font("Calibri",10,"203C45") valign(center)
        putdocx table estimates(`row',5), font("Calibri",10,"4F6269")
        if group[`i']==0 putdocx table estimates(`row',.), bold
        if !`same' & `i'>1 putdocx table estimates(`row',.), border(top,single,"BDCDCC",.5)
    }
    putdocx table estimates(.,3), halign(right)
    putdocx table estimates(.,4), halign(right)
    putdocx table estimates(.,5), halign(right)
    putdocx table estimates(`rows',.), border(bottom,single,"BDCDCC",.5)
    putdocx paragraph, spacing(before,7 pt) spacing(after,0 pt)
    putdocx text ("`method'. N counts source records contributing to each mean. Missing outcomes are excluded separately for each measure."), font("Calibri",9,"465862")
    if `groups' > 0 putdocx text (" Overall estimates cover observations with a recorded group."), font("Calibri",9,"465862")
    // quietly: putdocx would otherwise print the path of the temporary file.
    quietly putdocx save `"`document'"', replace
    local figure_alt `"Means and `level'% confidence intervals for `macval(unit)'. Exact estimates and contributing record counts appear in the table."'
    javacall askdo.BriefLayout finish, jars(askdo.jar)
end
