program define _askdo_meanplot
    version 19
    syntax, TYPE(string) TITLE(string) METRIC(string) METHOD(string) LEVEL(real) ///
        [NOTE(string) NAME(name) REPLACE COMPACT NOCI MOBILE]
    preserve
    quietly keep if measure == 1
    if _N > 1 quietly drop if group == 0
    quietly summarize estimate, meanonly
    if r(N) == 0 error 2000
    local xmin = r(min)
    local xmax = r(max)

    tempvar row value pos
    tempname axislabels
    quietly gen double `row' = .
    mata: _askdo_plot_rows("`row'", "`axislabels'")
    label values `row' `axislabels'

    // Keep text height smaller than a continuation line, even in tall charts.
    local height = min(20,max(2.7,1.25 + .45 * `extent'/12))
    if "`compact'" == "" local height = `height' + .30
    if _N==1 & "`compact'" != "" local height = 2.15
    local shortside = min(7.6,`height')
    local textsize = min(4.45,19/`shortside',420*(`height'-.8)/(`extent'*`shortside'))

    if "`type'" == "bar" {
        local xmin = min(0,`xmin')
        local xmax = max(0,`xmax')
    }
    if "`noci'" == "" {
        quietly summarize lower, meanonly
        local xmin = min(`xmin', r(min))
        quietly summarize upper, meanonly
        if r(N) local xmax = max(`xmax', r(max))
    }
    if `xmin' == `xmax' {
        local width = cond(`xmin' == 0, 1, abs(`xmin')/5)
        if "`type'" != "bar" | `xmin' != 0 local xmin = `xmin' - `width'
        local xmax = `xmax' + `width'
    }
    quietly _natscale `xmin' `xmax' 5
    local ticks "`r(min)'(`r(delta)')`r(max)'"
    local span = `xmax' - `xmin'
    local left = `xmin'
    local right = `xmax'

    // Use one display precision across the rows; leave room for the signed tip labels.
    if "`noci'" != "" {
        quietly count if !missing(estimate) & estimate != int(estimate)
        local magnitude = max(abs(`xmin'),abs(`xmax'))
        local digits = cond(r(N)==0,0,min(8,max(1,1-floor(log10(`magnitude')))))
        local fmt "%14.`digits'fc"
        if `magnitude' >= 1e7 | `magnitude' < 1e-6 local fmt "%10.3g"
        quietly gen str20 `value' = strtrim(string(estimate,"`fmt'")) if !missing(estimate)
        quietly gen byte `pos' = cond(estimate < 0,9,3)
        tempvar labelwidth
        quietly gen byte `labelwidth' = strlen(`value')
        quietly summarize `labelwidth' if estimate < 0, meanonly
        if r(N) local left = `xmin' - `span' * (.06 + .032*r(max))
        quietly summarize `labelwidth' if estimate >= 0 & !missing(estimate), meanonly
        if r(N) local right = `xmax' + `span' * (.06 + .032*r(max))
        local data_labels `"(scatter `row' estimate, msymbol(none) mlabel(`value') mlabvposition(`pos') mlabgap(1.2) mlabcolor("31 61 64") mlabsize(`textsize'))"'
    }

    local interval_text
    if "`noci'" == "" {
        local interval `"(rcap lower upper `row', horizontal msize(small) lwidth(medthin) lcolor("41 86 88"))"'
        // Say "with confidence intervals" only when at least one row has one. A group with a
        // single record has a mean and no interval.
        quietly count if !missing(lower, upper)
        if r(N) local interval_text " with `level'% confidence intervals"
    }
    local branding `"title(`"`macval(title)'"', pos(11) span size(4.5) color("25 52 59")) subtitle("`method'`interval_text'", pos(11) span size(2.9) color("67 88 92"))"'
    if "`compact'" != "" local branding
    if `"`macval(note)'"' != "" local foot `"note(`"`macval(note)'"', pos(7) span size(2.6) color("70 90 93"))"'
    if "`name'" != "" local gname "name(`name', `replace')"
    if "`type'" == "bar" local layers `"(bar estimate `row', horizontal base(0) barwidth(5.6) bcolor("30 114 114") lwidth(none)) `interval'"'
    else local layers `"`interval' (scatter `row' estimate, msymbol(O) msize(medlarge) mcolor("23 111 111") mlcolor(white) mlwidth(vthin))"'
    if `xmin' < 0 & `xmax' > 0 local zero `"xline(0, lcolor("158 177 177") lwidth(thin))"'
    quietly count if missing(estimate)
    if r(N) {
        tempvar empty xempty
        quietly gen str7 `empty' = "No data" if missing(estimate)
        quietly gen double `xempty' = `left' if missing(estimate)
        local empty_layer `"(scatter `row' `xempty' if missing(estimate), msymbol(none) mlabel(`empty') mlabpos(3) mlabcolor("85 102 104") mlabsize(2.7))"'
    }

    twoway `layers' `data_labels' `empty_layer', ///
        yscale(reverse range(0 `extent') noline) ///
        ylabel(`ticks_y', valuelabel angle(0) nogrid noticks labgap(1.8) labsize(`textsize') labcolor("37 61 64")) ///
        xscale(range(`left' `right') noline) xlabel(`ticks', grid noticks glcolor("221 230 229") ///
            glpattern(solid) glwidth(vthin) labsize(3.35) labcolor("67 88 92")) `zero' ///
        ytitle("") xtitle(`"`macval(metric)'"', size(3.6) color("52 76 80") margin(t=1.5)) legend(off) ///
        `branding' `foot' `gname' scheme(stcolor) ///
        graphregion(color(white) margin(l=2 r=4 t=2 b=2)) ///
        plotregion(lstyle(none) margin(l=1 r=1)) xsize(7.6) ysize(`height')
    // Register the aggregate rows for a report that later captures this exact figure.
    if "`mobile'" != "" & _N <= 120 {
        tempfile vector
        if "`name'" != "" local selection "name(`name')"
        capture quietly graph export "`vector'", as(svg) `selection' replace
        if !_rc {
            capture quietly javacall askdo.ReportBook rememberFigure, jars(askdo.jar)
        }
    }
end

// Wrap category names by displayed width. Give each continuation its own tick
// and place the estimate at the vertical centre of the complete name.
mata:
void _askdo_plot_rows(string scalar rowvar, string scalar lblname)
{
    real scalar i, width, cut, next, first, last
    real colvector rows, ticks
    string colvector names, labels
    string scalar rest, part
    names = st_sdata(., "group_label")
    rows = J(rows(names), 1, .)
    ticks = J(0,1,.)
    labels = J(0,1,"")
    next = 6
    for (i=1; i<=rows(names); i++) {
        rest = ustrtrim(names[i])
        first = next
        do {
            width = 24
            if (udstrlen(rest) <= width) {
                part = rest
                rest = ""
            }
            else {
                part = udsubstr(rest, 1, width)
                cut = strrpos(part, " ")
                if (cut > 1) part = strtrim(substr(part, 1, cut-1))
                rest = ustrtrim(usubstr(rest,ustrlen(part)+1,.))
            }
            ticks = ticks \ next
            labels = labels \ part
            last = next
            next = next + 6
        } while (rest!="")
        rows[i] = (first + last)/2
        next = last + 12
    }
    st_store(., rowvar, rows)
    st_vlmodify(lblname,ticks,labels)
    st_local("ticks_y",invtokens(strofreal(ticks',"%12.0f")))
    st_local("extent",strofreal(last+6))
}
end
