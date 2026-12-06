program define _askdo_listen, rclass
    version 19
    syntax [, VARS(string) MODEL(string) PROVider(name) PRIVacy(name) FOLLOWUP RUN REPLACE]
    if `: length local vars' _askdo_expand_vars `macval(vars)'
    local desktop = ("`c(mode)'" != "batch" & "`c(console)'" != "console")
    if !`desktop' {
        display as error "askdo listen needs desktop Stata. Enter a typed askdo question in batch mode."
        exit 198
    }
    // Set every local that the typed question path sets, so the Java side sees the same session.
    local repair -1
    local active_frame "`c(frame)'"
    local active_file `"`c(filename)'"'
    // Java does not follow cd, so the working folder is passed as an absolute path.
    local dashboard_cwd `"`c(pwd)'"'
    local stata_version "`c(stata_version)'"
    // Enter through the same class as setup and questions, so a key typed in setup is found here.
    javacall askdo.StataBridge listen, jars(askdo.jar askdo-gson-2.13.2.jar)
    if "`voice_status'" == "cancelled" {
        return local status "cancelled"
        exit
    }
    // Java puts the approved transcript in the request local. Never parse it as Stata source.
    local bridge_method live
    if "`dashboard_all'" == "1" local bridge_method liveWithAllVariables
    javacall askdo.StataBridge `bridge_method', jars(askdo.jar askdo-gson-2.13.2.jar)
    return add
    return local status "`live_status'"
    if `: length local dashboard_path' > 0 return local dashboard `"`macval(dashboard_path)'"'
    if "`repair_count'" != "" return scalar repairs = `repair_count'
    return local provider "`used_provider'"
    return local model `"`macval(used_model)'"'
    return local answer `"`macval(live_answer)'"'
end
