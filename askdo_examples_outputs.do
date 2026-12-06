* askdo output examples. Each help link runs one recipe in its own folder.
version 19
args example
if inlist("`example'", "map_local", "map_street", "map_hybrid") {
    local layer = subinstr("`example'", "map_", "", 1)
    if "`layer'" == "local" local layer embedded
    quietly findfile askdo_gps_example.do
    do `"`r(fn)'"' `layer'
    exit
}
sysuse auto, clear

if "`example'" == "dashboard_groups" {
    char mpg[askdo_definition] "Miles a car travels per US gallon of fuel"
    char mpg[askdo_source] "Stata's 1978 automobile data"
    askdo dashboard mpg price if mpg < 40 in 1/70, by(foreign) ///
        saving("mileage-by-origin.html") title("Mileage and price by origin") ///
        source("Stata's 1978 automobile data") mincell(5) ci level(90) replace
    display as text "Open the HTML file and click a mean to see its calculation."
    exit
}
if "`example'" == "dashboard_coverage" {
    askdo dashboard rep78 mpg, saving("coverage.htm")
    display as text "Switch between observed and missing values for each measure."
    exit
}
if "`example'" == "dashboard_weights" {
    * Invent weights for the example. The original car data have no sampling weights.
    generate double example_weight = 1 + mod(_n, 4)
    askdo dashboard mpg [aw=example_weight], by(foreign) ci saving("analytic.html")
    askdo dashboard mpg [pw=example_weight], by(foreign) ci saving("probability.html")
    exit
}

if "`example'" == "custom_live" {
    * Create a first, local version in the example folder. The new page will replace it.
    askdo dashboard mpg, by(foreign) saving("dashboard.html")
    askdo "Build a dashboard of mileage by car origin.", ///
        vars(mpg foreign) provider(openai) run repair(1) replace
    display as text "Checked dashboard: " as result `"`r(dashboard)'"'
    exit
}
if "`example'" == "custom_all" {
    askdo "Build a dashboard of this dataset.", vars(_all) run
    display as text "Select mpg for its distribution. Set Group by to foreign to compare mean mileage."
    display as text "Domestic cars average 19.83 mpg (52 cars), and foreign cars average 24.77 mpg (22 cars)."
    display as text "Choose None to return to mileage ranges."
    display as text "Select make to see coverage for a text field."
    display as result `"`r(dashboard)'"'
    exit
}
if "`example'" == "custom_draft" {
    askdo draft "Make a dashboard comparing mileage by car origin.", ///
        vars(mpg foreign) provider(claude) run repair(2) ///
        saving("make-dashboard.do") replace
    display as text "Checked dashboard: " as result `"`r(dashboard)'"'
    display as text "With the same variables loaded, run do make-dashboard.do to rebuild the page locally."
    exit
}
if "`example'" == "custom_preview" {
    askdo draft "Build a dashboard of mileage by car origin.", vars(mpg foreign) ///
        privacy(strict) repair(0) saving("preview-dashboard.do")
    display as text "Open preview-dashboard.do to inspect the code before running it."
    exit
}

if "`example'" == "graph_means" {
    tempname figure
    askdo graph mpg if mpg < 40 in 1/70, type(dot) by(foreign) level(90) ///
        title("Average mileage by car origin") xtitle("Miles per gallon") ///
        note("Points show means. Lines give 90% confidence intervals.") ///
        name(`figure') saving("mileage-dot.png") replace
    exit
}
if "`example'" == "graph_bar" {
    tempname figure
    askdo graph mpg, type(bar) by(foreign) noci notitle ///
        xtitle("Miles per gallon") name(`figure') saving("mileage-bar.gph")
    exit
}
if "`example'" == "graph_scatter" {
    tempname figure
    askdo graph price weight, type(scatter) title("Car price and weight") ///
        xtitle("Weight in pounds") name(`figure') saving("price-weight.pdf")
    exit
}
if "`example'" == "graph_weights" {
    tempname figure
    generate int example_weight = 1 + mod(_n, 4)
    * These invented weights illustrate the syntax for each weight type.
    foreach weight in aw fw pw {
        askdo graph mpg [`weight'=example_weight], by(foreign) ///
            name(`figure') saving("mileage-`weight'.png") replace
    }
    svyset _n [pw=example_weight], strata(foreign)
    askdo graph mpg if mpg >= 18, svy level(90) name(`figure') ///
        saving("mileage-survey.png") replace
    exit
}

if "`example'" == "brief_grouped" {
    askdo report mpg price if mpg < 40 in 1/70 using "car-summary.docx", ///
        by(foreign) level(90) title("Car mileage and price") format(%9.1f) ///
        note("Means and 90% confidence intervals for the selected cars.") replace
    exit
}
if "`example'" == "brief_weights" {
    generate int example_weight = 1 + mod(_n, 4)
    foreach weight in aw fw pw {
        askdo report mpg using "brief-`weight'.docx" [`weight'=example_weight], ///
            by(foreign) note("Weights are invented for this demonstration.")
    }
    svyset _n [pw=example_weight], strata(foreign)
    askdo report mpg if mpg >= 18 using "brief-survey.docx", svy level(90) ///
        note("Demonstration survey design, with car origin as the stratum.")
    exit
}

if "`example'" == "table_current" {
    regress price mpg weight
    askdo table using "price-model.xlsx", keep(mpg weight) format(%12.4f) ///
        title("Price, mileage and weight") note("The outcome is price in dollars.") replace
    exit
}
if "`example'" == "table_models" {
    tempname base adjusted
    quietly regress price mpg
    estimates store `base'
    quietly regress price mpg weight, vce(robust)
    estimates store `adjusted'
    foreach format in docx html tex {
        askdo table `base' `adjusted' using "price-models.`format'", ///
            keep(mpg weight) title("Two models of car price")
    }
    exit
}

if inlist("`example'", "book_start", "book_indicators", "book_weights", ///
    "book_graphs", "book_rows", "book_models", "book_export") {
    * The report book is shared across frames. Protect any report the reader has open.
    javacall askdo.ReportBook status, jars(askdo.jar)
    if "`book_active'" == "1" {
        display as error "Save and close your open askdo report before trying this example."
        exit 110
    }
    * Clean up our own book even if a file cannot be written.
    capture noisily {
        if "`example'" == "book_start" {
            askdo report begin, title("Practice outline")
            askdo report begin, title("The 1978 car market") subtitle("Mileage and price") ///
                author("Stata example") replace
            askdo report section, title("Fuel economy") text("The data cover 74 cars.")
            askdo report text, body("Mileage is measured in miles per US gallon.")
        }
        else {
            askdo report begin, title("The 1978 car market")
        }
        if "`example'" == "book_indicators" {
            char mpg[askdo_definition] "Miles traveled per US gallon"
            char mpg[askdo_source] "Stata's 1978 automobile data"
            askdo report kpi mpg if foreign == 1 in 1/74, label("Mean foreign-car mileage") ///
                format(%5.1f) level(90) note("Click the figure to inspect the calculation.")
            askdo report kpi, label("Fuel economy target") value(25) format(%5.1f) ///
                note("Illustrative target in miles per gallon.")
            askdo report kpi, label("Model year") value("1978 cars")
        }
        if "`example'" == "book_weights" {
            generate int example_weight = 1 + mod(_n, 4)
            foreach weight in aw fw pw {
                askdo report kpi mpg [`weight'=example_weight], ///
                    label("Mileage with `weight'") note("Weights are invented for illustration.")
            }
            svyset _n [pw=example_weight], strata(foreign)
            askdo report kpi mpg if mpg >= 18, svy level(90) label("Survey mean mileage")
        }
        if "`example'" == "book_graphs" {
            tempname figure
            askdo graph mpg, by(foreign) name(`figure')
            askdo report graph, name(`figure') title("Mileage by origin") ///
                note("Points mark the means and lines mark the confidence intervals.") ///
                alt("Two points compare mean domestic and foreign car mileage.")
            graph box price, over(foreign) name(`figure', replace)
            askdo report graph, title("Price distributions") alt("Boxplots of prices by origin.")
        }
        if "`example'" == "book_rows" {
            askdo report table make foreign mpg if mpg >= 18 in 1/70, rows(8) ///
                title("Eight selected cars") note("The origin column uses value labels.")
            askdo report table foreign mpg in 1/5, format(%6.1f) title("Origin codes and mileage")
            quietly correlate price mpg weight
            tempname correlations
            matrix `correlations' = r(C)
            askdo report table, matrix(`correlations') format(%6.2f) title("Correlations") ///
                note("Rows and columns identify the measures.")
        }
        if "`example'" == "book_models" {
            tempname base adjusted
            quietly regress price mpg
            estimates store `base'
            askdo report table, estimates(.) keep(mpg) title("Price and mileage")
            quietly regress price mpg weight
            estimates store `adjusted'
            askdo report table, estimates(`base' `adjusted') keep(mpg weight) ///
                title("Two price models") note("The second model adjusts for weight.")
        }
        if "`example'" == "book_export" {
            askdo report kpi mpg, label("Average mileage")
            foreach format in html htm docx pdf {
                askdo report save using "car-report.`format'", replace
            }
            askdo report text, body("This paragraph was added after the first export.")
            askdo report save using "revised.html"
        }
        else {
            askdo report save using "car-report.html"
        }
    }
    local rc = _rc
    askdo report cancel
    exit `rc'
}

display as error "Choose an output example from help askdo."
exit 198
