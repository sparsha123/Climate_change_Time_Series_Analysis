/* Adapted from ARIMA(1,0,1)(1,0,1)s.sas in the repo.
   The PROC ARIMA step is unchanged from the original: same IDENTIFY,
   ESTIMATE (p=(1)(12) q=(1)(12) method=ML), FORECAST and OUTLIER options.
   The original STSM.GLOBALTEMPERATURE libname read + PROC SORT is replaced
   by the Work.preProcessedData built in autoexec.sas (see meta.json). */

ods noproctitle;
ods graphics / imagemap=on;

proc arima data=Work.preProcessedData plots
    (only)=(series(corr crosscorr) residual(corr normal)
		forecast(forecastonly));
	identify var=LandAndOceanAverageTemperature;
	estimate p=(1) (12) q=(1) (12) method=ML;
	forecast lead=12 back=24 alpha=0.05 id=dt interval=month;
	outlier;
	run;
quit;

proc delete data=Work.preProcessedData;
run;
