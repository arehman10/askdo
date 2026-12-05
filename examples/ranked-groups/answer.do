* Create frequency-ranked identifiers for region, sector, and size combinations.
* User-written commands: none.

version 19.5

* Check inputs and protect existing variables
confirm string variable region sector size
confirm new variable grp_id

* Rank combinations by frequency, breaking ties alphabetically
* Empty strings are included as values and sort before nonempty strings.
tempvar original_order frequency
generate double grp_id = .

if _N > 0 {
    generate double `original_order' = _n
    bysort region sector size: generate double `frequency' = _N
    gsort -`frequency' region sector size

    replace grp_id = sum(_n == 1 | region != region[_n-1] | ///
        sector != sector[_n-1] | size != size[_n-1])

    * Check that every combination has one identifier.
    bysort region sector size: assert grp_id == grp_id[1]
    sort `original_order'
}

label variable grp_id "Frequency-ranked region, sector, and size combination"
