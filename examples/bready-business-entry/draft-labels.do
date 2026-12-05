* Business Ready 2024. Draft labels on a names-and-types-only copy of the export.
* Run from a folder containing blank-schema.dta and the original questionnaire PDF.
version 19
set more off
use "blank-schema.dta", clear
assert _N == 0
local task "Use the entire attached 2024 Business Entry questionnaire, including its appendices, to label the fields in the supplied Stata schema."
local task "`task' Write one do-file for the dataset already in memory. Cover every field whose identity you can establish."
local task "`task' Match the exact case-sensitive field names, and give each supported field a clear English variable label of at most 80 characters."
local task "`task' Preserve the question's scope, conditions, unit, and reference period where relevant. Distinguish follow-up explanations and legal-basis text from the main question."
local task "`task' For numeric categorical fields, copy the documented numeric codes and choice wording for that field. Only expand a multi-select convention if the export coding is established."
local task "`task' For any unmatched field or incomplete code list, put the name and reason in a Stata comment. Do not invent missing codes or captions."
local task "`task' Apply only variable and value labels. Use compact, readable Stata label commands with explicit mappings. The target starts with no labels."
local task "`task' Leave the observations, values, types and field order intact. Do not load or save data, use external files, or call packages."
askdo draft "`task'" using "business-entry-2024.pdf", ///
    vars(_all) provider(openai) model(gpt-6-luna) privacy(strict) allowfile ///
    saving("askdo-generated-labels.do")
confirm file "askdo-generated-labels.do"
display "FULL_DRAFT_SAVED"
