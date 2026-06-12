/* DSC510_PA1_ShuyaChiang_update.sas - Framingham Heart Study Analysis */
/* Adapted: replaced UNC LIBNAME/PROC IMPORT with inline DATALINES dataset */

/* Check that File was Read in Correctly */
PROC PRINT DATA=frmgham2; RUN;

PROC CONTENTS DATA=frmgham2 ORDER=varnum; RUN;

PROC FREQ DATA=frmgham2;
	TABLES SEX DIABETES PREVCHD PREVSTRK;
RUN;

/* Check for Normality of TOTCHOL and Plot TOTCHOL, as well as Percentiles */
PROC UNIVARIATE DATA=frmgham2 NORMAL PLOT;
	VAR TOTCHOL;
RUN;

PROC UNIVARIATE DATA=frmgham2 NORMAL PLOT;
	VAR GLUCOSE;
RUN;

DATA frmgham2;
	SET frmgham2;
	/* Gender */
	IF SEX=2 THEN gender_num=0;
    IF SEX=1 THEN gender_num=1;
RUN;

/* Check Descriptive Statistics of Continuous Variables */
PROC MEANS DATA=frmgham2 N NMISS MEAN STD MIN Q1 MEDIAN Q3 MAX SKEWNESS KURTOSIS MAXDEC=2;
	VAR TOTCHOL GLUCOSE SYSBP;
RUN;

/* Research Question: Is there a difference in cholesterol levels between male and female patients? */
PROC SORT DATA=frmgham2;
	BY SEX;
RUN;

/* Check Normality Visually Looking at Boxplots */
PROC SGPLOT DATA=frmgham2;
	TITLE "Boxplots of TOTCHOL by SEX";
	VBOX TOTCHOL / Category=SEX;
RUN;

/* Independent (Student) T-test */
PROC TTEST DATA=frmgham2;
	CLASS SEX;
	VAR TOTCHOL;
RUN;

/* Mann-Whitney U (Wilcoxon) test - Nonparametric T-Test */
PROC NPAR1WAY DATA=frmgham2 WILCOXON;
	CLASS SEX;
	VAR TOTCHOL;
RUN;

/* Research Question: Is there a relationship between Glucose levels and Diabetes? */
PROC SORT DATA=frmgham2;
	BY DIABETES;
RUN;

/* Independent (Student) T-test */
PROC TTEST DATA=frmgham2;
	CLASS DIABETES;
	VAR GLUCOSE;
RUN;

/* One-Way ANOVA */
PROC ANOVA DATA=frmgham2;
	CLASS DIABETES;
	MODEL GLUCOSE = DIABETES;
	MEANS DIABETES / SNK;
RUN;

PROC CORR DATA=frmgham2 PEARSON;
	VAR DIABETES GLUCOSE;
RUN;
