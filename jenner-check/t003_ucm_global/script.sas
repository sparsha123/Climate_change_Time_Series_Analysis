/* Adapted from UCM.sas in the repo.
   The PROC UCM step is unchanged from the original: same MODEL, IRREGULAR,
   ESTIMATE, FORECAST and OUTLIER options.
   The original STSM.GLOBALTEMPERATURE libname read + PROC SORT is replaced
   by the Work.preProcessedData built in autoexec.sas (see meta.json). */

ods noproctitle;
ods graphics / imagemap=on;

proc ucm data=Work.preProcessedData;
	id dt interval=month;
	model LandAndOceanAverageTemperature;
	irregular;
	estimate plot=(panel acf pacf histogram);
	forecast lead=12 back=0 alpha=0.05 plot=(forecasts);
	outlier;
run;

proc delete data=Work.preProcessedData;
run;
