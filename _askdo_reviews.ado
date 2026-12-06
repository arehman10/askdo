*! Local Google reviews viewer
program define _askdo_reviews, rclass
    version 19
    syntax varname(string) [if] [in], SAVing(string) [ADDRess(varname) REPLACE]
    if "`address'" != "" confirm string variable `address'
    if !regexm(lower(`"`macval(saving)'"'), "\.html?$") {
        display as error "saving() needs an .html or .htm filename."
        exit 198
    }
    if "`replace'" == "" confirm new file `"`macval(saving)'"'
    tempvar use
    mark `use' `if' `in'
    local selected `use'
    quietly findfile askdo_reviews.html
    local template `"`r(fn)'"'
    mata: st_local("destination", pathresolve(pwd(), st_local("saving")))
    javacall askdo.StataBridge exportReviews, jars(askdo.jar askdo-gson-2.13.2.jar)
    display as text "Saved " as result `"`macval(destination)'"'
    display as text "The HTML contains " as result `distinct' as text " distinct firm name and address combinations."
    return scalar N = `observations'
    return scalar distinct = `distinct'
    return scalar requests = 0
    return local filename `"`macval(destination)'"'
end
