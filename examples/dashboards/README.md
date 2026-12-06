# Explore askdo dashboards

These HTML dashboards open in a browser and work offline. On a GitHub file page, choose **Download raw file**, then open the downloaded HTML. Select a filter or statistic and check how the chart and table change. Each example includes a Stata do-file you can inspect and run.

## Chart a variable or compare group means

Open the dashboard and select `mpg` in the variable explorer. Each bar counts cars in one mileage range. Switch to `price` to plot prices or `make` to see text coverage. With `mpg` selected, set **Group by** to `foreign`. The mean is **19.83 mpg** among the 52 domestic cars and **24.77 mpg** among the 22 foreign cars. Choose **None** to return to counts by mileage range. Both selectors work offline. The explorer covers all 12 variables in Stata's 74-car dataset. The mileage-by-origin panels below it use the same saved layout as the next example. Stata built this page with the installed askdo package. No provider call is needed to rebuild it.

[HTML file](auto-variable-chart.html) · [Stata do-file](auto-variable-chart.do)

## Mean or median mileage by car origin

Which cars get better mileage? Open the dashboard and compare domestic and foreign cars in Stata’s 1978 automobile data. Foreign cars have a mean of **24.77** and a median of **24.5** miles per gallon. Domestic cars have a mean of **19.83** and a median of **19**. Choose mean or median, filter by origin or change the sort order. The chart and table update together. Hover over a bar, focus it with the keyboard, or tap it to read its value. You can rebuild this saved dashboard with askdo installed and no provider key.

[HTML file](mileage-by-origin.html) · [Stata do-file](mileage-by-origin.do)

![Dashboard comparing domestic and foreign car mileage.](previews/mileage-by-origin.png)

## Power interruptions in six regions

How long do firms lose power in a typical month? In this simulated survey, 398 of 420 firms report a duration. Their weighted mean is **12.8 hours**. Select **Monthly power outages (hours)**, filter to a region, then choose **Download summary CSV** to export the rows in view. The overall figure still refers to all reporting firms.

[HTML file](power-interruptions.html) · [Stata do-file](power-interruptions.do)

![Power interruptions dashboard showing monthly means in six regions and 398 firms reporting a duration. Eastern lowlands has the highest regional mean, 17.79 hours.](previews/power-interruptions.png)

## Car mileage and price by origin

Select mileage and click the point for **Foreign**. The calculation panel shows its sum of 545 and denominator of 22. Dividing gives **24.77 miles per gallon** for the foreign cars in Stata’s 1978 automobile dataset. Change the measure to price or choose a reference group to compare means.

[HTML file](fuel-economy.html) · [Stata do-file](fuel-economy.do) · [Screenshot of the calculation panel](previews/fuel-economy-calculation.png)

![Mileage dashboard with 74 cars and a mean of 24.77 miles per gallon for foreign cars and 19.83 for domestic cars.](previews/fuel-economy.png)

## Rebuild the examples

From the repository root, run one of these commands in Stata 19 or later with askdo 0.7.13 or later installed.

```stata
do examples/dashboards/auto-variable-chart.do
do examples/dashboards/mileage-by-origin.do
do examples/dashboards/power-interruptions.do
do examples/dashboards/fuel-economy.do
```

The survey example creates simulated firms. The car examples use Stata’s built-in automobile data. The published HTML files contain the aggregate results.
