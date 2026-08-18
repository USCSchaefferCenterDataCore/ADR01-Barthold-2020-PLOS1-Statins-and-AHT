/* Caller for the %listv macro in clmids.sas (USCSchaefferCenterDataCore/ADR01-Barthold-2020-PLOS1-Statins-and-AHT).
   clmids.sas builds a bene-level flag file across claim types (ip, snf, op,
   hha, car, dme, partd, ...) by pulling distinct bene_ids from restricted
   CMS claim-type libraries (%include setup.inc, libname claimdt/pdesum/
   benestat all point outside the repo). The %listv helper macro that
   expands a claim-type list into a prefixed/suffixed variable list is
   self-contained, so this bundle exercises it directly - build a small
   synthetic "has claim of type X" flag dataset using the repo's own
   types06p claim-type list and typstr06p flag-string convention, then use
   %listv to construct the array/rename lists the same way clmids.sas does. */

%macro listv(pref,types,sfx=);
    %let i=1;
    %let typ=%scan(&types,&i);
    %do %while (%length(&typ)>0);
        &pref&typ&sfx
        %let i=%eval(&i+1);
        %let typ=%scan(&types,&i);
    %end;
%mend;

%let types06p=ip snf med op hha hos car dme partd;
%let ntyp06p=9;
%let typstr06p=ismohxcdp;

data claim_flags_2010;
	length bene_id $ 15;
	length %listv(in,&types06p,sfx=2010) 3;
	length typstr2010 $ &ntyp06p;
	input bene_id $ inip2010 insnf2010 inmed2010 inop2010 inhha2010 inhos2010 incar2010 indme2010 inpartd2010;
	datalines;
S00000001 1 0 1 1 0 0 1 0 1
S00000002 0 1 1 0 0 0 1 1 1
S00000003 1 1 1 1 1 0 1 1 1
S00000004 0 0 1 0 0 0 0 0 1
;

	array in_[*] %listv(in,&types06p,sfx=2010);
	do i=1 to dim(in_);
		if in_[i]=1 then substr(typstr2010,i,1)=substr("&typstr06p",i,1);
		else substr(typstr2010,i,1)="-";
	end;
	drop i;
run;

proc print data=claim_flags_2010; run;

proc freq data=claim_flags_2010;
	table typstr2010 / missing list;
run;
