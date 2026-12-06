*! askdo offline installation checks
program define _askdo_doctor, rclass
    version 19.0
    syntax

    // Look up names only. Do not start Java, read the data, open a key, or connect.
    foreach component in askdo_ado doctor_ado profile_ado local_ado help_file core_jar gson_jar {
        if "`component'" == "askdo_ado"    local fname "askdo.ado"
        if "`component'" == "doctor_ado"   local fname "_askdo_doctor.ado"
        if "`component'" == "profile_ado"  local fname "_askdo_profile.ado"
        if "`component'" == "local_ado"    local fname "_askdo_local.ado"
        if "`component'" == "help_file"    local fname "askdo.sthlp"
        if "`component'" == "core_jar"     local fname "askdo.jar"
        if "`component'" == "gson_jar"     local fname "askdo-gson-2.13.2.jar"
        capture quietly findfile "`fname'"
        local `component' = (_rc == 0)
        local show_`component' = cond(``component'', "found", "NOT FOUND")
    }

    display as text "askdo installation check (offline)"
    display as text "Stata " as result c(stata_version) as text " on " as result c(os)
    display as text "Stata search path:"
    display as text "  askdo: `show_askdo_ado'; doctor: `show_doctor_ado'; profile: `show_profile_ado'; local: `show_local_ado'"
    display as text "  Help: `show_help_file'; askdo.jar: `show_core_jar'; Gson JAR: `show_gson_jar'"
    display as text "Found means the file name is on the search path. Its version is not checked."
    display as text "The local commands need neither Java nor a provider key."
    display as text "Java, credentials, and provider access were not tested."
    if !(`askdo_ado' & `doctor_ado' & `profile_ado' & `local_ado' & `help_file' & `core_jar' & `gson_jar') {
        display as text "For missing files, reinstall from the same package source and check again."
    }

    foreach component in askdo_ado doctor_ado profile_ado local_ado help_file core_jar gson_jar {
        return scalar `component' = ``component''
    }
    return scalar stata_version = c(stata_version)
    return local os "`c(os)'"
    return scalar java_checked = 0
    return scalar provider_checked = 0
end