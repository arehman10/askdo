* Runnable askdo examples for Stata's Help Viewer.
* The launcher supplies a new working folder and an empty frame.
* Use a fresh session for examples that change the askdo conversation or undo history.
version 19
args recipe

if "`recipe'" == "setup_status" {
    * Sources are reported as session, keyfile, environment, saved or missing.
    askdo setup, status
    return list
    exit
}
if "`recipe'" == "setup_store" {
    askdo setup, status
    local previous "`r(openai_store)'"
    capture noisily askdo setup openai, store(off)
    local rc = _rc
    if !`rc' {
        capture noisily askdo setup openai, store(on)
        local rc = _rc
    }
    askdo setup openai, store(`previous')
    if `rc' exit `rc'
    askdo setup, status
    exit
}
if "`recipe'" == "setup_trust" {
    * Remember the preference, which may be auto even when Windows is in use.
    askdo setup, status
    local previous "`r(trust_mode)'"
    askdo setup, trust(auto)
    local automatic "`r(trust)'"
    display as text "Automatic selection chose " as result "`automatic'"
    local rc = 0
    if "`automatic'" == "windows" {
        capture noisily askdo setup, trust(windows)
        local rc = _rc
    }
    if !`rc' {
        capture noisily askdo setup, trust(java)
        local rc = _rc
    }
    askdo setup, trust(`previous')
    if `rc' exit `rc'
    askdo setup, status
    exit
}
if inlist("`recipe'", "setup_keyfile", "setup_keyfile_perm", "setup_claude_keyfile_perm") {
    local provider openai
    local service OpenAI
    if "`recipe'" == "setup_claude_keyfile_perm" {
        local provider claude
        local service Claude
    }
    local remember = "`recipe'" != "setup_keyfile"
    if `remember' & c(os) != "Windows" {
        display as text "Remembering a private key file across sessions requires Windows."
        exit
    }
    if c(mode) == "batch" | c(console) == "console" {
        display as text "Use desktop Stata to choose a private `service' key file."
        exit
    }
    tempname chooser
    local picker askdo`chooser'
    capture window fopen `picker' "Choose your `service' API key file" "Key files|*.key|All files|*.*"
    local selection : copy global `picker'
    capture macro drop `picker'
    if `"`macval(selection)'"' == "" exit
    if `remember' {
        capture window stopbox rusure "Remember this file location for `service' in future Stata sessions? Keep the private key file at that location."
        if _rc exit
        askdo setup `provider', keyfile(`"`macval(selection)'"') perm
    }
    else {
        askdo setup `provider', keyfile(`"`macval(selection)'"')
    }
    askdo setup `provider', status
    exit
}
if "`recipe'" == "setup_dialog" {
    * Apply changes only if you want to configure this provider. Cancel leaves setup.
    if c(mode) == "batch" | c(console) == "console" {
        display as text "Open desktop Stata to try the masked setup dialog."
        exit
    }
    askdo setup claude
    exit
}
if "`recipe'" == "setup_test" {
    * This asks the account for its model list. No question or data are sent.
    askdo setup openai, test
    return list
    exit
}
if "`recipe'" == "setup_forget" {
    * Forgetting clears the remembered path and any askdo-managed Claude key.
    * The original file, environment key and provider account stay under your control.
    askdo setup claude, status
    if c(mode) == "batch" | c(console) == "console" {
        display as text "An interactive desktop confirmation is required to forget a key."
        exit
    }
    capture window stopbox rusure "Remove askdo's stored Claude key from this computer or session?"
    if _rc exit
    askdo setup claude, forget
    askdo setup claude, status
    exit
}

if "`recipe'" == "clean_text" {
    clear
    input str50 source
    "  North   Harbor  Foods  "
    "VILLAGE   BAKERY"
    end
    foreach style in preserve lower upper proper {
        askdo clean source, generate(text_`style') case(`style')
    }
    list source text_*, noobs
    exit
}
if "`recipe'" == "translate_text" {
    clear
    input str45 greeting
    "Buenos días"
    "Muchas gracias"
    end
    askdo translate greeting, generate(english) from(Spanish) to(English) reason(why)
    list greeting english why, noobs
    exit
}
if "`recipe'" == "classify_isic" {
    clear
    input str80 activity
    "Our main activity is growing wheat."
    "We manufacture wooden household chairs."
    "We do various things."
    end
    askdo classify activity, scheme(isic4) generate(isic) review(check) reason(why)
    list activity isic check why, noobs
    exit
}
if inlist("`recipe'", "classify_oslo", "classify_oslo2018") {
    local scheme = cond("`recipe'"=="classify_oslo", "oslo", "oslo2018")
    clear
    input str160 change
    "We launched ready-to-bake frozen loaves for the first time and replaced weekly depot pickup with daily refrigerated home delivery."
    "We made no changes to our products or business practices."
    end
    askdo classify change, scheme(`scheme') generate(innovation) review(check) reason(why)
    list change innovation check why, noobs
    exit
}

if "`recipe'" == "lookup_text" {
    clear
    input str44 firm str60 address
    "Example Harbor Loom Cooperative" "Example Market Quarter"
    end
    * This invented business can legitimately return no match.
    askdo lookup firm, address(address) fields(website phone email owner reviews google) ///
        generate(web) allowtext
    list firm web_match web_date web_website web_website_status web_website_source, noobs
    exit
}

if "`recipe'" == "google_reviews" {
    clear
    input str50 firm str50 address
    "Example Harbor Loom Cooperative" "Example Market Quarter"
    "Invented Acorn Bakery" "Example West Arcade"
    "Invented Acorn Bakery" "Example West Arcade"
    end
    * Build the viewer locally. The example does not open Google or send a search.
    askdo reviews firm, address(address) saving("reviews.html")
    display as result `"`r(filename)'"'
    exit
}

if "`recipe'" == "three_facts" {
    sysuse auto, clear
    askdo "Give me three facts comparing domestic and foreign cars on mileage, price and weight. Give each group's mean and number of cars, with units.", ///
        vars(foreign mpg price weight) privacy(standard)
    tabstat mpg price weight, by(foreign) statistics(n mean) columns(statistics)
    exit
}

if "`recipe'" == "conversation" {
    sysuse auto, clear
    askdo "Describe the mileage variable.", vars(mpg) provider(openai) model(gpt-6-luna)
    askdo "What is its unit?", followup
    * Recall the latest response, inspect this conversation, then clear it.
    askdo
    askdo, history
    askdo, reset
    exit
}
if "`recipe'" == "approval" {
    sysuse auto, clear
    askdo "Propose a Stata command to summarize mileage in detail.", vars(mpg)
    local status "`r(status)'"
    if "`status'" != "pending" {
        display as text "No command is waiting for approval. Read the answer above."
        exit
    }
    if c(mode) == "batch" | c(console) == "console" {
        display as text "In desktop Stata, read the proposed command before approving it."
        exit
    }
    capture window stopbox rusure "Did you review the displayed command and want to run it on the example data?"
    if _rc exit
    askdo, run repair(0)
    return list
    exit
}
if "`recipe'" == "run_command" {
    sysuse auto, clear
    * Ask for immediate execution. Askdo can still pause when it needs a decision.
    askdo "Run summarize mpg, detail.", vars(mpg) provider(claude) privacy(standard) run repair(1)
    return list
    exit
}
if inlist("`recipe'", "voice", "voice_followup") {
    if c(mode) == "batch" | c(console) == "console" {
        display as text "This example needs the desktop transcript editor."
        exit
    }
    sysuse auto, clear
    if "`recipe'" == "voice" {
        display as text "Say or type: Compare mean mileage by car origin. Review the transcript before sending."
        askdo listen, vars(mpg foreign) provider(openai) model(gpt-6-luna) privacy(strict)
    }
    else {
        askdo "Describe the mileage variable.", vars(mpg foreign) provider(claude)
        display as text "Say or type: Build a dashboard of mileage by origin. Review the transcript before sending."
        * Replace allows a custom dashboard with the same name in this scratch folder.
        askdo listen, followup run replace
    }
    exit
}
if "`recipe'" == "draft_revise" {
    sysuse auto, clear
    askdo draft "Compare average mileage for domestic and foreign cars.", ///
        vars(mpg foreign) provider(openai) model(gpt-6-luna) saving("mileage.do")
    type "mileage.do"
    askdo draft "Keep the means and add the nonmissing count in each group.", ///
        revise vars(mpg foreign)
    * Recall and save the revision over the example's own earlier file.
    askdo draft
    askdo draft, saving("mileage.do") replace
    type "mileage.do"
    exit
}
if "`recipe'" == "draft_check" {
    sysuse auto, clear
    askdo draft "Compare average mileage by car origin and report the number in each group.", ///
        vars(mpg foreign) provider(claude) model(claude-sonnet-5-5) privacy(standard)
    * Two is the maximum number of correction attempts. A hold means inspect the file.
    askdo draft, run repair(2) saving("checked-mileage.do")
    return list
    type "checked-mileage.do"
    exit
}
if "`recipe'" == "pattern" {
    input str24 note byte include
    "T82 and T104" 1
    "T7"           1
    "No ticket"    1
    "T96"          0
    end
    askdo enrich note if include in 1/4, pattern("T([0-9]+)") group(1) ///
        generate(ticket1 ticket2) numeric
    return list
    list note ticket1 ticket2, noobs
    exit
}
if "`recipe'" == "classify" {
    input str36 activity byte include
    "We bake bread to sell." 1
    "We sell shoes."         1
    "We bake bread to sell." 1
    ""                       1
    "We repair bicycles."    0
    end
    * Only the distinct, nonblank, selected descriptions need coding.
    askdo enrich activity if include in 1/5, generate(sector) reason(why) ///
        instruction("Classify the main business activity.") ///
        choices("Manufacturing|Retail|Services|Review") batch(2) ///
        provider(claude) model(claude-sonnet-5-5)
    return list
    list activity sector why, noobs
    char list sector[]
    exit
}
if "`recipe'" == "translate" {
    input str32 phrase
    "Muchas gracias" 
    "Buenos dias"
    end
    * Only these two invented greetings are shared. With strict privacy text
    * coding requires explicit allowtext. Omitting choices() permits free text.
    askdo enrich phrase, generate(english) instruction("Translate into English.") ///
        provider(openai) privacy(strict) allowtext
    list phrase english, noobs
    exit
}
if "`recipe'" == "privacy_levels" {
    askdo privacy
    * Restore the original level at the end. Changing it may clear an earlier draft.
    local prior "`r(privacy)'"
    askdo privacy strict
    askdo privacy standard
    askdo privacy open
    askdo privacy `prior'
    exit
}
if "`recipe'" == "private_request" {
    sysuse auto, clear
    * This example uses a public dataset. The command displays the latest payload.
    askdo draft "Write a command to summarize mileage.", vars(mpg) privacy(strict)
    askdo privacy, last
    exit
}
if "`recipe'" == "identifiers" {
    input int firm_code byte mobile_money
    101 1
    102 0
    end
    askdo pii
    if "`r(marked)'`r(allowed)'" != "" {
        display as text "Run this example in a fresh Stata session to preserve your earlier identifier settings."
        exit
    }
    askdo pii firm_code
    askdo pii mobile_money, off
    askdo pii
    return list
    * Clear only the marks and exceptions just made in this clean demonstration.
    askdo pii, clear
    exit
}
if inlist("`recipe'", "undo", "undo_force") {
    input str15 note
    "Ticket T82"
    "Ticket T104"
    end
    askdo enrich note, pattern("T[0-9]+") generate(ticket)
    list, noobs
    if "`recipe'" == "undo" {
        askdo undo
    }
    else {
        * A later edit in this scratch frame prevents plain undo. Force also
        * discards that edit. The data you opened before the example stay separate.
        replace note = "Later edit" in 1
        capture noisily askdo undo
        if _rc == 0 exit 459
        askdo undo, force
    }
    return list
    list, noobs
    exit
}
if "`recipe'" == "file_pdf" {
    sysuse auto, clear
    putpdf begin
    putpdf paragraph
    putpdf text ("Report mean mileage for domestic and foreign cars. Show how many cars contributed to each mean.")
    putpdf save "assignment.pdf"
    askdo draft using "assignment.pdf", vars(mpg foreign) ///
        provider(openai) model("gpt-6-luna") saving("mileage.do")
    exit
}
if "`recipe'" == "suso_labels" {
    * Build a blank questionnaire and an example dataset in the demo folder.
    putpdf begin
    putpdf paragraph
    putpdf text ("Household questionnaire"), bold
    putpdf paragraph
    putpdf text ("Variable name: has_internet")
    putpdf paragraph
    putpdf text ("Does this household have internet access at home?")
    putpdf paragraph
    putpdf text ("1 = Yes    2 = No")
    putpdf save "questionnaire.pdf"

    input byte has_internet
    1
    2
    .
    end
    quietly save "household-example.dta"

    askdo draft "Write variable and value labels from this questionnaire." ///
        using "questionnaire.pdf", vars(has_internet) ///
        provider(openai) model(gpt-6-luna) privacy(strict) allowfile ///
        saving("variable-labels.do")
    type "variable-labels.do"
    exit
}

if "`recipe'" == "file_image" {
    sysuse auto, clear
    tempname fig
    graph bar (mean) mpg, over(foreign) ytitle("Miles per gallon") name(`fig')
    graph export "mileage.png", name(`fig')
    askdo draft "Recreate the chart using these data" using "mileage.png", ///
        vars(mpg foreign) provider(claude) model("claude-sonnet-5-5") ///
        privacy(strict) allowfile saving("chart.do")
    exit
}
if "`recipe'" == "file_transcript" {
    * The only download is a public synthesized voice sample.
    copy "https://raw.githubusercontent.com/arehman10/askdo/main/examples/file-input/instructions.wav" "instructions.wav"
    tempname captions
    file open `captions' using "transcript.txt", write text
    file write `captions' "Calculate the average income. Draw a graph of income by region." _n
    file close `captions'
    input str6 region income
    "North" 100
    "North" 140
    "South" 150
    "South" 170
    end
    askdo draft using "instructions.wav", transcript("transcript.txt") ///
        vars(income region) provider(claude) model("claude-sonnet-5-5") ///
        saving("income-graph.do")
    exit
}
display as error "Unknown live example `recipe'."
exit 198

