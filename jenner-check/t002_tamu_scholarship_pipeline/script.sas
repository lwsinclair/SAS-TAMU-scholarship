/* Author: Sneha Naik                                                        */
/* Purpose: SAS assignment — arrays, variable lists, combining data, reports. */
/* Bundle t002: full scholarship pipeline — wide-to-narrow, merge, transpose  */

title;
footnote;
ods noproctitle;

/* Sample rows from tamu_scholarships.sas7bdat (source repo)                 */
/* fund1-fund5 hold fund codes; amount1-amount5 hold award amounts           */
data tamu_scholarships;
    length name $40 major $30
           fund1 $10 fund2 $10 fund3 $10 fund4 $10 fund5 $10;
    infile datalines dsd delimiter='|' missover;
    input student_id name $ major $
          amount1-amount5 fund1 fund2 fund3 fund4 fund5;
    datalines;
1001|Jane Smith|Computer Science|3000|1500|.|.|.|1001|1161|.|.|.
1002|Bob Johnson|Mechanical Engineering|2500|2000|1000|.|.|1033|CARE1124|1080|.|.
1003|Maria Garcia|Biology|4000|1800|.|.|.|1161|1080|.|.|.
1004|Wei Chen|Electrical Engineering|3500|2500|1200|.|.|CARE1124|1001|1033|.|.
1005|Alex Brown|Business Administration|2000|.|.|.|.|1080|.|.|.|.
;
run;

/* Sample rows from funds_list.sas7bdat (source repo)                       */
data funds_list;
    length fund_code $10 Category $20;
    infile datalines dsd delimiter='|' missover;
    input fund_code $ Category $;
    datalines;
1001|Academic
1033|Work
1080|State Grant
1161|Academic
CARE1124|Emergency
;
run;

/* Create a narrow table from the wide table to list fund codes             */
/* (uses explicit array bounds in place of the fund: colon-list shorthand)  */
data student_funds;
    set tamu_scholarships;
    keep student_id i fund_code;
    length fund_code $10;
    array fundcodes{5} fund1 fund2 fund3 fund4 fund5;
    num_funds = dim(fundcodes);
    do i = 1 to num_funds;
        if not missing(fundcodes{i}) then do;
            fund_code = fundcodes{i};
            output;
        end;
    end;
run;

/* Sort and merge to attach category labels                                  */
proc sort data=student_funds; by fund_code; run;
proc sort data=funds_list out=funds_sorted; by fund_code; run;

data fund_type (keep=student_id i fund_code Category);
    merge student_funds funds_sorted;
    by fund_code;
    if missing(student_id) then delete;
run;

/* Transpose back to wide — one FUND_TYPE column per award index             */
proc sort data=fund_type; by student_id; run;

proc transpose data=fund_type prefix=FUND_TYPE
               out=wide_types (drop=_name_ _label_);
    by student_id;
    id i;
    var category;
run;

/* Summarize: academic funds, emergency funds, and total per student         */
data scholarship_funds;
    merge wide_types tamu_scholarships;
    by student_id;
    array fund_type_arr{5} FUND_TYPE1 FUND_TYPE2 FUND_TYPE3 FUND_TYPE4 FUND_TYPE5;
    array fund_amount{5} amount1-amount5;
    fund_ctr = dim(fund_type_arr);
    do i = 1 to fund_ctr;
        if fund_type_arr{i} = "Academic" then
            funds_acad = fund_amount{i};
        else if fund_type_arr{i} = "Emergency" then
            funds_emerg = fund_amount{i};
    end;
    funds_tot = sum(of amount1-amount5);
    label funds_acad  = "Academic amount"
          funds_emerg = "Emergency amount"
          funds_tot   = "Total Scholarships";
run;

title "Descriptor portion of the final data set";
proc contents data=scholarship_funds VARNUM;
run;

title "Data portion of the final data set";
proc print data=scholarship_funds noobs label;
    var student_id name major funds_acad funds_emerg funds_tot;
run;
