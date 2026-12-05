* Create fuel-economy.html in the current folder using Stata's automobile data.
* Requires Stata 19 or later and askdo. Rerunning replaces the example HTML.
version 19.0
preserve
sysuse auto, clear

* Give readers a definition and data source in the calculation panel.
char mpg[askdo_definition] "Mean miles per gallon among cars with recorded mileage in the selected group."
char mpg[askdo_source] "Stata 1978 automobile example data."

askdo dashboard mpg price, by(foreign) ci ///
    title("Fuel economy and price by car origin") ///
    source("Stata 1978 automobile data, 74 cars") ///
    saving("fuel-economy.html") replace

restore
