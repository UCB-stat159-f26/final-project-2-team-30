# STAT 159 Final Project - Team 30
# Run all commands from the repository root.

CONDA_ENV := stat159-final-project
# Use the active environment in Binder.
# Run: make USE_ACTIVE_ENV=1 all
ifeq ($(USE_ACTIVE_ENV),1)
RUN := env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE
else
RUN := conda run --no-capture-output -n $(CONDA_ENV) env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE
endif

.PHONY: env all shared-data a b c d report website

# Create or update the project Conda environment.
env:
	@if conda env list | grep -Eq '^$(CONDA_ENV)[[:space:]]'; then \
		conda env update -n $(CONDA_ENV) -f environment.yml --prune; \
	else \
		conda env create -f environment.yml; \
	fi

all: website

# Shared data used by Parts B and D.
shared-data:
	$(RUN) Rscript code/Year-to-Year-Stability/clean_calls.R
	$(RUN) Rscript code/Geographic/clean_stops_2024_2025.R

# Part A: Temporal Patterns.
a:
	$(RUN) Rscript code/Temporal-Patterns/check_data.R
	$(RUN) Rscript code/Temporal-Patterns/clean_data.R
	$(RUN) Rscript tests/Temporal-Patterns/test_temporal_functions.R
	$(RUN) Rscript code/Temporal-Patterns/a1_weekday_weekend.R
	$(RUN) Rscript code/Temporal-Patterns/a2_hourly_concentration.R
	$(RUN) Rscript code/Temporal-Patterns/plot_a1.R
	$(RUN) Rscript code/Temporal-Patterns/plot_a2.R

# Part B: Geographic Distribution.
b: shared-data
	$(RUN) Rscript code/Geographic/summarize_areas.R
	$(RUN) Rscript code/Geographic/plot_concentration.R
	$(RUN) Rscript code/Geographic/plot_area_gaps.R
	$(RUN) Rscript code/Geographic/check_sensitivity_2025.R
	$(RUN) Rscript tests/Geographic/test_area_summary.R
	$(RUN) Rscript tests/Geographic/test_plot_helpers.R
	$(RUN) Rscript tests/Geographic/test_clean_stops.R
	$(RUN) Rscript tests/Geographic/test_sensitivity_helpers.R

# Part C: Incident Categories.
c:
	mkdir -p data/Category/processed outcome/Category
	$(RUN) quarto render code/Category/check_data.qmd --to html --execute-dir code/Category
	$(RUN) Rscript code/Category/calls_categories.R
	$(RUN) Rscript code/Category/still_highest.R
	$(RUN) Rscript code/Category/most_frequent.R
	$(RUN) Rscript tests/Category/test_call_categories.R
	$(RUN) Rscript tests/Category/test_area_comparison.R
	$(RUN) Rscript tests/Category/test_arrest_charges.R

# Part D: Year-to-Year Stability.
d: shared-data
	$(RUN) Rscript code/Year-to-Year-Stability/d1_calls_stability.R
	$(RUN) Rscript code/Year-to-Year-Stability/d2_calls_stops.R
	$(RUN) Rscript code/Year-to-Year-Stability/check_d1_zip_sensitivity.R
	$(RUN) Rscript code/Year-to-Year-Stability/check_d2_zip_sensitivity.R
	$(RUN) Rscript tests/Year-to-Year-Stability/test_analysis_functions.R

# Integrated final report.
report: a b c d
	$(RUN) quarto render report.qmd --to html

# Execute all analysis notebooks and build the website.
website: report
	$(RUN) Rscript -e 'IRkernel::installspec(sys_prefix = TRUE)'
	$(RUN) npm install --no-save --package-lock=false mystmd@1.10.1
	$(RUN) bash -c 'export PATH="$(CURDIR)/node_modules/.bin:$$PATH"; myst clean --execute --yes && bash website/assets/build_notebooks.sh'
