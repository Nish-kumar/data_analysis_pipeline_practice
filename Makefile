# ==========================================
# Makefile
# ==========================================

.PHONY: all clean data figures report deploy

# 1. Run the entire pipeline
all: data figures report deploy

# 2. Clean up all generated files
clean:
	rm -rf results docs report/count_report.html

# 3. Process Data (Text -> DAT)
# Runs a loop over the files: isles, abyss, last, sierra
data:
	mkdir -p results
	for file in isles abyss last sierra; do \
		python scripts/wordcount.py \
			--input_file=data/$$file.txt \
			--output_file=results/$$file.dat; \
	done

# 4. Generate Figures (DAT -> PNG)
figures: data
	mkdir -p results/figure
	for file in isles abyss last sierra; do \
		python scripts/plotcount.py \
			--input_file=results/$$file.dat \
			--output_file=results/figure/$$file.png; \
	done

# 5. Render the Report (QMD -> HTML)
report: figures
	quarto render report/count_report.qmd

# 6. Deploy to Docs (Prepare for GitHub Pages)
deploy: report
	mkdir -p docs/figure
	
	# Copy the figures to the docs folder
	cp results/figure/*.png docs/figure/
	
	# Copy the HTML report to index.html and fix the image paths
	# (Changes "../results/figure/" to just "figure/")
	sed 's|../results/figure/|figure/|g' report/count_report.html > docs/index.html