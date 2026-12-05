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
    if `: length local askdo_prepared_parts' exit
    quietly findfile askdo_attachment.py
    local helper `"`r(fn)'"'
    capture noisily python script `"`helper'"'
    if _rc {
        display as error "Word, slides, audio and video require Python 3 configured in Stata. Check python query."
        exit 198
    }
    if `: length local askdo_prepare_error' {
        display as error `"`macval(askdo_prepare_error)'"'
        exit 198
    }
    if !`: length local askdo_prepared_parts' {
        display as error "The attachment could not be prepared."
        exit 198
    }
end
