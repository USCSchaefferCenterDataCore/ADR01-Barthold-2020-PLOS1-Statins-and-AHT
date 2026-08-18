/* Adapted from ndcbyclass.sas (USCSchaefferCenterDataCore/ADR01-Barthold-2020-PLOS1-Statins-and-AHT).
   The original reads fdb.fdb_ndc_extract from a restricted First DataBank
   extract behind a CMS Data Use Agreement library (%include setup.inc,
   libname fdb "&datalib.Extracts/FDB/") and is not runnable outside that
   environment. This bundle keeps the original's own %freq_hic3 / %freq_ahfs
   macros verbatim and drives them against a small synthetic NDC-by-class
   sample built inline, using the same HIC3/AHFS drug-class label strings
   (ACE INHIBITOR, BETA BLO, THIAZIDE, ...) the original script searches for -
   these are First DataBank / published drug-classification labels, not
   patient data. */

data fdb_ndc_extract;
	length ndc $ 11 hic3_desc $ 40 ahfs_desc $ 40;
	input ndc $ hic3_desc & $40. ahfs_desc & $40.;
	datalines;
00071015523 ACE INHIBITOR  CARDIOVASCULAR AGENTS
00378201505 BETA BLOCKER,CARDIO-SELECTIVE  CARDIOVASCULAR AGENTS
00591377410 THIAZIDE DIURETIC  CARDIOVASCULAR AGENTS
00781538192 CALCIUM CHANNEL BLOCKER  CARDIOVASCULAR AGENTS
00904629061 LOOP DIURETIC  CARDIOVASCULAR AGENTS
51079040901 ANGIOTENSIN II RECEPTOR ANTAG  CARDIOVASCULAR AGENTS
52959004630 BIGUANIDE  ANTIDIABETIC AGENTS
54569446600 SULFONYLUREA  ANTIDIABETIC AGENTS
55111012105 INSULIN  ANTIDIABETIC AGENTS
68115049430 DPP-4 INHIBITOR  ANTIDIABETIC AGENTS
;
run;

/* macros copied verbatim from ndcbyclass.sas */
%macro freq_hic3(str);
proc freq data=fdb_ndc_extract;
	where find(hic3_desc,"&str.");
	table hic3_desc;
	title3 "HIC3 &str.";
run;
%mend;

%macro freq_ahfs(str);
proc freq data=fdb_ndc_extract;
	where find(ahfs_desc,"&str.");
	table ahfs_desc;
	title3 "AHFS &str.";
run;
%mend;

/* same drug-class searches as the Hypertension section of ndcbyclass.sas */
%freq_hic3(ACE INHIBITOR);
%freq_hic3(BETA BLO);
%freq_hic3(THIAZIDE);
%freq_hic3(BIGUANIDE);
%freq_ahfs(ANTIDIABETIC);
