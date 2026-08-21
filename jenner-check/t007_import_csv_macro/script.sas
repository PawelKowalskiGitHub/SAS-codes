*build a small CSV in the working directory to exercise the author's %import
 macro (the source file defines the macro with an empty example call and no
 sample file, so a file is written here for the macro to read back);
data _null_;
	file "./employees.csv";
	put "id,name,dept,salary";
	put "1,Alice,Sales,52000";
	put "2,Bob,Engineering,71000";
	put "3,Carol,Engineering,68000";
	put "4,Dave,Marketing,49000";
	put "5,Eve,Sales,55000";
run;

%macro import(path, filename, extension, output, getnames=yes);

	%do i=1 %to %sysfunc(countw(&filename.));

		proc import datafile=
					%if %sysfunc(countw(&path., ' ')) eq 1 %then
						"&path./%scan(&filename. ,&i., ' ').%scan(&extension., &i., ' ')";
					%else
						"%scan(&path. ,&i., ' ')/%scan(&filename. ,&i., ' ').%scan(&extension., &i., ' ')";
			dbms=%scan(&extension., &i., %str( ))
			out=%scan(&output., &i., %str( ))
			replace;
			getnames=yes;
		run;

	%end;

%mend import;

%import(
		path=.,
		filename=employees,
		extension=csv,
		output=employees_imported,
		getnames=yes)

proc print data=employees_imported; run;
