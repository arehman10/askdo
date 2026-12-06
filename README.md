# askdo for Stata

Askdo turns a question typed in Stata into a do-file you can read, change and run again. Ask it to compare two groups, for example, and you can open the saved file to see which observations counted, change the grouping variable, or send the calculation to a coauthor. You can use OpenAI or Claude to write the code. Askdo’s built-in commands can also make dashboards, export tables and reports, or check a model change entirely in Stata.

[Install](#install) · [Use a file of instructions](#turn-a-file-of-instructions-into-a-do-file) · [See a real do-file](#see-what-askdo-writes) · [Draft and revise](#draft-and-revise-a-do-file) · [Dashboard gallery](#dashboard-gallery) · [Map GPS locations](#map-gps-locations) · [Research workflows](#research-workflows) · [Privacy](#choose-what-the-provider-sees)

## Install

Version **0.8.2** requires Stata 19 or later with Java 17 or later. File preparation and dashboard calculations run without a Python installation. In the Stata Command window, run

```stata
net install askdo, from("https://raw.githubusercontent.com/arehman10/askdo/main")
which askdo
help askdo
```

To update an existing installation, restart Stata and run the following commands before using askdo. On Windows, a session that has already loaded askdo can keep its Java file locked and the update can stop with `r(602)`.

```stata
net install askdo, from("https://raw.githubusercontent.com/arehman10/askdo/main") replace
which askdo
```

Upgrading from 0.7.7 with `replace` can leave the old `askdo_attachment.py` file on disk. Askdo 0.7.8 no longer uses it. To remove it during the upgrade, restart Stata, run `ado uninstall askdo`, then run the installation command above.

`which askdo` shows the file Stata will use. For this release, its version line starts with `*! askdo 0.8.2`. For an offline install, download and unzip the repository and use the path to the folder containing `askdo.pkg` in `from()`.

**Before your first OpenAI request.** Starting in 0.7.7, each new Stata session asks OpenAI to store responses by default. To turn that off for the session, run `askdo setup openai, store(off)` before sending your question or file. Use `askdo setup openai, store(on)` to turn it back on. Both commands work offline and keep your current provider and credentials. [Privacy and retention](#choose-what-the-provider-sees)

In desktop Stata, open `help askdo`, choose a topic, and click a worked example to try its commands. The examples say which ones run locally and which use a provider.

## Plan and verify a Stata run

Use these offline commands for reviewed do-files, without a provider key.


1. Draft with `askdo draft "…", saving("analysis.do")` if wanted, or use any existing Stata do-file. Review the specific code yourself. Include any nested do-files as declared inputs and list dynamically used ado dependencies in `requires()`; automatic discovery is not exhaustive.
2. Put the do-file and the approved inputs in the project folder. Predeclare independent expected numbers and absolute tolerances in `expected.csv` with header `metric,expected,abs_tol`. Your script should write a CSV with header `metric,actual`.
3. In that folder:

       askdo bundle plan using analysis.do, saving(plan.json) kind(synthetic) ///
           inputs(input.dta) outputs(audit.csv table.csv) checks(expected.csv) audit(audit.csv) ///
           goal("Table 1") design("Eligible sample and declared weight") settings("Seed 42")

       * Only after reviewing and approving the code and relevant inputs:
       do analysis.do
       askdo bundle record using plan.json, saving(receipt.json)
       askdo bundle verify using receipt.json, plan(plan.json)

Use `inputs()` and `outputs()` as lists, quoting each filename only if it contains spaces. Select new filenames for the plan, receipt and outputs. Plans and receipts live together. This feature never runs your code itself. A receipt reporting `checks_passed` says the declared audit matched and fingerprints were recorded. It is not proof a particular process ran, that a design is valid, that all outputs were inspected, or that the code had no unlisted side effects. Keep files and fingerprints within the approved project. A failed check or absent output is returned as a status, so do-files should assert that `r(status)` is what they need. Use the existing `askdo bundle` and approved replay process for its separate purpose.

### What the receipt establishes

A plan binds the do-file, selected inputs and check file by exact bytes, plus the Stata release and detected/declared ado versions. A receipt stores the declared results, observed audit and output fingerprints. Verification is read-only and reports stale when the current evidence no longer matches. It does not rewrite past receipts. Input kind (synthetic, approved, unavailable) is separate from check status. An approved label is the operator’s declaration, not approval conferred by the tool. See `help askdo##run_receipt` for syntax.

### Verify the exact sample and final report

In addition to the numeric audit, prepare independent references before the run and
add the outputs and options below to the plan:

    outputs(audit.csv sample.csv report.html observed_args.txt) ///
    benchmarks(sample.csv expected_sample.csv report.html expected_report.html) ///
    invocation(observed_args.txt expected_args.txt)

Have the reviewed do-file write sorted stable sample IDs to sample.csv, write the
final report to report.html, and log its received positional arguments to
observed_args.txt in a stable format. Do not record secrets in those arguments.
Exact comparisons match the entire deterministic file byte for byte; they don't
interpret arbitrary report formats or ignore timestamps. The arguments reflect
what the script reports, not independent proof of execution. Anything listed
only in outputs() and not checked through these options or audit() is labeled
fingerprint_only. It can become stale, but the receipt makes no claim about
its content. Generate a new plan and receipt rather than reusing private
0.8.1-dev JSON.

### Use a local key file

If your work laptop already has an approved provider key in a private file, you can use it without changing an environment variable. The file should contain only the key, on one line of plain UTF-8 text. Set up the provider you want in Stata.

```stata
askdo setup openai, keyfile("C:/private/openai.key")
askdo setup openai, status
```

On a Mac, for example, use `askdo setup claude, keyfile("~/private/claude.key")`. Importing the key selects that provider for this Stata session and makes no network request. You can also put `provider(claude) keyfile("...")` on a new draft, a typed question or AI text enrichment. For that request, an explicit file takes precedence over other credential sources. An unreadable or invalid file stops the request. Store the file outside shared folders and source control. A managed laptop still needs approved Stata packages, provider access and permission to share the selected material.

**Remember a private key file on Windows.** In askdo 0.7.10, `perm` remembers the full path to a key file. Keep the file in a private, stable folder. Run the command for the provider you use, or run each once if you use both. These examples assume the files are in Stata's current folder. You can also give a full path.

**OpenAI**

```stata
askdo setup openai, keyfile("openai.key") perm
```

**Claude (Anthropic)**

```stata
askdo setup claude, keyfile("claude.key") perm
```

Setup runs locally. The saved setting contains the absolute path only. You can start Stata in a different folder and askdo will read the original file when it needs the key. You do not need PowerShell or a `profile.do` entry for this setup. Without `perm`, an import lasts for the current Stata session. If a previous setup line in your personal `profile.do` imports a key at startup, it supplies a session key. Remove that line when switching to the remembered file.

After restarting Stata, run `askdo setup, status`. A provider with a remembered file shows `keyfile`. Askdo first uses a key imported or entered for the current session, then the remembered file, then the provider's environment variable, and finally a previously saved encrypted key. **If the remembered file is missing or unreadable, askdo stops.** Restore it or run the setup command again with its new path.

To forget one provider's setting and clear keys managed by askdo for that provider, run `askdo setup openai, forget` or `askdo setup claude, forget`. The original key file stays on disk. The Windows setup dialog still lets you save an encrypted copy of a key you enter there. That option shows as `saved` when it supplies the key.

### Check a provider connection

Askdo automatically uses Windows’ trusted root certificates when available. An explicit Java trust-store configuration, including a `lib/security/jssecacerts` file in the Java installation, takes precedence. Askdo uses Java’s settings on other operating systems and if it cannot initialize the Windows store. This applies to its connections to OpenAI and Claude.

```stata
askdo setup, status
display "`r(trust_mode)' / `r(trust)'"
```

Status works offline. For example, `auto / windows` means that automatic selection chose Windows certificates. To test access to the model list with your configured key, run `askdo setup openai, test` or `askdo setup claude, test`. If the certificate check fails, askdo reports the error without retrying the request with a different store.

If your IT team asks you to select a specific store for this session, run `askdo setup, trust(java)` or, on Windows, `askdo setup, trust(windows)`. An explicit Java trust-store setting prevents a switch to Windows. Use `askdo setup, trust(auto)` to return to automatic selection. Each new Stata session starts in `auto`.

## Turn a file of instructions into a do-file

Suppose a worksheet asks for mileage by car origin. Open the relevant data in Stata, select the worksheet and give the provider the variable names it can use. To focus on one question, add a short request before `using`.

```stata
sysuse auto, clear
askdo draft using "worksheet.pdf", vars(mpg foreign) ///
    provider(openai) model("gpt-6-luna") saving("worksheet.do")
askdo draft "Answer question 2 only" using "worksheet.docx", vars(mpg foreign) ///
    provider(claude) model("claude-sonnet-5-5") saving("question2.do")
```

| Give askdo | What GPT or Claude receives | What your computer needs |
|---|---|---|
| PDF, including a scanned page | The full PDF, with its pages, figures and instructions | Stata with Java |
| PNG, JPEG or WebP | The original picture | Stata with Java |
| Plain text, Markdown, Stata code, logs, CSV, TSV or JSON | File contents as text, including any values written there | Stata with Java |
| Word, RTF, OpenDocument or a slide deck | A locally rendered PDF, preserving page layout and embedded figures | LibreOffice, or Microsoft Word/PowerPoint on Windows. Exporting to PDF yourself also works. |
| Saved audio, including WAV, MP3 or M4A | Locally recognized speech or the text you supply with `transcript("narration.txt")` | A mono, 16 kHz, 16-bit PCM WAV with a supplied transcript uses Java alone. Install FFmpeg for compressed audio or a WAV that needs conversion. |
| Saved video, including MP4, MOV or WebM | Speech as text, when present, and up to 16 time-labeled still frames spaced through the clip | FFmpeg for frame extraction. A supplied transcript can replace speech recognition. |

Open `help askdo##filedraft` for clickable examples using a generated PDF or a chart. To try recorded instructions, download the repository and run [the audio example](examples/file-input/audio.do) from its root. It uses a short synthesized voice recording and its checked transcript.

**Local setup for recordings.** Put FFmpeg on your PATH or set `ASKDO_FFMPEG` to its executable before starting Stata. Windows can use an installed desktop speech recognizer. On macOS or Linux, configure `whisper-cli` with a compatible local model, point `ASKDO_WHISPER_MODEL` to that model before launching Stata, or supply your own UTF-8 transcript. Mac installations of LibreOffice in Applications and Homebrew programs in `/opt/homebrew/bin` or `/usr/local/bin` are recognized. Clips can be up to 60 minutes. A brief instruction between sampled frames can be missed. A screenshot helps when a precise moment matters.

**Before sending.** Both providers receive the same kind of material. Selecting a file includes the content visible in it, including names, figures and any embedded data. Under `privacy(strict)`, you must explicitly add `allowfile` to share it. Askdo keeps the prepared material with the current draft for revision and repair. It sends the attachment to the provider you selected. Data files mentioned by the worksheet stay on your computer. Check variable names and paths in the saved code before running it. Choose a smaller file if the prepared material exceeds 16 MiB or 120,000 text characters.

<a id="label-a-survey-solutions-export"></a>

### Label variables and assign value labels

Give askdo a blank questionnaire and select the variables in your Stata dataset. It drafts a do-file that describes each variable and assigns the questionnaire’s answer labels to its numeric codes. For example, `has_internet` can be labeled “Household has internet access at home,” with `1` displayed as “Yes” and `2` as “No.” Review the do-file before running it. Type `help askdo##susolabels` for a runnable example.

### Try it without an API key

Choose **Code → Download ZIP** and unzip the repository. In a fresh Stata session, change the working directory to the folder containing `askdo.pkg` and run

```stata
do examples/offline.do
```

The [six-observation example](examples/offline.do) fits a regression and checks that the adjusted slope is 2.

## See what askdo writes

A [Statalist user](https://www.statalist.org/forums/forum/general-stata-discussion/general/1787852-controlling-group-order-when-using-egen-group) wanted to number groups from most to least frequent. In this example, group 1 is the most common combination of region, sector and size. Alphabetical order breaks ties. Run the [saved do-file](examples/ranked-groups/answer.do) on the [60-row synthetic dataset](examples/ranked-groups/setup.do) and compare it with the [independent check](examples/ranked-groups/check.do).

```stata
do examples/ranked-groups/setup.do
do examples/ranked-groups/answer.do
do examples/ranked-groups/check.do
tabulate grp_id
```

North/Retail/Small occurs 14 times and receives ID 1. Open `answer.do` to see where the observations are counted and the ties broken. The saved file specifies StataNow 19.5 and runs without a provider account.

## Work with text variables

Use `askdo clean` to tidy a copy of a string variable locally. Use `translate` for another language or `classify` for a coding scheme. The latter two send selected text to the AI provider. Each command writes a new variable so you can compare the result with the original.

```stata
clear
input str55 activity str45 greeting
"  Growing   wheat  "         "Buenos días"
"Making wooden chairs"        "Muchas gracias"
end
askdo clean activity, generate(tidy) case(lower)
askdo translate greeting, generate(english) from(Spanish) to(English)
askdo classify tidy, scheme(isic4) generate(isic) reason(why) review(check)
list activity tidy isic why check english, noobs
```

For a spelling correction, use `enrich` with a specific instruction. This sends the selected text to the provider. Compare the new variable with the original before accepting edits.

```stata
askdo enrich activity, generate(corrected) ///
    instruction("Correct obvious spelling errors. Preserve meaning, numbers and negation.")
list activity corrected, noobs
```

ISIC Rev. 4 gives four-digit class codes as text, including any initial zero. An activity description that lacks the necessary detail can return `Review`. For innovation responses, `scheme(oslo)` and `scheme(oslo2005)` use the 2005 product, process, marketing and organizational categories. `scheme(oslo2018)` uses product and business process. One answer can receive more than one type. The optional review flag is 1 for records needing attention and 0 for accepted results. Read flagged descriptions alongside the original text and reason. [UN ISIC Rev. 4](https://unstats.un.org/unsd/classifications/Family/Detail/27) · [OECD/Eurostat Oslo Manual, 2005](https://www.oecd.org/en/publications/oslo-manual_9789264013100-en.html) · [OECD/Eurostat Oslo Manual, 2018](https://www.oecd.org/en/publications/2018/10/oslo-manual-2018_g1g9373b/full-report/component-9.html)

**Look up a public business record.** With one firm per row, use the company name and, when available, its business address to distinguish firms with similar names. For example, with string variables named `firm` and `address`, run

```stata
askdo lookup firm, address(address) fields(website phone google) generate(web) allowtext
list firm web_match web_website web_website_status web_website_source, noobs
```

The selected provider uses web search. `allowtext` authorizes sending the selected names and addresses. Provider and web-search charges can apply. Each distinct name/address pair is looked up for all requested fields. Choose from `website`, `phone`, `email`, `owner`, `reviews` and `google`. Askdo saves a match status with its source and evidence, the UTC lookup date and a value, status, source and evidence for each requested field. A status of `found` means the cited source reports that field. Directories can disagree about contact details or show different review counts. A cited owner is a lead marked `needs_review`. Confirm ownership against a current company disclosure or official registry before using it. The Google field holds a cited place link when available or a marked Google Maps search link. The reviews field looks for an aggregate published by a named non-Google source. If the provider stops partway, the attempted search is marked `search_unavailable`. Later businesses are marked `not_run`. To retry those rows without repeating completed searches, use a new output prefix.

```stata
askdo lookup firm if inlist(web_match,"not_run","search_unavailable"), ///
    address(address) fields(website phone google) generate(retry) allowtext
```

To view Google's own ratings and reviews, create a review viewer.

```stata
askdo reviews firm, address(address) saving("reviews.html")
```

Stata creates the HTML locally using the chosen names and addresses. The viewer gives each entry a key-free Google Maps search link. For Google's live display inside the page, host it on an approved HTTPS site or authorized localhost, enter a browser-restricted Google Maps key and start a search for one business. Confirm the matching name and address before opening the place details. Google can display its rating, review count and available reviews. This option requires a Google Cloud billing project with Places UI Kit and Maps JavaScript API enabled. The generated page holds the supplied names and addresses. Ratings and reviews stay in Google's widget and are never written to the Stata dataset or saved by askdo. [Google Maps setup](https://developers.google.com/maps/documentation/javascript/places-ui-kit/get-started) · [Google place details](https://developers.google.com/maps/documentation/javascript/places-ui-kit/place-details)

## Ask for three findings from real data

With Stata's example automobile data, ask a live question about the 74 cars.

```stata
sysuse auto, clear
askdo "Give me three facts comparing domestic and foreign cars on mileage, price and weight. Give each group's mean and number of cars, with units.", ///
    vars(foreign mpg price weight) privacy(standard)
```

Askdo can read the category labels and calculate an unweighted mean and a nonmissing count for each group. In this sample the 52 domestic cars averaged about **19.8 mpg** and the 22 foreign cars about **24.8 mpg**. To check the original figures for all three measures in Stata, run

```stata
tabstat mpg price weight, by(foreign) statistics(n mean) columns(statistics)
```

The live comparison uses a numeric grouping field with 2–20 observed categories that have distinct text labels defined in Stata. The remaining fields must be numeric. Under standard privacy, askdo can send the category labels and eligible counts and means to your chosen provider. It rounds numerical results to three significant digits and withholds comparisons that could reveal cells below five, including by subtraction. Strict privacy keeps the numbers local. For a weighted estimate or a complex survey, request an analysis that uses the appropriate weights and design.

## Draft and revise a do-file

Tell askdo what to produce, which variables to use, and what should count. A request might read, “For each region, report the percentage of households with internet access. Divide the number answering Yes by the number answering Yes or No. Exclude missing answers and show the denominator beside each percentage.”

Askdo sends the same task and output requirements to GPT and Claude. When you attach a file, the source material comes first and your request follows it. A code review asks for findings tied to the draft. A repair of a single failed Stata statement asks for one correction. [OpenAI prompting guide](https://developers.openai.com/api/docs/guides/prompt-engineering) · [Anthropic prompting guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)

Type `askdo setup` in desktop Stata, choose OpenAI or Claude, and apply your API key. Generation, model reviews and requested corrections use your provider account and can incur charges. With Stata’s example automobile data, try these lines in a do-file in a writable folder.

```stata
sysuse auto, clear
askdo draft "Compare mean mileage for domestic and foreign cars.", ///
    vars(mpg foreign) provider(claude)
askdo draft "Also show how many cars contribute to each mean.", ///
    revise vars(mpg foreign)
askdo draft, saving("compare-mileage.do")
doedit compare-mileage.do
```

The first request shows the proposed code. The second asks the same provider to revise it. Saving the current draft takes no further model call. To start with OpenAI, use `provider(openai)` on the first request. You can then edit the saved file and run it with `do compare-mileage.do`.

**Let askdo check and correct a draft.** To run the current draft with checks and save the resulting code in a second file, use

```stata
askdo draft, run repair(2) saving("compare-mileage-checked.do")
```

With repairs enabled under standard or open privacy, askdo checks the code locally, can try eligible commands on a temporary copy of the data, and asks the same provider to review the code against your request. For supported problems it can request up to two corrections. Use `repair(0)` to skip the additional provider review and corrections. For a group mean, check both the mean and the number of contributing observations in the result.

An automatically run draft can check whether it has enough data. After counting the eligible observations, for example, `if r(N) == 0 exit 2000` stops the do-file with Stata’s “no observations” code when the count is zero. A positive count lets the analysis continue. Askdo pauses for review before running a new draft that contains a standalone `exit`, closes Stata or saves over a dataset.

**Ask a follow-up or use your voice.** For a quick question in the same data, try `askdo "What is the average mileage?", vars(mpg)`, then `askdo "Draw a histogram of mileage.", followup`. Type `askdo, run` to execute proposed commands waiting for approval. In desktop Stata, `askdo listen, vars(mpg)` lets you dictate and edit a question before sending it. Windows can transcribe with an installed speech recognizer. Choosing OpenAI transcription sends the audio to OpenAI and requires an audio-enabled key.

## Dashboard gallery

Each dashboard is a single HTML file a coauthor can open offline. Select a group, inspect the calculation behind a plotted mean, or download a summary as a CSV. The gallery uses a World Bank–inspired design with a navy header, blue highlights and white chart panels.

| Power interruptions in six regions | Fuel economy by car origin |
|---|---|
| [![Weighted monthly outage hours in a simulated survey of 420 firms.](examples/dashboards/previews/power-interruptions.png)](examples/dashboards/README.md) | [![Average fuel economy by car origin in the 1978 Stata automobile data.](examples/dashboards/previews/fuel-economy.png)](examples/dashboards/README.md) |

- **Power interruptions.** Compare six regions or switch from monthly hours to the percentage of firms losing at least 12 hours. [HTML file](examples/dashboards/power-interruptions.html) · [Stata do-file](examples/dashboards/power-interruptions.do)
- **Fuel economy.** See how 22 foreign cars give a mean of 24.77 miles per gallon. [HTML file](examples/dashboards/fuel-economy.html) · [Stata do-file](examples/dashboards/fuel-economy.do) · [Calculation panel](examples/dashboards/previews/fuel-economy-calculation.png)
- **Mean or median mileage.** Choose a statistic, filter by origin or change the sort order to update the chart and table together. Hover over a bar, focus it with the keyboard or tap it to inspect a value. Rebuild the page from the saved do-file without a provider key. [HTML file](examples/dashboards/mileage-by-origin.html) · [Stata do-file](examples/dashboards/mileage-by-origin.do)

On a GitHub HTML file page, choose **Download raw file** and open the saved file in a browser. To build a dashboard from Stata, use the following command. [Gallery guide](examples/dashboards/README.md)

```stata
sysuse auto, clear
askdo dashboard mpg price, by(foreign) ci saving("cars.html")
```

You can also describe a custom dashboard in a live question or draft. The provider specifies the summaries and designs the interactive view. Askdo calculates the summaries locally in Java and checks the page and its controls in Chrome, Edge or Chromium. The built-in gallery command above works offline. Its tables show group names on the left and center numbers under their headings. If the group has Stata value labels, readers see those names.

**Explore every variable in a dashboard.** Load Stata’s example car data and type

```stata
sysuse auto, clear
askdo "Build a dashboard of this dataset.", vars(_all) run
```

The AI chooses the charts. A separate variable explorer includes every field allowed by your privacy settings, even if none of the charts uses it. Select `mpg` to see how many cars fall in each mileage range, then select `price` to switch the chart to dollars. Switching variables works offline. Askdo combines small groups of cars with neighboring ranges when needed to protect counts. For a text field such as `make`, the explorer shows coverage. A numeric field with no data or too few observations has no chart. Askdo also withholds the chart when its bars could reveal a suppressed count, for example when only one value is missing and the minimum cell size is two. Askdo calculates the explorer locally using all observations and no weights. It shows available and missing counts for text and numeric fields, and a mean for numeric fields when available. Individual text values stay out of the explorer. Small cells are suppressed. To give the AI a narrower choice of fields, use a list such as `vars(mpg foreign)`.

**Compare groups in the explorer.** With `mpg` selected, choose `foreign` under **Group by**. Domestic cars average **19.83 mpg** (52 cars) and foreign cars average **24.77 mpg** (22 cars). The bars now show unweighted means. Each category also shows its number of nonmissing mileage values. Choose **None** to return to the frequency distribution. You can change either selector offline.

The grouping menu lists eligible numeric fields with 2–20 distinct nonmissing codes that have Stata value labels or are integers. It displays value labels when available and can display a missing grouping category when disclosure rules permit. For a meaningful text category such as a region, run `encode region, generate(region_group)` before building the page. Its category labels will appear in the HTML. Individual text records stay out of the explorer. If any cell or its complement would disclose a small count, askdo withholds the whole comparison.

An existing HTML file keeps the display it was built with. After updating askdo, run the saved all-variable dashboard do-file again to rebuild the HTML locally. If you only kept the HTML, repeat the original dashboard request. [Download the car dashboard](examples/dashboards/auto-variable-chart.html) · [Rebuild the example in Stata](examples/dashboards/auto-variable-chart.do)

The plan supports counts, missing values, means, medians, sums, minima, maxima and percentages for 0/1 indicators. It can compare categories of one variable and use a positive weight for means, sums and percentages. Request the median without a weight. With askdo installed, run a dashboard do-file saved by 0.7.8 on updated data to rebuild the page without another provider request. If an older do-file contains a Python block, draft the dashboard again with this version to get a Java-based replay.

If the custom dashboard stops because the browser could not start, check that Chrome, Edge or Chromium opens locally. Keep the same data and pending dashboard in Stata. After a live question, retry with `askdo, run repair(0)`. After an `askdo draft` request, use `askdo draft, run repair(0)`. Both commands reuse the pending dashboard without another model request. If startup keeps failing, ask IT whether your browser permits headless use and local debugging.

## Map GPS locations

When a survey dataset has a latitude and a longitude, you can inspect its locations before analysis. With the relevant data in memory, name the latitude first, followed by the longitude. Supply decimal degrees.

```stata
askdo map latitude longitude, by(region) label(site) ///
    title("Field sites by region") saving("field-sites.html")
```

The map runs locally and uses no AI credit. The saved HTML contains the coordinates and any group or label you selected. A recipient of that file can read them. Keep individual locations private when sharing would identify a respondent.

For your own region, use `background("basemap.jpg")`, `bounds(south west north east)` and `credit("Source of the image")` on the same command. Replace the four compass words with the image edges in decimal degrees. Askdo embeds that image inside the HTML. The image covers only its stated extent. With no image or online basemap selected, a custom map shows its points on a coordinate grid. The two gallery examples below include their own regional images.

**Ridgecrest, California.** This map places 30 USGS earthquakes on a geographic background embedded in the HTML. It covers the July 4–10, 2019 sequence inside the example’s study area, including the magnitude 7.1 earthquake. Click any event to see its magnitude, UTC time and catalog ID.

[![First view of the offline Ridgecrest map, with earthquake locations over regional aerial imagery.](examples/maps/ridgecrest.png)](examples/maps/README.md)

[Download the askdo HTML map](https://raw.githubusercontent.com/arehman10/askdo/main/examples/maps/ridgecrest.html) · [Explore the points in GitHub’s GeoJSON viewer](examples/maps/ridgecrest.geojson) · [Stata do-file](examples/maps/ridgecrest.do) · [USGS data](examples/maps/ridgecrest-usgs.csv) · [Selection rules and source](examples/maps/README.md)

Save the HTML link as `ridgecrest.html` and open the saved file in your browser. Its points and local background work offline.

**Fieldwork in Washington, DC.** The visit locations are invented. Their geographic background is embedded in the file, so landmarks remain visible when you open it offline.

[![Fieldwork locations in the generated interactive Leaflet map.](examples/maps/fieldwork-locations.png)](examples/maps/fieldwork-locations.html)

Save the [fieldwork HTML file](https://raw.githubusercontent.com/arehman10/askdo/main/examples/maps/fieldwork-locations.html) to your computer and open it in a browser. Click a visit to see its label, or use the legend to display one team. In Stata, open `help askdo##gpsmap` for the runnable fieldwork example. The [Stata do-file](askdo_gps_example.do) defines four visits apiece for the North, Central and South teams. [Instructions and map credits](examples/maps/README.md)

Choose `basemap(street)` for online street tiles. To load tiles, serve the HTML from an HTTP or HTTPS address. With `basemap(hybrid)`, the same Leaflet map can show Google imagery with labels when you supply an authorized Google Map Tiles API browser key. Restrict that browser key to the hosting site's referrer and the Map Tiles API. Online tile services receive requests for the area in view.

## Research workflows

**Explain a changing regression coefficient.** Five cars lack a repair record in Stata’s automobile data. This comparison fits the base regression on all eligible cars, refits it on the same 69 cars as the expanded model, then adds repair record. You can see how much of the change in the mileage coefficient comes from the sample and how much from the additional control. [Example do-file](examples/compare-price-models.do)

```stata
sysuse auto, clear
askdo compare price mpg, base(weight) add(i.rep78) id(make)
```

These tools also work locally. Type the help command in the last column for a complete worked example.

| What you want to do | How askdo helps | Help in Stata |
|---|---|---|
| Write a report from the analysis you ran | Combine text, estimates, graphs and tables in HTML, Word or PDF. An HTML indicator can show its source, sample, weights and confidence interval. Use `svy` on a report indicator after `svyset` for a stratified or clustered survey. | `help askdo##book` |
| Export one result | After fitting a model, `askdo table using "model.xlsx"` exports its estimates. With the car data loaded, `askdo graph mpg, by(foreign) saving("mileage.pdf")` saves a mean plot. | `help askdo##tables`, `help askdo##graphs` |
| Compare two survey waves | `askdo harmonize` matches indicator IDs in structured codebooks and puts their wording, codes, units and other definition fields side by side. A reviewer records whether pooling is appropriate. It accepts CSV, Stata, Excel and structured Word tables. | `help askdo##harmonize` |
| Reproduce a Stata error for a forum post | With the car data loaded, `askdo example foreign, command("isid foreign") saving("id-example")` tries invented observations. If the diagnostic matches, you get a small do-file and a draft post to review. | `help askdo##example` |
| Hand off a reproducible analysis | `askdo bundle` collects your do-file, named inputs and reference outputs. On Windows, `replay` runs it in fresh Stata and compares output files byte for byte. Restricted inputs can be listed by fingerprint for the recipient to supply separately. | `help askdo##bundle` |

**Make an indicator readers can check.** With the car data loaded, these lines create an HTML report. Click the mileage estimate to see the calculation, contributing observations and confidence interval. Add a graph or model table before saving when you want a longer report.

```stata
askdo report begin, title("Fuel economy in the 1978 automobile data")
askdo report kpi mpg, label("Mean miles per gallon")
askdo report save using "mileage-report.html"
askdo report cancel
```

**Code or extract survey text.** Suppose a string variable called `activity` holds businesses’ descriptions of what they do. The following sends the selected nonblank text to your provider and adds a category and a reason you can compare with the original answer.

```stata
askdo enrich activity, generate(sector) reason(why) ///
    instruction("Classify the main business activity.") ///
    choices("Manufacturing|Retail|Services|Review")
```

For a fixed pattern, extraction runs locally. Given a string variable `note` containing “Tickets T82 and T104,” this command puts 82 and 104 in two numeric variables. See `help askdo##enrich`.

```stata
askdo enrich note, pattern("T([0-9]+)") group(1) generate(ticket1 ticket2) numeric
```

## Choose what the provider sees

**OpenAI response storage.** At every privacy level, including strict, askdo defaults to `store=true` for OpenAI Responses API calls. This covers questions, drafts, follow-ups and any automatic review or repair requests. `askdo setup, status` returns the preference in `r(openai_store)` (`on` or `off`). OpenAI says it normally keeps stored responses for at least 30 days. For organizations with Zero Data Retention enabled, it treats the flag as false. Separate rules cover abuse-monitoring logs. [OpenAI data controls](https://developers.openai.com/api/docs/guides/your-data)

A draft uses your question, Stata version and the permitted metadata for variables named in `vars()`. Its observation rows stay in Stata. For live questions, standard privacy can share rounded summaries for variables with at least five nonmissing observations. `askdo privacy strict` keeps numeric summaries and command results local and skips automatic provider repair. `askdo privacy open` permits eligible exact numeric results. Text sent for AI coding and audio sent for transcription are separate transfers.

Type `askdo pii` to check which identifiers are protected. `askdo privacy, last` displays the latest outbound request locally, so a running Stata log can capture it. After a live command, executed draft or enrichment changes the data, `askdo undo` can restore the previous data in that frame. This is a single checkpoint. Files, graphs and other frames have their own state. [Full command guide](askdo.sthlp)

## Author

Attique Ur Rehman, Economist, Enterprise Analysis Unit, Development Economics, World Bank. [Author’s website](https://sites.google.com/view/attique-ur-rehman)

Gson 2.13.2 is bundled under the terms in [askdo-gson-license.txt](askdo-gson-license.txt).
