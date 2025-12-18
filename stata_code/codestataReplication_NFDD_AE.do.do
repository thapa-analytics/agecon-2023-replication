/****************************************************************************************
Project:        NSAF Project: CIMMYT Kathmandu
File:           Replication_NFDD_AE.do
Purpose:        Replicate main tables and appendix results for AE paper
Author:         Ganesh Thapa/Yam Gaihre/Dyutiman Choudhary/Shriniwas Gautam
Contact:        thapaganesh@gmail.com
Last updated:   2025-12-17
Stata version:  15+ (recommended 16/17/18)

Repository notes:
- Do NOT hard-code machine paths. Set PROJ to your repo root.
- Outputs written to: output/ (tables/logs)
****************************************************************************************/

version 17.0
clear all
set more off
set linesize 120

*----------------------------------*
* 0) Project paths and folders     *
*----------------------------------*
* Set project root (repo folder). Option A: manual
* global PROJ "C:\Users\thapagxc\Desktop\Git_docs\agecon_replication\AE_Data_and_Model_Appendix"

* Option B: assume you started Stata in the repo root
global PROJ "`c(pwd)'"

global INPUT  "$PROJ/Stata_Datafiles"
global OUTPUT "$PROJ/Output"

cap mkdir "$OUTPUT"
cap mkdir "$OUTPUT/logs"
cap mkdir "$OUTPUT/tables"

cap log close _all
log using "$OUTPUT/logs/Replication_NFDD_AE.log", replace text

di as txt "Project root: $PROJ"
di as txt "Input folder: $INPUT"
di as txt "Output folder: $OUTPUT"

*----------------------------------*
* 1) Dependencies (user-written)   *
*----------------------------------*
* estout (esttab/eststo/estpost)
cap which esttab
if _rc ssc install estout, replace

* outreg2
cap which outreg2
if _rc ssc install outreg2, replace

* pscore + pbalchk (Becker & Ichino style matching)
* NOTE: pscore is user-written; install if missing.
cap which pscore
if _rc {
    di as txt "Installing pscore from SSC..."
    ssc install pscore, replace
}

cap which pbalchk
if _rc {
    di as txt "Installing pbalchk from SSC..."
    ssc install pbalchk, replace
}

*----------------------------------*
* 2) Helper macros                 *
*----------------------------------*
* Standard star levels for esttab/outreg2 (if used)
global STAR "star(* 0.10 ** 0.05 *** 0.01)"

*----------------------------------*
* TABLE 1: Descriptive statistics  *
*----------------------------------*
use "$INPUT/nfdd_data", clear

di as result "Running Table 1: Descriptive statistics..."

global XVAR ///
    subsfert_agcoop hh_size highest_year_educ gender_hh_head age_hh_head resid_yr eco_good ///
    bank_acct peer_inter agprog_tv_fm take_risk time_preferen net_seller hh_activ_farm ///
    tract_mintill agext_seek recycl_seed irrig_access_78 lease_land_78 fym_app fert_short ///
    hoard_fertz land_own_katt rice_kattha_78 covid_fertav_purch_20 covid_fr_luckcl_20 ///
    covid_fr_lvis_20 covid_fertav_purch_21 covid_fr_luckcl_21 covid_fr_lvis_21 ///
    owner_close_rel_21 rural gravel blacktopp adj_min_mkt adj_min_bankcred altitude ///
    bara chitwan jhapa kailali nawalpur tanahun

eststo clear
quietly eststo A: estpost tabstat $XVAR if treat_stat==1, stat(mean sd) columns(statistics)
quietly eststo B: estpost tabstat $XVAR if treat_stat==0, stat(mean sd) columns(statistics)
quietly eststo C: estpost tabstat $XVAR,              stat(mean sd) columns(statistics)

* Export descriptive stats table
esttab A B C using "$OUTPUT/tables/Table1_Descriptives.rtf", ///
    cells(mean(fmt(2)) sd(fmt(2) par)) ///
    label mtitle("Treated group" "Control group" "Pooled") ///
    se $STAR replace

* Mean difference t-test (pooled, by treat_stat)
eststo clear
quietly eststo D: estpost ttest $XVAR, by(treat_stat)

esttab D using "$OUTPUT/tables/Table1_MeanDiff.rtf", ///
    label mtitle("Mean diff") se $STAR replace


*----------------------------------*
* TABLE 2: Before vs after status  *
*----------------------------------*
di as result "Running Table 2: Before/After t-tests..."

* Time spent in a single visit (minutes)
ttest tm_spend_sing_21 == tm_spend_sing_20 if treat_stat==1
ttest tm_spend_sing_21 == tm_spend_sing_20 if treat_stat==0
ttest change_time_single_coop = change_time_single_agdeal, unpaired

* Opportunity cost (NPR)
ttest opp_cost_time_21 == opp_cost_time_20 if treat_stat==1
ttest opp_cost_time_21 == opp_cost_time_20 if treat_stat==0
ttest change_opp_cost_coop = change_opp_cost_agdeal, unpaired

* Search cost (NPR)
ttest search_cost_21 == search_cost_20 if treat_stat==1
ttest search_cost_21 == search_cost_20 if treat_stat==0
ttest change_search_cost_coop = change_search_cost_agdeal, unpaired

* Waiting time (minutes)
ttest wait_tm_21 == wait_tm_20 if treat_stat==1
ttest wait_tm_21 == wait_tm_20 if treat_stat==0
ttest change_wait_tm_coop = change_wait_tm_agdeal, unpaired

* Travel cost (NPR)
ttest trav_cost_21 == trav_cost_20 if treat_stat==1
ttest trav_cost_21 == trav_cost_20 if treat_stat==0
ttest change_trav_cost_coop = change_trav_cost_agdeal, unpaired

* Phone cost (NPR)  NOTE: use == for equality test
ttest cost_sp_ph_21 == cost_sp_ph_20 if treat_stat==1
ttest cost_sp_ph_21 == cost_sp_ph_20 if treat_stat==0
ttest change_cost_sp_ph_coop = change_cost_sp_ph_agdeal, unpaired

* Prices and quantity
ttest urea_price_21 == urea_price_20 if treat_stat==1
ttest urea_price_21 == urea_price_20 if treat_stat==0
ttest change_urea_price_coop = change_urea_price_agdeal, unpaired

ttest dap_price_21 == dap_price_20 if treat_stat==1
ttest dap_price_21 == dap_price_20 if treat_stat==0
ttest change_dap_price_coop = change_dap_price_agdeal, unpaired

ttest mop_price_21 == mop_price_20 if treat_stat==1
ttest mop_price_21 == mop_price_20 if treat_stat==0
ttest change_mop_price_coop = change_mop_price_agdeal, unpaired

ttest urea_21 == urea_20 if treat_stat==1
ttest urea_21 == urea_20 if treat_stat==0
ttest change_urea_qt_coop = change_urea_qt_agdeal, unpaired

ttest qt_dap_21 == qt_dap_20 if treat_stat==1
ttest qt_dap_21 == qt_dap_20 if treat_stat==0
ttest change_dap_qt_coop = change_dap_qt_agdeal, unpaired

ttest qt_mop_21 == qt_mop_20 if treat_stat==1
ttest qt_mop_21 == qt_mop_20 if treat_stat==0
ttest change_mop_qt_coop = change_mop_qt_agdeal, unpaired


/****************************************************************************************
TABLE 3: DID + PSM (agrodealers) – travel time, search cost, opp cost
****************************************************************************************/
di as result "Running Table 3: DID + PSM..."

use "$INPUT/nfdd_double_diff", clear

* Construct future-treated indicator (treated in 2021), assign to baseline (2020)
bysort _id: egen treat_stat20 = max(treat_stat*(year==2021))
label var treat_stat20 "Treated in 2021 (indicator), used for baseline PS estimation"

* Baseline only for propensity score estimation
keep if year==2020

* District fixed effects dummies for matching (optional)
tab district, gen(dis_)

* P-score estimation + common support + blocking
* Note: pscore must be installed (SSC). Level is significance for balancing in blocks.
pscore treat_stat20 ///
    highest_year_educ perc_agrprod_sold hh_size gender_hh_head rural blacktopp gravel ///
    rice_kattha irrig_access covid_fertav_purch owner_close_rel hill fym_app, ///
    pscore(ps98) blockid(blockf1) comsup level(0.001)

* Keep matched blocks only, retain ids
keep if blockf1 < .
keep _id
duplicates drop _id, force
sort _id
tempfile matched_ids
save `matched_ids'

* Merge matched IDs back to full panel
use "$INPUT/nfdd_double_diff", clear
merge m:1 _id using `matched_ids'
keep if _merge==3
drop _merge

xtset _id year

*------------------------------*
* Outcomes for Table 3         *
*------------------------------*
* Time spent (single visit)
xtreg tm_spend_sing int_yr_tr year_dum treat_stat, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table3_timsp_dd.doc", word dec(3) replace label ctitle(Model 1)

xtreg tm_spend_sing year_dum treat_stat int_yr_tr ///
    covid_fertav_purch covid_fr_luckcl rice_kattha qt_fert cycle wait_time ///
    lease_land fym_app, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table3_timsp_dd.doc", word dec(3) append label ctitle(Model 2)

* Search cost
xtreg search_cost int_yr_tr year_dum treat_stat, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table3_timsp_dd.doc", word dec(3) append label ctitle(Search cost: Model 1)

xtreg search_cost year_dum treat_stat int_yr_tr ///
    covid_fertav_purch covid_fr_luckcl rice_kattha qt_fert cycle lease_land fym_app, ///
    fe vce(robust)
outreg2 using "$OUTPUT/tables/Table3_timsp_dd.doc", word dec(3) append label ctitle(Search cost: Model 2)

* Opportunity cost of time
xtreg opp_cost_time int_yr_tr year_dum treat_stat, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table3_timsp_dd.doc", word dec(3) append label ctitle(Opp cost: Model 1)

xtreg opp_cost_time int_yr_tr year_dum treat_stat ///
    covid_fertav_purch covid_fr_luckcl rice_kattha qt_fert cycle lease_land fym_app, ///
    fe vce(robust)
outreg2 using "$OUTPUT/tables/Table3_timsp_dd.doc", word dec(3) append label ctitle(Opp cost: Model 2)


/****************************************************************************************
TABLE 4: DID + PSM – fertilizer prices and quantities
****************************************************************************************/
di as result "Running Table 4: DID + PSM – prices and quantities..."

* Prices
xtreg urea_price year_dum treat_stat int_yr_tr, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table4_fertqtpr_dd.doc", word dec(3) replace label ctitle(Urea price: Model 1)

xtreg urea_price year_dum treat_stat int_yr_tr ///
    covid_fertav_purch owner_close_rel rice_kattha qt_urea irrig_access fym_app, ///
    fe vce(robust)
outreg2 using "$OUTPUT/tables/Table4_fertqtpr_dd.doc", word dec(3) append label ctitle(Urea price: Model 2)

xtreg dap_price year_dum treat_stat int_yr_tr, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table4_fertqtpr_dd.doc", word dec(3) append label ctitle(DAP price: Model 1)

xtreg dap_price year_dum treat_stat int_yr_tr ///
    covid_fertav_purch owner_close_rel rice_kattha qt_dap irrig_access fym_app, ///
    fe vce(robust)
outreg2 using "$OUTPUT/tables/Table4_fertqtpr_dd.doc", word dec(3) append label ctitle(DAP price: Model 2)

xtreg mop_price year_dum treat_stat int_yr_tr, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table4_fertqtpr_dd.doc", word dec(3) append label ctitle(MOP price: Model 1)

xtreg mop_price year_dum treat_stat int_yr_tr ///
    covid_fertav_purch owner_close_rel rice_kattha qt_mop irrig_access fym_app, ///
    fe vce(robust)
outreg2 using "$OUTPUT/tables/Table4_fertqtpr_dd.doc", word dec(3) append label ctitle(MOP price: Model 2)

* Quantities
xtreg qt_urea year_dum treat_stat int_yr_tr, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table4_fertqtpr_dd.doc", word dec(3) append label ctitle(Urea qty: Model 1)

xtreg qt_urea year_dum treat_stat int_yr_tr ///
    covid_fertav_purch owner_close_rel rice_kattha irrig_access ///
    urea_price search_cost tm_spend_sing fym_app, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table4_fertqtpr_dd.doc", word dec(3) append label ctitle(Urea qty: Model 2)

xtreg qt_dap year_dum treat_stat int_yr_tr, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table4_fertqtpr_dd.doc", word dec(3) append label ctitle(DAP qty: Model 1)

xtreg qt_dap year_dum treat_stat int_yr_tr ///
    covid_fertav_purch owner_close_rel rice_kattha irrig_access ///
    dap_price search_cost tm_spend_sing fym_app, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table4_fertqtpr_dd.doc", word dec(3) append label ctitle(DAP qty: Model 2)

xtreg qt_mop year_dum treat_stat int_yr_tr, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table4_fertqtpr_dd.doc", word dec(3) append label ctitle(MOP qty: Model 1)

xtreg qt_mop year_dum treat_stat int_yr_tr ///
    covid_fertav_purch owner_close_rel rice_kattha irrig_access ///
    mop_price search_cost tm_spend_sing fym_app, fe vce(robust)
outreg2 using "$OUTPUT/tables/Table4_fertqtpr_dd.doc", word dec(3) append label ctitle(MOP qty: Model 2)


/****************************************************************************************
TABLE 5: Cooperative bias (before/after directive)
****************************************************************************************/
di as result "Running Table 5: Cooperative bias regressions..."

use "$INPUT/nfdd_data", clear

* Before directive implementation (2020)
reg urea_20 urea_coop subsfert_agcoop cooperative i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table5_bias_coop.doc", word dec(3) replace label ctitle(Model 1) addtext(District FE, YES)

reg urea_20 urea_coop subsfert_agcoop cooperative urea_price_20 highest_year_educ ///
    gender_hh_head age_hh_head eco_good bank_acct peer_inter take_risk time_preferen ///
    agext_seek recycl_seed irrig_access_77 fert_short land_own_katt rural earthen ///
    adj_min_bankcred i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table5_bias_coop.doc", word dec(3) append label ctitle(Model 2) addtext(District FE, YES)

reg qt_dap_20 dap_coop subsfert_agcoop cooperative i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table5_bias_coop.doc", word dec(3) append label ctitle(DAP: Model 1) addtext(District FE, YES)

reg qt_dap_20 dap_coop subsfert_agcoop cooperative dap_price_20 highest_year_educ ///
    gender_hh_head age_hh_head eco_good bank_acct peer_inter take_risk time_preferen ///
    agext_seek recycl_seed irrig_access_77 fert_short land_own_katt rural earthen ///
    adj_min_bankcred i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table5_bias_coop.doc", word dec(3) append label ctitle(DAP: Model 2) addtext(District FE, YES)

reg qt_mop_20 mop_coop subsfert_agcoop cooperative i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table5_bias_coop.doc", word dec(3) append label ctitle(MOP: Model 1) addtext(District FE, YES)

reg qt_mop_20 mop_coop subsfert_agcoop cooperative mop_price_20 highest_year_educ ///
    gender_hh_head age_hh_head eco_good bank_acct peer_inter take_risk time_preferen ///
    agext_seek recycl_seed irrig_access_77 fert_short land_own_katt rural earthen ///
    adj_min_bankcred i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table5_bias_coop.doc", word dec(3) append label ctitle(MOP: Model 2) addtext(District FE, YES)

* After directive implementation (2021)
reg urea_21 urea_coop1 subsfert_agcoop coop_ward i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table5_bias_coop.doc", word dec(3) append label ctitle(Urea 2021: Model 3) addtext(District FE, YES)

reg urea_21 urea_coop1 subsfert_agcoop coop_ward urea_price_21 highest_year_educ ///
    gender_hh_head age_hh_head eco_good bank_acct peer_inter take_risk time_preferen ///
    agext_seek recycl_seed irrig_access_78 fert_short land_own_katt rural earthen ///
    adj_min_bankcred i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table5_bias_coop.doc", word dec(3) append label ctitle(Urea 2021: Model 4) addtext(District FE, YES)

reg qt_dap_21 dap_coop1 subsfert_agcoop coop_ward i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table5_bias_coop.doc", word dec(3) append label ctitle(DAP 2021: Model 3) addtext(District FE, YES)

reg qt_dap_21 dap_coop1 subsfert_agcoop coop_ward dap_price_21 highest_year_educ ///
    gender_hh_head age_hh_head eco_good bank_acct peer_inter take_risk time_preferen ///
    agext_seek recycl_seed irrig_access_78 fert_short land_own_katt rural earthen ///
    adj_min_bankcred i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table5_bias_coop.doc", word dec(3) append label ctitle(DAP 2021: Model 4) addtext(District FE, YES)

reg qt_mop_21 mop_coop1 subsfert_agcoop coop_ward i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table5_bias_coop.doc", word dec(3) append label ctitle(MOP 2021: Model 3) addtext(District FE, YES)

reg qt_mop_21 mop_coop1 subsfert_agcoop coop_ward mop_price_21 highest_year_educ ///
    gender_hh_head age_hh_head eco_good bank_acct peer_inter take_risk time_preferen ///
    agext_seek recycl_seed irrig_access_78 fert_short land_own_katt rural earthen ///
    adj_min_bankcred i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table5_bias_coop.doc", word dec(3) append label ctitle(MOP 2021: Model 4) addtext(District FE, YES)


/****************************************************************************************
TABLE 6: Agrodealers bias (interaction terms)
****************************************************************************************/
di as result "Running Table 6: Agrodealers bias regressions..."

use "$INPUT/nfdd_data", clear

gen agrodeal_coopmem   = subsfert_agcoop * treat_stat
gen agrodeal_largefarm = large_farmer   * treat_stat
gen agrodeal_medfarm   = med_farmer     * treat_stat
gen agrodeal_smallfarm = marginal_farmer* treat_stat

reg urea_21 agrodeal_coopmem agrodeal_largefarm agrodeal_medfarm ///
    subsfert_agcoop large_farmer med_farmer treat_stat i.district, ///
    vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table6_bias_coop_agdeal.doc", word dec(3) replace label ctitle(Model 3) addtext(District FE, YES)

reg urea_21 agrodeal_coopmem agrodeal_largefarm agrodeal_medfarm ///
    subsfert_agcoop large_farmer med_farmer treat_stat ///
    urea_price_21 highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_78 fert_short land_own_katt ///
    rural earthen adj_min_bankcred i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table6_bias_coop_agdeal.doc", word dec(3) append label ctitle(Model 4) addtext(District FE, YES)

* (DAP and MOP blocks retained as in your script)
reg qt_dap_21 agrodeal_coopmem agrodeal_largefarm agrodeal_medfarm ///
    subsfert_agcoop large_farmer med_farmer treat_stat i.district, ///
    vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table6_bias_coop_agdeal.doc", word dec(3) append label ctitle(DAP: Model 3) addtext(District FE, YES)

reg qt_dap_21 agrodeal_coopmem agrodeal_largefarm agrodeal_medfarm ///
    subsfert_agcoop large_farmer med_farmer treat_stat ///
    dap_price_21 highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_78 fert_short land_own_katt ///
    rural earthen adj_min_bankcred i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table6_bias_coop_agdeal.doc", word dec(3) append label ctitle(DAP: Model 4) addtext(District FE, YES)

reg qt_mop_21 agrodeal_coopmem agrodeal_largefarm agrodeal_medfarm ///
    subsfert_agcoop large_farmer med_farmer treat_stat i.district, ///
    vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table6_bias_coop_agdeal.doc", word dec(3) append label ctitle(MOP: Model 3) addtext(District FE, YES)

reg qt_mop_21 agrodeal_coopmem agrodeal_largefarm agrodeal_medfarm ///
    subsfert_agcoop large_farmer med_farmer treat_stat ///
    mop_price_21 highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_78 fert_short land_own_katt ///
    rural earthen adj_min_bankcred i.district, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/Table6_bias_coop_agdeal.doc", word dec(3) append label ctitle(MOP: Model 4) addtext(District FE, YES)


/****************************************************************************************
APPENDIX: Balancing tests and robustness checks
****************************************************************************************/
di as result "Running Appendix tables..."

* Table A2: Balancing test
use "$INPUT/nfdd_double_diff", clear
bysort _id: egen treat_stat20 = max(treat_stat*(year==2021))
keep if year==2020
tab district, gen(dis_)

pscore treat_stat20 ///
    highest_year_educ perc_agrprod_sold hh_size gender_hh_head rural blacktopp gravel ///
    rice_kattha irrig_access covid_fertav_purch owner_close_rel hill fym_app, ///
    pscore(ps98) blockid(blockf1) comsup level(0.001)

* Without matching
pbalchk treat_stat highest_year_educ perc_agrprod_sold hh_size gender_hh_head ///
    rural blacktopp gravel rice_kattha irrig_access covid_fertav_purch owner_close_rel hill fym_app

* With matching (by strata)
pbalchk treat_stat highest_year_educ perc_agrprod_sold hh_size gender_hh_head ///
    rural blacktopp gravel rice_kattha irrig_access covid_fertav_purch owner_close_rel hill fym_app, ///
    strata(blockf1)

* Table A3: Robustness test (panel FE)
use "$INPUT/nfdd_double_diff", clear
xtset _id year

xtreg search_cost year_dum treat_stat int_yr_tr ///
    covid_fertav_purch owner_close_rel rice_kattha qt_urea qt_dap qt_mop irrig_access fym_app, ///
    fe vce(robust)
outreg2 using "$OUTPUT/tables/TableA3_tspen_fix.doc", word dec(3) replace label ctitle(Search cost (NRs))

xtreg tm_spend_sing year_dum treat_stat int_yr_tr ///
    covid_fertav_purch owner_close_rel rice_kattha qt_urea qt_dap qt_mop irrig_access fym_app, ///
    fe vce(robust)
outreg2 using "$OUTPUT/tables/TableA3_tspen_fix.doc", word dec(3) append label ctitle(Time spent (minutes))

xtreg mop_price year_dum treat_stat int_yr_tr ///
    covid_fertav_purch owner_close_rel rice_kattha qt_mop irrig_access fym_app, ///
    fe vce(robust)
outreg2 using "$OUTPUT/tables/TableA3_tspen_fix.doc", word dec(3) append label ctitle(NRs/kg)



*------------------------------*
* Table A4: Urea (by farmer type)
*------------------------------*
use "$INPUT/nfdd_data", clear

* Before directive implementation (2020)
reg urea_20 urea_coop subsfert_agcoop cooperative urea_price_20 ///
    highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_77 fert_short ///
    land_own_katt rural earthen adj_min_bankcred i.district ///
    if marginal_farmer==1, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/TableA4_bias_coop_urea_farmer_types.doc", ///
    word dec(3) replace label ctitle("Marginal/Small farmers (2020)") addtext(District FE, YES)

reg urea_20 urea_coop subsfert_agcoop cooperative urea_price_20 ///
    highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_77 fert_short ///
    land_own_katt rural earthen adj_min_bankcred i.district ///
    if med_farmer==1, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/TableA4_bias_coop_urea_farmer_types.doc", ///
    word dec(3) append label ctitle("Medium farmers (2020)") addtext(District FE, YES)

reg urea_20 urea_coop subsfert_agcoop cooperative urea_price_20 ///
    highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_77 fert_short ///
    land_own_katt rural earthen adj_min_bankcred i.district ///
    if large_farmer==1, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/TableA4_bias_coop_urea_farmer_types.doc", ///
    word dec(3) append label ctitle("Large farmers (2020)") addtext(District FE, YES)

* After directive implementation (2021)
reg urea_21 urea_coop1 subsfert_agcoop coop_ward urea_price_21 ///
    highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_78 fert_short ///
    land_own_katt rural earthen adj_min_bankcred i.district ///
    if marginal_farmer==1, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/TableA4_bias_coop_urea_farmer_types.doc", ///
    word dec(3) append label ctitle("Marginal/Small farmers (2021)") addtext(District FE, YES)

reg urea_21 urea_coop1 subsfert_agcoop coop_ward urea_price_21 ///
    highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_78 fert_short ///
    land_own_katt rural earthen adj_min_bankcred i.district ///
    if med_farmer==1, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/TableA4_bias_coop_urea_farmer_types.doc", ///
    word dec(3) append label ctitle("Medium farmers (2021)") addtext(District FE, YES)

reg urea_21 urea_coop1 subsfert_agcoop coop_ward urea_price_21 ///
    highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_78 fert_short ///
    land_own_katt rural earthen adj_min_bankcred i.district ///
    if large_farmer==1, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/TableA4_bias_coop_urea_farmer_types.doc", ///
    word dec(3) append label ctitle("Large farmers (2021)") addtext(District FE, YES)


*------------------------------*
* Table A5: MOP (by farmer type)
*------------------------------*
di as result "Running Appendix Table A5: Cooperative bias (MOP), by farmer type..."

* Before directive implementation (2020)
reg qt_mop_20 mop_coop subsfert_agcoop cooperative mop_price_20 ///
    highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_77 fert_short ///
    land_own_katt rural adj_min_bankcred i.district ///
    if marginal_farmer==1, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/TableA5_bias_coop_mop_farmer_types.doc", ///
    word dec(3) replace label ctitle("Marginal/Small farmers (2020)") addtext(District FE, YES)

reg qt_mop_20 mop_coop subsfert_agcoop cooperative mop_price_20 ///
    highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_77 fert_short ///
    land_own_katt rural adj_min_bankcred i.district ///
    if med_farmer==1, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/TableA5_bias_coop_mop_farmer_types.doc", ///
    word dec(3) append label ctitle("Medium farmers (2020)") addtext(District FE, YES)

reg qt_mop_20 mop_coop subsfert_agcoop cooperative mop_price_20 ///
    highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_77 fert_short ///
    land_own_katt rural adj_min_bankcred i.district ///
    if large_farmer==1, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/TableA5_bias_coop_mop_farmer_types.doc", ///
    word dec(3) append label ctitle("Large farmers (2020)") addtext(District FE, YES)

* After directive implementation (2021)
reg qt_mop_21 mop_coop subsfert_agcoop coop_ward mop_price_21 ///
    highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_78 fert_short ///
    land_own_katt rural adj_min_bankcred i.district ///
    if marginal_farmer==1, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/TableA5_bias_coop_mop_farmer_types.doc", ///
    word dec(3) append label ctitle("Marginal/Small farmers (2021)") addtext(District FE, YES)

reg qt_mop_21 mop_coop subsfert_agcoop coop_ward mop_price_21 ///
    highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_78 fert_short ///
    land_own_katt rural adj_min_bankcred i.district ///
    if med_farmer==1, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/TableA5_bias_coop_mop_farmer_types.doc", ///
    word dec(3) append label ctitle("Medium farmers (2021)") addtext(District FE, YES)

reg qt_mop_21 mop_coop subsfert_agcoop coop_ward mop_price_21 ///
    highest_year_educ gender_hh_head age_hh_head eco_good bank_acct peer_inter ///
    take_risk time_preferen agext_seek recycl_seed irrig_access_78 fert_short ///
    land_own_katt rural adj_min_bankcred i.district ///
    if large_farmer==1, vce(cluster uniqu_clust)
outreg2 using "$OUTPUT/tables/TableA5_bias_coop_mop_farmer_types.doc", ///
    word dec(3) append label ctitle("Large farmers (2021)") addtext(District FE, YES)

di as result "Appendix Tables A4–A5 completed."
log close

di as result "Replication completed."
log close _all
