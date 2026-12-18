# Reporting competing risks prognostic models

This repository accompanies our paper on reporting models so that others can reproduce the cumulative incidence function (CIF) and apply the fitted model to new data. The example uses colon cancer data and predicts the risk of cancer death within one year, with death from other causes as a competing event.

- [code](code/) has the data preparation, model fitting and validation scripts in Stata and R.
- [model-objects](model-objects/) has the saved fits and instructions for using them without refitting.
- [full-numerical-specification](full-numerical-specification/) has the Excel calculator, which shows how to calculate a CIF for an individual.

## Start here

1. [Download the colon cancer data](data/README.md). Run the Stata **or** R version of `code/00_prepare_data` to create the two cohorts. You do not need both programs.
2. **To use the saved fits**, follow the [model instructions](model-objects/README.md). There is no need to run a fitting script.
3. **To refit the models**, run `01_fit` in the relevant model folder. It saves the new fits under `fits/` without changing the published files. Pass `fits/stata` or `fits/r` to `02_validate` to use those new fits.

Run the scripts from the main repository folder. The models are fitted using up to 60 months of follow-up. The validation scripts print the mean predicted one-year CIF and an estimate of the observed CIF for the 1985-1994 cohort. They do not make plots or save individual predictions.

## Software

### Stata

The scripts were tested in Stata 19. Install the Stata Journal commands for pseudo-observations, which include `stpci`:

```stata
net install st0202_1, from("https://www.stata-journal.com/software/sj15-3")
```

The FPM scripts also use [Paul Lambert's Stata packages](https://pclambert.net/software/stpm3/). Install `gensplines` with `ssc install gensplines`. We tested **stpm3 1.16 (10 August 2026)** and **standsurv 1.11 (14 October 2026)**. Put copies obtained from the package author in `stata-packages/stpm3/` and `stata-packages/standsurv/`. The scripts look in those folders first. We did not include the packages in this repository. The older SSC versions tested here (stpm3 1.14 and standsurv 1.08) did not run the Stata FPM validation. Use the R FPM scripts if you do not have the tested Stata versions.

### R

The scripts were tested in R 4.5.1. The package versions are listed in `renv.lock`. Install `renv` once with `install.packages("renv")`. Run `renv::restore()` from the repository folder, then `renv::load()` in the R session before running the scripts.

If you run a script from the terminal in a new session, load the restored library as part of that call. For example:

```sh
Rscript -e 'renv::load(); source("code/fine-gray/02_validate.R")'
```

To validate a newly fitted model from the terminal, add `fits/r` after the closing quote. In Stata, for example, use `do "code/fine-gray/02_validate.do" "fits/stata"`.
