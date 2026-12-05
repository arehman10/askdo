* Turn a short recorded assignment into a Stata do-file with Claude.
* Run from the downloaded repository root. This example uses Claude API credit.
version 19
clear
input str6 region income
"North" 100
"North" 140
"South" 150
"South" 170
end

* The transcript reproduces the words in the synthesized recording.
* It also lets the example work without a local speech recognizer.
askdo draft using "examples/file-input/instructions.wav", ///
    transcript("examples/file-input/transcript.txt") vars(income region) ///
    provider(claude) model("claude-sonnet-5-5") saving("income-graph.do")

* Open the saved analysis and check the instructions against its commands.
type "income-graph.do"
