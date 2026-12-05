*! Interactive GPS maps
program define _askdo_map, rclass
    version 19.0
    syntax varlist(min=2 max=2 numeric) [if] [in], SAVing(string) ///
        [BY(varname) LABel(varname) TITle(string) BASEmap(name) ///
         BACKground(string) BOUNDS(numlist min=4 max=4) CREDIT(string) REPLACE]

    if !regexm(lower(`"`macval(saving)'"'), "\.html?$") {
        display as error "saving() needs an .html or .htm filename."
        exit 198
    }
    if "`replace'" == "" confirm new file `"`macval(saving)'"'
    local basemap = lower("`basemap'")
    if `: length local background' {
        if "`bounds'" == "" {
            display as error "background() needs bounds(south west north east) in decimal degrees."
            exit 198
        }
        if "`basemap'" == "" local basemap embedded
        mata: st_local("background_path", pathresolve(pwd(), st_local("background")))
    }
    else if "`bounds'" != "" | `: length local credit' | "`basemap'" == "embedded" {
        display as error "Supply background(filename) to use bounds(), credit() or basemap(embedded)."
        exit 198
    }
    if "`basemap'" == "" local basemap none
    if !inlist("`basemap'", "none", "street", "hybrid", "embedded") {
        display as error "Choose basemap(none), basemap(street), basemap(hybrid) or basemap(embedded)."
        exit 198
    }
    if !`: length local title' local title "GPS locations"
    gettoken latitude longitude : varlist
    local longitude = strtrim("`longitude'")
    tempvar selected
    mark `selected' `if' `in'
    quietly count if `selected' & missing(`latitude', `longitude')
    local omitted = r(N)
    quietly replace `selected' = 0 if missing(`latitude', `longitude')
    quietly count if `selected' & (!inrange(`latitude', -90, 90) | !inrange(`longitude', -180, 180))
    if r(N) {
        display as error r(N) " selected observation(s) have coordinates outside the GPS range. Supply latitude first, then longitude, in decimal degrees."
        exit 459
    }
    quietly count if `selected'
    local mapped = r(N)
    if !`mapped' error 2000

    quietly findfile askdo_map.html
    local template `"`r(fn)'"'
    mata: st_local("destination", pathresolve(pwd(), st_local("saving")))
    javacall askdo.StataBridge exportMap, jars(askdo.jar askdo-gson-2.13.2.jar)
    display as text "Mapped " as result `mapped' as text " point(s). The HTML contains their coordinates."
    if `omitted' display as text "Omitted " as result `omitted' as text " observation(s) with missing coordinates."
    display as text "Saved " as result `"`macval(destination)'"'
    return scalar N = `mapped'
    return scalar N_missing = `omitted'
    return local filename `"`macval(destination)'"'
end
