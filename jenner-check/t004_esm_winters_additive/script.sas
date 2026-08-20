/* Adapted from winteradditivemethod.sas in the repo.
   The PROC ESM step is unchanged from the original: same BACK/LEAD/
   SEASONALITY, ID, and FORECAST (model=addwinters) options.
   The original STSM.GLOBALTEMPERATURE libname read + PROC SORT is replaced
   by the Work.preProcessedData built in autoexec.sas (see meta.json). */

ods noproctitle;
ods graphics / imagemap=on;

proc esm data=Work.preProcessedData back=12 lead=12 seasonality=12 plot=(corr
		errors modelforecasts) out=work.out outest=work.outest outstat=work.outstat;
	id dt interval=month;
	forecast LandAndOceanAverageTemperature / alpha=0.05 model=addwinters
		transform=none;
run;

proc delete data=Work.preProcessedData;
run;
