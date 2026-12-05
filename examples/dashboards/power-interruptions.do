* Create power-interruptions.html from a simulated survey. All firms and values are invented.
* Requires Stata 19 or later and askdo. Rerunning replaces the example HTML in the current folder.
version 19.0
preserve
clear

* Create 420 firms in six regions. Give each firm an illustrative sampling weight.
set obs 420
generate int firm_id = _n
generate byte region = 1 + (_n > 98) + (_n > 173) + (_n > 255) + (_n > 319) + (_n > 377)
label define region_names 1 "Central" 2 "North coast" 3 "Eastern lowlands" ///
    4 "Western corridor" 5 "Southern plateau" 6 "Lake district"
label values region region_names
label variable region "Region"
generate double weight = 1 + mod(firm_id * 11, 17) / 6

* Leave missing reports out of the mean and the percentage.
generate double outage_hours = round(3 + 1.7 * (7 - region) + 6 * (region == 3) ///
    + 2 * (cos(firm_id * .49) + 1), .01)
replace outage_hours = . if mod(firm_id, 19) == 0
generate byte long_outage = 100 * (outage_hours >= 12) if !missing(outage_hours)

label variable outage_hours "Monthly power outages (hours)"
label variable long_outage "Firms losing at least 12 hours (%)"
char outage_hours[askdo_definition] "Hours of electricity outages in a typical month among firms reporting outage duration."
char outage_hours[askdo_source] "Synthetic enterprise survey, monthly outage question."
char long_outage[askdo_definition] "Percentage of responding firms losing at least 12 hours to electricity outages in a typical month."
char long_outage[askdo_source] "Synthetic enterprise survey, monthly outage question; threshold chosen for this example."

askdo dashboard long_outage outage_hours [pw=weight], by(region) ci ///
    title("Power interruptions across six regions") ///
    source("Synthetic enterprise survey, 420 establishments") ///
    saving("power-interruptions.html") replace

restore
