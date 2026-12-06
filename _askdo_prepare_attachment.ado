program define _askdo_prepare_attachment
    version 19
    syntax using/, MANifest(string) [TRANSCRIPT(string)]
    local askdo_workdir `"`c(pwd)'"'
    local askdo_prepare_error
    local askdo_prepared_parts
    javacall askdo.DirectAttachment prepare, jars(askdo.jar askdo-gson-2.13.2.jar)
    if `: length local askdo_prepare_error' {
        display as error `"`macval(askdo_prepare_error)'"'
        exit 198
    }
    if !`: length local askdo_prepared_parts' {
        display as error "The attachment could not be prepared."
        exit 198
    }
end
