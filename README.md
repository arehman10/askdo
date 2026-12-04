# askdo for Stata

Askdo lets you ask questions about a dataset, draft and revise do-files, and make tables, graphs and reports from within Stata. Live requests use OpenAI or Claude. Local commands such as `askdo compare` run in Stata without a provider key.

## Install

This distribution contains askdo 0.6.4. It requires Stata 19 or later with Java 17 or later. To install from GitHub, run in Stata

```stata
net install askdo, from("https://raw.githubusercontent.com/arehman10/askdo/main")
which askdo
help askdo
```

To update an existing installation, add `replace` to the installation command. Restart Stata after updating a loaded Java plugin. An offline installation can use the path to the downloaded directory containing `askdo.pkg` in the `from()` option.

## Try it offline

From the downloaded repository, run the following in a fresh Stata session. The example creates six observations. The adjusted regression coefficient is 2, and the do-file checks that all six observations entered the model.

```stata
do examples/offline.do
```

## Ask a live question

Run `askdo setup` in desktop Stata to configure your chosen provider. For example, the following commands ask Claude about mileage using Stata's bundled automobile data. Provider requests incur any applicable API charges.

```stata
sysuse auto, clear
askdo "What is the average mileage of these cars?", vars(mpg) provider(claude)
```

Type `help askdo` for supported commands, model settings and privacy options. Gson 2.13.2 is bundled under the terms in [askdo-gson-license.txt](askdo-gson-license.txt).
