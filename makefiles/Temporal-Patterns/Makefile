# STAT 159 Project 3
# Section A: Temporal Patterns
# Run this Makefile from the repository root.

# Define directory paths.
CODE = code/Temporal-Patterns
TESTS = tests/Temporal-Patterns
REPORTS = reports/Temporal-Patterns

# Automatically locate software executables in the active environment.
RSCRIPT ?= $(shell command -v Rscript)
QUARTO ?= $(shell command -v quarto)

# Define targets that do not represent individual files.
.PHONY: all validate clean-data test a1 a2 analysis figures reports

# Reproduce the complete temporal analysis.
all: reports

# Validate the original raw datasets.
validate:
	$(RSCRIPT) $(CODE)/check_data.R

# Clean the raw datasets for 2024 and 2025.
clean-data: validate
	$(RSCRIPT) $(CODE)/clean_data.R

# Run unit tests for all seven temporal functions.
test: clean-data
	$(RSCRIPT) $(TESTS)/test_temporal_functions.R

# A1: Analyze weekday and weekend temporal patterns.
a1: test
	$(RSCRIPT) $(CODE)/a1_weekday_weekend.R

# A2: Analyze hourly concentration of police activity.
a2: test
	$(RSCRIPT) $(CODE)/a2_hourly_concentration.R

# Run both research question analyses.
analysis: a1 a2

# Generate all four temporal analysis figures.
figures: analysis
	$(RSCRIPT) $(CODE)/plot_a1.R
	$(RSCRIPT) $(CODE)/plot_a2.R

# Render both Quarto reports as HTML files.
reports: figures
	$(QUARTO) render $(REPORTS)/a1_results.qmd --to html
	$(QUARTO) render $(REPORTS)/a2_results.qmd --to html
