{smcl}
{vieweralsosee "suso" "help suso"}{...}
{vieweralsosee "survEye" "help survEye"}{...}
{viewerjumpto "Start offline" "askdo##offline_start"}{...}
{viewerjumpto "Quick start" "askdo##quick"}{...}
{viewerjumpto "Run the examples" "askdo##runexamples"}{...}
{viewerjumpto "Choose a command" "askdo##syntax"}{...}
{viewerjumpto "Ask a question" "askdo##live"}{...}
{viewerjumpto "Speak a question" "askdo##listen"}{...}
{viewerjumpto "Set up OpenAI or Claude" "askdo##setup"}{...}
{viewerjumpto "Write a do-file" "askdo##draft"}{...}
{viewerjumpto "Draft from a file" "askdo##filedraft"}{...}
{viewerjumpto "Variable and value labels from a questionnaire" "askdo##susolabels"}{...}
{viewerjumpto "Work with text variables" "askdo##texttools"}{...}
{viewerjumpto "Write your own text instruction" "askdo##enrich"}{...}
{viewerjumpto "Make a dashboard" "askdo##dashboard"}{...}
{viewerjumpto "Map GPS points in HTML" "askdo##gpsmap"}{...}
{viewerjumpto "Draw a graph" "askdo##graphs"}{...}
{viewerjumpto "Write a short Word report" "askdo##brief"}{...}
{viewerjumpto "Export a model table" "askdo##tables"}{...}
{viewerjumpto "Build a full report" "askdo##book"}{...}
{viewerjumpto "Why did my coefficient change?" "askdo##compare"}{...}
{viewerjumpto "Compare wave definitions" "askdo##harmonize"}{...}
{viewerjumpto "Plan, record, and verify a run" "askdo##run_receipt"}{...}
{viewerjumpto "Share and replay an analysis" "askdo##bundle"}{...}
{viewerjumpto "What the AI can see" "askdo##privacy"}{...}
{viewerjumpto "Undo changes and fix errors" "askdo##undo"}{...}
{viewerjumpto "Prepare a Statalist example" "askdo##example"}{...}
{viewerjumpto "Requirements and troubleshooting" "askdo##access"}{...}
{viewerjumpto "Stored results" "askdo##results"}{...}
{viewerjumpto "Author" "askdo##author"}{...}
{viewerjumpto "Also see" "askdo##alsosee"}{...}

{title:askdo - Ask questions and make research outputs in Stata}

{pstd}Ask OpenAI or Claude a question about your data, then review the Stata
commands it suggests. You can also build a dashboard, graph, table, or report
directly from the data in memory. Those commands work without an API key.{p_end}

{pstd}{help askdo##quick:Quick start} | {help askdo##runexamples:Run examples} | {help askdo##syntax:Choose a command} |
{help askdo##privacy:What the AI can see} | {help askdo##results:Stored results}.
Use the Viewer's {bf:Jump to} menu to reach any section on this page.{p_end}

{marker offline_start}{...}
{title:Inspect your data offline}

{pstd}These commands do not contact an AI provider, require an API key, or run
generated code. They do not write a do-file automatically.{p_end}

{p 8 8 2}{cmd:askdo doctor}{p_end}
{p 8 8 2}{cmd:sysuse auto}{p_end}
{p 8 8 2}{cmd:askdo profile price mpg make if foreign == 1}{p_end}
{p 8 8 2}{cmd:askdo local "average mpg"}{p_end}
{p 8 8 2}{cmd:askdo local "profile price mpg"}{p_end}

{phang}{cmd:askdo doctor} checks the local package, without testing access to an
AI provider. Finding a JAR does not prove Java can load it.{p_end}
{phang}{cmd:askdo profile} [{it:varlist}] {ifin} reports missing and nonmissing
counts, and means for numeric variables. Without a varlist it profiles all
variables in the active frame. Counts refer to the selected observations;
the numeric means exclude missing values. A mean of category or date codes is usually not meaningful. String values are not printed. Local output can still be sensitive if you share your Stata log.{p_end}
{phang}{cmd:askdo local} accepts the quoted patterns {cmd:"average varname"},
{cmd:"mean varname"}, and {cmd:"profile"} with optional variable names. Use full
variable names (ASCII in this route). This is not a general natural-language model. Unknown patterns
stop with return code 198 and never fall back to a provider. A missing variable gives code 111, and asking for the mean of a string gives code 109.
For conditions, use the explicit {cmd:askdo profile} syntax.{p_end}
{phang}{cmd:askdo local} returns {cmd:r(route)} and {cmd:r(sent_remote)} (zero).
A mean also returns {cmd:r(N)} and {cmd:r(mean)}. Existing AI question and
draft syntax is unchanged for quoted prompts. The exact unquoted first words {cmd:doctor}, {cmd:profile}, and {cmd:local} are now reserved for offline subcommands. See {help askdo##privacy:What the AI can see}
before using it.{p_end}

{marker quick}{...}
{title:Quick start}

{p 4 8 2}{bf:1. Open example data.} Start in an empty Stata session.
The example dataset lists cars. The variable {cmd:mpg} measures miles
per gallon and {cmd:foreign} identifies domestic and foreign cars.{p_end}

{p 8 8 2}{cmd:sysuse auto}{p_end}

{p 4 8 2}{bf:2. Ask a question.} If this is your first AI request and you
need a key, Stata opens setup. Choose OpenAI or Claude, enter your API key,
and click {bf:Apply}. Your original question continues automatically.
With OpenAI, askdo requests response storage by default. You can
{help askdo##openai_store:turn it off before your first question}.{p_end}

{p 8 8 2}{cmd:askdo "What is the average mileage?", vars(mpg)}{p_end}

{p 4 8 2}{bf:3. Ask for a graph.} Add {cmd:followup} to keep talking about
the same data. Read the proposed command. When Stata shows a command waiting
to run, type {cmd:askdo, run} to draw the graph.{p_end}

{p 8 8 2}{cmd:askdo "Draw a histogram of mileage.", followup}{p_end}
{p 8 8 2}{cmd:askdo, run}{p_end}

{pstd}{bf:Try a dashboard without a key.} With the same data loaded, run the
line below. Open {cmd:cars.html} from Stata's current folder in your browser.
Switch between mileage and price to compare domestic and foreign cars.{p_end}

{p 8 8 2}{cmd:askdo dashboard mpg price, by(foreign) saving("cars.html")}{p_end}

{marker runexamples}{...}
{title:Run the examples}

{pstd}Each feature below has a clickable example. Choose {bf:Run} to try it or {bf:Read the do-file} to see the Stata commands first. The file contains a named section for each example. All examples use invented or built-in data. Generated files are left in the example folder shown in Results.{p_end}

{pstd}Start a fresh Stata session for these examples. The launcher returns you to your original data frame and working directory. A live conversation, saved draft, report, graph or undo checkpoint can change during an example. Local examples need no provider account. A link marked as using a provider can use API credit for every model request, including automatic review and repair. Voice examples require microphone interaction.{p_end}

{phang}{stata _askdo_help_example research compare:Run a local regression comparison}. See which cars drop out when you add a control.{p_end}
{phang}{help askdo##live:Ask and follow up} | {help askdo##draft:Create and revise a do-file} | {help askdo##dashboard:Make a dashboard} | {help askdo##book:Build a report}.{p_end}

{marker syntax}{...}
{title:Choose a command}

{pstd}Each link below takes you to the syntax, options, and an example on
this page. In a do-file, {cmd:///} continues a command on the next line. In
the Command window, enter the whole command on one line and omit {cmd:///}.{p_end}

{phang}{help askdo##live:Ask a question} to get an answer or review commands before running them.{p_end}
{phang}{help askdo##listen:Speak a question} and check the transcript before sending it.{p_end}
{phang}{help askdo##example:Prepare a Statalist example} with invented observations.{p_end}
{phang}{help askdo##draft:Write a do-file} to save, revise, and share the code.{p_end}
{phang}{help askdo##texttools:Clean, translate or classify text and look up a business}, or {help askdo##enrich:write your own text instruction}.{p_end}
{phang}{help askdo##dashboard:Make a dashboard} from a written request,
or use the built-in dashboard to explore group means and download a CSV.{p_end}
{phang}{help askdo##graphs:Draw a graph} to compare means or plot two variables.{p_end}
{phang}{help askdo##gpsmap:Map GPS points} in an interactive Leaflet HTML file.{p_end}
{phang}{help askdo##brief:Write a short Word report} for a summary table and a graph in one command.{p_end}
{phang}{help askdo##tables:Export a model table} to put regression results in Word, Excel, HTML, or LaTeX.{p_end}
{phang}{help askdo##book:Build a full report} to combine text, graphs, and tables in HTML, Word, or PDF.{p_end}
{phang}{help askdo##compare:Explain a coefficient change} when a regression gains controls or loses observations.{p_end}
{phang}{help askdo##harmonize:Compare wave definitions} before pooling survey indicators.{p_end}
{phang}{help askdo##bundle:Share and replay an analysis} to check a coauthor can reproduce the results.{p_end}

{marker live}{...}
{title:Ask a question}

{pstd}Put the question in quotation marks. Use {opt vars(varlist)} to tell
the AI which variables to look at. For example, with the auto data loaded:{p_end}

{p 8 8 2}{cmd:askdo "How does mileage vary with weight?", vars(mpg weight)}{p_end}

{p 8 12 2}{cmd:askdo} {cmd:"}{it:question}{cmd:"} [{cmd:,} {opt vars(varlist)} {opt followup} {opt run}
{opt provider(name)} {opt model(name)} {opt keyfile(filename)} {opt privacy(level)} {opt repair(#)}]{p_end}
{p 8 12 2}{cmd:askdo, run} [{opt repair(#)}]{p_end}
{p 8 12 2}{cmd:askdo, history}{p_end}
{p 8 12 2}{cmd:askdo, reset}{p_end}

{phang}{opt vars(varlist)} limits which variables the AI can look up or
summarize. By default it can look up variables in the current dataset. It
starts with up to 100 variable descriptions and can search for more.
In a {help askdo##customdashboard:custom dashboard}, typing {cmd:vars(_all)} also adds a local explorer for all eligible variables.
Commands you approve still run with Stata's usual access to the data.{p_end}

{phang}{opt followup} continues the conversation. A question without this
option starts a new one. Type {cmd:askdo} on its own to see the latest
answer or proposed commands. Use {cmd:askdo, history} to see recent questions,
answers, and commands that ran. Use {cmd:askdo, reset} to clear that conversation.{p_end}

{phang}{opt run} lets Stata run the first set of proposed commands immediately.
If you omit it, the AI can look up variables and calculate simple unweighted
summaries, then show any other commands for review. Type {cmd:askdo, run} to
run the waiting commands once. Review any further proposal separately.{p_end}

{pstd}Even with {opt run}, askdo shows the commands and waits for
{cmd:askdo, run} when one of them reaches outside Stata: it starts a program,
runs another file or other language, installs commands, deletes or overwrites
a file, clears more than the active dataset, or reads an environment variable.
{help askdo##undo:askdo undo} cannot put those back. The same applies to
{cmd:askdo draft} with {opt run}; an output file is expected from a do-file,
so there the pause is for code that leaves Stata and for saving over a
dataset. This check reads the text of the code. It is a prompt to read it,
not a barrier against code written to get round it.{p_end}

{pstd}Stata checks the dataset name, frame, number of observations, variable
names, and storage types before running a waiting proposal. If you edit values
in place, ask the question again when those edits matter. Graphs and model
results produced by approved commands are available in Stata. Use
{help askdo##draft:askdo draft} for a script with loops or several lines per command.{p_end}

{pstd}For {opt provider()} and {opt model()}, see {help askdo##setup:Set up OpenAI or Claude}.
For {opt privacy()} and {opt repair()}, see {help askdo##privacy:What the AI can see}
and {help askdo##undo:Undo changes and fix errors}.{p_end}

{pstd}{bf:Ask for three findings from real data.} Load {cmd:sysuse auto},
then ask a live question comparing groups. In the example below, askdo can
use the Stata value labels Domestic and Foreign and calculate mean mileage,
price and weight alongside each group's nonmissing count.{p_end}

{p 8 12 2}{cmd:askdo "Give me three facts comparing domestic and foreign cars on mileage, price and weight. Give each group's mean and number of cars, with units.",} {cmd:///}{break}
{cmd:vars(foreign mpg price weight) privacy(standard)}{p_end}

{pstd}The 52 domestic cars averaged about 19.8 mpg. The 22 foreign cars
averaged about 24.8 mpg. Check the figures for all three measures with
{cmd:tabstat mpg price weight, by(foreign) statistics(n mean)}.{p_end}

{pstd}The live comparison uses one numeric grouping field with 2 to 20
observed categories that have distinct text labels defined in Stata. The
measures must be numeric. Under standard privacy, askdo can send category
labels, nonmissing counts and unweighted means. Numbers are rounded to three
significant digits. Askdo withholds comparisons that could reveal a count below
five, including by subtraction. With strict privacy the numbers stay local.
For weighted or survey estimates, ask for a separate analysis using the
appropriate weights and design.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example live three_facts:Run: Compare three facts about domestic and foreign cars}. Uses your chosen provider's API credits, then shows Stata's local table for comparison.{p_end}
{phang}{stata _askdo_help_example live conversation:Run: Ask about mileage and continue the conversation}. Uses provider credit. Shows followup, history and reset in a fresh session.{p_end}
{phang}{stata _askdo_help_example live approval:Run: Read proposed code before approving it}. Uses provider credit. Interactive confirmation runs the proposed command on the example data.{p_end}
{phang}{stata _askdo_help_example live run_command:Run: Run a mileage summary with one correction allowed}. Uses provider credit. Askdo may pause if a command needs your decision.{p_end}
{phang}{view askdo_examples_live.do, adopath asis:Read the do-file}.{p_end}

{marker listen}{...}
{title:Speak a question}

{pstd}In desktop Stata, type {cmd:askdo listen}. Hold the microphone button
while speaking and release it when finished. You can also hold Space while the
button has keyboard focus. Each recording can last up to one minute.{p_end}

{p 8 12 2}{cmd:askdo listen} [{cmd:,} {opt vars(varlist)} {opt provider(name)}
{opt model(name)} {opt privacy(level)} {opt followup} {opt run} {opt replace}]{p_end}
{p 8 8 2}{cmd:sysuse auto}{p_end}
{p 8 8 2}{cmd:askdo listen, vars(mpg price)}{p_end}
{pstd}Try saying {it:What is the average mileage?} Read and edit the transcript,
then click {bf:Use this question}. Stata handles it just like a typed question.
Read proposed code and type {cmd:askdo, run} to execute it. With {opt run},
sending the reviewed question also permits its proposed code to run.{p_end}

{pstd}On Windows, {bf:Use Windows speech} uses an installed Windows speech
recognizer on the recording. {bf:Transcribe with OpenAI} sends the recording
to the OpenAI audio API and needs an OpenAI key with audio access.\nSet {cmd:ASKDO_TRANSCRIBE_MODEL} to choose a transcription model available to your project. You can
send the reviewed question to Claude with {cmd:provider(claude)}. If you
use only Claude, you can dictate into the text box using Windows+H or your
Mac's Dictation shortcut, or type there directly.{p_end}

{pstd}A built-in, USB or headset microphone can work. Allow microphone access
in the operating system. For Mac Dictation, open System Settings, choose Keyboard,
and check the Dictation shortcut. Askdo keeps its recording in memory. Your
chosen transcription service handles the audio under its own settings.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example live voice:Run: Dictate or edit a question about mileage}. Interactive desktop. Sending the question uses provider credit. OpenAI transcription also sends the recording to OpenAI.{p_end}
{phang}{stata _askdo_help_example live voice_followup:Run: Dictate a follow-up about a dashboard}. Interactive desktop. Uses provider credit. A custom dashboard also uses a local Chrome, Edge or Chromium browser.{p_end}
{phang}{view askdo_examples_live.do, adopath asis:Read the do-file}.{p_end}

{marker setup}{...}
{title:Set up OpenAI or Claude}

{pstd}An API key connects Stata to your account with the AI provider. If
the key is missing, your first desktop question, do-file request, or text
coding request opens the setup window. Paste your key into the API key box.
The characters are hidden as you type.
{bf:Apply} continues what you typed. {bf:Cancel} stops before sending the
request. You can also open setup yourself.{p_end}

{p 8 8 2}{cmd:askdo setup}{p_end}
{p 8 8 2}{cmd:askdo setup, status}{p_end}
{p 8 8 2}{cmd:askdo setup claude, test}{p_end}

{pstd}{bf:Use a private key file.} If your work computer already has an
approved provider key in a file, import it for the current Stata session.
Choose the provider that issued the key. The file must contain one raw key
on a single line of UTF-8 text. The import runs locally and leaves the source
file intact. Status shows where Stata found the key.{p_end}

{p 8 8 2}{cmd:askdo setup openai, keyfile("C:/private/openai.key")}{p_end}
{p 8 8 2}{cmd:askdo setup claude, keyfile("~/private/claude.key")}{p_end}
{p 8 8 2}{cmd:askdo setup claude, status}{p_end}

{pstd}{bf:Remember a key file on Windows.} To use a key in future Stata
sessions, run the example for the provider that issued it. These examples
assume the key file is in Stata's current folder. You can also supply its
full path.{p_end}

{phang}{bf:OpenAI} ({cmd:openai.key}){p_end}
{p 8 8 2}{cmd:askdo setup openai, keyfile("openai.key") perm}{p_end}
{p 8 8 2}{cmd:askdo setup openai, status}{p_end}

{phang}{bf:Claude} ({cmd:claude.key}){p_end}
{p 8 8 2}{cmd:askdo setup claude, keyfile("claude.key") perm}{p_end}
{p 8 8 2}{cmd:askdo setup claude, status}{p_end}

{pstd}The setup runs locally and remembers the absolute path for that
provider. Keep the key file in a private, stable location. When you start
Stata again, askdo reads that file when it needs the key, even if Stata
has a different working folder. This setup requires neither PowerShell
nor a {cmd:profile.do} entry. Without {opt perm}, an import lasts for the
current session.{p_end}

{pstd}After restarting Stata, run {cmd:askdo setup, status}.
A remembered file shows as {cmd:keyfile}. Askdo checks for a current
session key first. It then tries the remembered file, the provider's
environment variable and finally an encrypted key saved by askdo.
If the remembered file is missing, unreadable or invalid, the request stops.
Restore the file or run the setup command again with the new path.{p_end}

{pstd}Use {cmd:askdo setup openai, forget} or {cmd:askdo setup claude, forget}
to remove the remembered path and clear askdo-managed keys for that provider.
The original key file stays on disk. To test a connection, use {opt test}
in a separate command.{p_end}

{pstd}You can also use {opt keyfile(filename)} with a new draft, a typed
question, or AI text enrichment. Add {opt provider(name)} to choose the account.
For that request, an explicit file takes precedence over other key sources.
An invalid file stops the request. Keep your key file in a private location.
Provider access and permission to share the selected material still apply on
a managed laptop.{p_end}

{pstd}Choose {cmd:openai} or {cmd:claude}. To get a key, use the link in the
setup window for {browse "https://platform.openai.com/api-keys":OpenAI} or
{browse "https://platform.claude.com/settings/keys":Claude}. If a key is
already available, leave the field blank. Setup remembers the provider for
this Stata session. The Windows dialog can still save an encrypted copy of
a key entered there. Status reports {cmd:saved} when that copy supplies the key.
The provider bills API use to the account that owns the key.{p_end}

{phang}{cmd:askdo setup} [{it:provider}]{cmd:, status} shows where each key
comes from, which provider Stata will use, the OpenAI response storage
setting, and the certificate trust preference and store in use. This check works offline.{p_end}

{phang}{cmd:askdo setup} [{it:provider}]{cmd:, test} asks for the provider's
model list to check that the key works. The request contains no question
or observations.{p_end}

{marker openai_store}{...}
{phang}{bf:Choose whether OpenAI stores responses.} Each new Stata session
starts with storage on. Before sending a question or document, type the first
command below to request {cmd:store=false} on subsequent OpenAI Responses
API calls. The second command restores the default, {cmd:store=true}.
Each command works offline, requires no key and keeps your provider selection.{p_end}

{p 8 8 2}{cmd:askdo setup openai, store(off)}{p_end}
{p 8 8 2}{cmd:askdo setup openai, store(on)}{p_end}

{phang}To check the setting, type {cmd:askdo setup, status}, then
{cmd:display "`r(openai_store)'"}. See {help askdo##providerstorage:What OpenAI can retain}.{p_end}

{marker certificates}{...}
{phang}{bf:How askdo checks provider certificates.} Each session starts
with automatic selection. Use askdo as usual. On Windows, askdo uses
Windows trusted root certificates when available. An explicitly configured
Java trust store, including a {cmd:jssecacerts} file in Java's
{cmd:lib/security} folder, takes precedence. Askdo uses Java on other operating
systems and when it cannot initialize the Windows store. The selection
applies to askdo's connections to OpenAI and Claude.{p_end}

{phang}To select a store for this session, type {cmd:askdo setup, trust(java)}
or, on Windows, {cmd:askdo setup, trust(windows)}. An explicit Java
trust-store configuration prevents a switch to Windows. Use
{cmd:askdo setup, trust(auto)} to restore automatic selection. Changing
the preference is local. See {help askdo##certcheck:Check a certificate error}.{p_end}

{phang}{cmd:askdo setup} {it:provider}{cmd:, forget} removes the key that
askdo holds for that provider in memory, removes its remembered file path
and clears its encrypted saved key. The source file stays on disk. To revoke
the key itself, use the provider's key page. Manage any environment key in
your operating system.{p_end}

{phang}{opt provider(openai)} or {opt provider(claude)} selects the provider
for a new AI request. You can use {opt model(name)} to select a model with
structured output support. Follow-ups, pending commands, and draft revisions
keep the original provider. See {help askdo##access:Requirements and troubleshooting}
for batch jobs and default model settings.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example live setup_status:Run: Check where Stata finds your provider keys}. Offline. Shows key sources.{p_end}
{phang}{stata _askdo_help_example live setup_store:Run: Change OpenAI response storage}. Offline. Tries both settings and restores the one you started with.{p_end}
{phang}{stata _askdo_help_example live setup_trust:Run: Inspect automatic certificate selection}. Offline. Shows the available settings and restores your starting preference.{p_end}
{phang}{stata _askdo_help_example live setup_keyfile:Run: Choose a private OpenAI key file}. Interactive desktop. Imports it for this session and checks its source offline.{p_end}
{phang}{stata _askdo_help_example live setup_keyfile_perm:Run: Choose an OpenAI key to remember on Windows}. Interactive desktop. Asks before remembering the file's location. Works offline.{p_end}
{phang}{stata _askdo_help_example live setup_claude_keyfile_perm:Run: Choose a Claude key to remember on Windows}. Interactive desktop. Asks before remembering the file's location. Works offline.{p_end}
{phang}{stata _askdo_help_example live setup_dialog:Run: Open masked Claude setup}. Interactive desktop. Apply to change setup or cancel to leave it.{p_end}
{phang}{stata _askdo_help_example live setup_test:Run: Test OpenAI account access}. Contacts the provider for its model list. Requires an OpenAI key.{p_end}
{phang}{stata _askdo_help_example live setup_forget:Run: Review and optionally forget a stored Claude key}. Interactive desktop. A separate confirmation is required before askdo removes its stored key.{p_end}
{phang}{view askdo_examples_live.do, adopath asis:Read the do-file}.{p_end}

{marker draft}{...}
{title:Write and save a do-file}

{pstd}
Use {cmd:askdo draft} when you want code you can read, edit, and share.
In a fresh Stata session, try these lines in a do-file.{p_end}

{p 8 8 2}{cmd:sysuse auto}{p_end}
{p 8 8 2}{cmd:askdo draft "Compare mean mileage by car origin", ///}{p_end}
{p 12 12 2}{cmd:vars(mpg foreign)}{p_end}
{p 8 8 2}{cmd:askdo draft "Show the number of cars in each group", ///}{p_end}
{p 12 12 2}{cmd:revise vars(mpg foreign)}{p_end}
{p 8 8 2}{cmd:askdo draft, saving("mileage.do")}{p_end}
{p 8 8 2}{cmd:do "mileage.do"}{p_end}

{pstd}
The first request shows the code. The second asks the same provider to rewrite
it with the group counts. The last two lines save that version in the current
folder and run the saved file. You can also name a graph style in your request,
for example, {it:Plot mileage densities by origin in Asjad Naqvi's style}.{p_end}

{p 8 12 2}{cmd:askdo draft} {cmd:"}{it:request}{cmd:"}
[{cmd:,} {opt vars(varlist)} {opt revise} {opt saving(filename)} {opt replace}
{opt run} {opt provider(name)} {opt model(name)} {opt keyfile(filename)} {opt privacy(level)} {opt repair(#)}]{p_end}
{p 8 12 2}{cmd:askdo draft} [{cmd:,} {opt saving(filename)} {opt replace} {opt run} {opt repair(#)}]{p_end}
{p 8 12 2}{cmd:askdo draft} [{cmd:"}{it:request}{cmd:"}] {cmd:using} {it:filename}
[{cmd:,} {opt provider(name)} {opt model(name)} {opt saving(filename)} {opt vars(varlist)}
{opt transcript(filename)} {opt allowfile} {opt keyfile(filename)} {opt privacy(level)} {opt run} {opt repair(#)} {opt replace}]{p_end}

{phang}{bf:Describe the output you want.} Name the variables, who counts,
and what the result should look like. For example, ask for the percentage of
households with internet access in each region. Specify that Yes and No
answers count in the denominator, missing answers are excluded, and the
table should show the denominator beside each percentage.{p_end}

{phang}{bf:Give the AI the variable names.} {opt vars(varlist)} shares the
selected names, storage types, and variable labels allowed by your privacy
settings. {cmd:vars(_all)} selects all variables. Without {cmd:vars()}, the
draft uses your request and Stata version. Stata keeps the observation values
on your computer. For a revision, specify {cmd:vars()} again if needed.{p_end}

{phang}{bf:Check the code.} The heading explains its purpose, lists any
user-written commands or graph schemes, and shows how to check for them. Look
for the package name there if a command is missing. The comments explain
choices such as which observations enter a calculation.{p_end}

{phang}{bf:Keep or run a draft.} Type {cmd:askdo draft} to see the most
recent draft again, or {cmd:askdo draft, run} to run it in the active dataset.
Repeating {cmd:run} repeats the commands. Add {opt saving(filename)} to keep
a copy after closing Stata. Use {opt replace} to overwrite an existing file.
After editing a saved file, run it with {cmd:do} and its filename.{p_end}

{phang}{bf:What the draft can check.} Askdo asks the provider to use
Stata to check facts such
as whether a firm appears twice in a year. If the answer depends on a
choice, such as which weight to use, the provider may ask you.{p_end}

{phang}{bf:Stop when a check fails.} Suppose a draft counts the observations
available for an analysis, then checks {cmd:if r(N) == 0 exit 2000}.
With {opt run}, askdo can run this check automatically. If the count is
positive, Stata continues. If the count is zero, Stata stops the do-file
with return code 2000 (no observations). Askdo pauses for review before
running a new draft that contains a standalone {cmd:exit} or an instruction
to close Stata.{p_end}

{pstd}Before running a draft, askdo checks for common Stata errors.
With repairs on, it can try simple data commands on a temporary copy of
your data. It also asks your provider to compare the code with your
question. For example, the review can catch code that runs but counts
the wrong observations. The provider sees the question and the proposed
code. The temporary data stay in Stata. A do-file can create a variable
and then use it in a {cmd:foreach} loop. A scalar and a variable can
share a name. Use {cmd:scalar(name)} when you mean the scalar.{p_end}

{pstd}When a check finds a problem, askdo can request a correction and
continue with the question you already typed. If a local check still finds
an error, Stata stops before running the draft. A preview by itself uses
the local code checks. The additional provider review happens when you
choose {cmd:run}, with repairs on and standard or open privacy. Each review
uses an API request. A revised draft can receive another review while a
correction attempt is still available. For GPT-6 Luna, GPT-6.1 Terra,
GPT-6.2 Sol, Claude Sonnet 5.5 and Claude Opus 5.5, the initial do-file
request sets high reasoning and a 25,600-token output limit. Source
reviews and source corrections request extra-high reasoning. Each
provider defines how it uses these settings. Reviews can take
longer and use more billed tokens.{p_end}

{pstd}Sometimes the provider returns the same calculation after a review
flags an error. If a correction attempt remains, askdo can ask the same
provider to check the disputed lines again. A confirmed error still needs
a working correction before the draft can run.{p_end}

{pstd}If the provider asks about something Stata can check, such as whether
group membership changes over time, askdo can use one available correction
attempt to check it locally and continue. If the analysis needs a choice
only you can make, Stata shows you the question.{p_end}

{phang}{bf:Choose a provider or limit repairs.} On a new request,
{cmd:provider(openai)} or {cmd:provider(claude)} selects the service and
{opt model(name)} selects its model. Revisions keep the original provider.
With {cmd:run}, askdo can request a correction if a supported command fails.
The default allows two attempts. Use {cmd:repair(0)} to turn this off or
{cmd:repair(1)} to allow one. Saving and running together writes the code
first and updates the file if a repair succeeds. See
{help askdo##undo:Undo and repair} and {help askdo##privacy:Privacy settings}.{p_end}

{pstd}
If a key is needed, {help askdo##setup:setup} opens on your first desktop
request. Choose {bf:Apply} to continue the same request, or {bf:Cancel} to
keep the earlier draft. A provider request that fails or asks for more
information clears the draft held in memory. Saving an earlier version lets you
come back to it.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example live draft_revise:Run: Write and revise the same mileage do-file}. Uses provider credit. Reads and saves the retained draft in an example folder.{p_end}
{phang}{stata _askdo_help_example live draft_check:Run: Check a do-file and save the result}. Uses provider credit. Asks the provider to review the draft and permits up to two automatic corrections.{p_end}
{phang}{view askdo_examples_live.do, adopath asis:Read the do-file}.{p_end}

{marker filedraft}{...}
{title:Draft from an assignment, picture or recording}

{pstd}Give askdo a file with the instructions and choose who writes the code.
The file can supply the entire question. Add a quoted request before
{cmd:using} when you want a particular part or result.{p_end}

{p 8 8 2}{cmd:askdo draft using "assignment.pdf", provider(openai) model("gpt-6-luna") saving("assignment.do")}{p_end}
{p 8 8 2}{cmd:askdo draft "Write the code for question 2" using "assignment.docx", ///}{p_end}
{p 12 12 2}{cmd:provider(claude) model("claude-sonnet-5-5") saving("question2.do")}{p_end}
{p 8 8 2}{cmd:askdo draft using "walkthrough.mp4", transcript("narration.txt") saving("walkthrough.do")}{p_end}

{pstd}{bf:What goes to the provider.} A PDF is sent whole. Word documents
can be rendered to PDF locally so the model can see their layout. A picture
is sent as an image. For recordings, askdo sends the transcript. For video
it also sends a sample of time-labeled frames. Speech and screen changes between
frames can be missed. A plain UTF-8 transcript in {opt transcript()} can supply
the spoken instructions for an audio or video file. Use the Results window
to check which representation was prepared. The current draft keeps that
material available to the selected provider for revision or repair.{p_end}

{pstd}{bf:Local file readers.} Askdo reads PDF, PNG, JPEG, WebP and ordinary
text using Stata's Java integration. For Word and slide files, install
LibreOffice, or use Microsoft Word or PowerPoint on Windows. If neither
is available, export the document to PDF before attaching it.{p_end}

{pstd}For video and most audio formats, install FFmpeg and put it on your
PATH or set {cmd:ASKDO_FFMPEG} to its executable before starting Stata.
A mono, 16 kHz, 16-bit PCM WAV file with a supplied transcript uses Java
alone. Video still needs FFmpeg when you supply a transcript. A video can
be up to 60 minutes and contributes at most 16 still frames. The prepared
attachment limit is 16 MiB and 120,000 text characters.{p_end}

{pstd}For speech recognition, Windows can use an installed desktop recognizer.
On macOS or Linux use an installed {cmd:whisper-cli} with a compatible local
model and set {cmd:ASKDO_WHISPER_MODEL} to its path before starting Stata.
Alternatively, supply your own transcript. On macOS askdo also looks for
LibreOffice in Applications and Homebrew programs under
{cmd:/opt/homebrew/bin} and {cmd:/usr/local/bin}.{p_end}

{pstd}{bf:Data and privacy.} Choosing {cmd:using} includes the selected
file's material in the provider request, including names and numbers visible
in its pages. Stata's variable privacy filters apply separately to the data in
memory. Under strict privacy add {opt allowfile} to authorize the attachment.
Datasets mentioned inside an assignment stay on your computer. Open the
relevant data in Stata and use {opt vars()} to give the model the permitted
field names and types. Check paths, variable mappings, and any assumptions
in the saved do-file before running it.{p_end}

{phang}{stata _askdo_help_example live file_pdf:Run: Turn a one-page assignment into a do-file}. Uses Luna credit. Builds the sample PDF locally.{p_end}
{phang}{stata _askdo_help_example live file_image:Run: Use a chart as the target for a do-file}. Uses Sonnet credit. The image contains only Stata's automobile example.{p_end}
{phang}{stata _askdo_help_example live file_transcript:Run: Turn a recorded exercise and its transcript into a do-file}. Downloads a public synthesized voice sample and uses Sonnet credit. Uses the supplied transcript and a PCM WAV file.{p_end}
{phang}{view askdo_examples_live.do, adopath asis:Read the do-file}.{p_end}

{marker susolabels}{...}
{marker susofull}{...}
{title:Variable and value labels from a Survey Solutions questionnaire}

{pstd}Askdo can write a do-file that describes each variable and attaches
answer text to numeric codes. Export the blank questionnaire as a PDF
showing its variable names and answer choices. Open the matching dataset
in Stata and list the fields to label in {opt vars()}. For example,
{cmd:has_internet} asks whether the household has internet access at home.
Its value labels display {it:Yes} for 1 and {it:No} for 2.{p_end}

{p 8 8 2}{cmd:askdo draft "Write variable and value labels from this questionnaire." ///}{p_end}
{p 12 12 2}{cmd:using "questionnaire.pdf", vars(has_internet) ///}{p_end}
{p 12 12 2}{cmd:provider(openai) model(gpt-6-luna) privacy(strict) allowfile ///}{p_end}
{p 12 12 2}{cmd:saving("variable-labels.do")}{p_end}

{pstd}For Claude, use {cmd:provider(claude) model(claude-sonnet-5-5)}.
Under strict privacy, {opt allowfile} permits sending the PDF to the selected
provider. Review the saved do-file against the questionnaire and any existing
labels before running it on your data.{p_end}

{phang}{stata _askdo_help_example live suso_labels:Run the household internet example in Stata}.
Uses OpenAI API credit. The example creates a one-question PDF and three
invented observations, then prints the draft for review.{p_end}

{marker texttools}{...}
{title:Work with text variables}

{pstd}{bf:Clean a string locally.} Use {cmd:askdo clean} {it:stringvar} {ifin}{cmd:,}
{opt generate(newvar)} [{opt case(style)}]. It normalizes Unicode text in a new {cmd:strL} variable, trims the
ends and replaces runs of whitespace with one space. The default {cmd:case(preserve)} keeps letter case. Choose
{cmd:case(lower)}, {cmd:case(upper)} or {cmd:case(proper)} to change it.
This operation needs no provider key.{p_end}
{phang}{stata _askdo_help_example live clean_text:Run: Clean spacing and compare four case settings}. Offline. Uses invented business descriptions.{p_end}

{pstd}For spelling corrections, {cmd:askdo enrich} sends the selected text
to the provider. Compare the two variables before accepting an edit.{p_end}
{p 8 12 2}{cmd:askdo enrich activity, generate(corrected) ///}{p_end}
{p 12 12 2}{cmd:instruction("Correct obvious spelling errors. Preserve meaning, numbers and negation.")}{p_end}
{p 8 12 2}{cmd:list activity corrected, noobs}{p_end}

{pstd}{bf:Translate responses.} Use {cmd:askdo translate} {it:stringvar} {ifin}{cmd:,}
{opt generate(newvar)} {opt to(language)} [{opt from(language)} {opt reason(newvar)}
{opt batch(#)} {opt provider(name)} {opt model(name)} {opt keyfile(filename)}
{opt privacy(level)} {opt allowtext}]. The target language is required. Give the
source language when known. Translation sends selected nonblank text to your
provider and retains the original variable. {help askdo##enrich:Text-sharing and batch options} apply.{p_end}
{phang}{stata _askdo_help_example live translate_text:Run: Translate two Spanish greetings into English}. Sends invented text and uses provider credit.{p_end}

{pstd}{bf:Classify a description.} Use {cmd:askdo classify} {it:stringvar} {ifin}{cmd:,}
{opt generate(newvar)} {opt scheme(name)} [{opt reason(newvar)} {opt review(newvar)}
{opt batch(#)} {opt provider(name)} {opt model(name)} {opt keyfile(filename)}
{opt privacy(level)} {opt allowtext}]. The optional {opt reason()} keeps the
explanation. {opt review()} creates a byte variable equal to 0 for an accepted
result, 1 for {cmd:Review} or withheld text, and missing for blank or unselected
observations. Read the original and the reason together when reviewing a code.{p_end}

{phang}{cmd:scheme(isic4)} assigns a four-digit ISIC Rev. 4 class for the main
economic activity. Storing the code as text preserves leading zeros. An
underspecified activity can return {cmd:Review}.
{browse "https://unstats.un.org/unsd/classifications/Family/Detail/27":UN classification}.{p_end}
{phang}{stata _askdo_help_example live classify_isic:Run: Code three activity descriptions}. Uses invented text and provider credit.{p_end}

{phang}{cmd:scheme(oslo)} and {cmd:scheme(oslo2005)} apply the 2005 Oslo Manual
types Product, Process, Marketing and Organizational. {cmd:scheme(oslo2018)}
uses Product and Business process. One description can contain more than one
type. For the 2005 scheme askdo checks all four types separately and asks for
the respondent's words supporting each selected type. For example, a new
customer service and a significantly different method of delivering it may
qualify as {cmd:Product + Process}. {opt reason()} retains the passage
covering the supporting words. If an assigned type lacks a verifiable
quotation, the row receives {cmd:Review}. {cmd:None} means the description
clearly reports no qualifying innovation. {cmd:Review} means the available
text is inconclusive. When text includes a labeled answer and staff notes on
separate lines, askdo checks evidence against the answer. A quote found only
in an interviewer's or coder's note sends the row to {cmd:Review}.
{browse "https://www.oecd.org/en/publications/oslo-manual_9789264013100-en.html":2005 manual} |
{browse "https://www.oecd.org/en/publications/2018/10/oslo-manual-2018_g1g9373b/full-report/component-9.html":2018 definitions}.{p_end}
{phang}{stata _askdo_help_example live classify_oslo:Run: Code an innovation response using the four-type scheme} |
{stata _askdo_help_example live classify_oslo2018:Run: Use the 2018 scheme}. Each link sends invented text and uses provider credit.{p_end}

{phang}{bf:Look up public business details.} Use {cmd:askdo lookup} {it:firm_name} {ifin}{cmd:,}
{opt fields(list)} {opt generate(stub)} {opt allowtext} [{opt address(stringvar)}
{opt provider(name)} {opt model(name)} {opt keyfile(filename)} {opt privacy(level)}].
Use string variables for the firm name and optional business address; both may
help distinguish firms with the same name. Choose one or more fields from
{cmd:website phone email owner reviews google}. {cmd:field()} also works.
{opt allowtext} explicitly authorizes sending the selected name and address to
the provider for web search. Model and search charges can apply. Askdo looks
up each distinct name/address pair for all fields you request.{p_end}

{pstd}{opt generate(stub)} names the outputs. For example, with
{cmd:generate(web) fields(website phone)}, {cmd:web_match} records whether
the firm could be matched. {cmd:web_match_source} and {cmd:web_match_evidence}
record the source and evidence for the match itself. {cmd:web_date} records the
UTC date for a lookup sent to the provider. For the website, askdo creates {cmd:web_website}, {cmd:web_website_status},
{cmd:web_website_source} and {cmd:web_website_evidence}. It creates the same
four columns for phone. A field marked {cmd:found} is reported by the cited source.
Statuses such as {cmd:not_found}, {cmd:ambiguous} and {cmd:unverified} identify
unresolved results. Directories can disagree on contact details and review counts. A cited owner is a lead marked {cmd:needs_review}. Confirm ownership against a current company disclosure or official registry before using it. For {cmd:reviews},
askdo looks for an aggregate from a named non-Google source. {cmd:google} gives
a cited Google Maps place link when available or a marked search link. A search
link opens a query, and supplies no Google stars, review counts or review text.{p_end}

{pstd}If the provider stops partway, {cmd:r(status)} is {cmd:partial}. The
attempted business has {cmd:search_unavailable} and later businesses have
{cmd:not_run} in the match column. The attempted search may have incurred a
charge. Use a new output prefix to retry those rows only.{p_end}
{p 8 12 2}{cmd:askdo lookup firm if inlist(web_match,"not_run","search_unavailable"),} {cmd:///}{break}
{cmd:address(address) fields(website phone) generate(retry) allowtext}{p_end}

{phang}{stata _askdo_help_example live lookup_text:Run: Look up an invented business name}. Sends the name and address to the provider's web search. Model and search charges can apply. The example may return no match.{p_end}

{phang}{bf:View Google's current ratings and reviews.}
{cmd:askdo reviews} {it:firm_name} {ifin}{cmd:,} {opt saving(filename)}
[{opt address(stringvar)} {opt replace}] builds an HTML viewer locally. Use
string fields for the firm name and optional business address. Each distinct
name/address pair appears once. The file contains those names and addresses.
Creating it needs no provider, key or network access.{p_end}
{p 8 12 2}{cmd:askdo reviews firm, address(address) saving("reviews.html")}{p_end}
{pstd}Open the HTML and choose a firm to use its key-free Google Maps search
link. For a live ratings and reviews widget inside the page, serve it from an
approved HTTPS site or authorized localhost and enter a browser-restricted
Google Maps key. Use a billing-enabled Google Cloud project with Places UI Kit
and Maps JavaScript API enabled. Start a search for the selected business,
compare the names and addresses, then confirm a match. Google displays its
available rating, review count and reviews. These stay in the widget and
askdo never saves them in the dataset or the HTML.
{browse "https://developers.google.com/maps/documentation/javascript/places-ui-kit/get-started":Google setup} |
{browse "https://developers.google.com/maps/documentation/javascript/places-ui-kit/place-details":Google place details}.{p_end}
{phang}{stata _askdo_help_example live google_reviews:Run: Build a business review viewer}. Creates a local page for invented businesses. Viewing the live Google widget is a separate choice in the browser.{p_end}

{marker enrich}{...}
{title:Turn text answers into new variables}

{pstd}When you know the text pattern, you can extract matches locally.
For example, a note might contain ticket codes such as T82 and T104. The
following command puts their numbers in two new columns, in the order they
appear. A missing match leaves that column empty.{p_end}

{p 8 8 2}{cmd:askdo enrich note, pattern("T([0-9]+)") group(1) ///}{p_end}
{p 12 12 2}{cmd:generate(ticket1 ticket2) numeric}{p_end}

{pstd}Write {cmd:pattern()} as a Java regular expression. The default
{cmd:group(0)} saves the entire match. Use {cmd:group(1)} for the first
set of capturing parentheses. Each name in {cmd:generate()} takes the next
match. In a Stata pattern, {cmd:[0-9]} matches a digit and {cmd:[.]}
matches a literal period. The output is text unless you specify
{cmd:numeric}, which converts
each match using Stata's {cmd:real()} function. The search respects
{cmd:if} and {cmd:in}, keeps all rows, and uses zero API requests.
{cmd:r(N)} counts selected rows with a match and {cmd:askdo undo} restores
the data. {cmd:real()} cannot read text such as {cmd:1,234} or {cmd:7.5%};
those values are left missing, askdo says how many there were, and
{cmd:r(unconverted)} holds the count.{p_end}

{pstd}
Use {cmd:instruction()} when you want AI to classify, translate, or
interpret text. This sends selected nonblank text to your provider.
Try this do-file in an empty Stata session. It creates two made-up survey
answers, asks the AI to classify each business, and lists the results.{p_end}

{p 8 8 2}{cmd:input str40 activity}{p_end}
{p 8 8 2}{cmd:"We bake bread to sell to local shops."}{p_end}
{p 8 8 2}{cmd:"We sell shoes in our store."}{p_end}
{p 8 8 2}{cmd:end}{p_end}
{p 8 8 2}{cmd:askdo enrich activity, generate(sector) reason(why) ///}{p_end}
{p 12 12 2}{cmd:instruction("Classify the main business activity") ///}{p_end}
{p 12 12 2}{cmd:choices("Manufacturing|Retail|Services|Review")}{p_end}
{p 8 8 2}{cmd:list activity sector why, noobs}{p_end}

{p 8 12 2}{cmd:askdo enrich} {it:stringvar} {ifin}{cmd:,}
{opt generate(newvar)} {opt instruction(string)}
[{opt choices(string)} {opt reason(newvar)} {opt batch(#)} {opt allowtext}
{opt provider(name)} {opt model(name)} {opt keyfile(filename)} {opt privacy(level)}]{p_end}

{phang}{bf:Choose the answers and the output.} Use {cmd:if} or {cmd:in} to
work on part of the data. {opt instruction(string)} tells the AI what to do.
{opt generate(newvar)} names the new text variable. {opt reason(newvar)}
adds a second variable with the AI's explanation. Give each output a new
name. You can compare both with the original answer.{p_end}

{phang}{bf:Choose the labels.} List distinct labels separated by a vertical
bar in {opt choices(string)}. Including a label such as {cmd:Review} gives
the AI a choice for unclear answers. Omit this option for free text, such
as a translation.{p_end}

{phang}{bf:Preview what you are sharing.} Inspect the selected source text
before running the command. Under {cmd:privacy(strict)}, or when askdo flags
the variable or finds a possible identifier in the text, add {opt allowtext}
only if you want to send those answers. For a particular service or model use
{opt provider(name)} or {opt model(name)}. If a desktop key is missing,
click {bf:Apply} in setup to send the original request. {bf:Cancel} creates no new
variables. See {help askdo##privacy:Privacy settings}.{p_end}

{phang}{bf:Repeated and blank answers.} Askdo sends identical answers once
per command and copies the result to each matching selected row. {opt batch(#)}
sets the maximum number of different answers per request, from 1 to 50
(default 12). Long answers can make a batch smaller. Askdo adds the named
variables after all batches pass its checks. Blank and unselected rows stay
empty in the outputs. If every selected answer is blank, askdo creates the
empty outputs locally with zero requests and skips key setup.{p_end}

{phang}{bf:Answers that are not sent.} Askdo never sends an answer in an
altered form. If its privacy filters would change an answer (it holds a file
path, a credential, or the name of a protected field; without {opt allowtext}
also an e-mail address or a phone number), that answer is left out, its rows
stay blank, and askdo reports how many there were. {cmd:r(withheld)} counts
the distinct answers and {cmd:r(N_withheld)} the rows. Without
{opt allowtext}, askdo stops before sending anything if an answer holds an
e-mail address or a run of nine or more digits, which is how phone and
identity numbers look in most countries.{p_end}

{phang}{bf:If a run stops part way.} A provider error on one batch stops the
command and no variable is created. The answers already received are kept
for the session, so running the same command again continues from there and
sends only the answers that are still missing. A temporary refusal (the
provider is busy or asks you to slow down) is tried again twice before the
command stops. A reply that is cut off makes askdo halve the batch and send
those answers again.{p_end}

{phang}{bf:A record of how the variable was made.} The new variable carries
the source variable, provider, model, instruction, choices and date in its
characteristics. Type {cmd:char list} {it:newvar}{cmd:[]} to see them. A
model can answer the same text differently on another day, so keep this
record with the data and cite it when you report the variable.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example live pattern:Run: Extract the first two ticket numbers from a note}. Offline. Uses a Java regular expression and stores numeric results.{p_end}
{phang}{stata _askdo_help_example live classify:Run: Code business descriptions and record reasons}. Uses provider credit. Sends selected nonblank example text.{p_end}
{phang}{stata _askdo_help_example live translate:Run: Translate two invented greetings}. Uses provider credit. Explicitly allows the selected text to be sent under strict privacy.{p_end}
{phang}{view askdo_examples_live.do, adopath asis:Read the do-file}.{p_end}

{marker dashboard}{...}
{title:Make a dashboard}

{pstd}Built-in dashboards use the Grid Tool's World Bank colour palette: a navy title band,
gold rule, white panels and blue charts. In tables, group names are left
aligned and numbers are centered under their headings. Stata value labels
supply the group names when available. The dashboard file works offline.
Custom dashboard requests use this theme by default. You can specify another design in the request.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example outputs dashboard_groups:Run: Compare mileage and price by origin}. Select cars, suppress small cells and inspect 90% intervals and source notes.{p_end}
{phang}{stata _askdo_help_example outputs dashboard_coverage:Run: Explore missing repair records}. See overall coverage when no grouping variable is supplied.{p_end}
{phang}{stata _askdo_help_example outputs dashboard_weights:Run: Compare two kinds of dashboard weights}. Build pages with illustrative analytic and probability weights.{p_end}
{phang}{view askdo_examples_outputs.do, adopath asis:Read the do-file}.{p_end}

{marker customdashboard}{...}
{pstd}{bf:Ask for a custom dashboard.} With the example car data from
{help askdo##quick:Quick start} in memory, type the command below. The AI
chooses the charts and controls. Describe any layout, units, weights or
comparisons you want. Add {cmd:run} to build and check the page in the
same command.{p_end}

{p 8 12 2}{cmd:askdo "Build a dashboard of mpg by origin.",} {cmd:///}{break}
{cmd:vars(mpg foreign) run}{p_end}

{pstd}Open {cmd:dashboard.html} from Stata's current folder. To choose
another name, include it in your request, for example {it:save as cars.html}.
To see the actual path immediately after the command, type:{p_end}

{p 8 8 2}{cmd:display "`r(dashboard)'"}{p_end}

{pstd}{bf:Explore every variable.} With the car data loaded, type{p_end}

{p 8 12 2}{cmd:askdo "Build a dashboard of this dataset.",} {cmd:///}{break}
{cmd:vars(_all) run}{p_end}

{pstd}The AI chooses which variables to chart. Askdo also adds a local
variable explorer with every field allowed by your privacy settings. In the
car data, select {cmd:mpg} to see how many cars fall in each mileage range,
then choose {cmd:price} to see the distribution in dollars. The chart changes
offline. The explorer uses all observations and no weights. Neighboring ranges
are combined when a positive count is too small to show. A numeric field with
no data or too few observations has no chart. Askdo also withholds the chart
when its bars could reveal a suppressed count, for example if only one value
is missing and the minimum cell size is two.{p_end}

{pstd}{bf:Compare means by category.} Select {cmd:mpg}, then choose
{cmd:foreign} under {bf:Group by}. Domestic cars average 19.83 mpg (52 cars)
and foreign cars average 24.77 mpg (22 cars). Each bar shows an unweighted
mean with the count of nonmissing mileage values. Choose {bf:None}, the
default, to return to the frequency distribution. You can switch either
selector offline.{p_end}

{pstd}The grouping menu lists eligible numeric fields with 2 to 20 distinct
nonmissing codes that have value labels or are integers. Stata value labels
supply category names when available. A missing grouping category can appear
when its count can be shown. If any cell or its complement would disclose a
small count, askdo withholds the entire comparison.{p_end}

{pstd}For a meaningful text category such as region, run
{cmd:encode region, generate(region_group)} before building the page. Its
category labels will appear in the HTML. The explorer keeps individual text
records out of the page.{p_end}

{pstd}Choose {cmd:make} for text coverage or {cmd:rep78} for missing repair
records. The explorer reports available and missing counts for text and numeric
fields and means for numeric fields when available. It suppresses small cells
and keeps individual text values out of the display. A narrower list, such as
{cmd:vars(mpg foreign)}, limits the fields the AI can use.{p_end}

{pstd}To update an existing HTML page, install the new askdo package and run
the saved all-variable dashboard do-file again. The replay recalculates the
charts locally. If you only kept the HTML, repeat the original dashboard
request. {browse "https://github.com/arehman10/askdo/blob/main/examples/dashboards/auto-variable-chart.do":Get the runnable car example}.{p_end}

{phang}{stata _askdo_help_example outputs custom_all:Run: Chart mileage and compare means by origin}. Uses your configured provider's API credits and a local browser.{p_end}

{pstd}You can also use {cmd:askdo draft} and save the do-file. For
example, enter the following command with the car data loaded in a fresh
output folder. Here {opt saving()} names the code file. Add {opt replace}
if you want to overwrite existing output.{p_end}

{p 8 12 2}{cmd:askdo draft} {cmd:///}{break}
{cmd:"Make a full dashboard of price and mpg.",} {cmd:///}{break}
{cmd:vars(price mpg foreign) saving("cars.do") run replace}{p_end}

{pstd}To rebuild the page with updated data, load a dataset with the same
variables and run {cmd:do cars.do} with askdo installed. The saved code
recalculates the summaries locally without calling a provider. {browse "https://github.com/arehman10/askdo/tree/main/examples/dashboards":See a worked mileage example and its HTML output}. In that example, the
statistic, origin and sort controls update the table and chart together. Hover
over a bar, focus it with the keyboard or tap it to read the value.{p_end}

{pstd}In a live question, use an English instruction such as
{it:build a dashboard} or {it:make a dashboard}. Choose a provider with
{cmd:provider(openai)} or {cmd:provider(claude)}. The first desktop request
opens {help askdo##setup:setup} if you need a key. If the provider reports
that it ran out of room, askdo retries the same request once with a larger
output allowance.{p_end}

{pstd}For a custom dashboard, the provider proposes a summary plan and a page
layout. Askdo reads the plan and uses Java to calculate the summaries from
the data in Stata. The plan can count rows, nonmissing or missing values,
and calculate means, medians, sums, minima, maxima and percentages for 0/1 indicators.
It can group by one variable and weight means, sums or percentages.
Request the median without a weight. A positive weight contributes to a weighted summary. Missing and zero
weights are excluded and negative weights stop the calculation.
The provider designs the HTML, CSS and JavaScript for the
display. Askdo opens the page offline in a local Chrome, Edge or Chromium
browser and tries its controls. If a chart or
control fails a check, askdo can ask the same provider to fix the display.
The calculated values stay on your computer. By default askdo can request
two display fixes. Use {cmd:repair(1)} for one or {cmd:repair(0)} to
check the page without requesting a fix. With {cmd:privacy(strict)}, the
browser still checks the page and skips requests for display fixes.
If the checks still fail, Stata
reports the problem and leaves the final HTML file unwritten.{p_end}

{pstd}If the local browser cannot start, check that Chrome, Edge or Chromium
opens on this computer. Keep the same data and pending dashboard in Stata.
After a live question, retry with {cmd:askdo, run repair(0)}. After an
{cmd:askdo draft} request, use {cmd:askdo draft, run repair(0)}. Both
commands reuse the pending dashboard without a new model request. If startup
keeps failing, ask IT whether the browser permits headless use and local
debugging.{p_end}

{pstd}{bf:Use the built-in dashboard.}{p_end}
{pstd}Write one HTML file that readers can open in a browser. With Stata's
example car data loaded, this command compares price and fuel economy for
domestic and foreign cars. It works without an API key.{p_end}

{p 8 8 2}{cmd:askdo dashboard price mpg, by(foreign) saving("car-prices.html")}{p_end}

{pstd}Open {cmd:car-prices.html} and choose mileage under {bf:Measure}.
Open {bf:Groups} and select the groups you want to see. Under {bf:Compare with},
choose domestic cars. Set {bf:View} to {bf:Difference from reference} to see
how many miles per gallon each group averages above or below them.
The gap is the group mean minus the reference mean. It is shown only when
both means are available. The overall figures at the top always describe
the full eligible sample.{p_end}

{pstd}Use {bf:Order} to sort the groups. Open {bf:Exact summary values} to
see the means and counts for the groups you selected. The CSV uses the
same group filter and order. With all groups selected, it includes a separate
overall row. Click {bf:Reset view} to restore the opening display.
If the chart shows only the first 12 rows,
the table and CSV still include every selected group.{p_end}

{pstd}Without {opt by()}, you can switch between the share of eligible
records with a value and the share with a missing value for each measure.
For example, compare coverage for repair record and mileage with the
same car data.{p_end}

{p 8 8 2}{cmd:askdo dashboard rep78 mpg, saving("car-coverage.html")}{p_end}

{p 8 12 2}{cmd:askdo dashboard} {it:numeric_varlist} {ifin} [{it:weight}]{cmd:,}
{opt saving(filename)} [{opt by(varname)} {opt title(string)}
{opt source(string)} {opt mincell(#)} {opt ci} {opt level(#)} {opt replace}]{p_end}

{phang}{opt saving()} names the {cmd:.html} or {cmd:.htm} file.
Use {opt title()} for the heading and {opt source()} to say where the data
came from. The dashboard uses your variable labels for the measures.
Add {opt replace} to overwrite an existing file.{p_end}

{phang}{opt by()} adds a row for each group. Missing group values form
their own group. Each mean uses the records with a value for that measure.
For a weighted mean, supply {cmd:aweight} or {cmd:pweight}. Zero or missing
weights are excluded. Negative weights cause an error. The counts are
numbers of records, even when the means are weighted.{p_end}

{phang}{opt mincell(#)} sets the minimum number of records, normally 2.
For example, {cmd:mincell(5)} hides groups with fewer than five eligible
records. Within a displayed group it hides a measure's mean if fewer than five
records have a value for it. The same rule applies to the overall mean,
which can include records from hidden groups.{p_end}

{pstd}Click an underlined mean to see the variable, sample restrictions,
excluded records, contributing rows and weights. The panel gives the Stata
command to recreate the dashboard. Switch measures or click a different
group to inspect its own calculation.{p_end}

{phang}{opt ci} adds a confidence interval to the calculation panel using
Stata's {help mean} command. {opt level(#)} changes the confidence level.
For a stratified or clustered survey, use a {help askdo##blocks:report indicator}
with {opt svy} to account for the declared survey design.{p_end}

{pstd}To include a definition or a source for a particular variable,
attach it before building the dashboard or report. For example:{p_end}
{p 8 8 2}{cmd:char mpg[askdo_definition] "Miles traveled per US gallon"}{p_end}
{p 8 8 2}{cmd:char mpg[askdo_source] "Stata's 1978 auto example"}{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example outputs custom_live:Run: Build a custom dashboard with OpenAI}. Uses your OpenAI API credits and a local browser. Allows one display repair.{p_end}
{phang}{stata _askdo_help_example outputs custom_draft:Run: Save a Claude dashboard and its do-file}. Uses your Claude API credits and a local browser. Allows two display repairs.{p_end}
{phang}{stata _askdo_help_example outputs custom_preview:Run: Preview a custom dashboard do-file}. Uses your configured provider's API credits. Strict privacy and a zero repair allowance apply.{p_end}
{phang}{view askdo_examples_outputs.do, adopath asis:Read the do-file}.{p_end}

{marker gpsmap}{...}
{title:Map GPS points in HTML}

{pstd}{cmd:askdo map} {it:latitude longitude} {ifin},
{cmd:saving(}{it:filename.html}{cmd:)}
[{cmd:by(}{it:group}{cmd:)} {cmd:label(}{it:point_label}{cmd:)}
{cmd:title(}{it:text}{cmd:)} {cmd:background(}{it:image}{cmd:)}
{cmd:bounds(}{it:south west north east}{cmd:)} {cmd:credit(}{it:text}{cmd:)}
{cmd:basemap(}{it:embedded}|{it:none}|{it:street}|{it:hybrid}{cmd:)} {cmd:replace}]{p_end}

{pstd}Give latitude first and longitude second, in decimal degrees. Each selected observation
with both coordinates becomes a point on the Leaflet map. Open the saved HTML in a browser
to zoom, click points and switch layers. Use {cmd:by()} to colour points by a numeric or
string variable and {cmd:label()} to choose the text shown when you click a point.
Numeric variables use their Stata value labels where available.{p_end}

{pstd}To show a basemap when a reader double-clicks the HTML, supply a PNG or JPEG in
{cmd:background()} and its geographic extent in {cmd:bounds()}. The four numbers are
southern latitude, western longitude, northern latitude and eastern longitude, in decimal
degrees. Use a north-up Web Mercator (EPSG:3857) image covering your points, up to
16 MiB and 24 megapixels. The background covers that region as you pan and zoom.
{cmd:credit()} shows the source on the map. Askdo embeds the image and selects it when
the HTML opens. The Washington, DC example below works even with the browser offline.{p_end}

{pstd}Without an image, the offline view shows a coordinate grid. Use {cmd:basemap(none)}
to start on the grid explicitly. The HTML includes the coordinates and labels of the selected observations.
Anyone who has the file can read them. OpenAI and Claude receive no data from this command.{p_end}

{pstd}For an online background, serve the HTML on a website or localhost.
{cmd:basemap(street)} offers OpenStreetMap streets. {cmd:basemap(hybrid)} offers
Google satellite imagery with roads and place names. For Google, enter a browser key
enabled for Google's Map Tiles API and restricted to your website. The browser requests tiles
for the displayed area. Google may charge for use. The exported file contains no Google key.
You can switch to the embedded map or the coordinate grid from the Layers control.{p_end}

{phang}{stata _askdo_help_example outputs map_local:Run: Map 12 invented fieldwork visits on a Washington, DC basemap}.
Open the saved HTML to see the points against the embedded geography.{p_end}
{phang}{stata _askdo_help_example outputs map_street:Run: Create the street-map version}.{p_end}
{phang}{stata _askdo_help_example outputs map_hybrid:Run: Create the Google Hybrid version}.
Generating the file in Stata makes no network request.{p_end}

{pstd}{cmd:r(N)} gives the number of mapped points, {cmd:r(N_missing)} counts
selected observations missing either coordinate, and {cmd:r(filename)} gives the saved path.
The command stops if a complete coordinate pair falls outside the latitude or longitude range.{p_end}

{marker graphs}{...}
{title:Draw a graph}

{pstd}With the example car data loaded, compare average mileage by origin.
The dots mark the means. The lines show their confidence intervals.{p_end}

{p 8 8 2}{cmd:askdo graph mpg, by(foreign) saving("mileage.png")}{p_end}

{pstd}To see how price varies with weight across individual cars, draw a
scatterplot. Give the vertical variable first and the horizontal variable
second.{p_end}

{p 8 8 2}{cmd:askdo graph price weight, type(scatter)}{p_end}

{p 8 12 2}{cmd:askdo graph} {it:y} {ifin} [{it:weight}]
[{cmd:,} {opt by(varname)} {opt type(dot|bar)} {opt svy} {opt level(#)}
{opt noci} {opt title(string)} {opt notitle} {opt xtitle(string)}
{opt note(string)} {opt name(graphname)} {opt saving(filename)} {opt replace}]{p_end}

{p 8 12 2}{cmd:askdo graph} {it:y x} {ifin}{cmd:,} {opt type(scatter)}
[{opt title(string)} {opt notitle} {opt xtitle(string)} {opt note(string)}
{opt name(graphname)} {opt saving(filename)} {opt replace}]{p_end}

{phang}{opt type(bar)} draws horizontal bars for the means. Each group has
its own labeled row. Add {opt noci} to hide the intervals on a mean graph.
{opt level(#)} changes the confidence level from Stata's current setting.
The scatterplot uses unweighted records with values for both variables.{p_end}

{phang}{opt xtitle()} labels the horizontal axis, for example
{cmd:xtitle("Miles per gallon")}. Use {opt title()} to set a heading, or
{opt notitle} to leave room for a heading in your report. {opt note()} adds
a line below the plot. {opt name()} keeps the graph under a name in Stata.
{opt saving()} writes a file. Use {cmd:.gph} to edit the graph later,
{cmd:.png} for an image, or {cmd:.pdf} for a figure that stays sharp when
enlarged. {opt replace} allows an existing graph name or file to be reused.{p_end}

{pstd}For other graph types, describe what you want in a live question or
a draft. You can ask for a histogram, a time series, or a specific style
such as Asjad Naqvi's. Askdo can use Stata's own graphics and installed
community commands.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example outputs graph_means:Run: Plot average mileage with 90% intervals}. Save a titled dot plot as PNG.{p_end}
{phang}{stata _askdo_help_example outputs graph_bar:Run: Save an editable horizontal bar chart}. Write a Stata graph file with the intervals and title suppressed.{p_end}
{phang}{stata _askdo_help_example outputs graph_scatter:Run: Plot price against weight}. Export the unweighted scatterplot to PDF.{p_end}
{phang}{stata _askdo_help_example outputs graph_weights:Run: Plot weighted means and a survey subpopulation}. Try analytic, frequency and probability weights and a design declared with svyset.{p_end}
{phang}{view askdo_examples_outputs.do, adopath asis:Read the do-file}.{p_end}

{marker brief}{...}
{title:Write a short Word report}

{pstd}With the example car data loaded, make an editable Word document.
The first variable supplies the opening sentence and graph when it has
usable data. The table lists the mean, confidence interval and number
of records for every variable.{p_end}

{p 8 8 2}{cmd:askdo report mpg price using "cars.docx", by(foreign)}{p_end}

{p 8 12 2}{cmd:askdo report} {it:numeric_varlist} {ifin} {cmd:using} {it:filename.docx}
[{it:weight}] [{cmd:,} {opt by(varname)} {opt svy} {opt level(#)}
{opt title(string)} {opt note(string)} {opt format(%fmt)} {opt replace}]{p_end}

{phang}{opt by()} adds estimates for each group alongside the overall
estimate. {opt title()} sets the heading. {opt note()} adds a source or
interpretation. {opt format()} controls the display of numbers. The
default {cmd:%12.2fc} uses two decimal places and thousands separators.
Save any open {helpb putdocx} document before starting. Add {opt replace}
to overwrite an existing brief.{p_end}

{pstd}{bf:Weights and confidence intervals for mean graphs and Word briefs.}
Both commands accept {cmd:aweight}, {cmd:fweight}, or {cmd:pweight}.
For survey data, declare the design and weights with {helpb svyset}, then
add {opt svy} to the graph or brief command. Askdo uses
{cmd:svy, subpop(): mean} for the selected records and each group so the
intervals account for the survey design. With {opt by()}, even the overall
mean excludes records whose group is missing. Each measure uses its own
available observations. An interval can be missing even when a mean is
available.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example outputs brief_grouped:Run: Make a Word brief on mileage and price}. Select cars, group by origin, change the confidence level and format the estimates.{p_end}
{phang}{stata _askdo_help_example outputs brief_weights:Run: Make weighted and survey Word briefs}. Compare the three weight syntaxes with a survey-design subpopulation.{p_end}
{phang}{view askdo_examples_outputs.do, adopath asis:Read the do-file}.{p_end}

{marker tables}{...}
{title:Export a model table}

{pstd}Fit a model, then export its coefficients, confidence intervals and
sample size. With the example car data loaded, these commands write an
Excel table with the coefficients for mileage and weight.{p_end}

{p 8 8 2}{cmd:regress price mpg weight}{p_end}
{p 8 8 2}{cmd:askdo table using "price-model.xlsx", keep(mpg weight)}{p_end}

{p 8 12 2}{cmd:askdo table} [{it:stored_estimates}] {cmd:using} {it:filename}
[{cmd:,} {opt keep(coeflist)} {opt title(string)} {opt note(string)}
{opt format(%fmt)} {opt replace}]{p_end}

{pstd}To compare models side by side, store each one after fitting it.
List their names in the order you want the columns to appear.{p_end}

{p 8 8 2}{cmd:regress price mpg}{p_end}
{p 8 8 2}{cmd:estimates store Base}{p_end}
{p 8 8 2}{cmd:regress price mpg weight, vce(robust)}{p_end}
{p 8 8 2}{cmd:estimates store Adjusted}{p_end}
{p 8 8 2}{cmd:askdo table Base Adjusted using "models.docx"}{p_end}

{pstd}{opt keep()} selects coefficients by their {helpb etable} names.
{opt title()} sets the heading and {opt note()} adds a note under the table.
The filename selects Word ({cmd:.docx}), Excel ({cmd:.xlsx}), LaTeX
({cmd:.tex}), or HTML ({cmd:.html}). Use {opt replace} to overwrite a file.
Your current estimates and Stata's active table collection remain available.{p_end}

{pstd}Coefficients and intervals are shown with three decimals
({cmd:%9.3f}). When a coefficient is smaller than 0.0005, three decimals
would print it as 0.000, so the table switches to three significant digits
({cmd:%9.3g}) and says so. {opt format(%fmt)} sets the format yourself, for
example {cmd:format(%12.5f)}.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example outputs table_current:Run: Export the current regression to Excel}. Choose coefficients, number format, heading and note.{p_end}
{phang}{stata _askdo_help_example outputs table_models:Run: Export two stored models side by side}. Write Word, HTML and LaTeX versions.{p_end}
{phang}{view askdo_examples_outputs.do, adopath asis:Read the do-file}.{p_end}

{marker book}{...}
{title:Build a report with several parts}

{pstd}Use {cmd:askdo report} to put text, numbers, graphs and tables in one
document. Add them in reading order. Stata keeps a copy of each result when
you add it, so you can run another analysis before saving the report.
For a Word document with a graph and a table of means in one command,
see {help askdo##brief:Make a Word brief}.{p_end}

{pstd}{help askdo##blocks:Add headings, text, numbers, and graphs} |
{help askdo##booktables:Add a table} | {help askdo##export:Save or close the report}.{p_end}

{p 4 8 2}{bf:1. Start a report.} In a fresh Stata session, load the example
car data and give the report a title.{p_end}
{p 8 8 2}{cmd:sysuse auto}{p_end}
{p 8 8 2}{cmd:askdo report begin, title("Car mileage")}{p_end}

{p 4 8 2}{bf:2. Add the results.} The section below shows the average
mileage and a graph comparing domestic and foreign cars. In HTML, click
the mileage figure to see how it was calculated.{p_end}
{p 8 8 2}{cmd:askdo report section, title("Fuel economy")}{p_end}
{p 8 8 2}{cmd:askdo report kpi mpg, label("Mean miles per gallon") format(%5.1f)}{p_end}
{p 8 8 2}{cmd:graph box mpg, over(foreign) name(mileage)}{p_end}
{p 8 8 2}{cmd:askdo report graph, name(mileage) ///}{p_end}
{p 12 12 2}{cmd:alt("Mileage of domestic and foreign cars")}{p_end}

{p 4 8 2}{bf:3. Save the report.} Open {cmd:car-mileage.html} in your browser.
To make a Word or PDF copy, run {cmd:askdo report save} with a new filename
ending in {cmd:.docx} or {cmd:.pdf} before you run {cmd:cancel}.{p_end}
{p 8 8 2}{cmd:askdo report save using "car-mileage.html"}{p_end}
{p 8 8 2}{cmd:askdo report cancel}{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example outputs book_start:Run: Start a report and add its first section}. Replace a practice outline, add a subtitle and author, save the page and close the example book.{p_end}
{phang}{view askdo_examples_outputs.do, adopath asis:Read the do-file}.{p_end}

{marker blocks}{...}
{title:Add headings, text, numbers and graphs}

{p 8 12 2}{cmd:askdo report begin,} {opt title(string)}
[{opt subtitle(string)} {opt author(string)} {opt replace}]{p_end}
{pstd}One report can be open at a time. Save the current report before using
{opt replace} to start a new one.{p_end}

{p 8 12 2}{cmd:askdo report section,} {opt title(string)} [{opt text(string)}]{p_end}
{p 8 12 2}{cmd:askdo report text,} {opt body(string)}{p_end}
{pstd}Use {cmd:section} for a heading and an optional opening sentence.
Use {cmd:text} for a paragraph anywhere in the report.{p_end}

{p 8 12 2}{cmd:askdo report kpi} {it:numeric_variable} {ifin} [{it:weight}]
[{cmd:,} {opt label(string)} {opt format(%fmt)} {opt note(string)}
{opt svy} {opt level(#)}]{p_end}
{pstd}Give a variable to calculate its mean from the data in memory.
The HTML report lets readers click the result to see its source,
sample counts, weight and confidence interval. Supply an {cmd:aweight},
{cmd:fweight} or {cmd:pweight} directly, or set up the design with
{help svyset} and add {opt svy}. With {opt svy}, {cmd:if} and {cmd:in}
select a survey subpopulation. Use {opt level(#)} to change the confidence
level. The optional {cmd:askdo_definition} and {cmd:askdo_source} variable
characteristics are shown in {help askdo##dashboard:Make a dashboard}.{p_end}

{p 8 12 2}{cmd:askdo report kpi,} {opt label(string)} {opt value(string)}
[{opt format(%fmt)} {opt note(string)}]{p_end}
{pstd}Use {opt value()} to enter a number or text yourself. Give it a
label with units. Set the decimal places with {opt format()} for a numeric
value, or supply text such as {cmd:value("14.2 hours")}. A {opt note()}
appears below the value.{p_end}

{p 8 12 2}{cmd:askdo report graph} [{cmd:,} {opt name(graphname)}
{opt title(string)} {opt note(string)} {opt alt(string)}]{p_end}
{pstd}Add the current Stata graph or select a named graph with {opt name()}.
Use {opt note()} for a source or explanation and {opt alt()} for a short
description that screen readers can read in HTML and Word. In HTML readers
can enlarge the figure. Recent {cmd:askdo graph} mean plots with up to
120 rows can also rearrange their labels on a narrow screen.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example outputs book_start:Run: Add a heading and a paragraph}. Combine a report title, section introduction and body text.{p_end}
{phang}{stata _askdo_help_example outputs book_indicators:Run: Add calculated and manually entered figures}. Compare a subgroup mean, a numeric target and a text indicator.{p_end}
{phang}{stata _askdo_help_example outputs book_weights:Run: Add weighted and survey indicators}. See three weight types and an example survey design.{p_end}
{phang}{stata _askdo_help_example outputs book_graphs:Run: Add named and current graphs}. Add titles, a source note and accessible graph descriptions.{p_end}
{phang}{view askdo_examples_outputs.do, adopath asis:Read the do-file}.{p_end}

{marker booktables}{...}
{title:Add a table to the report}

{p 4 8 2}{bf:Selected observations.} Give the variables in the order you
want the columns. The table shows the first 20 selected observations in
their current order. Use {opt rows(#)} for a different positive number.
These are individual records, so choose fields you can share. Variable
labels supply the headings. By default the table shows value labels where
available. Use {opt format()} to show numeric codes in a chosen format.{p_end}
{p 8 12 2}{cmd:askdo report table} {varlist} {ifin} [{cmd:,} {opt rows(#)}
{opt format(%fmt)} {opt title(string)} {opt note(string)}]{p_end}

{p 4 8 2}{bf:A Stata matrix.} Supply the name of a matrix. The table keeps
its row and column names. The default numeric format is {cmd:%10.3g}.{p_end}
{p 8 12 2}{cmd:askdo report table,} {opt matrix(matname)} [{opt format(%fmt)}
{opt title(string)} {opt note(string)}]{p_end}

{p 4 8 2}{bf:Model results.} Run a model, then use {cmd:estimates(.)} to add
its coefficients, confidence intervals and sample size. To compare saved
models, list their names inside {opt estimates()}. Use {opt keep()} to
choose coefficients. Your current estimates stay available in Stata.{p_end}
{p 8 12 2}{cmd:askdo report table,} {opt estimates(names)} [{opt keep(coeflist)}
{opt title(string)} {opt note(string)}]{p_end}
{pstd}For example, with the car data loaded and a report open:{p_end}
{p 8 8 2}{cmd:regress price mpg weight}{p_end}
{p 8 8 2}{cmd:askdo report table, estimates(.) keep(mpg weight)}{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example outputs book_rows:Run: Add selected rows and a correlation matrix}. Compare value labels, numeric codes and formatted matrix entries.{p_end}
{phang}{stata _askdo_help_example outputs book_models:Run: Add current and stored regression results}. Select coefficients and compare two models in the same report.{p_end}
{phang}{view askdo_examples_outputs.do, adopath asis:Read the do-file}.{p_end}

{marker export}{...}
{title:Save or close the report}

{p 8 12 2}{cmd:askdo report save using} {it:filename} [{cmd:,} {opt replace}]{p_end}
{p 8 12 2}{cmd:askdo report cancel}{p_end}

{pstd}The filename sets the format. HTML ({cmd:.html} or {cmd:.htm}) opens
offline in a browser. Readers can sort and filter tables of observations
and matrices, and download the displayed rows of any table as CSV. Choose
{cmd:.docx} for an editable Word file or {cmd:.pdf} for a fixed page layout.
Before exporting to Word or PDF, finish any document of the same type that
you already have open in Stata with {cmd:putdocx} or {cmd:putpdf}.{p_end}

{pstd}Use {opt replace} to overwrite the named file. After saving, you can
add more results or save another copy. If saving fails, the report is still
open. {cmd:cancel} discards the copy in memory. Files you have saved stay
on disk. Keep the commands in a do-file to rebuild the report later.{p_end}

{pstd}Once a report has been saved and nothing has been added since,
{cmd:askdo report begin} starts the next one without {opt replace}, so a
do-file that builds a report can be run again. If you added something after
the last save, {cmd:begin} stops and asks for {opt replace}, so unsaved work
is not lost by accident.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example outputs book_export:Run: Export one report to HTML, Word and PDF}. Save again after adding a paragraph, then close the example report.{p_end}
{phang}{view askdo_examples_outputs.do, adopath asis:Read the do-file}.{p_end}

{marker compare}{...}
{title:Why did my coefficient change?}

{pstd}Use {cmd:askdo compare} when adding controls to an ordinary linear
regression changes the coefficient you care about. Askdo fits the base model
first on its own sample and then on the rows the expanded model uses. The
first change shows what happened when the sample changed. The second shows
what happened when you added the controls on those same rows.{p_end}

{p 8 12 2}{cmd:askdo compare} {it:outcome exposure} {ifin} [{it:weight}]
{cmd:,} {opt add(varlist)} [{opt base(varlist)} {opt vce(type)}
{opt id(varlist)} {opt saving(filename)} {opt replace}]{p_end}

{p 8 8 2}{cmd:sysuse auto, clear}{p_end}
{p 8 8 2}{cmd:askdo compare price mpg, base(weight) add(rep78) id(make)}{p_end}

{pstd}Here {cmd:price} is the outcome and {cmd:mpg} is the coefficient to
compare. {opt base()} lists controls in both models. {opt add()} lists the
extra controls. Both accept Stata factor variables. You can use analytic,
frequency, importance or probability weights with Stata's usual weight
syntax. Add {cmd:vce(robust)} or {cmd:vce(cluster clustervar)} when needed.
The displayed row counts count observations, including when a frequency
weight represents several units.{p_end}

{pstd}{opt id()} displays the IDs of up to 20 excluded rows. Add
{cmd:saving("excluded.csv")} to save all excluded rows with their original row
numbers and any IDs you selected. {opt replace} lets you overwrite an existing
list. The output includes the commands for the three fits. Your data and
previously active estimates remain available.{p_end}

{pstd}Type {cmd:return list} for the results. {cmd:r(sample_change)} and
{cmd:r(controls_change)} add up to {cmd:r(total_change)}. {cmd:r(b_original)},
{cmd:r(b_common)} and {cmd:r(b_expanded)} are the three coefficients.
{cmd:r(N_original)}, {cmd:r(N_common)} and {cmd:r(N_dropped)} are row counts.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example research compare:Run: Explain a coefficient change and list excluded cars}. Local. Inspect the saved CSV and the three slopes.{p_end}
{phang}{stata _askdo_help_example research compare_weights:Run: Compare analytic, importance and survey weights}. Local. Includes robust and clustered standard errors.{p_end}
{phang}{view askdo_examples_research.do, adopath asis:Read the do-file}.{p_end}

{marker harmonize}{...}
{title:Compare indicator definitions across waves}

{pstd}Start with one codebook table per wave in CSV, Stata, Excel or Word format.
For Excel, put it on the first sheet. For Word, put the column names in a
header row of each questionnaire table; a title row above it is fine. A Word
row without a source gets a reference to its original table and row. Merged
cells are read in their grid position, a cell merged down several rows
repeats its text, and a row merged across the whole table is treated as a
section title and skipped. Askdo prints a note when it skips a table or a
row, or when a cell uses Word's automatic list numbering, whose numbers are
not stored as text.
Each row describes one indicator. Use the same text ID for a candidate match
in both waves, even when the survey question numbers differ.{p_end}

{p 8 12 2}{cmd:askdo harmonize using} {it:"first codebook"}{cmd:,}
{opt against(filename)} {opt saving(filename)} [{opt replace}]{p_end}

{pstd}Give both tables these column names, in upper or lower case. Store each as text.{p_end}
{phang}{cmd:indicator} is the unique common ID. For example, use
{cmd:outage_hours} for the same candidate indicator in both tables.{p_end}
{phang}{cmd:question} is the wording that respondents saw.{p_end}
{phang}{cmd:universe} identifies who answered and any skip rule.{p_end}
{phang}{cmd:codes} describes response options and their numeric codes.{p_end}
{phang}{cmd:unit} gives the unit or scale. For a yes/no item,
you might write {cmd:binary}.{p_end}
{phang}{cmd:source} is optional. Put the questionnaire item or page here
so a reviewer can find the original.{p_end}

{p 8 8 2}{cmd:askdo harmonize using "wave1.csv", against("wave2.dta") saving("review.csv")}{p_end}

{pstd}The CSV keeps both waves' text side by side. It flags changed fields,
missing definitions, and indicators that appear in one wave. It ignores
differences in spacing. Use the {cmd:decision} and {cmd:notes} columns to
record whether pooling makes sense and why. {opt replace} overwrites an
earlier review sheet, including decisions entered in it. The input tables
and data in memory stay intact. The sheet is UTF-8. When it holds text
outside plain ASCII, such as Urdu or Arabic, it starts with a byte-order
mark so that Excel opens it correctly.{p_end}

{pstd}{cmd:return list} shows the counts in {cmd:r(N)}, {cmd:r(N_same)},
{cmd:r(N_changed)}, {cmd:r(N_incomplete)}, {cmd:r(N_only1)} and
{cmd:r(N_only2)}. {cmd:r(file)} gives the review sheet's path.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example research codebooks:Run: Compare a CSV codebook with a Stata dataset}. Local. Read the generated decision sheet.{p_end}
{phang}{stata _askdo_help_example research office_codebooks:Run: Compare an Excel sheet with a Word questionnaire table}. Local. Run with no Word document open in Stata's putdocx.{p_end}
{phang}{view askdo_examples_research.do, adopath asis:Read the do-file}.{p_end}

{marker run_receipt}{...}
{title:Plan, record, and verify a run}

{pstd}Use these local commands with a reviewed do-file, whether it came
from {cmd:askdo draft} or you wrote it yourself. The commands do not run
the do-file, install packages, or contact a provider.{p_end}

{p 8 12 2}{cmd:askdo bundle plan using analysis.do, saving(plan.json)}
{cmd:kind(synthetic) inputs(input.dta) outputs(audit.csv table.csv)}
{cmd:checks(expected.csv) audit(audit.csv)}{p_end}
{p 8 12 2}{cmd:do analysis.do}{p_end}
{p 8 12 2}{cmd:askdo bundle record using plan.json, saving(receipt.json)}{p_end}
{p 8 12 2}{cmd:askdo bundle verify using receipt.json, plan(plan.json)}{p_end}

{phang}{cmd:plan} saves fingerprints for the selected do-file, inputs, and
discoverable or explicitly declared dependencies. Set {cmd:kind(synthetic)},
{cmd:kind(approved)}, or {cmd:kind(unavailable)}. Use {cmd:requires()} for
dependencies hidden behind macros or called scripts. Optional {cmd:goal()},
{cmd:design()} and {cmd:settings()} record your purpose, sample and methods,
and relevant execution settings.{p_end}
{phang}Name files relative to the plan folder in {cmd:inputs()},
{cmd:outputs()}, {cmd:checks()} and {cmd:audit()}. Quote each individual
filename containing spaces. The plan and receipt must be new files and
kept together. Use new output paths. These commands verify declared files,
not unknown side effects. Keep receipts and logs private when they contain
sensitive information.{p_end}
{phang}Use {cmd:checks()} and {cmd:audit()} together or omit both. The
expected CSV header is {cmd:metric,expected,abs_tol}. The generated audit
CSV header is {cmd:metric,actual}; name it in {cmd:outputs()}. Use unique,
simple metric names and finite decimal values. Declare tolerances and
results independently before running the do-file.{p_end}
{phang}For exact checks use {cmd:benchmarks(sample.csv expected_sample.csv report.html expected_report.html)}.
Give each output followed by its independently prepared reference. Both
the sample manifest and the final report must be in {cmd:outputs()}.
Use stable IDs and sort the sample manifest. Exact comparison checks the
whole file byte for byte, including formatting. Prefer deterministic files;
for output with timestamps or other changing metadata, validate the
published values separately and do not call the unexamined file checked.{p_end}
{phang}Optional {cmd:invocation(observed_args.txt expected_args.txt)} compares
the arguments written by the reviewed do-file with a predeclared argument
file. Include the observed file in {cmd:outputs()}. Write arguments in a
stable format, one per line, and never include credentials. This checks the
reported arguments; it does not prove what was executed. A reviewed
entry-point do-file with fixed arguments and sealed helper do-files is
another way to make the intended invocation explicit.{p_end}
{phang}The receipt labels outputs as {cmd:numeric_audit}, {cmd:exact_reference},
{cmd:reported_arguments}, or {cmd:fingerprint_only}. A fingerprint-only
file is tracked for later changes, not checked for correctness. Only
declared comparisons contribute to {cmd:checks_passed}.{p_end}
{phang}{cmd:record} does not attest execution. It compares the audit with
the declared checks and records fingerprints for available outputs.
{cmd:verify} compares current evidence with an existing receipt, without
rewriting it. A changed input, output, do-file, dependency, or Stata
environment can make a previous receipt stale.{p_end}
{phang}Check {cmd:r(status)} in a do-file. Common values are
{cmd:checks_passed}, {cmd:checks_failed}, {cmd:invalid_audit},
{cmd:missing_outputs}, {cmd:outputs_unchecked}, {cmd:blocked}, and
{cmd:stale}. {cmd:r(kind)} is the input kind; {cmd:r(evidence)} is the file.
Matching the declared checks does not validate the research design or
prove other side effects did not occur.{p_end}


{marker bundle}{...}
{title:Share and replay an analysis}

{pstd}Start with a do-file you have reviewed and run. Keep its inputs and
reference outputs in the do-file's folder or a folder beneath it. Use
relative paths inside the do-file so a coauthor can run it elsewhere.
Askdo can collect these files in a new folder and replay the analysis in
a fresh Stata session on Windows. No provider key is needed.{p_end}

{p 8 12 2}{cmd:askdo bundle using} {it:"analysis.do"}{cmd:,}
{opt saving(folder)} {opt outputs(files)} [{opt inputs(files)}
{opt external(files)} {opt instructions(text)} {opt requires(commands)}
{opt replay} {opt timeout(seconds)}]{p_end}
{p 8 12 2}{cmd:askdo bundle replay using} {it:"bundle folder"}
[{cmd:,} {opt datafrom(folder)} {opt timeout(seconds)}]{p_end}

{pstd}For example, suppose {cmd:analysis.do} reads {cmd:firms.dta} and
writes {cmd:results.csv} in the same folder. Once all three files exist,
run this from that folder.{p_end}

{p 8 8 2}{cmd:askdo bundle using "analysis.do", saving("team") inputs("firms.dta") outputs("results.csv") replay}{p_end}

{phang}{opt saving()} names a new folder. {opt outputs()} lists existing
results to compare on replay. {opt inputs()} lists data or additional
do-files to include. Separate paths with spaces and quote names containing
spaces.{p_end}
{phang}{opt external()} lists inputs you cannot redistribute. Askdo records
their names and file fingerprints. Use {opt instructions()} to tell your
coauthor how to obtain them. On replay, {opt datafrom()} points to the folder
holding those files with the same relative paths.{p_end}
{phang}{opt requires()} lists additional user-written commands the analysis
needs. Include indirect dependencies too, for example {cmd:requires(csdid drdid)}.
Your coauthor needs to install the recorded dependencies.{p_end}
{phang}{opt replay} immediately runs the packaged code. To replay later,
type {cmd:askdo bundle replay using "team"}. {opt timeout()} allows 1 to
86,400 seconds per Stata process. The default is 600.{p_end}

{pstd}The bundle includes a README and a manifest describing the files,
Stata environment and detected dependencies. Each replay saves its report
and Stata log under {cmd:replays/}. A match means the file contents agree
byte for byte. For reproducible comparisons, include a CSV of estimates
when a document or graph format embeds changing dates. Set the seed in your
do-file if it uses random draws.{p_end}

{pstd}{cmd:r(bundle)} gives the bundle folder. After a successful replay,
{cmd:r(report)} points to the replay report. {cmd:r(status)} is
{cmd:created} or {cmd:matched}.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example research bundle:Run: Bundle and replay a small analysis}. Windows. Makes a handoff folder, supplies an external input and checks the CSV in a second Stata process.{p_end}
{phang}{view askdo_examples_research.do, adopath asis:Read the do-file}.{p_end}

{marker privacy}{...}
{title:What the AI can see}

{pstd}Type {cmd:askdo privacy} to see the current setting. Use one of the
commands below to set it for this Stata session. To change it for a single
request, add {opt privacy(level)} to the question, draft, or text command.{p_end}

{phang}{cmd:askdo privacy standard} is the default. For a live question the
AI can see eligible variable names, storage types, and labels. Its summary
tool can send counts, means, and standard deviations rounded to three
significant digits for variables with at least five nonmissing observations.{p_end}

{phang}{cmd:askdo privacy strict} limits the variable information to names
and storage types. Stata keeps numerical summaries and command results local.
Use this when you want help writing code and will read the results yourself.{p_end}

{phang}{cmd:askdo privacy open} allows exact summaries. The AI may also
receive numerical results it requests from a Stata command, such as model
coefficients, if the dataset has no protected fields.{p_end}

{pstd}The privacy level, the fields you mark and the exceptions you make
last for the Stata session. {cmd:clear all} and {cmd:discard} do not reset
them. They do end the live conversation, the saved draft and a report that
is open, and a key typed for the session has to be entered again.{p_end}

{phang}{bf:Protect identifiers.} Type {cmd:askdo pii} to see which fields
askdo treats as personal identifiers. It flags a field when its name or label
contains a word such as id, name, phone, e-mail or address, and when its name
looks like a key ({cmd:hhid}, {cmd:caseid}, {cmd:id2}, {cmd:cnic}, {cmd:lat}).
The list is a starting point: check it against your data. To protect a field
it missed, mark it. For example, if your dataset contains {cmd:firm_code} and
{cmd:contact}, type {cmd:askdo pii firm_code contact}. Use
{cmd:askdo pii contact, off} to remove a manual mark.{p_end}

{pstd}If askdo flags a field that is not an identifier, such as
{cmd:mobile_money} or a variable labelled "uses e-mail", type
{cmd:askdo pii mobile_money, off}. That makes an exception for the session
and the AI can see the field again. Marking a field again ends its
exception. {cmd:askdo pii, clear} removes all manual marks and all
exceptions. When a question names a protected field, or lists one in
{opt vars()}, askdo says which fields were held back. Changing these
settings invalidates earlier AI conversations or drafts for requests that
rely on the old privacy settings.{p_end}

{phang}{bf:Use a key in a do-file.} Suppose {cmd:id} identifies the panel in
your data. With standard or open privacy, select it explicitly in your
draft request.{p_end}

{p 8 8 2}{cmd:askdo draft "Regress y on x with standard errors clustered by id", vars(y x id)}{p_end}

{pstd}For eligible key fields, the provider sees a temporary variable name.
Askdo sends no data values or variable label from that column. The do-file
you inspect, save or run uses your original variable name. Strict privacy
and fields you mark with {cmd:askdo pii} retain their existing exclusions.
If the request selects a particular identifier value, askdo can stop before
contacting the provider. Apply that restriction locally in Stata before
requesting the analysis. Use {cmd:askdo privacy, last} to inspect the most
recent request the provider received.{p_end}

{phang}{bf:Check what was sent.} {cmd:askdo privacy, last} displays the
latest request sent under the current settings. For {cmd:askdo enrich}, this
can include survey text you agreed to share. A Stata log can record it. In a
question or a draft request, askdo replaces recognized credentials and local
file paths with a marker and sends the rest of the sentence unchanged; a web
address is not a local path and is sent as written. A survey answer that
holds one of these is not sent at all (see
{help askdo##enrich:Turn text answers into new variables}). With {opt allowtext}, identifiers
inside selected answers can reach the provider. Read the text before sharing it.{p_end}

{marker providerstorage}{...}
{phang}{bf:What OpenAI can retain.} The privacy level controls what askdo
sends. At every privacy level, including strict, askdo requests storage
for OpenAI Responses API calls by default. This includes questions, drafts,
follow-ups and any review or repair requests. To opt out for future calls in
this session, use {help askdo##openai_store:askdo setup openai, store(off)}.
OpenAI says it normally keeps stored responses for at least 30 days. For
organizations with Zero Data Retention enabled, OpenAI treats the storage
flag as false. Separate rules cover abuse-monitoring logs. See
{browse "https://developers.openai.com/api/docs/guides/your-data":OpenAI's data controls}.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example live private_request:Run: Inspect a drafting request under strict privacy}. Uses provider credit. Prints the latest outbound request for the public example data.{p_end}
{phang}{stata _askdo_help_example live identifiers:Run: Mark an identifier and review an exception}. Offline. Run in a fresh session with no existing manual marks or exceptions.{p_end}
{phang}{stata _askdo_help_example live privacy_levels:Run: Inspect the three session privacy levels}. Offline. Restores the original level. Changing levels clears earlier conversation and draft state.{p_end}
{phang}{view askdo_examples_live.do, adopath asis:Read the do-file}.{p_end}

{marker undo}{...}
{title:Undo changes and fix errors}

{pstd}If an askdo command changed your dataset, type {cmd:askdo undo} to
restore the data in that frame to the state before the most recent change
made by a live command, a draft, or text coding. There is one undo step.
A read-only analysis leaves that step available. Undo also clears the
live conversation. Files, graphs, results from models, and other frames
are outside this undo step.{p_end}

{pstd}The undo step is a copy of the dataset held in a frame whose name
starts with {cmd:_askdo_}. It needs as much memory as the data and is
replaced by the next change, or removed by {cmd:askdo undo}. It survives
{cmd:discard}. {cmd:clear all} and {cmd:frames reset} remove it, and with
it the undo step.{p_end}

{pstd}If you edited the data afterwards, Stata stops and tells you. Type
{cmd:askdo undo, force} only if you also want to discard those later edits.{p_end}

{pstd}Use {opt repair(#)} to allow 0, 1, or 2 correction attempts when
running a question or draft. The default is 2. For example,
{cmd:askdo, run repair(0)} runs the waiting commands with repairs off.
For supported numeric commands such as a simple {cmd:generate},
{cmd:replace}, {cmd:summarize}, or {cmd:regress}, askdo can restore the
starting data, send the failed statement and Stata error number to the same
provider, and try a correction. Strict privacy skips these requests.{p_end}

{pstd}In a longer draft, a simple numeric {cmd:generate} or {cmd:replace}
can sometimes be fixed where it failed. For example, if the code misspelled
a variable name, askdo tests the suggested name on a copy of the data. If
the correction works and keeps the calculation and sample the same, the
do-file continues from that line. Earlier commands run once. With
{cmd:saving()}, the saved code includes the accepted correction even if a
later command stops. Stata reports the error when it cannot continue.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example live undo:Run: Restore the data after local text extraction}. Offline. Uses one undo checkpoint in the example frame.{p_end}
{phang}{stata _askdo_help_example live undo_force:Run: See what force does to a later edit}. Offline. Only the demonstration frame is edited.{p_end}
{phang}{view askdo_examples_live.do, adopath asis:Read the do-file}.{p_end}

{marker example}{...}
{title:Prepare a Statalist example}

{pstd}If an analysis command gives an error, askdo can build a small example
for a forum post. Give it the variables needed by your command and a new
folder. It tests the command on a copy of your data, then tries invented
observations. A matching diagnostic produces {cmd:example.do} and
{cmd:post.txt}. Open the post and review it before sharing it.{p_end}

{p 8 12 2}{cmd:askdo example} [{it:varlist}]{cmd:,}
{opt command(text)} {opt saving(newfolder)}{p_end}
{p 8 8 2}{cmd:sysuse auto, clear}{p_end}
{p 8 8 2}{cmd:askdo example foreign, command("isid foreign") saving("id-example")}{p_end}

{pstd}Here several cars share the same origin. The saved do-file creates
invented values that reproduce the same ID error. Askdo checks both the
Stata return code and the diagnostic. If it cannot reproduce them, it
explains why and leaves the destination empty or absent.{p_end}
{pstd}Supported commands include {cmd:isid}, {cmd:xtset}, {cmd:regress},
{cmd:xtreg}, {cmd:logit}, {cmd:probit}, {cmd:poisson}, {cmd:summarize},
{cmd:tabulate}, {cmd:correlate}, {cmd:ttest}, {cmd:anova}, {cmd:csdid},
{cmd:drdid} and {cmd:reghdfe}. Use a single literal analysis command with
simple read-only options. The draft includes variable names, the command
as entered (including numeric literals), the matching diagnostic, and
available package details. Check them for sensitive information.{p_end}
{pstd}A successful example returns {cmd:r(directory)}, {cmd:r(status)}
and the numeric return code of the reproduced error in {cmd:r(error)}.{p_end}

{pstd}{bf:Try it in Stata}{p_end}
{phang}{stata _askdo_help_example research forum:Run: Make a forum example for duplicate firm IDs}. Local. Read the post generated from invented observations.{p_end}
{phang}{view askdo_examples_research.do, adopath asis:Read the do-file}.{p_end}

{marker access}{...}
{title:Requirements and troubleshooting}

{phang}{bf:Stata and Java.} Askdo requires Stata 19 or later and Java 17
or later. If Stata already loaded askdo's Java code before you updated the
package, reopen Stata to use the new code.{p_end}

{marker certcheck}{...}
{phang}{bf:Check a certificate error.} After updating, restart Stata and
use your usual askdo command. To diagnose a connection, check the selected
store locally and optionally test access to the provider's model list.{p_end}

{p 8 8 2}{cmd:askdo setup, status}{p_end}
{p 8 8 2}{cmd:display "`r(trust_mode)' / `r(trust)'"}{p_end}
{p 8 8 2}{cmd:askdo setup openai, test}{p_end}

{pstd}For example, {cmd:auto / windows} means automatic selection chose the
Windows store. Use {cmd:askdo setup claude, test} for a Claude key. A test
uses the configured key. If certificate verification fails, askdo reports
the error. It does not retry the connection with another trust store.
Your IT team can check whether the selected store trusts the provider's
certificate chain.{p_end}

{phang}{bf:A batch job needs a key.} Set {cmd:OPENAI_API_KEY} or
{cmd:ANTHROPIC_API_KEY} in the environment used to start Stata, or use a
remembered Windows key file or a saved encrypted key. Askdo checks the
current session, a remembered file, the environment, then the encrypted
store. A batch job
cannot open the desktop setup window. Use {cmd:askdo setup, status} to
check the key source.{p_end}

{phang}{bf:Which service or model ran?} A new request uses the provider you
name, then your choice in setup, then {cmd:ASKDO_PROVIDER}. If none is set,
askdo chooses Claude when only Claude has a key and OpenAI otherwise.
The default model comes from {cmd:ASKDO_MODEL} for OpenAI or
{cmd:ASKDO_CLAUDE_MODEL} for Claude. Without these settings, the package
defaults are {cmd:gpt-6-luna} and {cmd:claude-sonnet-5-5}, respectively.
Use {opt model(name)} to select a model your account can access.{p_end}

{phang}{bf:A request is slow or the provider is busy.} When a provider
answers that it is busy or that you should slow down, askdo waits two
seconds, then six, and tries again before it reports the error. While a
request is waiting you can press Break to stop it. A model name with a date
on the end, such as {cmd:gpt-6-luna-2026-11-01}, gets the same settings as
the default model of that name.{p_end}

{phang}{bf:Stata says a file already exists.} Choose a different name to
keep both copies. Add {opt replace} if you intend to overwrite the old file.
Relative paths start in Stata's current folder. Type {cmd:pwd} to see it.
Put file paths that contain spaces in quotation marks.{p_end}

{phang}{stata _askdo_help_example live setup_status:Show the configured provider and key source}.{p_end}

{marker results}{...}
{title:Stored results}

{pstd}Type {cmd:return list} immediately after a command to see its
results. To keep a filename for later, copy it before the next command
replaces {cmd:r()}.{p_end}

{p 8 8 2}{cmd:local dashboard "`r(file)'"}{p_end}

{phang}{bf:Questions.} {cmd:r(answer)} holds the latest reply.
{cmd:r(status)} can be {cmd:idle}, {cmd:pending}, {cmd:answered},
{cmd:history}, {cmd:cleared}, or {cmd:cancelled}. When available,
{cmd:r(provider)} and {cmd:r(model)} identify the service and model.
{cmd:askdo, history} returns the commands that ran successfully in
{cmd:r(commands)}. Failed commands are shown separately. After execution,
{cmd:r(repairs)} counts correction requests. A model fitted in Stata can
leave its estimates in {cmd:e()}.{p_end}

{phang}{bf:Do-files.} {cmd:r(provider)} and {cmd:r(model)} identify who
generated the draft. Running it sets {cmd:r(status)} to {cmd:executed} or
{cmd:repaired} and reports {cmd:r(repairs)}. A cancelled setup gives
{cmd:cancelled}. When {opt run} was given and the draft was shown for
reading instead, {cmd:r(status)} is {cmd:review}. The last command in the
draft can also leave results in {cmd:r()} or {cmd:e()}. If a check or a
provider error stops a new draft, the draft is kept: {cmd:askdo draft}
shows it, and {opt saving()} still receives the file.{p_end}

{phang}{bf:Custom AI dashboards.} After a successful build,
{cmd:r(dashboard)} contains the path to the checked HTML page.
{cmd:r(repairs)} counts requests to correct the dashboard display.{p_end}

{phang}{bf:Text cleaning.} {cmd:r(N)} is the number of selected observations,
{cmd:r(changed)} is the number whose text changed, and {cmd:r(generated)} gives
the new variable name. {cmd:r(requests)} is zero.{p_end}

{phang}{bf:Google review viewer.} {cmd:r(filename)} identifies the HTML file.
{cmd:r(N)} and {cmd:r(distinct)} describe the selected entries and distinct
name/address pairs. {cmd:r(requests)} is zero when Stata builds the page.{p_end}

{phang}{bf:Business lookup.} {cmd:r(requests)} counts provider requests.
{cmd:r(N)} counts selected observations, {cmd:r(distinct)} counts distinct
eligible businesses, and {cmd:r(status)}, {cmd:r(provider)} and {cmd:r(model)}
describe the lookup and the provider used. See
{help askdo##texttools:Work with text variables} for the match and field
evidence stored in the dataset.{p_end}

{phang}{bf:Text coding, classification and translation.} {cmd:r(N)} counts the observations that received a
result. {cmd:r(distinct)} counts the different texts that were coded and
{cmd:r(requests)} counts successful batches in this call and {cmd:r(attempts)}
counts submitted batches, including output-limit retries. These counts describe
batches at the command level. {cmd:r(withheld)} counts different
texts that were not sent and {cmd:r(N_withheld)} their observations.
{cmd:r(generated)} names the new variable. When a provider was
used, {cmd:r(provider)} and {cmd:r(model)} identify it. Cancelling setup
returns {cmd:r(status)} as {cmd:cancelled} and {cmd:r(requests)} as zero.
With {opt pattern()}, {cmd:r(N)} counts selected rows with a match and
{cmd:r(unconverted)} counts matched values that {opt numeric} could not
read as numbers.{p_end}

{phang}{bf:Identifier fields.} After {cmd:askdo pii}, {cmd:r(allowed)} lists
the fields you told askdo to treat as ordinary variables.{p_end}

{phang}{bf:Built-in dashboards, graphs, briefs, and model tables.} {cmd:r(file)}
gives the output filename when one was specified. A dashboard also gives
the eligible record count in {cmd:r(N)}, the number of measures in
{cmd:r(measures)}, and the number of groups hidden by the minimum group
size in {cmd:r(omitted_groups)}. Graphs give the number of contributing
records in {cmd:r(N)}.{p_end}

{phang}{bf:Mean graphs and Word briefs.} {cmd:r(groups)} is the number of
groups. {cmd:r(table)} is a matrix with the measure number, group number,
contributing record count, mean, standard error, and lower and upper
confidence limits, in that order. Group zero is the overall result.
Use {cmd:matrix list r(table)} to inspect it.{p_end}

{phang}{bf:Full reports.} {cmd:r(blocks)} counts the parts added to the
report. {cmd:askdo report save} also returns the output path in {cmd:r(file)}.{p_end}

{phang}{bf:Setup.} {cmd:r(status)} can be {cmd:configured}, {cmd:cancelled},
{cmd:status}, {cmd:tested}, {cmd:trust}, {cmd:store}, or {cmd:forgotten}. {cmd:r(provider)} names the
selected provider and {cmd:r(default_provider)} the current default when
available. {cmd:r(openai)} and {cmd:r(claude)} give each key source as
{cmd:session}, {cmd:environment}, {cmd:saved}, or {cmd:missing}.
{cmd:r(trust_mode)} gives the session preference ({cmd:auto}, {cmd:windows},
or {cmd:java}). {cmd:r(trust)} gives the store in use ({cmd:windows} or
{cmd:java}). After {cmd:askdo setup, status}, {cmd:r(openai_store)} gives
the OpenAI response storage preference ({cmd:on} or {cmd:off}).{p_end}

{phang}{bf:Privacy and undo.} {cmd:r(privacy)} is the selected privacy level.
After {cmd:askdo pii}, {cmd:r(marked)} lists manual marks and {cmd:r(detected)}
lists automatically detected identifiers. A successful undo returns
{cmd:r(status)} as {cmd:undone}.{p_end}

{phang}{stata _askdo_help_example research compare:Run an example and inspect its returned results}.{p_end}

{marker author}{...}
{title:Author}

{pstd}
{bf:Attique Ur Rehman}, Economist{break}
The World Bank {hline 1} Development Economics (DEC), Enterprise Surveys{break}
Email: {browse "mailto:attique@worldbank.org":attique@worldbank.org}{break}
Web: {browse "https://sites.google.com/view/attique-ur-rehman":https://sites.google.com/view/attique-ur-rehman}{p_end}

{marker alsosee}{...}
{title:Also see}

{pstd}Related Stata commands include {helpb do}, {helpb graph}, {helpb etable}, and {helpb svyset}.{p_end}
{pstd}Author's SSC commands include {helpb suso} and {helpb survEye}.{p_end}
