---
title: '2.1 Spot-level Quality Control: Global Outliers'
teaching: 10
exercises: 10
---

:::::::::::::::::::::::::::::::::::::: questions

- Which spots are low quality, and how do I find them?
- Why must I look at *where* flagged spots are before I remove them?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Compute per-spot QC metrics (library size, detected genes, mitochondrial
  proportion).
- Choose global thresholds and visualize flagged spots in space.
- Explain why a threshold that looks reasonable can remove real biology.

::::::::::::::::::::::::::::::::::::::::::::::::

## Setup

```r
library(SpatialExperiment)
library(ggspavis)
library(ggplot2)
library(patchwork)
library(scater)
library(scrapper)

ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m1_dlpfc_raw.rds"))

# keep only spots over tissue
spe <- spe[, spe$in_tissue == 1]
dim(spe)
```

## QC metrics

We use the same three metrics as in scRNA-seq, computed per spot:

- **Library size** (`sum`): total UMI counts.
- **Detected genes** (`detected`): number of genes with count > 0.
- **Mitochondrial proportion** (`subset.proportion.mito`): fraction of UMIs
  from mitochondrial genes.

```r
is_mito <- grepl("(^MT-)|(^mt-)", rowData(spe)$gene_name)
table(is_mito)

spe <- quickRnaQc.se(spe, subsets = list(mito = is_mito))
head(colData(spe))
```

```r
par(mfrow = c(1, 4))
hist(spe$sum, xlab = "sum", main = "UMIs per spot")
hist(spe$detected, xlab = "detected", main = "Genes per spot")
hist(spe$subset.proportion.mito, xlab = "proportion mito", main = "Proportion mito UMIs")
hist(spe$cell_count, xlab = "no. cells", main = "No. cells per spot")
par(mfrow = c(1, 1))
```

## Global thresholds

A **global** threshold applies the same cut-off to every spot on the slide.

```r
spe$qc_lib_size  <- spe$sum < 600
spe$qc_detected  <- spe$detected < 400
spe$qc_mito_prop <- spe$subset.proportion.mito > 0.30

qc <- grep("^qc", names(colData(spe)))
sapply(colData(spe)[qc], table)
```

Always check **where** the flagged spots are:

```r
p1 <- plotObsQC(spe, plot_type = "spot", annotate = "qc_lib_size") +
    ggtitle("Library size (< 600 UMI)")
p2 <- plotObsQC(spe, plot_type = "spot", annotate = "qc_detected") +
    ggtitle("Detected genes (< 400 genes)")
p3 <- plotObsQC(spe, plot_type = "spot", annotate = "qc_mito_prop") +
    ggtitle("Mito proportion (> 0.30)")
p1 | p2 | p3
```

:::::::::::::::::::::::::::::::::::::::::: callout

## Spatial QC rule of thumb

If the flagged spots form a **structure**, such as a layer, a ring or a
region, the threshold is probably removing biology, not noise. Flagged spots
should be scattered or should follow obvious artifacts (tissue edge, tears).

::::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: A threshold that is too strict (7 min)

1. Flag spots with fewer than **2,000** UMIs and store the flag as
   `spe$qc_lib_size_2000`.
2. Plot the flagged spots next to the manually annotated layers
   (`ground_truth`, palette `"libd_layer_colors"`).
3. Which layer would you lose? Why is that a problem?

:::::::::::::::: solution

```r
spe$qc_lib_size_2000 <- spe$sum < 2000
table(spe$qc_lib_size_2000)

plotObsQC(spe, plot_type = "spot", annotate = "qc_lib_size_2000") +
    ggtitle("Library size (< 2000 UMI)") |
plotCoords(spe, annotate = "ground_truth", pal = "libd_layer_colors") +
    ggtitle("Manually annotated layers")

# library size by layer
plotColData(spe, x = "ground_truth", y = "sum", colour_by = "ground_truth")
```

With the 2,000 UMI threshold, the flagged spots are no longer scattered. They
follow the **cortical layers** in the `ground_truth` map, and the per-layer
plot shows that library size differs by layer. In brain, gray matter holds
neuronal cell bodies, while white matter is mostly neuronal processes, so
library size and detected genes differ between regions *for biological
reasons*. A threshold that looks reasonable on a histogram can delete a whole
anatomical region.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 2: Library size vs. cell count (3 min)

Use `plotObsQC(spe, plot_type = "scatter", x_metric = "cell_count",
y_metric = "sum", y_threshold = 600)`. Are low-library-size spots mostly spots
with few cells?

:::::::::::::::: solution

```r
plotObsQC(spe, plot_type = "scatter",
    x_metric = "cell_count", y_metric = "sum", y_threshold = 600)
```

Look at where the points below the red line fall along the x-axis. If
low-library-size spots appear across a range of cell counts, and not only
at 0–1 cells, then low library size is not simply an "empty spot". That is
a reason to also check for *local* problems (next episode). Also note the
tail of spots with very high cell counts: these can be segmentation errors.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Per-spot QC uses library size, detected genes and mitochondrial proportion.
- Global thresholds are simple but can remove whole tissue regions with real
  biological differences.
- Always plot flagged spots in space before discarding them.

::::::::::::::::::::::::::::::::::::::::::::::::
