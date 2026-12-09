# Part D: Year-to-Year Stability
# Run from the repository root:
# make -f makefiles/Year-to-Year-Stability/Makefile all

CONDA_ENV := stat159-year-to-year-stability
RUN := conda run -n $(CONDA_ENV) env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE

.PHONY: all clean-data analysis sensitivity reports test

all: reports test

clean-data:
	$(RUN) Rscript code/Year-to-Year-Stability/clean_calls.R
	$(RUN) Rscript code/Geographic/clean_stops_2024_2025.R

analysis: clean-data
	$(RUN) Rscript code/Year-to-Year-Stability/d1_calls_stability.R
	$(RUN) Rscript code/Year-to-Year-Stability/d2_calls_stops.R

sensitivity: analysis
	$(RUN) Rscript code/Year-to-Year-Stability/check_d1_zip_sensitivity.R
	$(RUN) Rscript code/Year-to-Year-Stability/check_d2_zip_sensitivity.R

reports: sensitivity
	$(RUN) quarto render reports/Year-to-Year-Stability/d1_results.qmd --to html
	$(RUN) quarto render reports/Year-to-Year-Stability/d2_results.qmd --to html

test:
	$(RUN) Rscript tests/Year-to-Year-Stability/test_analysis_functions.R
