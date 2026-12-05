*! Native model tables for askdo
program define _askdo_table, rclass
    version 19.0
    syntax [namelist(name=models)] using/ [, KEEP(string) TITLE(string) NOTE(string) FORmat(string) REPLACE]

    // format() is the number format for coefficients and intervals. The local called format
    // below is the file type, so keep the option under another name.
    local nformat "`format'"
    if "`nformat'" != "" confirm numeric format `nformat'
    local format = lower(substr(`"`macval(using)'"', strrpos(`"`macval(using)'"', ".") + 1, .))
    if !inlist("`format'", "docx", "xlsx", "tex", "html") {
        display as error "use a .docx, .xlsx, .tex, or .html filename"
        exit 198
    }
    if "`replace'" == "" {
        confirm new file `"`macval(using)'"'
    }
    if "`models'" == "" & "`e(cmd)'" == "" {
        display as error "fit a model or specify stored estimate names"
        exit 301
    }
    if "`models'" != "" local selected estimates(`models') column(estimates)
    if `: length local keep' local coefficients keep(`macval(keep)')
    if `: length local title' == 0 local title "Model estimates"
    if `: length local note' local usernote note(`"`macval(note)'"')

    // Three decimals suit most models. A coefficient smaller than 0.0005 would print as 0.000 and
    // read as "no effect", so when one is present use three significant digits instead.
    if "`nformat'" == "" {
        local nformat "%9.3f"
        local small 0
        if "`models'" == "" {
            mata: st_local("small", strofreal(_askdo_small_coefficient(st_matrix("e(b)"))))
        }
        else {
            tempname active
            _estimates hold `active', restore nullok
            foreach model of local models {
                capture quietly estimates restore `model'
                if !_rc {
                    mata: st_local("one", strofreal(_askdo_small_coefficient(st_matrix("e(b)"))))
                    if `one' local small 1
                }
            }
            _estimates unhold `active'
        }
        if `small' {
            local nformat "%9.3g"
            display as text "A coefficient is smaller than 0.0005, so the table shows three significant digits. Use format() to choose."
        }
    }

    // Work in a temporary collection so an existing table can remain open.
    mata: st_local("prior", _collect_current())
    tempname collection
    tempfile staged
    local output "`staged'.`format'"
    local build etable, name(`collection') `selected' `coefficients' ///
        cstat(_r_b, nformat(`nformat')) cstat(_r_ci, nformat(`nformat')) mstat(N) ///
        title(`"`macval(title)'"') showeq ///
        note("Brackets show the confidence intervals reported by each model.") `usernote'
    capture quietly `macval(build)'
    local rc = _rc
    // etable prints the whole table. Build it quietly, and only if it fails run it in the open so
    // that Stata's own message explains why.
    if `rc' capture noisily `macval(build)'
    if !`rc' {
        capture noisily {
            // Use the native equation, result and header tags so intervals stay attached to their estimates.
            quietly collect style cell, font(Calibri, size(11) color(203C45)) valign(center)
            quietly collect style cell border_block, border(top, pattern(nil)) border(bottom, pattern(nil))
            quietly collect style cell cell_type[column-header], halign(right) font(Calibri, bold color(165C68)) ///
                shading(background(EAF2F1)) margin(top bottom, width(5pt))
            quietly collect style cell cell_type[corner], shading(background(EAF2F1))
            quietly collect style cell result[_r_b], halign(right) margin(top, width(5pt)) margin(bottom, width(0pt))
            quietly collect style cell result[_r_ci], halign(right) font(Calibri, size(10) color(4F6269)) ///
                margin(top, width(0pt)) margin(bottom, width(4pt)) cidelimiter(", ")
            quietly collect style cell result[N], font(Calibri, bold color(203C45)) ///
                border(top, pattern(single) width(.5pt) color(B9CCCB)) margin(top bottom, width(4pt))
            quietly collect style title, font(Calibri, bold size(16) color(163141))
            quietly collect style notes, font(Calibri, size(10) color(4F6269))
            if "`format'" == "docx" {
                quietly collect style putdocx, width(100%) layout(autofitwindow) halign(left) headerrow(2) ///
                    cellmargin(left,5pt) cellmargin(right,5pt) cellmargin(top,2pt) cellmargin(bottom,2pt)
            }
            if "`format'" == "html" quietly collect style html, useth bcollapse
            quietly collect export "`output'", name(`collection') replace
            if "`format'" == "html" {
                tempfile styled
                mata: _askdo_style_model_html(st_local("output"), st_local("styled"), st_local("title"))
                copy "`styled'" "`output'", replace
            }
            if "`format'" == "xlsx" {
                quietly import excel using "`output'", describe
                local range "`r(range_1)'"
                if !regexm("`range'","([0-9]+)$") error 498
                local lastrow = real(regexs(1))
                local nmodels : word count `models'
                local cols = 1 + max(1,`nmodels')
                local notes = 1 + (`: length local note' > 0)
                mata: _askdo_style_model_sheet(st_local("output"), `lastrow', `cols', `notes')
            }
        }
        local rc = _rc
    }
    capture quietly collect drop `collection'
    if "`prior'" != "" quietly collect set `prior'
    if !`rc' {
        capture noisily quietly copy "`output'" `"`macval(using)'"', `replace'
        local rc = _rc
    }
    capture erase "`output'"
    if `rc' exit `rc'
    display as text "Model table saved to " as result `"`macval(using)'"'
    return local file `"`macval(using)'"'
end

version 19.0
mata:
// 1 when some coefficient is not zero and smaller than 0.0005 in absolute value.
real scalar _askdo_small_coefficient(real matrix b)
{
    real rowvector size
    if (rows(b) == 0 | cols(b) == 0) return(0)
    size = abs(vec(b)')
    size = select(size, size :> 0 :& size :< .)
    if (cols(size) == 0) return(0)
    return(min(size) < .0005)
}

void _askdo_style_model_html(string scalar source, string scalar dest, string scalar title)
{
    real scalar input, output
    string matrix line
    title = subinstr(subinstr(subinstr(title,"&","&amp;"),"<","&lt;"),">","&gt;")
    input = fopen(source,"r")
    output = fopen(dest,"w")
    fput(output,"<!doctype html>")
    while ((line=fget(input)) != J(0,0,"")) {
        // collect uses unitless point sizes. Emit CSS lengths for consistent standards-mode rendering.
        if (regexm(line,"^  font-size: ([0-9.]+);$")) line = "  font-size: "+regexs(1)+"pt;"
        if (line == "</head>") {
            fput(output, "<title>"+title+"</title>")
            fput(output, `"<meta name="viewport" content="width=device-width, initial-scale=1">"')
            fput(output, "<style>")
            fput(output, "*{box-sizing:border-box}body{margin:0;color:#203c45;background:#f2f5f4;font:16px/1.45 Calibri,Arial,sans-serif}")
            fput(output, "main{max-width:60rem;margin:clamp(0rem,4vw,3rem) auto;background:#fff;padding:clamp(1rem,5vw,3.5rem)}")
            fput(output, "h1{margin:0 0 1.1rem;line-height:1.2}p[class$='_notes']{line-height:1.45;margin:.65rem 0 0}")
            fput(output, ".askdo-model-scroll{overflow-x:auto}table{border-spacing:0;width:100%;font-variant-numeric:tabular-nums}")
            fput(output, "td,th{padding:.10rem .7rem;vertical-align:middle}th{font-weight:normal}tr:first-child th{font-weight:bold;background:#eaf2f1}")
            fput(output, "td:not(:first-child),th:not(:first-child){white-space:nowrap}td:first-child,th:first-child{min-width:9rem}")
            fput(output, "@media print{body{background:white}main{margin:0;padding:0}.askdo-model-scroll{overflow:visible}tr{break-inside:avoid}}")
            fput(output, "</style>")
        }
        if (line=="<body>") line="<body><main>"
        if (line=="</body>") line="</main></body>"
        if (strpos(line,"<p class=")==1 & strpos(line,"_title"+char(34)+">")) {
            fput(output, subinstr(line,"<p ","<h1 "))
            while ((line=fget(input)) != J(0,0,"")) {
                if (line=="</p>") break
                fput(output,line)
            }
            fput(output,"</h1>")
            continue
        }
        if (strpos(line,"<table ")==1) {
            fput(output, `"<div class="askdo-model-scroll" role="region" aria-label="Model estimates" tabindex="0">"')
        }
        fput(output,line)
        if (line=="</table>") fput(output,"</div>")
    }
    fclose(output)
    fclose(input)
}

void _askdo_style_model_sheet(string scalar path, real scalar last, real scalar cols, real scalar notes)
{
    class xl scalar book
    string matrix contents
    real rowvector widths
    real scalar row, col, available, lines
    book = xl()
    book.load_book(path)
    book.set_mode("open")
    book.set_sheet(book.get_sheets()[1])
    contents = book.get_string((1,last),(1,cols))
    book.set_gridlines("off")
    widths = J(1,cols,0)
    for (col=1; col<=cols; col++) {
        widths[col] = max(((col==1 ? 24 : 16), max(udstrlen(contents[|2,col \ last-notes,col|]))+4))
        widths[col] = min((widths[col],(col==1 ? 58 : 45)))
        book.set_column_width(col,col,widths[col])
    }
    book.set_text_wrap((2,last-notes),(1,cols),"on")
    for (row=1;row<=last;row++) {
        if (row==1 | row>last-notes) {
            book.set_merge((row,row),(1,cols))
            book.set_text_wrap(row,1,"on")
            available = sum(widths) * (row==1 ? .56 : .88)
            lines = max((1,ceil(udstrlen(contents[row,1])/available)))
            book.set_row_height(row,row,min((409,(row==1 ? 24 : 16)*lines+5)))
        }
        else {
            lines = max((1,max(ceil(udstrlen(contents[row,.]):/(widths:-2)))))
            book.set_row_height(row,row,min((409,16*lines+3)))
        }
    }
    book.close_book()
}
end
