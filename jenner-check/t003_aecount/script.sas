/* Based on macros/aecount.sas — AE counting utility (inline core logic) */
/* Mock adverse event dataset (SDTM-style) */
data ae_mock;
  length usubjid $15 aebodsys $40 aedecod $40 aesev $10;
  input usubjid $ trt01pn aebodsys $ aedecod $ aesev $;
  datalines;
SUBJ-001 1 GASTROINTESTINAL NAUSEA MILD
SUBJ-001 1 GASTROINTESTINAL VOMITING MILD
SUBJ-002 1 GASTROINTESTINAL NAUSEA MODERATE
SUBJ-003 2 NERVOUS HEADACHE MILD
SUBJ-004 2 NERVOUS HEADACHE MILD
SUBJ-005 2 GASTROINTESTINAL NAUSEA MILD
SUBJ-006 1 NERVOUS DIZZINESS MILD
SUBJ-007 2 NERVOUS DIZZINESS MODERATE
SUBJ-008 1 GASTROINTESTINAL DIARRHEA MILD
SUBJ-009 2 GASTROINTESTINAL DIARRHEA MILD
;
run;

/* Sort and deduplicate (nodupkey) within subject+treatment+SOC */
proc sort data=ae_mock out=ae_coded nodupkey;
  by usubjid trt01pn aebodsys;
run;

/* Sort by by-variable (SOC) for PROC FREQ */
proc sort data=ae_coded;
  by aebodsys;
run;

/* Count by treatment group within each SOC */
proc freq data=ae_coded noprint;
  table trt01pn / out=ae_count(drop=percent);
  by aebodsys;
run;

title "AE counts by treatment group and body system";
proc print data=ae_count;
run;
