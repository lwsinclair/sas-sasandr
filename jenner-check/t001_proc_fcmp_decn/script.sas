*** Self-defined function to get decimal points;
proc fcmp outlib=work.math.cmp;
  function decN(number $) ;
    /* Return number of REAL decimal places number is collected to */
    length _strNum $100 ;
    _strNum=cats(number) ;
    if ^(missing(_strNum) or anyalpha(_strNum) or indexc(_strNum, '<=>+-')) then _decLoc=findc(_strNum,'.') ;
    return (ifN(_decLoc,length(_strNum)-_decLoc,0,.)) ;
  endsub ;
run;

options cmplib=work.math;

/* Test the decN function with sample values */
data results;
  length num_str $20;
  
  num_str = '3.14';
  dec_places = decN(num_str);
  output;
  
  num_str = '100';
  dec_places = decN(num_str);
  output;
  
  num_str = '2.5';
  dec_places = decN(num_str);
  output;
  
  num_str = '0.001';
  dec_places = decN(num_str);
  output;
  
  num_str = '<3.5';
  dec_places = decN(num_str);
  output;
run;

proc print data=results;
  title "decN function: number of decimal places";
run;
