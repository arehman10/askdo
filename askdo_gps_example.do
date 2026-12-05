* Fieldwork locations. All points and visit labels are invented.
version 19
args basemap
if "`basemap'" == "" local basemap embedded
clear
input double(latitude longitude) str8 team str12 visit
38.925  -77.034  "North"   "North 01"
38.921  -77.019  "North"   "North 02"
38.918  -77.041  "North"   "North 03"
38.916  -77.026  "North"   "North 04"
38.905  -77.028  "Central" "Central 01"
38.901  -77.015  "Central" "Central 02"
38.899  -77.035  "Central" "Central 03"
38.896  -77.022  "Central" "Central 04"
38.887  -77.005  "South"   "South 01"
38.882  -77.016  "South"   "South 02"
38.879  -77.004  "South"   "South 03"
38.875  -77.013  "South"   "South 04"
end

* The saved HTML includes this regional image, so the basemap travels with the points.
quietly findfile askdo_dc_basemap.jpg
local image `"`r(fn)'"'
askdo map latitude longitude, by(team) label(visit) basemap(`basemap') ///
    background(`"`image'"') bounds(38.82270658 -77.17197966 38.97720937 -76.87302034) ///
    credit("USGS National Map · USDA imagery") ///
    title("Fieldwork locations | Illustrative data") saving("fieldwork-locations.html") replace
