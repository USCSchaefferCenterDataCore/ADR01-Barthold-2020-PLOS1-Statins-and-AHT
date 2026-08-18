/* Adapted from ccw.sas (USCSchaefferCenterDataCore/ADR01-Barthold-2020-PLOS1-Statins-and-AHT).
   The original reads bsf.bsfccYYYY (2007-2014) from a restricted CMS Chronic
   Conditions Warehouse beneficiary summary file behind a Data Use Agreement
   library (%include setup.inc, %partABlib(types=bsf)) and is not runnable
   outside that environment. This bundle keeps the original's own merge /
   "earliest onset date across years" logic (the min(of ...) across per-year
   comorbidity-onset-date variables, plus the year_alzhe derived field)
   verbatim, driven against a small synthetic per-year CCW extract built
   inline instead of bsf.bsfccYYYY. */

data ccw2007;
	length bene_id $ 15;
	input bene_id $ amie_2007 :mmddyy10. atrialfe_2007 :mmddyy10. alzhe_2007 :mmddyy10.;
	format amie_2007 atrialfe_2007 alzhe_2007 mmddyy10.;
	datalines;
S00000001 03/14/2007 . .
S00000002 . . 01/05/2007
;
run;

data ccw2008;
	length bene_id $ 15;
	input bene_id $ amie_2008 :mmddyy10. atrialfe_2008 :mmddyy10. alzhe_2008 :mmddyy10.;
	format amie_2008 atrialfe_2008 alzhe_2008 mmddyy10.;
	datalines;
S00000001 . 06/02/2008 .
S00000002 09/09/2008 . 01/05/2007
;
run;

data ccw2009;
	length bene_id $ 15;
	input bene_id $ amie_2009 :mmddyy10. atrialfe_2009 :mmddyy10. alzhe_2009 :mmddyy10.;
	format amie_2009 atrialfe_2009 alzhe_2009 mmddyy10.;
	datalines;
S00000001 . . 11/20/2009
S00000002 . 02/18/2009 01/05/2007
;
run;

data ccw_merged;
	merge ccw2007 ccw2008 ccw2009;
	by bene_id;
	amie=min(of amie_2007-amie_2009);
	atrialfe=min(of atrialfe_2007-atrialfe_2009);
	alzhe=min(of alzhe_2007-alzhe_2009);
	year_alzhe=year(alzhe);
	format amie atrialfe alzhe mmddyy10.;
run;

proc freq data=ccw_merged;
	table year_alzhe;
run;

proc print data=ccw_merged; run;
