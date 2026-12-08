

# Part C: Incident Categories
# Run from the repository root: make all

CONDA_ENV := stat159-final-project
RUN := conda run --no-capture-output -n $(CONDA_ENV)

.PHONY: all env data figures test

# Run the complete Part C workflow.
all: figures test

# Create or update the Conda environment.
env:
	@if conda run -n $(CONDA_ENV) Rscript --version >/dev/null 2>&1; then \
		conda env update -n $(CONDA_ENV) -f environment.yml; \
	else \
		conda env create -n $(CONDA_ENV) -f environment.yml; \
	fi

# Generate cleaned datasets and the data inspection HTML report.
data:
	mkdir -p data/processed outputs
	$(RUN) quarto render scripts/check_data.qmd --to html --execute-dir scripts

# Generate all figures and CSV tables for Questions 1–3.
figures: data
	$(RUN) Rscript scripts/calls_categories.R
	$(RUN) Rscript scripts/still_highest.R
	$(RUN) Rscript scripts/most_frequent.R

# Run the tests after generating the analysis outputs and using small sample datasets.
test:
	$(RUN) Rscript tests/test_call_categories.R
	$(RUN) Rscript tests/test_area_comparison.R
	$(RUN) Rscript tests/test_arrest_charges.R