# Can askdo recover Stata labels from a blank questionnaire?

The Business Ready 2024 Business Entry questionnaire asks whether the law requires companies to register shareholder details. The published Stata file calls this field `BE_1_1_4` and gives it the short description `regshareholder`. From the blank questionnaire, askdo drafted the description “Must shareholder details be registered?” and correctly attached `1 = Yes` and `2 = No`. We repeated the check for every column in the published Business Entry file. [World Bank source and archive](https://reproducibility.worldbank.org/index.php/catalog/187/related-materials)

## What the model saw

We ran one fresh draft with askdo 0.7.2, GPT-6 Luna and Stata 19. The inputs were the complete 48-page blank Business Entry questionnaire, including its appendices, and the names and storage types of all 295 columns. We built the Stata input from scratch with zero observations and no variable or value labels. We asked the model to use exact field names, retain units and reference periods, reproduce documented numeric codes and captions, and flag uncertainties. The published labels were held back for checking. [Exact prompt and settings](draft-labels.do)

The questionnaire has 227 named fields, including follow-up questions and prefilled items. The public Stata file contains 94 columns that match questionnaire names directly, 116 columns for individual multiple-choice options, 84 columns for repeated procedures, and one system-generated interview key. Taken together, the substantive columns map to 125 distinct questionnaire fields. The other 102 have no separately name-matched column in this release. We scored all **295 published columns**.

## What matched

We applied the first [do-file exactly as delivered](askdo-generated-labels.do) to a working copy of the published file after removing all variable and value labels. Stata confirmed that all 224 observations retained their values, and the 295 fields retained their names, order and storage types.

| Check against the published Stata file | Result |
|:--|--:|
| Fields with the complete published numeric-code and caption mapping | 63 of 63 |
| Field–code–caption combinations matching exactly | 320 of 320 |
| Fields left without a value-label set where the published file has none | 232 of 232 |
| Fields given a variable description | 294 of 295 |
| Variable descriptions matching the published wording verbatim | 1 of 295 |

Each value-label comparison used the full definition attached to that field, including unused codes. For example, 138 of the 192 economy codes did not occur in the published observations. All 138 captions still matched. Stata lets several fields share one definition. The generated file used four definitions for the 63 fields and reproduced the same code meanings for each. [All 320 code comparisons](value-audit.csv)

## Where the descriptions need editing

The published file often uses shorthand, so we also reviewed each generated description against its question or response option. We judged **149 supported as standalone descriptions**, **144 imprecise**, **one incorrect**, and **one missing**. An imprecise description identified the subject but omitted a material detail, such as the institution, eligible population, or specific procedure. These are judgments about wording. The code–caption checks above are exact comparisons.

- **A missing qualifier.** For `BE_4_1_1`, the generated description asks whether agencies exchange company information electronically. Question 62 also requires the exchange to be *automatic*. A manually emailed file could satisfy the generated wording.
- **A repeated procedure.** The description for `BE_6_1_1_21` gives domestic pre-incorporation time in calendar days and calls it “selected step 1.” The underlying procedure is company-name verification. All 84 columns for repeated procedures need this kind of clarification.
- **A changed meaning.** For `BE_1_5_1b`, the draft asks whether high-risk businesses must *obtain* an operating licence. Question 29 asks whether a **new business** carrying out a high-risk activity must *apply for* a licence or permit. A suitable edit is “Must a new high-risk business apply for an operating licence or permit?”
- **A deliberate omission.** The do-file leaves `interview__key` unlabeled. Survey Solutions generates that identifier during export, and it has no printed question.

For each field, the audit shows both descriptions, the source question or option, our judgment, and the reason. [All 295 field reviews](field-audit.csv)

## Check the saved result in Stata

Download this example folder and the [official reproducibility archive](https://reproducibility.worldbank.org/index.php/catalog/187/download/537). Extract `be_2024_merged.dta` from `01_Raw/03_Pub_Raw` into the example folder. Set that folder as Stata's working directory. Run the local verifier with the unchanged public file and the saved draft:

```stata
do verify-labels.do "be_2024_merged.dta" "askdo-generated-labels.do"
```

This check uses no AI credits and leaves the source file intact. To look at a single result yourself on an empty dataset, run:

```stata
do prepare-schema.do
use "blank-schema.dta", clear
do askdo-generated-labels.do
describe BE_1_1_4
local answers : value label BE_1_1_4
label list `answers'
```

## Generate a new draft

Use a fresh working folder so the saved example and the new draft keep separate filenames or paths. Place the published Stata file, [prepare-schema.do](prepare-schema.do) and [draft-labels.do](draft-labels.do) there. From the archive's `05_Questionnaire` folder, copy the **Business Entry 2024** PDF there as `business-entry-2024.pdf`. With askdo installed and OpenAI configured, run:

```stata
do prepare-schema.do
do draft-labels.do
```

The first command creates `blank-schema.dta` locally. The second uses OpenAI API credit and saves `askdo-generated-labels.do` for review. Another run can produce different wording.
