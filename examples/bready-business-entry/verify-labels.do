* Verify the labels produced for the Business Ready 2024 Business Entry questionnaire.
* Supply the original published data and a reviewed, labels-only do-file.
* Example: do verify-labels.do "be_2024_merged.dta" "askdo-generated-labels.do"
version 19
args datafile labelfile
if `"`datafile'"' == "" | `"`labelfile'"' == "" {
    display as error "Supply the published .dta path followed by the labeling do-file path."
    exit 198
}
confirm file `"`datafile'"'
confirm file `"`labelfile'"'

* Strip labels on a working copy. The published data and the user's current frame stay intact.
tempname published working compare
frame create `published'
frame `published': quietly use `"`datafile'"', clear
frame copy `published' `working'
frame `working' {
    foreach v of varlist _all {
        quietly label variable `v' ""
        capture confirm numeric variable `v'
        if !_rc quietly label values `v'
    }
    quietly label drop _all
    capture quietly do `"`labelfile'"'
    local rc = _rc
    if `rc' {
        display as error "The labeling do-file stopped with Stata return code `rc'."
        exit `rc'
    }
    capture quietly cf _all using `"`datafile'"'
    if _rc {
        display as error "The values in the labeled copy differ from the published data."
        exit 9
    }
}

* Compare each field's full dictionary, including codes absent from the observations.
* Table names can differ. A code matches when its numeric value and caption both agree.
mata:
void `compare'(string scalar original, string scalar tested)
{
    string scalar caller, name, storage, label, binding, assigned, attached
    string colvector captions, actualcaptions
    real colvector codes, actualcodes, pos
    real scalar i, j, fields, observations, labeled, verbatim, bound, complete, unbound
    real scalar pairs, correct, matches, actualdefined, schemaok

    caller = st_framecurrent()
    st_framecurrent(original)
    fields = st_nvar()
    observations = st_nobs()
    st_framecurrent(tested)
    schemaok = fields == st_nvar() & observations == st_nobs()
    labeled = verbatim = bound = complete = unbound = pairs = correct = 0
    actualcodes = J(0,1,.)
    actualcaptions = J(0,1,"")

    for (i=1; i<=fields & schemaok; i++) {
        st_framecurrent(original)
        name = st_varname(i)
        storage = st_vartype(i)
        label = st_varlabel(i)
        binding = st_varvaluelabel(i)
        codes = J(0,1,.)
        captions = J(0,1,"")
        if (binding != "") st_vlload(binding, codes, captions)

        st_framecurrent(tested)
        schemaok = name == st_varname(i) & storage == st_vartype(i)
        assigned = st_varlabel(i)
        attached = st_varvaluelabel(i)
        labeled = labeled + (assigned != "")
        verbatim = verbatim + (assigned != "" & assigned == label)
        if (binding == "") {
            unbound = unbound + (attached == "")
            continue
        }
        bound++
        pairs = pairs + rows(codes)
        actualdefined = 0
        if (attached != "") actualdefined = st_vlexists(attached)
        if (!actualdefined) continue
        st_vlload(attached, actualcodes, actualcaptions)
        matches = 0
        for (j=1; j<=rows(codes); j++) {
            pos = selectindex(actualcodes :== codes[j])
            if (rows(pos)) matches = matches + (actualcaptions[pos[1]] == captions[j])
        }
        correct = correct + matches
        complete = complete + (matches == rows(codes) & matches == rows(actualcodes))
    }
    st_framecurrent(caller)
    if (!schemaok) _error(9, "Field names, order, storage types, or observation count differ")
    printf("Data values, names, order and storage types agree (%g observations).\n", observations)
    printf("Variable labels assigned                         %g/%g\n", labeled, fields)
    printf("Variable labels identical to published wording   %g/%g\n", verbatim, fields)
    printf("Complete attached value-label dictionaries       %g/%g\n", complete, bound)
    printf("Exact numeric code and caption pairs             %g/%g\n", correct, pairs)
    printf("Originally unbound fields still unbound          %g/%g\n", unbound, fields-bound)
}
end

mata: `compare'("`published'", "`working'")
mata: mata drop `compare'()
