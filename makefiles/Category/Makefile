# Part C: Incident Categories
# Run from the repository root:
# make -f makefiles/Category/Makefile all

CONDA_ENV := stat159-final-project
ENV_FILE := environments/Category/environment.yml
RUN := conda run --no-capture-output -n $(CONDA_ENV) env -u R_HOME

.PHONY: all env data figures test

# Generate analysis outputs and run tests.
all: figures test

# Create or update the Conda environment.
env:
	@if conda run -n $(CONDA_ENV) Rscript --version >/dev/null 2>&1; then \
		conda env update -n $(CONDA_ENV) -f $(ENV_FILE); \
	else \
		conda env create -n $(CONDA_ENV) -f $(ENV_FILE); \
	fi

# Generate cleaned datasets and the data inspection HTML.
data:
	mkdir -p data/Category/processed outcome/Category
	$(RUN) quarto render code/Category/check_data.qmd --to html --execute-dir code/Category

# Generate figures and CSV tables for Questions 1–3.
figures: data
	$(RUN) Rscript code/Category/calls_categories.R
	$(RUN) Rscript code/Category/still_highest.R
	$(RUN) Rscript code/Category/most_frequent.R

# Test calculation functions using small datasets.
test:
	$(RUN) Rscript tests/Category/test_call_categories.R
	$(RUN) Rscript tests/Category/test_area_comparison.R
	$(RUN) Rscript tests/Category/test_arrest_charges.R