---
title: '2.2 Spot-level Quality Control: Local Outliers'
teaching: 8
exercises: 7
---

:::::::::::::::::::::::::::::::::::::: questions

- How can I find low-quality spots that only look bad compared with their
  neighbors?
- How do I combine global and local QC?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Detect spatially local outliers with `SpotSweeper`.
- Combine global and local flags and filter the object.

::::::::::::::::::::::::::::::::::::::::::::::::

## Setup

This episode continues from 2.1. If you are starting fresh, run:

```r
library(SpatialExperiment)
library(ggspavis)
library(ggplot2)
library(patchwork)
library(scrapper)
library(SpotSweeper)

ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m1_dlpfc_raw.rds"))
spe <- spe[, spe$in_tissue == 1]
is_mito <- grepl("(^MT-)|(^mt-)", rowData(spe)$gene_name)
spe <- quickRnaQc.se(spe, subsets = list(mito = is_mito))
```

## Compare each spot with its neighbors

[`SpotSweeper`][spotsweeper] compares each spot's QC metric with those of its
*k* nearest neighbors on the array. It flags spots that are extreme
**relative to their local neighborhood**. This makes it robust to the
layer-to-layer differences we saw in 2.1.

```r
spe <- localOutliers(spe, metric = "sum", direction = "lower", log = TRUE)
spe <- localOutliers(spe, metric = "detected", direction = "lower", log = TRUE)
spe <- localOutliers(spe, metric = "subset.proportion.mito",
    direction = "higher", log = FALSE)

# new columns
grep("outliers|_z$|_log$", names(colData(spe)), value = TRUE)
```

```r
plotCoords(spe, annotate = "sum_log") + ggtitle("log2(library size)") |
plotObsQC(spe, plot_type = "spot", in_tissue = "in_tissue",
    annotate = "sum_outliers", point_size = 0.2) + ggtitle("Local outliers (library size)")
```

## Combine and filter

```r
# global thresholds (from 2.1; mito threshold slightly relaxed)
spe$qc_lib_size <- spe$sum < 600
spe$qc_detected <- spe$detected < 400
spe$qc_mito     <- spe$subset.proportion.mito > 0.28

spe$global_outliers <- spe$qc_lib_size | spe$qc_detected | spe$qc_mito
spe$local_outliers  <- spe$sum_outliers | spe$detected_outliers |
    spe$subset.proportion.mito_outliers

rbind(global = table(spe$global_outliers),
      local  = table(spe$local_outliers))

plotObsQC(spe, plot_type = "spot", annotate = "global_outliers") +
    plotObsQC(spe, plot_type = "spot", annotate = "local_outliers")
```

```r
spe$discard <- spe$global_outliers | spe$local_outliers
spe <- spe[, !spe$discard]
spe <- spe[rowSums(counts(spe)) > 0, ]   # drop genes with all-zero counts
dim(spe)
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Global vs. local (7 min)

1. How many spots are flagged by **both** global and local criteria? Use
   `table(spe$global_outliers, spe$local_outliers)` *before* filtering. If
   you already filtered, reload `m1_dlpfc_raw.rds` and re-run the code
   above up to the `rbind()` line.
2. Look at the two maps. Which kind of problem does each approach catch best?

:::::::::::::::: solution

```r
table(global = spe$global_outliers, local = spe$local_outliers)
```

The overlap is small. **Global** thresholds catch spots that are bad
everywhere on the slide, often at the tissue edge. **Local** detection
catches isolated spots that are bad compared with their neighbors, such as
small tears or bubbles. It does not penalize low-count layers like white
matter. In practice we combine both, as above.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::: instructor

`SpotSweeper` also detects larger *artifacts* (e.g. "hangnail" tissue
damage) with `localVariance()` and `findArtifacts()`; see OSTA
Chapter 11, "Advanced topics". Mention it but skip it for time.

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Local outlier detection compares each spot with its spatial neighbors and
  avoids removing biologically distinct regions.
- Combine global and local flags, then remove spots and all-zero genes.
- Light filtering is usually best for spatial data.

::::::::::::::::::::::::::::::::::::::::::::::::

[spotsweeper]: https://bioconductor.org/packages/SpotSweeper
