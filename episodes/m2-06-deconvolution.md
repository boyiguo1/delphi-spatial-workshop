---
title: '2.6 Cell-type Deconvolution'
teaching: 8
exercises: 4
---

:::::::::::::::::::::::::::::::::::::: questions

- A Visium spot contains several cells. Which cell types are in it?
- What do I need to run deconvolution?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Explain reference-based deconvolution.
- Read RCTD cell-type proportions into a `SpatialExperiment` and map them.
- Sanity-check deconvolution against a pathology annotation.

::::::::::::::::::::::::::::::::::::::::::::::::

## Why deconvolve?

A Visium spot is 55 µm wide, while a typical immune cell is about 10 µm. Each
spot's counts are therefore a **mixture** of several cells.
**Reference-based deconvolution** estimates the proportion of each cell type
per spot. It uses an annotated single-cell (or single-nucleus) reference from
the same tissue.

![A Visium spot (purple, 55 µm) over H&E; spot centers are 100 µm apart (yellow); an immune cell is about 10 µm (cyan). Figure from OSTA, CC BY 4.0.](fig/seq-deconvolution.png){alt="H&E image of breast tissue with a Visium spot outlined, showing that one spot covers many cells."}

We use a human breast cancer Visium section with a matched Chromium
scRNA-seq reference ([Janesick et al., 2023][janesick]) and the method
**RCTD** ([`spacexr`][spacexr]).

## Setup

```r
library(SpatialExperiment)
library(ggspavis)
library(ggplot2)
library(patchwork)
library(pheatmap)

ws_data <- Sys.getenv("WS_DATA")
vis <- readRDS(file.path(ws_data, "m2_breast_vis.rds"))   # Visium, post-QC
sce <- readRDS(file.path(ws_data, "m2_breast_ref.rds"))   # Chromium reference
table(sce$Annogrp)
table(vis$anno)                                            # pathology annotation
```

## Running RCTD

This is the code that produced the checkpoint. RCTD takes several minutes,
so **don't run it now**. Load the saved weights below instead.

```r
# NOT RUN in the workshop (takes several minutes; results are in the checkpoint)
library(spacexr)
rctd_data <- createRctd(vis, sce, cell_type_col = "Annogrp")
res <- runRctd(rctd_data, max_cores = 4, rctd_mode = "full")
ws <- assay(res)
ws <- sweep(ws, 2, colSums(ws), `/`)          # proportions sum to 1
ws_rctd <- data.frame(t(as.matrix(ws)))
```

```r
ws_rctd <- readRDS(file.path(ws_data, "m2_breast_rctd_weights.rds"))
round(head(ws_rctd), 2)

# add proportions to colData
colData(vis)[names(ws_rctd)] <- ws_rctd[colnames(vis), ]
```

## Map the proportions

```r
cts <- names(ws_rctd)
lapply(cts, \(ct) plotCoords(vis, annotate = ct, point_size = 0.3) + ggtitle(ct)) |>
    wrap_plots(nrow = 3) &
    scale_color_gradientn(colors = pals::jet(), limits = c(0, 1)) &
    theme(legend.key.width = unit(0.5, "lines"))
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Does deconvolution agree with pathology? (4 min)

1. Give each spot the label of its **most abundant** cell type, stored as
   `vis$RCTD`.
2. Cross-tabulate `vis$RCTD` against the pathology annotation `vis$anno`.
   Do the tumor-dominated spots fall in the tumor regions?

:::::::::::::::: solution

```r
ids <- names(ws_rctd)[apply(ws_rctd, 1, which.max)]
names(ids) <- rownames(ws_rctd)
vis$RCTD <- factor(ids[colnames(vis)])

round(prop.table(table(vis$anno, vis$RCTD), 2), 2)
plotCoords(vis, annotate = "anno", pal = unname(pals::trubetskoy())) |
    plotCoords(vis, annotate = "RCTD", pal = unname(pals::trubetskoy()))
```

`stromal` dominates the vote: in OSTA, more than half of the spots have a
stromal proportion above 50%. Spots voted `DCIS1`, `DCIS2` or `tumor` agree
well with the annotated DCIS and invasive tumor regions.

Stromal signal is broad, so rare types such as immune cells never "win" the
vote. Drop `stromal` and vote again:

```r
ws_ns <- ws_rctd[, names(ws_rctd) != "stromal"]
ids_ns <- names(ws_ns)[apply(ws_ns, 1, which.max)]
names(ids_ns) <- rownames(ws_ns)
vis$RCTD_no_stroma <- factor(ids_ns[colnames(vis)])
round(prop.table(table(vis$anno, vis$RCTD_no_stroma), 2), 2)
```

Now spots voted `T` fall almost entirely in the annotated immune regions.
The proportions carry more information than any single label.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

:::::::::::::::::::::::::::::::::::::::::: callout

## Practical tips

- The reference should come from the **same tissue** and, ideally, the same
  condition, with the cell types you expect.
- Coarse labels (e.g. "T cells", not 12 T cell subtypes) are estimated more
  reliably.
- RCTD and CARD are two widely used methods. OSTA Chapter 13 compares them.

::::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Visium spots are mixtures, and deconvolution estimates cell-type proportions
  per spot.
- Reference-based methods (RCTD, CARD) need an annotated single-cell reference
  from the same tissue.
- Check deconvolution against histology or pathology annotations.

::::::::::::::::::::::::::::::::::::::::::::::::

[janesick]: https://doi.org/10.1038/s41467-023-43458-x
[spacexr]: https://bioconductor.org/packages/spacexr
