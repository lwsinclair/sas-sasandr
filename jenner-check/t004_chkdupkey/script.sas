/* Based on keys.sas / chkdupkey.sas — duplicate key checker for clinical domains */

/* Mock LB dataset with known duplicate keys */
data lb_mock;
  length usubjid $15 lbtestcd $8;
  input usubjid $ lbtestcd $ visitnum lbseq;
  datalines;
SUBJ-001 ALT 1 1
SUBJ-001 AST 1 2
SUBJ-001 ALT 1 3
SUBJ-002 ALT 1 1
SUBJ-002 ALT 2 2
SUBJ-003 ALT 1 1
SUBJ-003 ALT 1 1
;
run;

%macro chkdup(dom, key1);
  %let key=%sysfunc(compress("&key1", ","));
  %let lastkey=%scan(&key, -1);

  proc sort data=&dom._mock out=&dom._out;
    by &key;
  run;

  data &dom._dup;
    set &dom._out end=eof;
    by  &key;

    retain count 0;

    if  ^(first.&lastkey and last.&lastkey) then do;
        count+1;
        output;
    end;

    if eof and count>0 then put "WARNING1: %upcase(&dom) has " count+(-1) " duplicates using keys %sysfunc(compbl(&key1))";
    if eof and count=0 then put "INFO0: %upcase(&dom) has no duplicates using keys: %sysfunc(compbl(&key1))";
  run;
%mend chkdup;

/* Check for duplicates using full key (should find 2 dups) */
%chkdup(lb, usubjid lbtestcd visitnum lbseq);

title "Duplicate records (full key: usubjid lbtestcd visitnum lbseq)";
proc print data=lb_dup;
run;

/* Check with fewer keys (should find 4 dups) */
%chkdup(lb, usubjid lbtestcd visitnum);

title "Duplicate records (keys: usubjid lbtestcd visitnum)";
proc print data=lb_dup;
run;
