/* Caller for sascontents.mac (USCSchaefferCenterDataCore/ADR01-Barthold-2020-PLOS1-Statins-and-AHT).
   sascontents.mac is a standalone utility macro (no external library
   dependencies) used throughout this repo's pipeline (e.g. from
   extprocs1.mac and clmids.sas) to dump PROC CONTENTS + PROC MEANS of a
   working dataset to a text file via PROC PRINTTO. This bundle exercises it
   directly against a small synthetic dataset shaped like the bene-level
   extracts the repo produces (bene_id + a couple of numeric flags), writing
   the contents listing to a relative path inside this bundle instead of the
   repo's own Contents/ directory tree. */

%macro sascontents(fn,lib=work,contdir=,opt=position,domeans=N);
   proc printto print="&contdir.&fn..contents.txt" new;
   proc contents data=&lib..&fn &opt;
   run;
   %if %upcase(&domeans)=Y %then %do;
       proc means data=&lib..&fn;
       run;
   %end;
   proc printto;
   run;
%mend;

data work.bene_sample;
	length bene_id $ 15;
	input bene_id $ ffs_flag ptd_flag age;
	datalines;
S00000001 1 1 68
S00000002 1 0 72
S00000003 0 1 81
S00000004 1 1 66
;
run;

%sascontents(bene_sample,lib=work,contdir=./,opt=position,domeans=Y)

/* print the captured contents listing back into the log/output for review */
data _null_;
	infile "./bene_sample.contents.txt";
	input;
	put _infile_;
run;
