#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
for cmd in myst Rscript jupyter python; do command -v "$cmd" >/dev/null || { echo "Missing command: $cmd" >&2; exit 1; }; done
Rscript -e 'p <- c("dplyr","tidyr","ggplot2","sf","ggrepel","scales","knitr","rmarkdown","testthat","IRkernel","IRdisplay"); m <- p[!vapply(p, requireNamespace, logical(1), quietly=TRUE)]; if(length(m)) stop("Missing R packages: ", paste(m, collapse=", "))'
jupyter kernelspec list --json | python -c 'import json,sys; assert "ir" in json.load(sys.stdin)["kernelspecs"], "R kernel ir not registered"'
myst build --html --execute --execute-parallel 1
python website/assets/enhance_notebooks.py
