* Runnable examples for research workflows. Open this file to adapt the code.
* The help launcher supplies a new frame and working folder for each example.
version 19
args example

if "`example'" == "compare" {
    sysuse auto, clear
    generate byte copies = 2
    askdo compare price mpg if weight < 4700 in 1/70 [fw=copies], ///
        base(c.weight) add(i.rep78) vce(robust) id(make) ///
        saving("excluded.csv") replace
    return list
    type "excluded.csv"
    exit
}

if "`example'" == "compare_weights" {
    sysuse auto, clear
    generate byte design_weight = 1 + foreign
    askdo compare price mpg [aw=design_weight], add(weight) vce(robust)
    askdo compare price mpg [iw=design_weight], add(weight)
    askdo compare price mpg [pw=design_weight], add(weight) vce(cluster rep78)
    return list
    exit
}

if inlist("`example'", "codebooks", "office_codebooks") {
    clear
    input str8 indicator str30 question str20 universe str20 codes str10 unit str8 source
    "outages" "Hours without power?" "All firms" "0 or more" "hours" "Q1"
    "export"  "Did you export?"      "All firms" "0 no, 1 yes" "binary" "Q2"
    end
    if "`example'" == "codebooks" {
        export delimited using "early.csv"
        replace question = "Did you export directly?" in 2
        save "later.dta"
        askdo harmonize using "early.csv", against("later.dta") saving("review.csv") replace
    }
    else {
        export excel using "early.xlsx", firstrow(variables)
        replace universe = "Manufacturers" in 1
        putdocx begin
        putdocx table codebook = data(indicator question universe codes unit source), varnames
        putdocx save "later.docx"
        askdo harmonize using "early.xlsx", against("later.docx") saving("review.csv")
    }
    return list
    type "review.csv"
    exit
}

if "`example'" == "bundle" {
    * The note stands in for a restricted input that a coauthor supplies locally.
    tempname script note
    file open `note' using "data-note.txt", write text
    file write `note' "Synthetic example input." _n
    file close `note'
    sysuse auto, clear
    keep foreign mpg
    save "cars.dta"
    file open `script' using "study.do", write text
    file write `script' "version 19" _n ///
        "confirm file data-note.txt" _n ///
        "use cars.dta, clear" _n ///
        "collapse (mean) mpg, by(foreign)" _n ///
        "export delimited using means.csv, replace" _n
    file close `script'
    do study.do
    askdo bundle using "study.do", saving("handoff") outputs("means.csv") ///
        inputs("cars.dta") external("data-note.txt") ///
        instructions("Supply data-note.txt from the example folder.") ///
        requires(collapse) replay timeout(120)
    return list
    askdo bundle replay using "handoff", datafrom(".") timeout(120)
    return list
    exit
}

if "`example'" == "forum" {
    clear
    set obs 12
    generate long firm = ceil(_n/2)
    askdo example firm, command("isid firm") saving("forum-post")
    return list
    type "forum-post/post.txt"
    exit
}

display as error "Unknown research example."
exit 198
