/* CheckISODate macro — validates SDTM ISO8601 date formats */
%macro CheckISODate(indsn=, isodate=);
  data _null_;
    length isoregex $200;
    set &indsn. (keep=&isodate);

    where ^missing(&isodate);
    retain re;

    Select (length(&isodate.));
        when (4)  isoregex ="/(\d{4})/";
        when (7)  isoregex ="/(\d{4})-[0-1][0-9]/";
        when (10) isoregex ="/(\d{4})-[0-1][0-9]-[0-3][0-9]/";
        when (16) isoregex ="/(\d{4})-[0-1][0-9]-[0-3][0-9]T(0[0-9]|1[0-9]|2[0-3]):[0-5][0-9]/";
        when (19) isoregex ="/(\d{4})-[0-1][0-9]-[0-3][0-9]T(0[0-9]|1[0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]/";
        Otherwise isoregex ="/AAAAAAAAAAAA/";
    end;

    re = prxparse(isoregex);
    if ^prxmatch(re, compress(&isodate.)) then
        put "WARNING: Invalid SDTM ISO8601 DATE FOUND: " &isodate.= " in dataset &indsn.";
    else if length(&isodate)=10 and missing(input(&isodate, ?? yymmdd10.)) then
      put "WARNING: Invalid SDTM ISO8601 DATE FOUND: " &isodate.= " in dataset &indsn.";
  run;
%mend CheckISODate;

/* Mock SDTM-style dataset with ISO date strings */
data mock_sdtm;
  length adtc $19;
  adtc = '2021-03-15';          output;  /* valid full date */
  adtc = '2021-03';             output;  /* valid year-month */
  adtc = '2021';                output;  /* valid year only */
  adtc = '2021-03-15T08:30';   output;  /* valid datetime */
  adtc = '2021-13-01';          output;  /* invalid month 13 */
  adtc = '2021-00-01';          output;  /* invalid month 00 */
run;

%CheckISODate(indsn=mock_sdtm, isodate=adtc);

/* Print the test records for reference */
proc print data=mock_sdtm;
  title "SDTM ISO8601 date validation test";
run;
