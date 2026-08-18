/* Adapted from dementia_dx.sas (USCSchaefferCenterDataCore/ADR01-Barthold-2020-PLOS1-Statins-and-AHT).
   The original reads dx.&ctyp._diag&year from a restricted CMS Chronic
   Conditions Data Warehouse diagnosis extract behind a Data Use Agreement
   library (%include setup.inc, libname dx cvp "...DiagnosisCodes") and is
   not runnable outside that environment. This bundle keeps the original's
   own dementia-subtype classification logic (the SELECT block mapping
   ICD-9 diagnosis codes to a dxtypes summary string) verbatim, and its own
   published CCW dementia ICD-9 code lists (%let ccw_dx / oth_dx / AD_dx /
   ftd_dx / ...), driven against a small synthetic diagnosis-code sample
   instead of the restricted claims extract. */

%let ccw_dx="3310"  "33111" "33119" "3312"  "3317"  "2900"  "29010"
            "29011" "29012" "29013" "29020" "29021" "2903"  "29040"
            "29041" "29042" "29043" "2940"  "29410" "29411" "29420"
            "29421" "2948"  "797";

%let oth_dx="33182" "33183" "33189" "3319" "2908" "2909" "2949";

/* dementia codes by type */
%let AD_dx="3310";
%let ftd_dx="33111", "33119";
%let vasc_dx="29040", "29041", "29042", "29043";
%let presen_dx="29010", "29011", "29012", "29013";
%let senile_dx="3312", "2900",  "29020", "29021", "2903", "797";
%let unspec_dx="29420", "29421";
%let class_else="3317", "2940", "29410", "29411", "2948" ;

/**** other dementia dx codes, not on ccw list ****/
%let lewy_dx="33182";
%let mci_dx="33183";
%let degen="33189", "3319";
%let oth_sen="2908", "2909";
%let oth_clelse="2949";

%let max_demdx=9;

data diag_sample;
	length bene_id $ 15 year 3 claim_id $ 15;
	length diag1-diag5 $ 7;
	input bene_id $ year claim_id $ diag1 $ diag2 $ diag3 $ diag4 $ diag5 $;
	datalines;
S00000001 2010 CLM00001 3310 . . . .
S00000002 2011 CLM00002 33111 29420 . . .
S00000003 2012 CLM00003 2900 . . . .
S00000004 2013 CLM00004 33182 33183 . . .
S00000005 2014 CLM00005 78900 25000 . . .
;
run;

data adrd_dx_sample;
	set diag_sample (keep=bene_id year claim_id diag1-diag5);

	length demdx1-demdx&max_demdx $ 5 dxtypes $ 13;
	length n_ccwdem n_othdem n_demdx dxsub 3;

	array diag_[*] diag1-diag5;
	array demdx_[*] demdx1-demdx&max_demdx;

	/* count how many dementia-related dx are found,
	   separately by ccw list and other list.
	   Keep first 5 dx codes found. (verbatim from dementia_dx.sas) */
	n_ccwdem=0;
	n_othdem=0;
	dxsub=0;
	do i=1 to dim(diag_);
		if diag_[i] in (&ccw_dx) then n_ccwdem=n_ccwdem+1;
		if diag_[i] in (&oth_dx) then n_othdem=n_othdem+1;
		if diag_[i] in (&ccw_dx &oth_dx) then do;
			found=0;
			do j=1 to dxsub;
				if diag_[i]=demdx_[j] then found=j;
			end;
			if found=0 then do;
				dxsub=dxsub+1;
				if dxsub<=&max_demdx then demdx_[dxsub]=diag_[i];
			end;
		end;
	end;

	if n_ccwdem=0 and n_othdem=0 then delete;  /* just keep dementia diagnoses */

	n_demdx=sum(n_ccwdem,n_othdem);

	/* summarize the types of dementia dx
	   into a string: AFVPSUElmdse
	   uppercase are CCW dx codes, lowercase are others */

	do j=1 to dxsub;
		select (demdx_[j]);
			when (&AD_dx)  substr(dxtypes,1,1)="A";
			when (&ftd_dx) substr(dxtypes,2,1)="F";
			when (&vasc_dx) substr(dxtypes,3,1)="V";
			when (&presen_dx) substr(dxtypes,4,1)="P";
			when (&senile_dx) substr(dxtypes,5,1)="S";
			when (&unspec_dx) substr(dxtypes,6,1)="U";
			when (&class_else) substr(dxtypes,7,1)="E";
			when (&lewy_dx) substr(dxtypes,8,1)="l";
			when (&mci_dx) substr(dxtypes,9,1)="m";
			when (&degen) substr(dxtypes,10,1)="d";
			when (&oth_sen) substr(dxtypes,11,1)="s";
			when (&oth_clelse) substr(dxtypes,12,1)="e";
			otherwise substr(dxtypes,13,1)="X";
		end;
	end;

	drop diag1-diag5 i j;
	rename dxsub=dx_max;

	label n_ccwdem="# of CCW dementia dx"
	      n_othdem="# of other dementia dx"
	      n_demdx="Total # of dementia dx"
	      dxsub="# of unique dementia dx"
	      dxtypes="String summarizing types of dementia dx"
	      ;
run;

proc print data=adrd_dx_sample; run;

proc freq data=adrd_dx_sample;
	table n_ccwdem n_othdem n_demdx dx_max dxtypes / missing list;
run;
