program define _askdo_signature
    version 19.0
    local data "empty-`c(N)'"
    if c(k) {
        quietly _datasignature
        local data "`r(datasignature)'"
    }
    local datalabel : data label
    local sorted : sortedby
    quietly label dir
    local labels "`r(names)'"
    mata: _askdo_undo_metadata()
    c_local askdo_signature "`data'|`metadata'"
end

version 19.0
mata:
void _askdo_undo_metadata()
{
    real scalar i, j, h
    string scalar var, attr
    string colvector chars, text
    string rowvector labels
    real colvector vals
    h = hash1((st_local("datalabel"), st_local("sorted"), st_global("c(filename)"), st_global("c(changed)")))
    for (i=0; i<=st_nvar(); i++) {
        var = "_dta"
        if (i) {
            var = st_varname(i)
            h = hash1((h, hash1((var, st_varlabel(i), st_varformat(i), st_varvaluelabel(i)))))
        }
        chars = sort(st_dir("char", var, "*"), 1)
        for (j=1; j<=rows(chars); j++) {
            attr = chars[j]
            h = hash1((h, hash1((attr, st_global(var + "[" + attr + "]")))))
        }
    }
    labels = tokens(st_local("labels"))
    for (i=1; i<=cols(labels); i++) {
        st_vlload(labels[i], vals, text)
        h = hash1((h, hash1(labels[i]), hash1(vals), hash1(text)))
    }
    st_local("metadata", strofreal(h,"%21.0f"))
}
end
