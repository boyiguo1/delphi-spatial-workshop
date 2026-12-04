---
title: '3.2 Cell-level Quality Control'
teaching: 10
exercises: 10
---

:::::::::::::::::::::::::::::::::::::: questions

- Which segmented cells are low quality?
- Why use counts *per area* instead of raw counts?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Compute and plot cell-level QC metrics for Xenium.
- Flag low-quality cells using counts per area and negative controls.
- Check flagged cells in space.

::::::::::::::::::::::::::::::::::::::::::::::::

## Setup

```r
library(SpatialExperiment)
library(ggspavis)
library(ggplot2)
library(patchwork)
library(scrapper)
library(scuttle)

ws_data <- Sys.getenv("WS_DATA")
xen <- readRDS(file.path(ws_data, "m1_xenium_raw.rds"))
dim(xen)
```

## QC metrics

Xenium already provides `total_counts`, `cell_area` and control-probe counts.
`quickRnaQc.se()` adds the standard `sum` and `detected`.

```r
xen <- quickRnaQc.se(xen, subsets = list())
summary(xen$total_counts)
summary(xen$cell_area)
```

Bigger cells contain more molecules, so raw counts mix cell size with
quality:

```r
df <- data.frame(colData(xen))
ggplot(df, aes(cell_area, total_counts)) +
    geom_point(shape = 16, size = 0, alpha = 0.1) +
    geom_smooth(method = "lm", col = "blue") +
    scale_x_log10() + scale_y_log10() +
    theme_minimal() + theme(aspect.ratio = 1)
```

## Flag low-quality cells

We flag cells whose **counts per µm²** are more than 3 MADs below the median,
on the log scale. We also flag any cell with negative-control probe or
codeword counts.

```r
nc <- xen$total_counts / xen$cell_area
ol <- isOutlier(nc, log = TRUE, type = "lower", nmads = 3)
(th <- attr(ol, "threshold")[1])

hist(log(nc), n = 50, col = "lavender", main = NULL,
    xlab = "log(total_counts / cell_area)")
abline(v = log(th), col = "blue")

ex <- ol | xen$control_probe_counts > 0 | xen$control_codeword_counts > 0
mean(ex)   # fraction of cells flagged
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Where are the bad cells? (6 min)

1. Store `ex` in `xen$ex` and plot it with `plotCoords()` (use
   `point_size = 0`, `y_reverse = FALSE`).
2. Are flagged cells scattered, or concentrated in specific regions?
3. Which of the three criteria flags the most cells?

:::::::::::::::: solution

```r
xen$ex <- ex
plotCoords(xen, annotate = "ex", point_size = 0, y_reverse = FALSE) &
    scale_color_manual(values = c("lavender", "blue"))

c(low_density = sum(ol),
  control_probe = sum(xen$control_probe_counts > 0),
  control_codeword = sum(xen$control_codeword_counts > 0))
```

Look for flagged cells at **tissue edges** and in sparse regions. There,
segmentation produces large, molecule-poor cells. If whole tissue regions
light up, the threshold may be too strict for that tissue. Compare the three
counts. The control criteria flag a cell for a *single* background molecule,
which is strict. On large panels, or noisier tissue, some analysts allow 1–2
control counts per cell. Decide this before looking at downstream results.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 2: Filter (4 min)

Remove the flagged cells and report how many remain. Compare with the
checkpoint `m3_xenium_qc.rds`, which we load in the next episode.

:::::::::::::::: solution

```r
xen_qc <- xen[, !xen$ex]
ncol(xen_qc)
ncol(readRDS(file.path(ws_data, "m3_xenium_qc.rds")))
```

The two numbers should match. The checkpoint was built with exactly this
code.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

:::::::::::::::::::::::::::::::::::::::::: callout

## CosMx and morphology-aware QC

For CosMx, the `SpaceTrooper` package adds field-of-view (FOV) border effects,
cell shape metrics and a combined QC score. See OSTA Chapter 20.

::::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Cell-level QC uses counts, detected genes, cell area and negative controls.
- Counts per area separates low quality from small cell size.
- Plot flagged cells in space; tissue edges and sparse regions are common
  culprits.

::::::::::::::::::::::::::::::::::::::::::::::::
