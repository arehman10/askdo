# askdo for Stata

Askdo turns a question typed in Stata into an ordinary do-file you can open in the Do-file Editor, change and share. Use your OpenAI or Claude account to draft code. Use the built-in commands locally to compare regression samples or make interactive dashboards of your data.

[Install](#install) · [Inspect a saved do-file](#see-what-askdo-writes) · [Dashboard gallery](#dashboard-gallery)

## Install

Version **0.6.8** requires Stata 19 or later with Java 17 or later. In the Stata Command window, run

```stata
net install askdo, from("https://raw.githubusercontent.com/arehman10/askdo/main")
which askdo
help askdo
```

To update an existing installation, add `replace` to the installation command. Restart Stata after updating a loaded Java plugin. An offline installation can use the path to the downloaded directory containing `askdo.pkg` in the `from()` option.

## Try an example without an API key

Download the repository using **Code → Download ZIP**, unzip it, and change Stata’s working directory to the folder containing `askdo.pkg`. In a fresh Stata session, run

```stata
do examples/offline.do
```

The [six-observation example](examples/offline.do) fits a regression and checks that the adjusted slope is 2. The [car-price comparison](#check-a-model-change-in-stata) shows what happens when the estimation sample changes.

## See what askdo writes

A [Statalist user](https://www.statalist.org/forums/forum/general-stata-discussion/general/1787852-controlling-group-order-when-using-egen-group) wanted to number groups by frequency. In this worked example, group 1 should be the most common combination of region, sector and size. Alphabetical order breaks ties. You can inspect and rerun the [saved do-file](examples/ranked-groups/answer.do) on the [60-row synthetic dataset](examples/ranked-groups/setup.do) without contacting a model.

```stata
do examples/ranked-groups/setup.do
do examples/ranked-groups/answer.do
do examples/ranked-groups/check.do
tabulate grp_id
```

The archived do-file specifies StataNow 19.5. The North/Retail/Small combination has 14 observations and receives ID 1. The [check](examples/ranked-groups/check.do) verifies the assigned IDs against the example data. The analysis remains readable Stata code after you close askdo.

## Dashboard gallery

Each dashboard is a single HTML file a coauthor can open offline. Select a group, inspect a plotted value and its calculation, or download the summary as a CSV.

| Power interruptions in six regions | Fuel economy by car origin |
|---|---|
| [![Weighted monthly outage hours in a simulated survey of 420 firms.](examples/dashboards/previews/power-interruptions.png)](examples/dashboards/README.md) | [![Average fuel economy by car origin in the 1978 Stata automobile data.](examples/dashboards/previews/fuel-economy.png)](examples/dashboards/README.md) |

- **Power interruptions.** Compare six regions or switch from hours to the percentage of firms losing at least 12 hours. [HTML file](examples/dashboards/power-interruptions.html) · [Stata do-file](examples/dashboards/power-interruptions.do)
- **Fuel economy.** Inspect how 22 foreign cars produce a mean of 24.77 miles per gallon. [HTML file](examples/dashboards/fuel-economy.html) · [Stata do-file](examples/dashboards/fuel-economy.do) · [Calculation panel](examples/dashboards/previews/fuel-economy-calculation.png)

On a GitHub HTML file page, choose **Download raw file** and open the saved file in a browser. The [gallery guide](examples/dashboards/README.md) includes both screenshots and the commands to regenerate each example.

## Check a model change in Stata

Why does the mileage coefficient change when you add a car’s repair record to a price regression? Five cars have missing repair records. `askdo compare` refits the original model on the same 69 cars as the adjusted model, so you can see the contribution of the sample change and the added controls. [Example do-file](examples/compare-price-models.do)

```stata
sysuse auto, clear
askdo compare price mpg, base(weight) add(i.rep78) id(make)
```

This comparison runs locally and prints the Stata commands behind the three estimates.

## Draft a new do-file with your provider

Run `askdo setup` in desktop Stata, choose OpenAI or Claude, and apply your provider key. The following example asks Claude to draft an analysis of Stata’s bundled automobile data and save an editable script. It uses your API account.

```stata
sysuse auto, clear
askdo draft "Compare mean mileage for domestic and foreign cars.", ///
    vars(mpg foreign) provider(claude) saving("compare-mileage.do")
doedit compare-mileage.do
```

Select `provider(openai)` to use OpenAI. Adding `run repair(2)` to a draft request permits askdo to run eligible code and request up to two automatic corrections for supported problems. Askdo can pause and show the saved file when a command needs your decision. For details on the checks, provider requests and privacy settings, type `help askdo`.

Gson 2.13.2 is bundled under the terms in [askdo-gson-license.txt](askdo-gson-license.txt).
