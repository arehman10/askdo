* Label the questionnaire fields supported by the supplied schema, using the attached
* Business Entry questionnaire and appendices.
* User-written commands: none.

* Business Entry 2024 questionnaire: variable and value labels only
* Multi-select fields are split into item variables in the schema. The questionnaire
* documents their options but not the export's yes/no numeric coding, so no value
* labels are attached to those fields.

* interview__key is not identified in the questionnaire; no label is assigned.

label define be_yesno 1 "Yes" 2 "No", replace
label define be_deposit_timing ///
    1 "Prior to incorporation" ///
    2 "At the time of incorporation" ///
    3 "Within one week from incorporation" ///
    4 "Within more than one week from incorporation", replace
label define be_expert_sector 111 "Public" 888 "Private", replace

* Economy codes follow Appendix B, Economies. The appendix provides the full list.
label define be_economy ///
    1 "Afghanistan" 2 "Albania" 3 "Algeria" 4 "Angola" ///
    5 "Antigua and Barbuda" 6 "Argentina" 7 "Armenia" 8 "Australia" ///
    9 "Austria" 10 "Azerbaijan" 11 "Bahamas, The" 12 "Bahrain" ///
    13 "Bangladesh" 14 "Barbados" 15 "Belarus" 16 "Belgium" ///
    17 "Belize" 18 "Benin" 19 "Bhutan" 20 "Bolivia" ///
    21 "Bosnia and Herzegovina" 22 "Botswana" 23 "Brazil" ///
    24 "Brunei Darussalam" 25 "Bulgaria" 26 "Burkina Faso" ///
    27 "Burundi" 28 "Cabo Verde" 29 "Cambodia" 30 "Cameroon" ///
    31 "Canada" 32 "Central African Republic" 33 "Chad" 34 "Chile" ///
    35 "China" 36 "Colombia" 37 "Comoros" 38 "Congo, Dem. Rep." ///
    39 "Congo, Rep." 40 "Costa Rica" 41 "Côte d’Ivoire" 42 "Croatia" ///
    43 "Cyprus" 44 "Czech Republic" 45 "Denmark" 46 "Djibouti" ///
    47 "Dominica" 48 "Dominican Republic" 49 "Ecuador" ///
    50 "Egypt, Arab Rep." 51 "El Salvador" 52 "Equatorial Guinea" ///
    53 "Eritrea" 54 "Estonia" 55 "Eswatini" 56 "Ethiopia" ///
    57 "Fiji" 58 "Finland" 59 "France" 60 "Gabon" ///
    61 "Gambia, The" 62 "Georgia" 63 "Germany" 64 "Ghana" ///
    65 "Greece" 66 "Grenada" 67 "Guatemala" 68 "Guinea" ///
    69 "Guinea-Bissau" 70 "Guyana" 71 "Haiti" 72 "Honduras" ///
    73 "Hong Kong SAR, China" 74 "Hungary" 75 "Iceland" 76 "India" ///
    77 "Indonesia" 78 "Iran, Islamic Rep." 79 "Iraq" 80 "Ireland" ///
    81 "Israel" 82 "Italy" 83 "Jamaica" 84 "Japan" ///
    85 "Jordan" 86 "Kazakhstan" 87 "Kenya" 88 "Kiribati" ///
    89 "Korea, Rep." 90 "Kosovo" 91 "Kuwait" 92 "Kyrgyz Republic" ///
    93 "Lao PDR" 94 "Latvia" 95 "Lebanon" 96 "Lesotho" ///
    97 "Liberia" 98 "Libya" 99 "Liechtenstein" 100 "Lithuania" ///
    101 "Luxembourg" 102 "Madagascar" 103 "Malawi" 104 "Malaysia" ///
    105 "Maldives" 106 "Mali" 107 "Malta" 108 "Marshall Islands" ///
    109 "Mauritania" 110 "Mauritius" 111 "Mexico" ///
    112 "Micronesia, Fed. Sts." 113 "Moldova" 114 "Mongolia" ///
    115 "Montenegro" 116 "Morocco" 117 "Mozambique" 118 "Myanmar" ///
    119 "Namibia" 120 "Nepal" 121 "Netherlands" 122 "New Zealand" ///
    123 "Nicaragua" 124 "Niger" 125 "Nigeria" 126 "North Macedonia" ///
    127 "Norway" 128 "Oman" 129 "Pakistan" 130 "Palau" ///
    131 "Panama" 132 "Papua New Guinea" 133 "Paraguay" 134 "Peru" ///
    135 "Philippines" 136 "Poland" 137 "Portugal" 138 "Puerto Rico" ///
    139 "Qatar" 140 "Romania" 141 "Russian Federation" 142 "Rwanda" ///
    143 "Samoa" 144 "San Marino" 145 "São Tomé and Príncipe" ///
    146 "Saudi Arabia" 147 "Senegal" 148 "Serbia" 149 "Seychelles" ///
    150 "Sierra Leone" 151 "Singapore" 152 "Slovak Republic" ///
    153 "Slovenia" 154 "Solomon Islands" 155 "Somalia" ///
    156 "South Africa" 157 "South Sudan" 158 "Spain" ///
    159 "Sri Lanka" 160 "St. Kitts and Nevis" 161 "St. Lucia" ///
    162 "St. Vincent and the Grenadines" 163 "Sudan" 164 "Suriname" ///
    165 "Sweden" 166 "Switzerland" 167 "Syrian Arab Republic" ///
    168 "Taiwan, China" 169 "Tajikistan" 170 "Tanzania" ///
    171 "Thailand" 172 "Timor-Leste" 173 "Togo" 174 "Tonga" ///
    175 "Trinidad and Tobago" 176 "Tunisia" 177 "Turkiye" ///
    178 "Turkmenistan" 179 "Uganda" 180 "Ukraine" ///
    181 "United Arab Emirates" 182 "United Kingdom" 183 "United States" ///
    184 "Uruguay" 185 "Uzbekistan" 186 "Vanuatu" 187 "Venezuela, RB" ///
    188 "Vietnam" 189 "West Bank and Gaza" 190 "Yemen, Rep." ///
    191 "Zambia" 192 "Zimbabwe", replace

label values pi_country be_economy
label values exp_sector be_expert_sector
label values BE_2_1_1a BE_2_2_1a be_deposit_timing
label values ///
    BE_0_1 BE_0_2 ///
    BE_1_1_1 BE_1_1_2 BE_1_1_3 BE_1_1_4 BE_1_1_5 ///
    BE_1_2_1 BE_1_2_3 BE_1_2_4 BE_1_2_5 BE_1_2_6 ///
    BE_1_3_1 BE_1_3_2 BE_1_3_3 BE_1_3_4 ///
    BE_1_4_1 BE_1_4_2 BE_1_4_3 BE_1_4_4 ///
    BE_1_5_1 BE_1_5_1a BE_1_5_1b BE_1_5_2 BE_1_5_2a BE_1_5_2b ///
    BE_2_1_1 BE_2_1_1b BE_2_1_2a BE_2_1_3_1 BE_2_1_3_2 ///
    BE_2_2_1 BE_2_2_1b ///
    BE_3_1_2 BE_3_2_1 BE_3_2_2 BE_3_2_3 BE_3_2_4 BE_3_2_5 BE_3_2_6 ///
    BE_4_1_1 BE_4_1_1_1 BE_4_2_1 BE_4_2_2 BE_4_3_1 BE_4_3_2 ///
    BE_5_1_2 BE_5_1_3 BE_5_1_4 BE_5_1_5 BE_5_2_1 ///
    BE_5_3_1 BE_5_3_2 BE_5_3_2b BE_5_3_2c BE_5_3_2d ///
    BE_7_1 BE_7_2 BE_7_3 be_yesno

* Identification and scenario settings
label variable pi_country "Economy assessed"
label variable exp_sector "Respondent sector: public or private"
label variable scap_lcu_dom "Startup capital for domestic firm (local currency units)"
label variable scap_lcu_for "Startup capital for foreign firm (local currency units)"
label variable scap_usd_dom "Startup capital for domestic firm (USD equivalent)"
label variable scap_usd_for "Startup capital for foreign firm (USD equivalent)"
label variable currency "Local currency"
label variable mostcommonllc "Most common type of limited liability company"
label variable businesscity "Business city used in questionnaire scenario"

* Reforms and type of limited liability company
label variable BE_0_1 "Business-entry reforms since May 1, 2022 (through survey date)?"
label variable BE_0_2 "Is the stated LLC type most common (May 1, 2022 to survey date)?"

* Quality of business entry regulations: company information and ownership
label variable BE_1_1_1 "Must entrepreneurs verify and obtain company-name approval?"
label variable BE_1_1_2 "Are company-name rejection rules clear, exhaustive, and specific?"
label variable BE_1_1_3 "Must entrepreneurs' identities be verified to start a business?"
label variable BE_1_1_3a__1 "Identity verification responsibility: registrar"
label variable BE_1_1_3a__2 "Identity verification responsibility: notary"
label variable BE_1_1_3a__3 "Identity verification responsibility: lawyer"
label variable BE_1_1_3a__88 "Identity verification responsibility: other"
label variable BE_1_1_4 "Must shareholder details be registered?"
label variable BE_1_1_5 "Must companies file annual returns and financial statements?"
label variable BE_1_2_1 "Must new companies register beneficial ownership information?"
label variable BE_1_2_2__1 "Beneficial-owner information required: full name"
label variable BE_1_2_2__2 "Beneficial-owner information required: identification number and information"
label variable BE_1_2_2__3 "Beneficial-owner information required: date of birth"
label variable BE_1_2_2__4 "Beneficial-owner information required: address"
label variable BE_1_2_2__88 "Beneficial-owner information required: other"
label variable BE_1_2_3 "Is a time limit specified for new beneficial-owner registration?"
label variable BE_1_2_4 "Does legislation allow nominee shareholders or directors?"
label variable BE_1_2_5 "Must nominee shareholder or director status be registered?"
label variable BE_1_2_6 "Must beneficial owners' identities be verified?"
label variable BE_1_2_6a__1 "Beneficial-owner identity verification responsibility: registrar"
label variable BE_1_2_6a__2 "Beneficial-owner identity verification responsibility: notary"
label variable BE_1_2_6a__3 "Beneficial-owner identity verification responsibility: lawyer"
label variable BE_1_2_6a__88 "Beneficial-owner identity verification responsibility: other"
label variable BE_1_3_1 "Must company-name changes be registered?"
label variable BE_1_3_2 "Must shareholder-detail changes be registered?"
label variable BE_1_3_3 "Must changes to articles of association be registered?"
label variable BE_1_3_4 "Must changes to beneficial-ownership information be registered?"
label variable BE_1_4_1 "Can entrepreneurs register using a standard form without intermediaries?"
label variable BE_1_4_2 "Can all entrepreneurs use standard registration forms without intermediaries?"
label variable BE_1_4_3 "Can entrepreneurs update statutory information without intermediaries?"
label variable BE_1_4_4 "Can all companies update statutory information without intermediaries?"

* Quality of business entry regulations: risk-based licensing
label variable BE_1_5_1 "Does legislation provide risk-based business operating licenses?"
label variable BE_1_5_1a "Are minimal- or no-risk businesses exempt from operating licenses?"
label variable BE_1_5_1b "Must high-operational-risk businesses obtain an operating license?"
label variable BE_1_5_1c__1 "Level implementing business operating licenses: national"
label variable BE_1_5_1c__2 "Level implementing business operating licenses: regional"
label variable BE_1_5_1c__3 "Level implementing business operating licenses: local"
label variable BE_1_5_1c__88 "Level implementing business operating licenses: other"
label variable BE_1_5_2 "Does legislation provide risk-based environmental permits?"
label variable BE_1_5_2a "Are minimal-impact businesses exempt from environmental permits?"
label variable BE_1_5_2b "Must high-impact businesses obtain environmental permits?"
label variable BE_1_5_2c__1 "Level implementing environmental permits: national"
label variable BE_1_5_2c__2 "Level implementing environmental permits: regional"
label variable BE_1_5_2c__3 "Level implementing environmental permits: local"
label variable BE_1_5_2c__88 "Level implementing environmental permits: other"

* Restrictions of business entry regulations
label variable BE_2_1_1 "Is paid-in minimum capital mandated for domestic LLCs?"
label variable BE_2_1_1a "When must domestic firms deposit minimum capital?"
label variable BE_2_1_1b "Are there consequences for not depositing domestic minimum capital?"
label variable BE_2_1_2__1 "General domestic requirement: minimum education or training"
label variable BE_2_1_2__2 "General domestic requirement: criminal-history records or affidavits"
label variable BE_2_1_2__3 "General domestic requirement: business, feasibility, or financial plan approval"
label variable BE_2_1_2__4 "General domestic requirement: general operating license"
label variable BE_2_1_2a "Must a required operating license be renewed?"
label variable BE_2_1_3_1 "Are sociodemographic requirements imposed to register a company?"
label variable BE_2_1_3_2 "Are sociodemographic requirements imposed to open a bank account?"
label variable BE_2_1_4__1 "Domestic private-ownership restriction: banking and insurance"
label variable BE_2_1_4__2 "Domestic private-ownership restriction: health care"
label variable BE_2_1_4__3 "Domestic private-ownership restriction: retail and tourism"
label variable BE_2_1_4__4 "Domestic private-ownership restriction: media"
label variable BE_2_1_4__5 "Domestic private-ownership restriction: construction"
label variable BE_2_1_4__6 "Domestic private-ownership restriction: light manufacturing"
label variable BE_2_1_4__7 "Domestic private-ownership restriction: electricity and telecommunications"
label variable BE_2_1_4__8 "Domestic private-ownership restriction: transportation"
label variable BE_2_1_4__9 "Domestic private-ownership restriction: agriculture and forestry"
label variable BE_2_1_4__10 "Domestic private-ownership restriction: metals and mining"
label variable BE_2_1_4__11 "Domestic private-ownership restriction: oil and gas"
label variable BE_2_1_4__12 "Domestic private-ownership restriction: waste management and disposal"
label variable BE_2_2_1 "Is paid-in minimum capital mandated for foreign LLCs?"
label variable BE_2_2_1a "When must foreign firms deposit minimum capital?"
label variable BE_2_2_1b "Are there consequences for not paying foreign minimum capital?"
label variable BE_2_2_2__1 "Foreign restriction: limits on share ownership"
label variable BE_2_2_2__2 "Foreign restriction: limits on number of joint ventures"
label variable BE_2_2_2__3 "Foreign restriction: investment screening or government approval"
label variable BE_2_2_2__4 "Foreign restriction: different minimum investment size"
label variable BE_2_2_2__5 "Foreign restriction: management nationality"
label variable BE_2_2_2__6 "Foreign restriction: board or manager nationality or legal residency"
label variable BE_2_2_2__7 "Foreign restriction: hiring foreign nationals"
label variable BE_2_2_2__8 "Foreign restriction: minimum number or share of national employees"
label variable BE_2_2_2__9 "Foreign restriction: mandatory local partner"
label variable BE_2_2_2__10 "Foreign restriction: local sourcing requirements"
label variable BE_2_2_2__11 "Foreign restriction: dividend distribution"
label variable BE_2_2_2__12 "Foreign restriction: foreign-currency commercial bank accounts"
label variable BE_2_2_3__1 "Foreign ownership limit: banking and insurance"
label variable BE_2_2_3__2 "Foreign ownership limit: health care"
label variable BE_2_2_3__3 "Foreign ownership limit: retail and tourism"
label variable BE_2_2_3__4 "Foreign ownership limit: media"
label variable BE_2_2_3__5 "Foreign ownership limit: construction"
label variable BE_2_2_3__6 "Foreign ownership limit: light manufacturing"
label variable BE_2_2_3__7 "Foreign ownership limit: electricity and telecommunications"
label variable BE_2_2_3__8 "Foreign ownership limit: transportation"
label variable BE_2_2_3__9 "Foreign ownership limit: agriculture and forestry"
label variable BE_2_2_3__10 "Foreign ownership limit: metals and mining"
label variable BE_2_2_3__11 "Foreign ownership limit: oil and gas"
label variable BE_2_2_3__12 "Foreign ownership limit: waste management and disposal"

* Online services for business incorporation and operations
label variable BE_3_1_1__1 "Company database feature: fully electronic"
label variable BE_3_1_1__2 "Company database feature: centralized, full national coverage"
label variable BE_3_1_1__3 "Company database feature: covers all company types and establishments"
label variable BE_3_1_2 "Are all company-registration records stored digitally?"
label variable BE_3_1_3__1 "Beneficial-ownership database feature: fully electronic"
label variable BE_3_1_3__2 "Beneficial-ownership database feature: centralized, full national coverage"
label variable BE_3_1_3__3 "Beneficial-ownership database feature: covers all company types"
label variable BE_3_2_1 "Is there an automated electronic company-name verification system?"
label variable BE_3_2_2 "Does an end-to-end electronic company registration system exist?"
label variable BE_3_2_2a__1 "Registration system permits electronic tax registration"
label variable BE_3_2_2a__2 "Registration system permits electronic beneficial-ownership registration"
label variable BE_3_2_2a__88 "Registration system permits another electronic step"
label variable BE_3_2_3 "Can companies update statutory information fully electronically?"
label variable BE_3_2_4 "Is there a fully electronic platform for beneficial-owner information?"
label variable BE_3_2_5 "Is electronic payment available for all company-incorporation fees?"
label variable BE_3_2_6 "Does the registry issue the incorporation certificate fully electronically?"

* Interoperability of services
label variable BE_4_1_1 "Do key public agencies exchange company information electronically?"
label variable BE_4_1_1_1 "Are company-information changes automatically updated across agencies?"
label variable BE_4_2_1 "Is a unique business identification number assigned to all companies?"
label variable BE_4_2_2 "Do all relevant government agencies use the unique business ID?"
label variable BE_4_3_1 "Is electronic signature or authentication available for online registration?"
label variable BE_4_3_2 "Is identity verification for entrepreneurs and owners fully automated?"

* Online information and transparency
label variable BE_5_1_1__1 "Startup information online: list of incorporation documents"
label variable BE_5_1_1__2 "Startup information online: list of company-incorporation fees"
label variable BE_5_1_1__3 "Startup information online: company-incorporation service standards"
label variable BE_5_1_1__4 "Startup information online: environmental requirements for low-risk firms"
label variable BE_5_1_lk1 "Link to online list of incorporation documents"
label variable BE_5_1_lk2 "Link to online list of company-incorporation fees"
label variable BE_5_1_lk3 "Link to online company-incorporation service standards"
label variable BE_5_1_lk4 "Link to online environmental requirements for low-risk firms"
label variable BE_5_1_2 "Do publicly funded programs support small and medium LLCs?"
label variable BE_5_1_3 "Is information on publicly funded SME programs available online?"
label variable BE_5_1_4 "Do publicly funded programs support women-owned small and medium LLCs?"
label variable BE_5_1_5 "Is information on women-owned SME programs available online?"
label variable BE_5_2_1 "Is electronic search available for all company records?"
label variable BE_5_2_2__1 "Company information available online: company name"
label variable BE_5_2_2__2 "Company information available online: company ID"
label variable BE_5_2_2__3 "Company information available online: directors' names"
label variable BE_5_2_2__4 "Company information available online: shareholders' names"
label variable BE_5_2_2__5 "Company information available online: beneficial owners' names"
label variable BE_5_2_2__6 "Company information available online: incorporation year"
label variable BE_5_2_2__7 "Company information available online: annual financial accounts"
label variable BE_5_2_2__8 "Company information available online: legal address"
label variable BE_5_2_2__9 "Company information available online: physical address"
label variable BE_5_2_2__10 "Company information available online: type of activity"
label variable BE_5_3_1 "Are 2022 newly registered LLC statistics publicly available online?"
label variable BE_5_3_2 "Does the registry collect sex-disaggregated ownership or staff data?"
label variable BE_5_3_2a__1 "Sex-disaggregated data: female LLC owners"
label variable BE_5_3_2a__2 "Sex-disaggregated data: female sole proprietors"
label variable BE_5_3_2a__3 "Sex-disaggregated data: female LLC directors"
label variable BE_5_3_2a__4 "Sex-disaggregated data: share of female LLC employees"
label variable BE_5_3_2b "Are sex-disaggregated data available for 2022?"
label variable BE_5_3_2c "Are sex-disaggregated data anonymized?"
label variable BE_5_3_2d "Are sex-disaggregated data publicly available online?"
label variable BE_5_3_2_C1 "2022 newly registered LLCs owned by at least one woman"
label variable BE_5_3_2_C2 "2022 newly registered LLCs owned by men only"

* Efficiency: domestic firms
label variable BE_6_1_1__1 "Domestic pre-incorporation step: company-name verification"
label variable BE_6_1_1__2 "Domestic pre-incorporation step: third-party intermediary involvement"
label variable BE_6_1_1__3 "Domestic pre-incorporation step: bank-related step"
label variable BE_6_1_2 "Domestic pre-incorporation total time (calendar days)"
label variable BE_6_1_3 "Domestic pre-incorporation total cost (local currency)"
label variable BE_6_2_1 "Agency completing domestic-firm incorporation"
label variable BE_6_2_2 "Domestic-firm incorporation time (calendar days)"
label variable BE_6_2_3 "Domestic-firm incorporation cost (local currency)"
label variable BE_6_3_1__1 "Domestic post-incorporation step: beneficial-ownership registration"
label variable BE_6_3_1__2 "Domestic post-incorporation step: tax registration"
label variable BE_6_3_1__3 "Domestic post-incorporation step: VAT or sales-tax registration"
label variable BE_6_3_1__4 "Domestic post-incorporation step: employer and employee registration"
label variable BE_6_3_1__5 "Domestic post-incorporation step: social security registration"
label variable BE_6_3_1__6 "Domestic post-incorporation step: company-information publication"
label variable BE_6_3_1__7 "Domestic post-incorporation step: company or accounting books registration"
label variable BE_6_3_1__8 "Domestic post-incorporation step: bank account for other steps"
label variable BE_6_3_1__9 "Domestic post-incorporation step: importer and exporter registration"
label variable BE_6_3_1__10 "Domestic post-incorporation step: general operating or trading license"
label variable BE_6_3_1__11 "Domestic post-incorporation step: local or municipal registration"
label variable BE_6_3_2 "Domestic post-incorporation total time (calendar days)"
label variable BE_6_3_3 "Domestic post-incorporation total cost (local currency)"
label variable BE_6_4_1 "Entire domestic-firm entry process total time (calendar days)"
label variable BE_6_4_2 "Entire domestic-firm entry process total cost (local currency)"

* Efficiency: foreign firms
label variable BE_7_1 "Do foreign pre-incorporation steps differ from domestic steps?"
label variable BE_7_1_1__1 "Different foreign pre-incorporation step: company-name verification"
label variable BE_7_1_1__2 "Different foreign pre-incorporation step: third-party intermediary"
label variable BE_7_1_1__3 "Different foreign pre-incorporation step: bank-related step"
label variable BE_7_1_2 "Foreign pre-incorporation total time (calendar days)"
label variable BE_7_1_3 "Foreign pre-incorporation total cost (local currency)"
label variable BE_7_2 "Does foreign-firm incorporation differ from domestic incorporation?"
label variable BE_7_2_1 "Agency completing foreign-firm incorporation"
label variable BE_7_2_2 "Foreign-firm incorporation time (calendar days)"
label variable BE_7_2_3 "Foreign-firm incorporation cost (local currency)"
label variable BE_7_3 "Do foreign post-incorporation steps differ from domestic steps?"
label variable BE_7_3_1__1 "Different foreign post-incorporation step: beneficial-owner registration"
label variable BE_7_3_1__2 "Different foreign post-incorporation step: tax registration"
label variable BE_7_3_1__3 "Different foreign post-incorporation step: VAT or sales-tax registration"
label variable BE_7_3_1__4 "Different foreign post-incorporation step: employer and employee registration"
label variable BE_7_3_1__5 "Different foreign post-incorporation step: social security registration"
label variable BE_7_3_1__6 "Different foreign post-incorporation step: company-information publication"
label variable BE_7_3_1__7 "Different foreign post-incorporation step: books registration"
label variable BE_7_3_1__8 "Different foreign post-incorporation step: bank account for other steps"
label variable BE_7_3_1__9 "Different foreign post-incorporation step: importer and exporter registration"
label variable BE_7_3_1__10 "Different foreign post-incorporation step: operating or trading license"
label variable BE_7_3_1__11 "Different foreign post-incorporation step: local or municipal registration"
label variable BE_7_3_2 "Foreign post-incorporation total time (calendar days)"
label variable BE_7_3_3 "Foreign post-incorporation total cost (local currency)"
label variable BE_7_4_1 "Entire foreign-firm entry process total time (calendar days)"
label variable BE_7_4_2 "Entire foreign-firm entry process total cost (local currency)"

* Domestic pre-incorporation roster: repeated selected-step details
label variable BE_6_1_1_11 "Domestic pre-incorporation selected step 1: agency"
label variable BE_6_1_1_21 "Domestic pre-incorporation selected step 1: time (calendar days)"
label variable BE_6_1_1_31 "Domestic pre-incorporation selected step 1: cost (local currency)"
label variable BE_6_1_1_12 "Domestic pre-incorporation selected step 2: agency"
label variable BE_6_1_1_22 "Domestic pre-incorporation selected step 2: time (calendar days)"
label variable BE_6_1_1_32 "Domestic pre-incorporation selected step 2: cost (local currency)"
label variable BE_6_1_1_13 "Domestic pre-incorporation selected step 3: agency"
label variable BE_6_1_1_23 "Domestic pre-incorporation selected step 3: time (calendar days)"
label variable BE_6_1_1_33 "Domestic pre-incorporation selected step 3: cost (local currency)"

* Domestic post-incorporation roster: repeated selected-step details
label variable BE_6_3_1_11 "Domestic post-incorporation selected step 1: agency"
label variable BE_6_3_1_21 "Domestic post-incorporation selected step 1: time (calendar days)"
label variable BE_6_3_1_31 "Domestic post-incorporation selected step 1: cost (local currency)"
label variable BE_6_3_1_12 "Domestic post-incorporation selected step 2: agency"
label variable BE_6_3_1_22 "Domestic post-incorporation selected step 2: time (calendar days)"
label variable BE_6_3_1_32 "Domestic post-incorporation selected step 2: cost (local currency)"
label variable BE_6_3_1_13 "Domestic post-incorporation selected step 3: agency"
label variable BE_6_3_1_23 "Domestic post-incorporation selected step 3: time (calendar days)"
label variable BE_6_3_1_33 "Domestic post-incorporation selected step 3: cost (local currency)"
label variable BE_6_3_1_14 "Domestic post-incorporation selected step 4: agency"
label variable BE_6_3_1_24 "Domestic post-incorporation selected step 4: time (calendar days)"
label variable BE_6_3_1_34 "Domestic post-incorporation selected step 4: cost (local currency)"
label variable BE_6_3_1_15 "Domestic post-incorporation selected step 5: agency"
label variable BE_6_3_1_25 "Domestic post-incorporation selected step 5: time (calendar days)"
label variable BE_6_3_1_35 "Domestic post-incorporation selected step 5: cost (local currency)"
label variable BE_6_3_1_16 "Domestic post-incorporation selected step 6: agency"
label variable BE_6_3_1_26 "Domestic post-incorporation selected step 6: time (calendar days)"
label variable BE_6_3_1_36 "Domestic post-incorporation selected step 6: cost (local currency)"
label variable BE_6_3_1_17 "Domestic post-incorporation selected step 7: agency"
label variable BE_6_3_1_27 "Domestic post-incorporation selected step 7: time (calendar days)"
label variable BE_6_3_1_37 "Domestic post-incorporation selected step 7: cost (local currency)"
label variable BE_6_3_1_18 "Domestic post-incorporation selected step 8: agency"
label variable BE_6_3_1_28 "Domestic post-incorporation selected step 8: time (calendar days)"
label variable BE_6_3_1_38 "Domestic post-incorporation selected step 8: cost (local currency)"
label variable BE_6_3_1_19 "Domestic post-incorporation selected step 9: agency"
label variable BE_6_3_1_29 "Domestic post-incorporation selected step 9: time (calendar days)"
label variable BE_6_3_1_39 "Domestic post-incorporation selected step 9: cost (local currency)"
label variable BE_6_3_1_110 "Domestic post-incorporation selected step 10: agency"
label variable BE_6_3_1_210 "Domestic post-incorporation selected step 10: time (calendar days)"
label variable BE_6_3_1_310 "Domestic post-incorporation selected step 10: cost (local currency)"
label variable BE_6_3_1_111 "Domestic post-incorporation selected step 11: agency"
label variable BE_6_3_1_211 "Domestic post-incorporation selected step 11: time (calendar days)"
label variable BE_6_3_1_311 "Domestic post-incorporation selected step 11: cost (local currency)"

* Foreign pre-incorporation roster: repeated selected-step details
label variable BE_7_1_1_11 "Foreign pre-incorporation selected step 1: agency"
label variable BE_7_1_1_21 "Foreign pre-incorporation selected step 1: time (calendar days)"
label variable BE_7_1_1_31 "Foreign pre-incorporation selected step 1: cost (local currency)"
label variable BE_7_1_1_12 "Foreign pre-incorporation selected step 2: agency"
label variable BE_7_1_1_22 "Foreign pre-incorporation selected step 2: time (calendar days)"
label variable BE_7_1_1_32 "Foreign pre-incorporation selected step 2: cost (local currency)"
label variable BE_7_1_1_13 "Foreign pre-incorporation selected step 3: agency"
label variable BE_7_1_1_23 "Foreign pre-incorporation selected step 3: time (calendar days)"
label variable BE_7_1_1_33 "Foreign pre-incorporation selected step 3: cost (local currency)"

* Foreign post-incorporation roster: repeated selected-step details
label variable BE_7_3_1_11 "Foreign post-incorporation selected step 1: agency"
label variable BE_7_3_1_21 "Foreign post-incorporation selected step 1: time (calendar days)"
label variable BE_7_3_1_31 "Foreign post-incorporation selected step 1: cost (local currency)"
label variable BE_7_3_1_12 "Foreign post-incorporation selected step 2: agency"
label variable BE_7_3_1_22 "Foreign post-incorporation selected step 2: time (calendar days)"
label variable BE_7_3_1_32 "Foreign post-incorporation selected step 2: cost (local currency)"
label variable BE_7_3_1_13 "Foreign post-incorporation selected step 3: agency"
label variable BE_7_3_1_23 "Foreign post-incorporation selected step 3: time (calendar days)"
label variable BE_7_3_1_33 "Foreign post-incorporation selected step 3: cost (local currency)"
label variable BE_7_3_1_14 "Foreign post-incorporation selected step 4: agency"
label variable BE_7_3_1_24 "Foreign post-incorporation selected step 4: time (calendar days)"
label variable BE_7_3_1_34 "Foreign post-incorporation selected step 4: cost (local currency)"
label variable BE_7_3_1_15 "Foreign post-incorporation selected step 5: agency"
label variable BE_7_3_1_25 "Foreign post-incorporation selected step 5: time (calendar days)"
label variable BE_7_3_1_35 "Foreign post-incorporation selected step 5: cost (local currency)"
label variable BE_7_3_1_16 "Foreign post-incorporation selected step 6: agency"
label variable BE_7_3_1_26 "Foreign post-incorporation selected step 6: time (calendar days)"
label variable BE_7_3_1_36 "Foreign post-incorporation selected step 6: cost (local currency)"
label variable BE_7_3_1_17 "Foreign post-incorporation selected step 7: agency"
label variable BE_7_3_1_27 "Foreign post-incorporation selected step 7: time (calendar days)"
label variable BE_7_3_1_37 "Foreign post-incorporation selected step 7: cost (local currency)"
label variable BE_7_3_1_18 "Foreign post-incorporation selected step 8: agency"
label variable BE_7_3_1_28 "Foreign post-incorporation selected step 8: time (calendar days)"
label variable BE_7_3_1_38 "Foreign post-incorporation selected step 8: cost (local currency)"
label variable BE_7_3_1_19 "Foreign post-incorporation selected step 9: agency"
label variable BE_7_3_1_29 "Foreign post-incorporation selected step 9: time (calendar days)"
label variable BE_7_3_1_39 "Foreign post-incorporation selected step 9: cost (local currency)"
label variable BE_7_3_1_110 "Foreign post-incorporation selected step 10: agency"
label variable BE_7_3_1_210 "Foreign post-incorporation selected step 10: time (calendar days)"
label variable BE_7_3_1_310 "Foreign post-incorporation selected step 10: cost (local currency)"
label variable BE_7_3_1_111 "Foreign post-incorporation selected step 11: agency"
label variable BE_7_3_1_211 "Foreign post-incorporation selected step 11: time (calendar days)"
label variable BE_7_3_1_311 "Foreign post-incorporation selected step 11: cost (local currency)"
