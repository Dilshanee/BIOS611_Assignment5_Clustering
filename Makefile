# Makefile for BIOS611 Assignment 5 - Clustering

setup:
	@echo "Installing system libraries..."
	sudo apt-get update
	sudo apt-get install -y libcurl4-openssl-dev libssl-dev libxml2-dev
	@echo "Installing R packages..."
	Rscript -e "install.packages(c('cluster','ggplot2','dplyr','tidyr','plotly'), repos='https://cloud.r-project.org/')"
	@mkdir -p results plots

# R scripts
TASK1_SCRIPT = task1_gap_statistic.R
TASK2_SCRIPT = task2_spectral_clustering.R

# Directories
RESULTS_DIR = results
PLOTS_DIR   = plots

# Output files
TASK1_RESULTS = $(RESULTS_DIR)/gap_results.csv
TASK1_PLOT    = $(PLOTS_DIR)/gap_statistic_results.png

TASK2_RESULTS = $(RESULTS_DIR)/spectral_results.csv
TASK2_PLOT    = $(PLOTS_DIR)/spectral_clustering_results.png

# Default target
all: $(TASK1_RESULTS) $(TASK1_PLOT) $(TASK2_RESULTS) $(TASK2_PLOT)

# Task 1
$(TASK1_RESULTS) $(TASK1_PLOT): $(TASK1_SCRIPT) | $(RESULTS_DIR) $(PLOTS_DIR)
	Rscript $(TASK1_SCRIPT)

# Task 2
$(TASK2_RESULTS) $(TASK2_PLOT): $(TASK2_SCRIPT) | $(RESULTS_DIR) $(PLOTS_DIR)
	Rscript $(TASK2_SCRIPT)

# Create necessary directories
$(RESULTS_DIR):
	mkdir -p $(RESULTS_DIR)

$(PLOTS_DIR):
	mkdir -p $(PLOTS_DIR)

# Clean generated files
clean:
	rm -rf $(RESULTS_DIR)/*.csv $(PLOTS_DIR)/*.png
