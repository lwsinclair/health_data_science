/* SAS Lab 1 - Stress Echo.sas */
/* Adapted: replaced UNC LIBNAME/PROC IMPORT with inline DATALINES dataset */

/* Check that File was Read in Correctly */
PROC PRINT DATA=stress_echo; RUN;

/* Check Structure of the File and Variables */
PROC CONTENTS DATA=stress_echo ORDER=varnum; RUN;

/* Show Levels of Gender, hxofCig, ecg Variable */
PROC FREQ DATA=stress_echo;
	TABLES Gender hxofCig ecg;
RUN;

/* Check for Normality of Age */
PROC UNIVARIATE DATA=stress_echo NORMAL PLOT;
	VAR AGE;
RUN;

/* Create an Age Categorical Variable using Tertiles */
PROC RANK DATA=stress_echo OUT=stress_echo2 GROUPS=3;
	VAR age;
	RANKS age_tert;
RUN;

PROC FORMAT;
	VALUE age_tert
		0 = "26-63"
		1 = "63-73"
		2 = "73-93";
RUN;

DATA stress_echo2;
	SET stress_echo2;
	FORMAT age_tert age_tert.;
	LABEL age_tert = "Age Tertiles";

	/* Gender */
	IF Gender="female" THEN gender_num=0;
    IF Gender="male" THEN gender_num=1;

	/* hxofCig */
	IF hxofCig="non-smoker" THEN hxofCig_num=0;
    IF hxofCig="moderate" THEN hxofCig_num=1;
	IF hxofCig="heavy" THEN hxofCig_num=2;

	/* ecg */
	IF ecg="normal" THEN ecg_num=0;
    IF ecg="equivocal" THEN ecg_num=1;
	IF ecg="MI" THEN ecg_num=2;
RUN;

/* Check Descriptive Statistics of Continuous Variables */
PROC MEANS DATA=stress_echo2 N NMISS MEAN STD MIN Q1 MEDIAN Q3 MAX SKEWNESS KURTOSIS MAXDEC=2;
	VAR basebp pkhr sbp age baseEF dobEF;
RUN;

/* Research Question: Is there a relationship between hxofCig and hxofMI? */
PROC FREQ DATA=stress_echo2;
	TABLES hxofCig*hxofMI;
RUN;

/* Research Question: Is there a difference between gender for Baseline Blood Pressure? */
PROC SORT DATA=stress_echo2;
	BY gender;
RUN;

/* Independent (Student) T-test */
PROC TTEST DATA=stress_echo2;
	CLASS Gender;
	VAR baseBP;
RUN;

/* Research Question: Is there a difference between ages for Baseline EF? */
PROC SORT DATA=stress_echo2;
	BY age_tert;
RUN;

/* One-Way ANOVA */
PROC ANOVA DATA=stress_echo2;
	CLASS age_tert;
	MODEL baseEF = age_tert;
	MEANS age_tert / SNK;
RUN;

/* Research Question: Is there a difference between baselineEF and dobEF? */
PROC TTEST DATA=stress_echo2;
	PAIRED baseEF * dobEF;
RUN;

/* Research Question: Is there an association between Baseline BP and Baseline EF? */
PROC CORR DATA=stress_echo2 PEARSON SPEARMAN KENDALL;
	VAR basebp;
	WITH baseEF;
RUN;
