---
title: '2.7 Visium HD (Instructor Demo)'
teaching: 15
exercises: 0
---

:::::::::::::::::::::::::::::::::::::: questions

- What changes when the capture grid is 2 µm instead of 55 µm?
- How do I choose a bin size?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Describe Visium HD's binned and segmented outputs.
- See the Visium pipeline (QC → normalization → spatially-aware clustering)
  applied to 16 µm bins.

::::::::::::::::::::::::::::::::::::::::::::::::

:::::::::::::::::::::::::::::::::::::::::: callout

## Watch, don't type

The instructor runs this episode on the projector. Visium HD objects are large,
and even one zoomed-in region uses more memory than our learner sessions have.
The code is here so you can run it after the workshop.

::::::::::::::::::::::::::::::::::::::::::::::::::

## From spots to bins

Visium HD captures RNA on a continuous grid of **2 × 2 µm** squares. Space
Ranger also aggregates these into **8 µm** and **16 µm** bins. Newer versions
can also assign the 2 µm squares to **segmented cells** from the H&E image.

![Visium HD: 2 µm squares, binned outputs and nucleus segmentation-based assignment. Figure: 10x Genomics, reproduced in OSTA.](fig/VisiumHD_nuclei_segmentation_binning_10x.png){alt="Three panels: cells and nuclei over a fine grid of 2 micrometre squares; the same grid aggregated into larger coloured bins that cut across cells; and squares assigned to individual segmented nuclei."}

| Bin size | Pros | Cons |
|---|---|---|
| 2 µm | Subcellular | Very sparse (a handful of UMIs per bin), huge |
| 8 µm | About cell-sized | Bins still split or merge cells |
| 16 µm | More counts per bin, manageable size | Mixtures of a few cells (like small Visium spots) |
| Segmented | Single cells | Depends on segmentation quality |

## Demo: human colon, 16 µm bins, one region

The dataset is a human colorectal cancer section ([de Oliveira et al.,
2025][oliveira]). The checkpoint holds the 16 µm bins of one zoomed region
(the same region as OSTA Chapter 16), after removing bins with ≤ 400 UMIs.

```r
library(SpatialExperiment)
library(ggspavis)
library(ggplot2)
library(patchwork)
library(scrapper)
library(SpotSweeper)
library(Banksy)

ws_data <- Sys.getenv("WS_DATA")
vhd <- readRDS(file.path(ws_data, "m2_vhd16_roi.rds"))
dim(vhd)

plotVisium(vhd, annotate = "libsize", zoom = TRUE, point_shape = 22,
    point_size = 1.3)
```

**Local QC**, as in episode 2.2:

```r
mt <- grepl("^MT-", rownames(vhd))
vhd <- quickRnaQc.se(vhd, subsets = list(mt = mt))
vhd <- localOutliers(vhd, metric = "sum", direction = "lower", log = TRUE)
vhd <- localOutliers(vhd, metric = "detected", direction = "lower", log = TRUE)
vhd <- localOutliers(vhd, metric = "subset.proportion.mt", direction = "higher", log = FALSE)
vhd$discard <- vhd$sum_outliers | vhd$detected_outliers |
    vhd$subset.proportion.mt_outliers
table(vhd$discard)
vhd <- vhd[, !vhd$discard]
```

**Normalize, select HVGs, and cluster with Banksy.** Banksy augments each
bin's expression with its neighbors' expression (`lambda` controls how much),
then clusters as usual.

```r
vhd <- normalizeRnaCounts.se(vhd)
vhd <- chooseRnaHvgs.se(vhd, top = 3e3, more.var.args = list(use.min.width = TRUE))
hvg <- rownames(vhd)[rowData(vhd)$hvg]

set.seed(112358)
tmp <- vhd[hvg, ]
tmp <- computeBanksy(tmp, assay_name = "logcounts",
    coord_names = c("array_row", "array_col"), k_geom = 8)
tmp <- runBanksyPCA(tmp, lambda = 0.2, npcs = 20)
reducedDim(vhd, "PCA") <- reducedDim(tmp)

vhd <- clusterGraph.se(vhd, num.neighbors = 20,
    method = "leiden", resolution = 1.2,
    more.build.args = list(weight.scheme = "jaccard"),
    more.cluster.args = list(leiden.objective = "modularity", seed = 112358),
    reddim.type = "PCA", output.name = "Banksy")

plotCoords(vhd, annotate = "Banksy", point_shape = 15, point_size = 0.4,
    pal = unname(pals::kelly()))
```

**Markers for each cluster:**

```r
mgs <- scoreMarkers.se(vhd, groups = vhd$Banksy)
lapply(mgs, \(df) head(rownames(df), 3))
```

::::::::::::::::::::::::::::::::::::::::::: instructor

Talking points while the code runs (2–3 min total on an 8-core, 32 GB node):

- The same toolkit (SpatialExperiment, scrapper, SpotSweeper) works across
  Visium and Visium HD. Only the scale and the bin size change.
- At 8 µm, OSTA also shows RCTD deconvolution of bins (Chapter 16) and a
  segmentation-based workflow (Chapter 17).
- Ask the room: which bin size would they pick for *their* tissue, and why?

::::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Visium HD measures 2 µm squares, analyzed as 8 or 16 µm bins or as
  segmented cells.
- Smaller bins are closer to single cells but sparser and much larger to
  store.
- The Visium workflow (local QC, normalization, spatially-aware clustering)
  carries over to binned HD data.

::::::::::::::::::::::::::::::::::::::::::::::::

[oliveira]: https://doi.org/10.1038/s41588-025-02193-3
