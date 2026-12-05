*! Compare a coefficient before and after adding controls
program define _askdo_compare, rclass sortpreserve
    version 19.0
    syntax varlist(numeric min=2 max=2) [if] [in] [aw fw iw pw], ADD(varlist numeric fv) ///
        [BASE(varlist numeric fv) VCE(string) ID(varlist) SAVING(string) REPLACE]
    local outcome : word 1 of `varlist'
    local exposure : word 2 of `varlist'
    if "`outcome'" == "`exposure'" {
        display as error "specify an outcome and a different exposure"
        exit 198
    }
    if `: length local saving' {
        if lower(substr(`"`macval(saving)'"', -4, .)) != ".csv" {
            display as error "saving() needs a .csv filename for the list of excluded observations"
            exit 198
        }
        if "`replace'" == "" {
            confirm new file `"`macval(saving)'"'
        }
    }
    if "`weight'" != "" local wgt "[`weight'`exp']"
    if "`vce'" != "" {
        gettoken kind clustvar : vce
        local clustvar = strtrim("`clustvar'")
        if !(("`kind'" == "robust" & "`clustvar'" == "") | ///
             ("`kind'" == "cluster" & `: word count `clustvar'' == 1)) {
            display as error "choose vce(robust) or vce(cluster clustervar)"
            exit 198
        }
        if "`kind'" == "cluster" confirm variable `clustvar'
        local options ", vce(`vce')"
    }

    // Preserve the caller's estimation results even when a model cannot be fit.
    marksample eligible, novarlist
    tempname prior b_original b_expanded b_common
    _estimates hold `prior', restore nullok
    tempvar original common row
    quietly generate long `row' = _n
    local original_model "`outcome' `exposure'"
    if "`base'" != "" local original_model "`original_model' `base'"
    local expanded_model "`original_model' `add'"

    quietly regress `original_model' if `eligible' `wgt' `options'
    _askdo_compare_slope `exposure'
    scalar `b_original' = r(slope)
    quietly generate byte `original' = e(sample)
    quietly count if `original'
    local n_original = r(N)

    quietly regress `expanded_model' if `eligible' `wgt' `options'
    _askdo_compare_slope `exposure'
    scalar `b_expanded' = r(slope)
    quietly generate byte `common' = e(sample)
    quietly count if `common'
    local n_common = r(N)
    quietly assert !`common' | `original'

    // Holding the estimation sample fixed isolates the change from the added controls.
    quietly regress `original_model' if `common' `wgt' `options'
    _askdo_compare_slope `exposure'
    scalar `b_common' = r(slope)
    quietly assert e(sample) == `common'

    local dropped = `n_original' - `n_common'
    display as text _newline "Coefficient on `exposure'" _col(44) "Estimate" _col(60) "Rows"
    display as text "Base model, original sample" _col(40) as result %12.6g `b_original' _col(55) %9.0fc `n_original'
    display as text "Base model, shared sample" _col(40) as result %12.6g `b_common' _col(55) %9.0fc `n_common'
    display as text "Expanded model, shared sample" _col(40) as result %12.6g `b_expanded' _col(55) %9.0fc `n_common'
    display as text _newline "Change from using the shared sample     " as result %12.6g (`b_common' - `b_original')
    display as text "Change from adding controls             " as result %12.6g (`b_expanded' - `b_common')
    display as text "Total change                            " as result %12.6g (`b_expanded' - `b_original')
    display as text "Rows lost when controls were added      " as result %12.0fc `dropped'

    // Built with compound quotes and macval(): the user's if may hold a quoted string, and plain
    // double quotes around it would end the text at the first quotation mark.
    local cmd1 `"regress `original_model'"'
    local cmd2 `"regress `expanded_model'"'
    local cmd3 `"regress `original_model' if e(sample)"'
    foreach part in if in wgt {
        if `"`macval(`part')'"' != "" {
            local cmd1 `"`macval(cmd1)' `macval(`part')'"'
            local cmd2 `"`macval(cmd2)' `macval(`part')'"'
            if "`part'" == "wgt" local cmd3 `"`macval(cmd3)' `macval(wgt)'"'
        }
    }
    foreach name in cmd1 cmd2 cmd3 {
        local `name' `"`macval(`name')'`macval(options)'"'
    }
    display as text _newline "To reproduce, run these three commands in order"
    display as result `"`macval(cmd1)'"'
    display as result `"`macval(cmd2)'"'
    display as result `"`macval(cmd3)'"'

    if "`id'" != "" & `dropped' {
        tempvar number
        quietly generate long `number' = sum(`original' & !`common')
        display as text "Excluded observations (first " min(20,`dropped') ")"
        list `id' if `original' & !`common' & `number' <= 20, noobs abbreviate(20)
    }
    if `: length local saving' {
        local rowname askdo_row
        while `: list rowname in id' {
            local rowname "_`rowname'"
        }
        tempfile stage
        if `dropped' {
            tempname listframe
            frame put `row' `id' if `original' & !`common', into(`listframe')
            frame `listframe': rename `row' `rowname'
            capture noisily frame `listframe': export delimited using "`stage'", replace nolabel
            local rc = _rc
            frame drop `listframe'
            if `rc' exit `rc'
        }
        else {
            tempname header
            file open `header' using "`stage'", write replace text
            file write `header' "`rowname'"
            foreach name of local id {
                file write `header' ",`name'"
            }
            file write `header' _n
            file close `header'
        }
        quietly copy "`stage'" `"`macval(saving)'"', `replace'
    }
    return scalar b_original = `b_original'
    return scalar b_common = `b_common'
    return scalar b_expanded = `b_expanded'
    return scalar sample_change = `b_common' - `b_original'
    return scalar controls_change = `b_expanded' - `b_common'
    return scalar total_change = `b_expanded' - `b_original'
    return scalar N_original = `n_original'
    return scalar N_common = `n_common'
    return scalar N_dropped = `dropped'
    return local original_command `"`macval(cmd1)'"'
    return local expanded_command `"`macval(cmd2)'"'
    return local common_command `"`macval(cmd3)'"'
    return local file `"`macval(saving)'"'
end

program define _askdo_compare_slope, rclass
    version 19.0
    args exposure
    tempname omitted
    quietly _ms_omit_info e(b)
    matrix `omitted' = r(omit)
    local index = colnumb(e(b), "`exposure'")
    if missing(`index') {
        display as error "the model could not estimate a coefficient for `exposure'"
        exit 498
    }
    if `omitted'[1,`index'] {
        display as error "`exposure' was omitted from a model; its coefficient cannot be compared"
        exit 498
    }
    return scalar slope = _b[`exposure']
end
