---
title: '4.2 Point Pattern Analysis'
teaching: 10
exercises: 8
---

:::::::::::::::::::::::::::::::::::::: questions

- Are cells of a given type clustered, random or regularly spaced?
- At what distances do two cell types attract or avoid each other?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Treat cell centroids as a marked point pattern.
- Estimate intensity, and compute cross-type Ripley's *K* and *G* functions
  with `spatialFDA`.
- Read a *K* or *G* curve against its complete-spatial-randomness baseline.

::::::::::::::::::::::::::::::::::::::::::::::::

## Cells as points

In imaging-based data each cell is a **point** with a location and a
**mark** (its cell type). Point pattern statistics compare the observed
pattern with **complete spatial randomness (CSR)**, where points are placed
independently and uniformly.

- **Ripley's *K*(r)**: the expected number of points within distance *r* of
  a typical point, divided by the intensity. Above the CSR curve means
  clustering at scale *r*; below means regularity or avoidance.
- ***G*(r)**: the distribution of nearest-neighbor distances, i.e. the
  fraction of points whose nearest neighbor is within *r*.
- **Cross-type** versions (`Kcross`, `Gcross`) ask the same questions
  between two types.

## Setup

```r
library(SpatialExperiment)
library(spatstat)
library(spatialFDA)
library(ggplot2)

ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m3_xenium_cl.rds"))
spe$Cluster <- spe$Label
spe <- spe[, !is.na(spe$Cluster)]
sort(table(spe$Cluster), decreasing = TRUE)
```

## Intensity

```r
df <- .speToDf(spe)
pp <- .dfToppp(df, marks = "Cluster")
plot(density(x = pp, sigma = bw.diggle), main = "Cell intensity")
```

## Cross-type *K* between tumor populations

```r
resK <- calcCrossMetricPerFov(spe,
    selection = c("DCIS_1", "DCIS_2", "Invasive_Tumor"),
    subsetby = "sample_id", fun = "Kcross", marks = "Cluster",
    rSeq = seq(0, 500, length.out = 100), by = "sample_id")

plotCrossMetricPerFov(resK, theo = TRUE, correction = "border",
    x = "r", imageId = "sample_id")
```

The dashed line is the CSR expectation. On the diagonal panels (a type with
itself), curves far above CSR show **strong self-clustering**. On the
off-diagonal panels, a curve below CSR means the two types are
**segregated**.

## Nearest-neighbor distances (*G*)

```r
resG <- calcCrossMetricPerFov(spe,
    selection = c("DCIS_1", "DCIS_2", "Invasive_Tumor"),
    subsetby = "sample_id", fun = "Gcross", marks = "Cluster",
    rSeq = seq(0, 100, length.out = 100), by = "sample_id")

plotCrossMetricPerFov(resG, theo = TRUE, correction = "km",
    x = "r", imageId = "sample_id")[[1]]
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Do T cells reach the tumor? (8 min)

1. Find the exact label names for CD8 T cells and invasive tumor cells:
   `grep("CD8|Invasive", unique(spe$Cluster), value = TRUE)`.
2. Compute `Gcross` for those two types, with `rSeq = seq(0, 100,
   length.out = 100)`.
3. From the CD8 → tumor panel: is the nearest tumor cell closer than expected
   under CSR (curve above the dashed line), or farther (below)?

:::::::::::::::: solution

```r
ct <- grep("CD8|^Invasive", unique(spe$Cluster), value = TRUE)
ct

resT <- calcCrossMetricPerFov(spe,
    selection = ct, subsetby = "sample_id", fun = "Gcross",
    marks = "Cluster", rSeq = seq(0, 100, length.out = 100),
    by = "sample_id")
plotCrossMetricPerFov(resT, theo = TRUE, correction = "km",
    x = "r", imageId = "sample_id")[[1]]
```

If the CD8 → tumor *G* curve lies **below** CSR, CD8 T cells are farther from
tumor cells than random placement would predict, i.e. relatively
*excluded*. A curve **above** CSR means they infiltrate the tumor.
Remember that CSR ignores tissue structure (e.g. ducts, stroma), so treat the
baseline as a reference, not as a "null biology".

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

:::::::::::::::::::::::::::::::::::::::::: instructor

Local versions of these statistics (local *K*, a LISA for point patterns)
appear in OSTA Chapter 32 ("Local analysis"). They are slow on the full
slide; mention them and skip them.

::::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Cell centroids with cell-type labels form a marked point pattern.
- *K* (counts within *r*) and *G* (nearest-neighbor distances) compare the
  observed pattern with complete spatial randomness.
- Cross-type functions quantify attraction or avoidance between cell types
  across distances.

::::::::::::::::::::::::::::::::::::::::::::::::
