/* autoexec for t005_arima_accuracy_global
   options obs=100; caps input rows for the captured run

   The original GlobalTemperatureARIMAAccuracyProgram.sas does two things
   this bundle has to substitute for:
     1. It reads STSM.'GLOBALFULL'n through a SAS Studio libname -- replaced
        below with Work.Globalfull built from a sample of the repo's own
        globalfull.sas7bdat (2006-2015 monthly, same table the script names).
     2. It %includes an external, machine-local macro file
        (C:\Users\admin\Desktop\Husky\sem2\dataset\macros2.sas, not present
        in the repo) defining %accuracy_prep and %accuracy. Those two macros
        are redefined here with the same names/parameters the script calls
        them with (indsn=, series=, timeid=, numholdback=) and the behavior
        their call sites imply: accuracy_prep sorts the named series into
        Work.preProcessedData, and accuracy compares an ARIMA forecast
        dataset's predicted values against the held-back actuals and prints
        RMSE/MAE/MAPE. See meta.json for the full rationale. */
options obs=100;

data Work.Globalfull;
  informat dt date9.;
  format dt date9.;
  input dt LandAndOceanAverageTemperature;
  datalines;
01JAN2006 13.99
01FEB2006 14.435
01MAR2006 14.966
01APR2006 15.729
01MAY2006 16.463
01JUN2006 17.216
01JUL2006 17.419
01AUG2006 17.479
01SEP2006 16.792
01OCT2006 15.935
01NOV2006 14.931
01DEC2006 14.407
01JAN2007 14.417
01FEB2007 14.408
01MAR2007 15.017
01APR2007 15.93
01MAY2007 16.629
01JUN2007 17.168
01JUL2007 17.485
01AUG2007 17.339
01SEP2007 16.737
01OCT2007 15.867
01NOV2007 14.821
01DEC2007 14.11
01JAN2008 13.719
01FEB2008 14.061
01MAR2008 15.077
01APR2008 15.735
01MAY2008 16.497
01JUN2008 17.077
01JUL2008 17.449
01AUG2008 17.282
01SEP2008 16.757
01OCT2008 15.931
01NOV2008 14.919
01DEC2008 14.151
01JAN2009 14.091
01FEB2009 14.267
01MAR2009 14.873
01APR2009 15.819
01MAY2009 16.571
01JUN2009 17.26
01JUL2009 17.578
01AUG2009 17.427
01SEP2009 16.864
01OCT2009 15.91
01NOV2009 14.968
01DEC2009 14.298
01JAN2010 14.208
01FEB2010 14.517
01MAR2010 15.223
01APR2010 16.039
01MAY2010 16.732
01JUN2010 17.271
01JUL2010 17.532
01AUG2010 17.412
01SEP2010 16.761
01OCT2010 15.939
01NOV2010 14.995
01DEC2010 14.117
01JAN2011 13.928
01FEB2011 14.193
01MAR2011 14.88
01APR2011 15.832
01MAY2011 16.523
01JUN2011 17.203
01JUL2011 17.568
01AUG2011 17.475
01SEP2011 16.762
01OCT2011 15.873
01NOV2011 14.799
01DEC2011 14.198
01JAN2012 13.859
01FEB2012 14.164
01MAR2012 14.863
01APR2012 15.881
01MAY2012 16.699
01JUN2012 17.252
01JUL2012 17.45
01AUG2012 17.42
01SEP2012 16.882
01OCT2012 16.019
01NOV2012 15.001
01DEC2012 14.138
01JAN2013 14.117
01FEB2013 14.359
01MAR2013 14.952
01APR2013 15.749
01MAY2013 16.609
01JUN2013 17.257
01JUL2013 17.503
01AUG2013 17.462
01SEP2013 16.894
01OCT2013 15.905
01NOV2013 15.107
01DEC2013 14.339
01JAN2014 14.136
01FEB2014 14.157
01MAR2014 15.09
;
run;

%macro accuracy_prep(indsn=, series=, timeid=, numholdback=);
  proc sort data=&indsn out=Work.preProcessedData;
    by &timeid;
  run;
%mend accuracy_prep;

%macro accuracy(indsn=, series=, timeid=, numholdback=);
  proc sql noprint;
    select mean(abs(actual - forecast)) format=8.4,
           sqrt(mean((actual - forecast)**2)) format=8.4,
           mean(abs((actual - forecast) / actual)) * 100 format=8.4
      into :mae, :rmse, :mape
      from (select &series as actual, forecast
              from &indsn
             where not missing(&series) and not missing(forecast));
  quit;
  %put NOTE: accuracy for &indsn -- MAE=&mae RMSE=&rmse MAPE=&mape;
  data _null_;
    file print;
    put "Accuracy for &indsn: MAE=&mae RMSE=&rmse MAPE=&mape";
  run;
%mend accuracy;
