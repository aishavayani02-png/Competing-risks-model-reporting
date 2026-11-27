# Using the saved models

Run one of the [data preparation scripts](../code) first. Then run the validation script from the main repository folder. The script loads the fit and calculates predictions without refitting.

| Model | Stata | R |
|---|---|---|
| Fine-Gray | [02_validate.do](../code/fine-gray/02_validate.do) | [02_validate.R](../code/fine-gray/02_validate.R) |
| Cause-specific FPMs | [02_validate.do](../code/fpm/02_validate.do) | [02_validate.R](../code/fpm/02_validate.R) |

The Fine-Gray model uses one fit. In Stata, the script loads it with `estimates use` and reads the baseline CIF from [fine-gray-baseline.csv](stata/fine-gray-baseline.csv). The baseline is for a 60-year-old man with localised disease. In R, the script loads the fit with `readRDS()` and obtains the CIF using `predict()`.

The FPMs use two fits, one for cancer death and one for other-cause death. Keep the two files together. Stata combines them using `predict` with `crmodels()`. R uses `markov_msm()`. The two R FPM files here are copies prepared for prediction, with the stored development data removed. The original objects produced by the R fitting script retain development data and are saved only in the local `fits/` folder.

## Input coding

- Age is in years. The scripts calculate the spline terms using the development settings.
- Stage is coded 1 for localised, 2 for regional and 3 for distant disease.
- Sex is coded 1 for male and 2 for female.
- Follow-up starts at diagnosis. The input time, `surv_mm`, is in months. The example is capped at 60 months.
- Status is coded 1 for colon cancer death, 2 for other-cause death, and 0 or 4 for censoring.

To use another validation dataset, change the input file in `02_validate` and match the coding above. You do not need the development dataset to apply the saved models.

With the colon cancer validation cohort, the observed five-year CIF is about **51.6%**. The mean predicted risk is about **57.3%** for Fine-Gray and **57.1%** for the cause-specific FPMs. This is a basic check of calibration overall, not a full assessment of model performance.
