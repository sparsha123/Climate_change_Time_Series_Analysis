/* Adapted from GlobalTemperatureARIMAAccuracyProgram.sas in the repo.
   The %accuracy_prep call, the PROC ARIMA IDENTIFY/ESTIMATE/FORECAST logic
   (first of the script's three model variants) and the %accuracy call are
   preserved as authored. Two adaptations, both explained in autoexec.sas
   and meta.json: the STSM.'GLOBALFULL'n libname read is replaced by
   Work.Globalfull, and the missing external macros.sas include is replaced
   by local %accuracy_prep/%accuracy definitions with the same call
   signature. The original script chains three ESTIMATE/FORECAST pairs
   under one IDENTIFY to compare three model orders; this bundle runs the
   first pair (p=(1 2) q=(1)(12)) end to end so the accuracy comparison
   completes cleanly -- see meta.json for why the other two pairs aren't
   included here. */

%let nhold=24;

%accuracy_prep(indsn=Work.Globalfull, series='LandAndOceanAverageTemperature'n, timeid='dt'n,
 numholdback=&nhold);


ods noproctitle;
ods graphics / imagemap=on;
ods select none;


proc arima data=Work.preProcessedData plots
     (only)=(series(corr crosscorr) residual(corr normal)
		forecast(forecast) );
	identify var=LandAndOceanAverageTemperature(12);
	estimate p=(1 2) q=(1) (12) method=ML outstat=work.outstat;
	forecast lead=60 back=12 alpha=0.05 id=dt interval=month  out=work.out;
	outlier;
	run;
quit;

ods select all;

%accuracy(indsn=work.out,series='LandAndOceanAverageTemperature'n,timeid='dt'n,
 numholdback=&nhold);


data work.allmodels;
  set work.out;
run;

proc print data=work.allmodels(obs=20) label;
 id dt;
run;
