/* Adapted from geoses.sas (USCSchaefferCenterDataCore/ADR01-Barthold-2020-PLOS1-Statins-and-AHT).
   The original merges bene_geo_YYYY.dta / zcta2010tozip.dta / ACS education & income
   extracts from a restricted CMS Data Use Agreement library (%include setup.inc,
   libname geo/xwalk/acs/repbase all point outside the repo to DUA-51866 paths) and
   is not runnable outside that environment. This bundle keeps the original's own
   fips_state -> cen4 (census region) recode logic verbatim -- the one piece of the
   pipeline that is pure derivation logic, not a restricted-data read -- and drives
   it against a small synthetic geography sample built inline instead of
   geo.bene_geo_YYYY. */

data geo_sample;
	length bene_id $ 15 fips_state $ 2 fips_county $ 3 zip3 $ 3 zip5 $ 5;
	input bene_id $ fips_state $ fips_county $ zip3 $ zip5 $;
	datalines;
S00000001 25 025 021 02138
S00000002 06 037 900 90001
S00000003 48 201 770 77002
S00000004 17 031 606 60601
S00000005 53 033 981 98101
S00000006 12 086 331 33101
S00000007 36 061 100 10001
S00000008 72 127 009 00901
S00000009 78 010 008 00820
S00000010 60 010 968 96799
;
run;

/* fips_state -> cen4 recode, copied verbatim from geoses.sas (geo_wide_0714 step) */
data geo_wide_0714;
	set geo_sample;

	* Census regions
			NE 1, MW 2, S 3, W 4, 0 5;
		if fips_state="01" then cen4=3; * AL;
		if fips_state="02" then cen4=4; * AK;
			* AS;
		if fips_state="04" then cen4=4; * AZ;
		if fips_state="05" then cen4=3; * AR;
		if fips_state="06" then cen4=4; * CA;
			* CZ;
		if fips_state="08" then cen4=4; * CO;
		if fips_state="09" then cen4=1; * CT;
		if fips_state="10" then cen4=3; * DE;
		if fips_state="11" then cen4=3; * DC;
		if fips_state="12" then cen4=3; * FL;
		if fips_state="13" then cen4=3; * GA;
			* GU;
		if fips_state="15" then cen4=4; * HI;
		if fips_state="16" then cen4=4; * ID;
		if fips_state="17" then cen4=2; * IL;
		if fips_state="18" then cen4=2; * IN;
		if fips_state="19" then cen4=2; * IA;
		if fips_state="20" then cen4=2; * KS;
		if fips_state="21" then cen4=3; * KY;
		if fips_state="22" then cen4=3; * LA;
		if fips_state="23" then cen4=1; * ME;
		if fips_state="24" then cen4=3; * MD;
		if fips_state="25" then cen4=1; * MA;
		if fips_state="26" then cen4=2; * MI;
		if fips_state="27" then cen4=2; * MN;
		if fips_state="28" then cen4=3; * MS;
		if fips_state="29" then cen4=2; * MO;
		if fips_state="30" then cen4=4; * MT;
		if fips_state="31" then cen4=2; * NE;
		if fips_state="32" then cen4=4; * NV;
		if fips_state="33" then cen4=1; * NH;
		if fips_state="34" then cen4=1; * NJ;
		if fips_state="35" then cen4=4; * NM;
		if fips_state="36" then cen4=1; * NY;
		if fips_state="37" then cen4=3; * NC;
		if fips_state="38" then cen4=2; * ND;
		if fips_state="39" then cen4=2; * OH;
		if fips_state="40" then cen4=3; * OK;
		if fips_state="41" then cen4=4; * OR;
		if fips_state="42" then cen4=1; * PA;
			* PR;
		if fips_state="44" then cen4=1; * RI;
		if fips_state="45" then cen4=3; * SC;
		if fips_state="46" then cen4=2; * SD;
		if fips_state="47" then cen4=3; * TN;
		if fips_state="48" then cen4=3; * TX;
		if fips_state="49" then cen4=4; * UT;
		if fips_state="50" then cen4=1; * VT;
		if fips_state="51" then cen4=3; * VA;
			* VI;
		if fips_state="53" then cen4=4; * WA;
		if fips_state="54" then cen4=3; * WV;
		if fips_state="55" then cen4=2; * WI;
		if fips_state="56" then cen4=4; * WY;
		if fips_state="60" then cen4=5; * AS;
		if fips_state="66" then cen4=5; * GU;
		if fips_state="72" then cen4=5; * PR;
		if fips_state="78" then cen4=5; * VI;
		if fips_state="FC" then cen4=5; * UP, FC;

run;

proc freq data=geo_wide_0714;
	table cen4;
run;

proc print data=geo_wide_0714;
	var bene_id fips_state zip5 cen4;
run;
