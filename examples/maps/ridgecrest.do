* Map the July 2019 Ridgecrest earthquake sequence in southeastern California.
* Run from the directory containing the USGS CSV and the supplied basemap image.
version 19
clear
import delimited "ridgecrest-usgs.csv", varnames(1) asdouble
isid id
assert !missing(latitude, longitude, mag)
assert inrange(latitude, 35.5, 36.0) & inrange(longitude, -117.85, -117.30)
assert mag >= 4.5

* Group points by reported magnitude. The popup identifies the event in the USGS catalog.
generate byte band = cond(mag >= 6, 3, cond(mag >= 5, 2, 1))
label define magnitude 1 "M 4.5 to <5" 2 "M 5 to <6" 3 "M 6 or larger"
label values band magnitude
generate str90 event = "M " + strtrim(string(mag, "%4.2f")) + " | " + ///
    substr(time, 1, 10) + " " + substr(time, 12, 8) + " UTC | " + id

askdo map latitude longitude, by(band) label(event) ///
    background("ridgecrest-basemap.jpg") bounds(35.31744300 -118.37189362 36.16032622 -116.80810638) ///
    credit("USGS National Map · USDA imagery") ///
    title("Ridgecrest earthquakes | July 4–10, 2019") saving("ridgecrest.html") replace
