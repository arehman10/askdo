# Explore two askdo dashboards

Stata generated both examples with askdo 0.7.1. Their World Bank–inspired theme uses a navy header and blue highlights. The screenshots come from the saved HTML files linked below.

Each dashboard is a single HTML file. On its GitHub file page, choose **Download raw file** and open the saved file in a browser. The charts, filters and calculation panels work offline. To change the analysis, open the matching Stata do-file.

## Power interruptions in six regions

How long do firms lose power in a typical month? In this simulated survey, 398 of 420 firms report a duration. Their weighted mean is **12.8 hours**. Select **Monthly power outages (hours)**, filter to a region, then choose **Download summary CSV** to export the rows in view. The overall figure still refers to all reporting firms.

[HTML file](power-interruptions.html) · [Stata do-file](power-interruptions.do)

![Power interruptions dashboard showing monthly means in six regions and 398 firms reporting a duration. Eastern lowlands has the highest regional mean, 17.79 hours.](previews/power-interruptions.png)

## Car mileage and price by origin

Select mileage and click the point for **Foreign**. The calculation panel shows its sum of 545 and denominator of 22. Dividing gives **24.77 miles per gallon** for the foreign cars in Stata’s 1978 automobile dataset. Change the measure to price or choose a reference group to compare means.

[HTML file](fuel-economy.html) · [Stata do-file](fuel-economy.do) · [Screenshot of the calculation panel](previews/fuel-economy-calculation.png)

![Mileage dashboard with 74 cars and a mean of 24.77 miles per gallon for foreign cars and 19.83 for domestic cars.](previews/fuel-economy.png)

## Rebuild the examples

From the repository root, run either command in Stata 19 or later with askdo installed.

```stata
do examples/dashboards/power-interruptions.do
do examples/dashboards/fuel-economy.do
```

Each do-file writes its HTML to Stata’s current working directory, replaces that example’s output on reruns, and restores the data you had in memory. The survey do-file creates its own synthetic observations. The car example uses `sysuse auto`. The distributed pages contain aggregate results. Generation and viewing use no provider key.

The included HTML files were generated with askdo 0.6.8.
