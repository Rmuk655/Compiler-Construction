#!/usr/bin/env bash
# mem2reg-report.md -> mem2reg-report.tex -> mem2reg-report.pdf
# Needs pandoc and pdflatex.
set -euo pipefail
cd "$(dirname "$0")"

pandoc mem2reg-report.md -s -o mem2reg-report.tex \
    -V geometry:margin=0.8in -V colorlinks=true \
    -M title="mem2reg Pass Analysis"

pdflatex -interaction=nonstopmode -halt-on-error mem2reg-report.tex > /dev/null
rm -f mem2reg-report.aux mem2reg-report.log mem2reg-report.out
echo "done: mem2reg-report.tex, mem2reg-report.pdf"
