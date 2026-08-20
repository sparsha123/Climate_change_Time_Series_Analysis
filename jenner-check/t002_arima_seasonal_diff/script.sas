/* Adapted from ARIMA(2,1,2)(2,1,2)s.sas in the repo.
   The PROC ARIMA step is unchanged from the original: same IDENTIFY with
   regular + seasonal differencing (1 12), ESTIMATE (p=(1 2)(12 24)
   q=(1 2)(12 24) method=ML), FORECAST and OUTLIER options.
   The original STSM.GLOBALTEMPERATURE libname read + PROC SORT is replaced
   by the Work.preProcessedData built in autoexec.sas (see meta.json). */

ods noproctitle;
ods graphics / imagemap=on;

proc arima data=Work.preProcessedData plots
    (only)=(series(corr crosscorr) residual(corr normal)
		forecast(forecastonly)) out=work.out;
	identify var=LandAndOceanAverageTemperature(1 12);
	estimate p=(1 2) (12 24) q=(1 2) (12 24) method=ML outest=work.outest
		outstat=work.outstat;
	forecast lead=1032 back=12 alpha=0.05 id=dt interval=month;
	outlier;
	run;
quit;

proc delete data=Work.preProcessedData;
run;
