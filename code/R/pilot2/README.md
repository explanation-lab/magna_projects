# Reproduce the Pilot 2 analyses

Run these commands from the repository root. The figure needs only the published cell means and the R package `ragg`. An R installation with Cairo support writes the vector PDF.

```sh
Rscript code/R/pilot2/plot.R data/pilot2/figure-means.csv figures/pilot2
```

To repeat the mediation analysis from the original production ZIP, use Python 3 and R with `data.table`, `jsonlite`, and `ragg`. The first command checks the raw and CSV ratings against each other, then assigns anonymous participant numbers. Both commands write to the local analysis folder.

```sh
python3 code/R/pilot2/prepare.py /path/to/MAGNA-PILOT-2-NXV5_prolific_data_2026-12-09.zip data/private/pilot2/run
Rscript code/R/pilot2/analyze.R data/private/pilot2/run 10000
```

In the results tables, `a_person` and `a_company` give the adjusted carelessness differences for each mediator. The `b` coefficients are conditional associations between each mediator and damages. The `via` terms are their products. The four omnibus tests compare each pathway across the four liability types and use Holm correction. The pairwise table applies Holm correction across 24 comparisons. Injury codes 1, 2, and 3 correspond to death, brain injury, and neck/back injury.

[Figure and findings](../../../figures/pilot2) · [Aggregate results](../../../data/pilot2)
