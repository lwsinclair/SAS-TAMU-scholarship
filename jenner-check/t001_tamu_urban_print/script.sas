/* Author: Sneha Naik                                                        */
/* Purpose: SAS assignment — arrays, variable lists, combining data, reports. */
/* Bundle t001: PROC FORMAT + PROC PRINT for urban counties (pct_city > 1)   */

title;
footnote;
ods noproctitle;

/* Sample of Texas county data (from all_texas.sas7bdat in the source repo)  */
data all_texas;
    length county_name $30 citylist $200 city_group $12;
    infile datalines delimiter='|' dsd missover;
    input county_name $ total_cases total_deaths citylist $
          county_population pct_city pct_cases pct_death city_group $;
    datalines;
Travis|45000|500|Austin|1200000|0.93|0.038|0.011|Several
Bexar|60000|700|San Antonio|2000000|0.97|0.030|0.012|Ten or More
Hays|8000|90|Kyle, San Marcos, Buda|240000|1.05|0.033|0.015|Several
Blanco|500|8|Johnson City, Round Mountain|12000|1.10|0.042|0.017|Single
Starr|4000|60|Rio Grande City, Roma|65000|0.55|0.062|0.015|Several
Harris|120000|1500|Houston|4700000|0.99|0.026|0.013|Ten or More
Williamson|30000|300|Round Rock, Georgetown|650000|0.88|0.046|0.010|Ten or More
Bastrop|6000|70|Bastrop, Elgin|90000|0.60|0.067|0.012|Several
;
run;

proc format;
    value $groupfmt 'Single'='1' 'Several'='2 - 9' 'Ten or More'='10+' other='0';
run;

title "Rows with over 100% urban population";

proc print data=all_texas noobs;
    where pct_city > 1;
    format city_group $groupfmt.;
run;
