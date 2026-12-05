*! Native figures for askdo
program define _askdo_graph, rclass
    version 19
    syntax varlist(numeric min=1 max=2) [if] [in] [aw fw pw], [BY(varname) ///
        TYPE(string) SVY Level(cilevel) TITLE(string) NOTE(string) SAVing(string) REPLACE NAME(name) ///
        NOCI NOTItle XTItle(string)]
    if "`type'" == "" local type "dot"
    if !inlist("`type'","dot","bar","scatter") {
        di as error "type() accepts dot, bar, or scatter."
        exit 198
    }
    if `"`macval(saving)'"' != "" & "`replace'" == "" confirm new file `"`macval(saving)'"'
    local k : word count `varlist'
    local y : word 1 of `varlist'
    local metric : variable label `y'
    if `"`macval(metric)'"' == "" local metric = usubinstr("`y'", "_", " ", .)
    if "`notitle'" != "" & `"`macval(title)'"' != "" {
        di as error "Specify title() or notitle."
        exit 198
    }
    local byopt
    if "`by'" != "" local byopt "by(`by')"
    if "`weight'" != "" local wspec "[`weight'`exp']"
    if "`type'" == "scatter" {
        if "`noci'" != "" {
            di as error "noci applies to bar and dot plots of means."
            exit 198
        }
        if `k' != 2 | "`weight'`svy'`by'" != "" {
            di as error "type(scatter) takes two variables, y x, and displays unweighted observations."
            exit 198
        }
        local x : word 2 of `varlist'
        local xlab : variable label `x'
        if `"`macval(xlab)'"' == "" local xlab = usubinstr("`x'", "_", " ", .)
        if `"`macval(xtitle)'"' != "" local xlab : copy local xtitle
        if `"`macval(title)'"' == "" local title `"`macval(metric)' by `macval(xlab)'"'
        marksample use
        quietly count if `use'
        local n = r(N)
        if `n' == 0 error 2000
        if "`name'" != "" local gname "name(`name', `replace')"
        if `"`macval(note)'"' != "" local foot `"note(`"`macval(note)'"', size(small) span)"'
        if "`notitle'" == "" local branding `"title(`"`macval(title)'"', pos(11) span color("25 52 59") size(4.5)) subtitle("`n' complete observations", pos(11) span size(2.9) color("67 88 92"))"'
        twoway scatter `y' `x' if `use', mcolor("24 112 112%63") mlwidth(none) msymbol(O) msize(medsmall) ///
            `branding' ytitle(`"`macval(metric)'"', size(3) color("52 76 80")) ///
            xtitle(`"`macval(xlab)'"', size(3) color("52 76 80") margin(t=1.5)) ///
            ylabel(#5, angle(0) grid noticks glcolor("221 230 229") glpattern(solid) glwidth(vthin) labsize(2.8)) ///
            xlabel(#5, nogrid noticks labsize(2.8)) yscale(noline) xscale(noline) ///
            graphregion(color(white) margin(medsmall)) plotregion(lstyle(none)) scheme(stcolor) `gname' `foot'
    }
    else {
        if `k' != 1 {
            di as error "Specify one outcome for a mean plot, or use type(scatter) with y x."
            exit 198
        }
        if `"`macval(title)'"' == "" local title `"`macval(metric)'"'
        if `"`macval(xtitle)'"' != "" local metric : copy local xtitle
        tempname estimates results
        _askdo_means `varlist' `if' `in' `wspec', frame(`estimates') `byopt' `svy' level(`level')
        local method "`r(method)'"
        local groups = r(groups)
        frame `estimates': quietly summarize N if group == 0, meanonly
        local n = r(sum)
        if "`name'" != "" local gname "name(`name')"
        if "`notitle'" != "" local compact compact
        frame `estimates': _askdo_meanplot, type(`type') title(`"`macval(title)'"') ///
            metric(`"`macval(metric)'"') method("`method'") level(`level') ///
            note(`"`macval(note)'"') `gname' `replace' `compact' `noci' mobile
        frame `estimates': quietly mkmat measure group N estimate se lower upper, matrix(`results')
    }
    if `"`macval(saving)'"' != "" {
        if lower(substr(`"`macval(saving)'"',-4,.)) == ".gph" {
            graph save `name' `"`macval(saving)'"', `replace'
        }
        else {
            if "`name'" != "" local exportname "name(`name')"
            // With replace and no existing file Stata prints "(file ... not found)". Pass replace
            // only when there is a file to replace.
            local overwrite `replace'
            capture confirm file `"`macval(saving)'"'
            if _rc local overwrite
            graph export `"`macval(saving)'"', `exportname' `overwrite'
        }
    }
    if "`type'" != "scatter" {
        return matrix table = `results'
        return scalar groups = `groups'
    }
    return scalar N = `n'
    return local file `"`macval(saving)'"'
end
