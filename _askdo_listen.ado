program define _askdo_listen, rclass
    version 19
    syntax [, VARS(varlist) MODEL(string) PROVider(name) PRIVacy(name) FOLLOWUP RUN]
    local desktop = ("`c(mode)'" != "batch" & "`c(console)'" != "console")
    if !`desktop' {
        display as error "askdo listen needs desktop Stata. Enter a typed askdo question in batch mode."
        exit 198
    }
    local repair -1
    local active_frame "`c(frame)'"
    local active_file `"`c(filename)'"'
    local stata_version "`c(stata_version)'"
    javacall askdo.Voice listen, jars(askdo.jar askdo-gson-2.13.2.jar)
    if "`voice_status'" == "cancelled" {
        return local status "cancelled"
        exit
    }
    // Java puts the approved transcript in the request local. Never parse it as Stata source.
    javacall askdo.StataBridge live, jars(askdo.jar askdo-gson-2.13.2.jar)
    return add
    return local status "`live_status'"
    return local provider "`used_provider'"
    return local model `"`macval(used_model)'"'
    return local answer `"`macval(live_answer)'"'
end
