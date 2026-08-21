*mock master/sample tables sized to exercise the macro (the source file
 defines the macro but never ships sample work.master / work.sample data);
data master;
  length name $10 val1 8;
  input name $ val1;
  datalines;
alice 10
bob 20
carol 30
dave 40
;
run;

data sample;
  length name $10 val2 8;
  input name $ val2;
  datalines;
alice 100
bob 200
eve 500
;
run;

*4GL way;
%macro find_common_and_separate_part(table1, table2, key);

proc sort data=&table1.; by &key.; run;
proc sort data=&table2.; by &key.; run;

data comparison;
	length comparison $100;
	merge &table1. (in=t1) &table2. (in=t2);
	by &key.;
	%sysfunc(scan(&table1.,2,.))=t1;
	%sysfunc(scan(&table2.,2,.))=t2;
	if %sysfunc(scan(&table1.,2,.)) = 1 and %sysfunc(scan(&table2.,2,.)) = 1 then comparison = "%sysfunc(scan(&table1.,2,.)) and %sysfunc(scan(&table2.,2,.))";
	else if %sysfunc(scan(&table1.,2,.)) = 1 then comparison = "%sysfunc(scan(&table1.,2,.))";
	else if %sysfunc(scan(&table2.,2,.)) = 1 then comparison = "%sysfunc(scan(&table1.,2,.))";
	drop %sysfunc(scan(&table1.,2,.)) %sysfunc(scan(&table2.,2,.));
run;

%mend find_common_and_separate_part;

%find_common_and_separate_part(work.master,work.sample,name);

proc print data=comparison; run;
