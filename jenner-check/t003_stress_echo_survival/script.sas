/* SAS Lab 2 - Stress Echo - Survival Analysis */
/* Adapted: replaced UNC LIBNAME/PROC IMPORT with inline DATALINES dataset */

/* Verify data from autoexec */
PROC PRINT DATA=stress_echo; RUN;

/* Check Structure of the File and Variables */
PROC CONTENTS DATA=stress_echo ORDER=varnum; RUN;

/* ROC Curves - Determining Optimal Cutoff Point */
ODS GRAPHIC ON;
PROC LOGISTIC DATA=stress_echo;
 MODEL any_event (EVENT='1')=baseEF/OUTROC=ROCDATA;
 ROC; ROCCONTRAST;
RUN;
ODS GRAPHIC OFF;

DATA ROCDATA;
	SET ROCDATA;
	logit=log(_prob_/(1-_prob_));
	cutoff=(logit+1.1058)/-0.0515;
	prob= _prob_;
	Sensitivity = _SENSIT_;
	Specificity = 1-_1MSPEC_;
	Youden= _SENSIT_+ (1-_1MSPEC_)-1;
RUN;

PROC SORT DATA=ROCDATA DESCENDING;
	BY Youden;
RUN;

PROC PRINT DATA=ROCDATA; RUN;

/* Kaplan-Meier Curve Analysis */
PROC LIFETEST DATA=stress_echo PLOTS=survival(atrisk=0 to 365 by 60);
  TIME time_to_any_event*any_event(0);
  STRATA gender;
RUN;

/* Cox-Proportional Hazards Regression */
PROC PHREG DATA=stress_echo;
	CLASS gender;
	MODEL time_to_any_event*any_event(0)= gender / RISKLIMITS TIES=efron;
RUN;
