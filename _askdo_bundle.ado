program define _askdo_bundle, rclass
    version 19.0
    gettoken action tail : 0, parse(" ,")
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
