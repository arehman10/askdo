program define _askdo_bundle, rclass
    version 19.0
    gettoken action tail : 0, parse(" ,")
    if inlist(`"`action'"', "plan", "record", "verify") {
        local receipt_action "`action'"
        local 0 `"`macval(tail)'"'
        if "`action'" == "plan" {
            syntax using/, SAVing(string) KIND(name) OUTputs(string asis) ///
                [INputs(string asis) CHECks(string) AUDit(string) GOal(string asis) ///
                 DESign(string asis) SETTings(string asis) REQuires(namelist) ///
                 BENchmarks(string asis) INVocation(string asis)]
        }
        else if "`action'" == "record" {
            syntax using/, SAVing(string)
        }
        else {
            syntax using/, PLAN(string)
        }
        local stata_base : sysdir BASE
        local stata_flavor = c(edition_real)
        local stata_version = c(stata_version)
        local stata_os = c(os)
        local stata_release = c(born_date)
        javacall askdo.RunContract run, jars(askdo.jar askdo-gson-2.13.2.jar)
        return local status "`receipt_status'"
        return local kind "`receipt_kind'"
        return local evidence `"`macval(receipt_document)'"'
        exit
    }

    if `"`action'"' == "replay" {
        local 0 `"`macval(tail)'"'
        syntax using/ [, DATAfrom(string) TIMEout(integer 600)]
    }
    else {
        local action create
        syntax using/ , SAVing(string) OUTputs(string asis) [INputs(string asis) ///
            EXternal(string asis) INStructions(string) REQuires(namelist) REPlay TIMEout(integer 600)]
    }
    if `timeout' < 1 | `timeout' > 86400 {
        display as error "Use a replay timeout from 1 to 86,400 seconds."
        exit 198
    }
    local stata_home : sysdir STATA
    local stata_base : sysdir BASE
    local stata_flavor = c(edition_real)
    local stata_version = c(stata_version)
    local stata_os = c(os)
    local stata_release = c(born_date)
    javacall askdo.Replication run, jars(askdo.jar askdo-gson-2.13.2.jar)
    return local bundle `"`macval(bundle_path)'"'
    return local report `"`macval(replay_report)'"'
    return local status "`bundle_status'"
end
