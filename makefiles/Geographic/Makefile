
# Part B: Geographic Distribution
# Run from the repository root:
# make -f makefiles/Geographic/Makefile all

CONDA_ENV := stat159-geographic
RUN := conda run -n $(CONDA_ENV) env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE

.PHONY: all check-calls clean-data analysis sensitivity reports test

all: reports test

# Check that the cleaned Calls data is available.
# The Calls file is maintained by the other team member.
check-calls:
	@test -f data/Year-to-Year-Stability/calls_clean_2021_2025.csv || { echo "Missing cleaned Calls data."; exit 1; }

# Clean police stops for 2024 and 2025.
clean-data:
	$(RUN) Rscript code/Geographic/clean_stops_2024_2025.R

# Create the 2025 area summary and two figures.
analysis: check-calls clean-data
	$(RUN) Rscript code/Geographic/summarize_areas.R
	$(RUN) Rscript code/Geographic/plot_concentration.R
	$(RUN) Rscript code/Geographic/plot_area_gaps.R

# Check geographic sensitivity to ZIP code exclusions.
sensitivity: analysis
	$(RUN) Rscript code/Geographic/check_sensitivity_2025.R

# Render the Geographic HTML report.
reports: sensitivity
	$(RUN) quarto render report/Geographic/report.qmd --to html

# Run the Geographic tests.
test:
	$(RUN) Rscript tests/Geographic/test_area_summary.R
	$(RUN) Rscript tests/Geographic/test_plot_helpers.R
	$(RUN) Rscript tests/Geographic/test_clean_stops.R
	$(RUN) Rscript tests/Geographic/test_sensitivity_helpers.R
