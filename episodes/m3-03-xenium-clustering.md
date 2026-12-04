---
title: '3.3 Normalization and Clustering of Cells'
teaching: 10
exercises: 10
---

:::::::::::::::::::::::::::::::::::::: questions

- How do I cluster hundreds of thousands of cells from a targeted panel?
- What does adding neighborhood information (Banksy) change?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Normalize, run PCA and Leiden-cluster Xenium cells.
- Explain how Banksy combines a cell's own expression with its neighbors'.
- Compare cell-type clusters with spatially-informed clusters.

::::::::::::::::::::::::::::::::::::::::::::::::

## Setup

```r
library(SpatialExperiment)
library(ggspavis)
library(ggplot2)
library(patchwork)
library(scrapper)

set.seed(20000229)
ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m3_xenium_qc.rds"))
dim(spe)
```

## Normalization and PCA

With a targeted panel, we use **all** panel genes for PCA. There is no HVG
step.

```r
spe <- normalizeRnaCounts.se(spe)
spe <- runPca.se(spe, features = rownames(spe), number = 20)
reducedDimNames(spe) <- "PCA_tx"
```

## Leiden clustering on expression

```r
spe <- clusterGraph.se(spe,
    method = "leiden", resolution = 0.7,
    output.name = "Leiden", reddim.type = "PCA_tx",
    more.build.args = list(weight.scheme = "jaccard"))
table(spe$Leiden)
```

:::::::::::::::::::::::::::::::::::::::::: instructor

Graph clustering on more than 100,000 cells takes about 1–3 minutes per
session. If the timing test was slower, skip ahead: everyone loads
`m3_xenium_cl.rds` (below), which already contains `Leiden` and `Banksy`.

::::::::::::::::::::::::::::::::::::::::::::::::::

## Banksy: expression + neighborhood

[`Banksy`][banksy] augments each cell's expression with the **average
expression of its spatial neighbors** (and a gradient term). The parameter
`lambda` sets the mix:

- small `lambda` (≈ 0.2): clusters ≈ **cell types**, refined by context.
- large `lambda` (≈ 0.8): clusters ≈ **spatial domains** (tissue regions).

`computeBanksy()` on the full dataset takes several minutes, so we **load the
result** from the checkpoint. This is the code that produced it:

```r
# NOT RUN in the workshop (takes several minutes; results are in the checkpoint)
library(Banksy)
spe <- computeBanksy(spe, assay_name = "logcounts")
spe <- runBanksyPCA(spe, npcs = 20, lambda = 0.2)
# ... then clusterGraph.se() on the Banksy PCs, as above, with output.name = "Banksy"
```

```r
spe <- readRDS(file.path(ws_data, "m3_xenium_cl.rds"))
reducedDimNames(spe)          # PCA_tx (expression) and PCA_sp (Banksy)
table(spe$Leiden, spe$Banksy)
```

## Compare in space

```r
lapply(c("Label", "Leiden", "Banksy"), \(.)
    plotCoords(spe, annotate = ., point_size = 0.1) + ggtitle(.)) |>
    wrap_plots(nrow = 1) &
    theme(legend.key.size = unit(0, "lines")) &
    scale_color_manual(values = unname(pals::trubetskoy()))
```

`Label` is the published cell-type annotation for this dataset (from 10x
Genomics). We use it as a reference.

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Zoom in (10 min)

Whole-slide plots of 100,000+ cells hide detail. Zoom into a 1 × 1 mm window
and compare `Leiden` and `Banksy` there:

1. Use `spatialCoords(spe)` to keep cells with x between 2000 and 3000 and
   y between 2000 and 3000 (µm).
2. Plot `Leiden` and `Banksy` for those cells with `point_size = 0.5`.
3. Where do the two disagree? Are the Banksy clusters smoother?

:::::::::::::::: solution

```r
xy <- spatialCoords(spe)
in_box <- xy[, 1] > 2000 & xy[, 1] < 3000 & xy[, 2] > 2000 & xy[, 2] < 3000
roi <- spe[, in_box]
ncol(roi)

(plotCoords(roi, annotate = "Leiden", point_size = 0.5) + ggtitle("Leiden") |
 plotCoords(roi, annotate = "Banksy", point_size = 0.5) + ggtitle("Banksy")) &
    scale_color_manual(values = unname(pals::trubetskoy()))
```

With `lambda = 0.2`, Banksy clusters still look like cell types, but they
are somewhat less noisy at tissue interfaces. Isolated cells whose
expression is ambiguous get pulled toward their neighbors' label. Raise
`lambda` and the clusters become tissue regions instead.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- For targeted panels, normalize and run PCA on all genes, then graph-cluster.
- Banksy adds neighbor expression; `lambda` moves clusters from cell types
  (low) to spatial domains (high).
- Zoom into regions to judge clusterings; whole-slide plots can mislead.

::::::::::::::::::::::::::::::::::::::::::::::::

[banksy]: https://bioconductor.org/packages/Banksy
