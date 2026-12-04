---
title: '3.6 Cell-type Colocalization'
teaching: 8
exercises: 7
---

:::::::::::::::::::::::::::::::::::::: questions

- Which cell types tend to sit together, and which avoid each other?
- Which cells live in mixed vs. homogeneous neighborhoods?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Estimate per-cell neighborhood probabilities with `hoodscanR`.
- Compute a cell-type colocalization matrix.
- Use entropy and perplexity to find mixed neighborhoods.

::::::::::::::::::::::::::::::::::::::::::::::::

## Setup

We work on a 2 × 2 mm region so this runs in about a minute.

```r
library(SpatialExperiment)
library(ggplot2)
library(patchwork)
library(pheatmap)
library(hoodscanR)

ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m3_xenium_cl.rds"))
spe$k <- colLabels(spe)

xy <- spatialCoords(spe)
spe <- spe[, xy[, 1] >= 1500 & xy[, 1] <= 3500 & xy[, 2] >= 2000 & xy[, 2] <= 4000]
ncol(spe)
```

## Neighborhood probabilities

For every cell, `hoodscanR` finds its 100 nearest cells. It converts their
distances into the **probability that the cell belongs to each cluster's
neighborhood**.

```r
sqe <- readHoodData(spe, anno_col = "k")
nbs <- findNearCells(sqe, k = 100)
mtx <- scanHoods(nbs$distance)
grp <- mergeByGroup(mtx, nbs$cells)
sqe <- mergeHoodSpe(sqe, grp)
```

## Colocalization

The correlation of these probabilities across cells summarizes which clusters
co-occur. Positive values mean the clusters share neighborhoods; negative
values mean they avoid each other.

```r
cor <- plotColocal(sqe, pm_cols = colnames(grp), return_matrix = TRUE)
pal <- colorRampPalette(rev(hcl.colors(9, "Roma")))(100)
pheatmap(cor, cellwidth = 15, cellheight = 15,
    col = pal, breaks = seq(-1, 1, length = 100))
```

## Mixed vs. homogeneous neighborhoods

```r
sqe <- calcMetrics(sqe, pm_cols = colnames(grp))
df <- data.frame(colData(sqe), spatialCoords(spe))

ggplot(df, aes(x_centroid, y_centroid, col = entropy)) +
    geom_point(shape = 16, size = 0.5) + coord_equal() + theme_void() +
    scale_color_viridis_c()
```

**Entropy** is high when a cell's neighborhood is mixed across many clusters
and low when it is dominated by one cluster.

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Interfaces (7 min)

1. Which clusters have the **highest** median entropy? Use `boxplot()` or
   `ggplot2` with `x = k, y = entropy`.
2. Use `table(spe$k, spe$Label)` (or your `k_named` from 3.4) to name them.
   What kind of cells live in the most mixed neighborhoods?
3. Find the most *positively* correlated pair of different clusters in `cor`.

:::::::::::::::: solution

```r
ggplot(df, aes(k, entropy, fill = k)) + geom_boxplot(outlier.shape = NA) +
    theme_bw() + theme(legend.position = "none")
sort(tapply(df$entropy, df$k, median), decreasing = TRUE)

diag(cor) <- NA
which(cor == max(cor, na.rm = TRUE), arr.ind = TRUE)
```

Cells with the highest entropy are typically **immune and stromal**
populations that infiltrate between other cell types. Cells inside **tumor
nests** have low entropy. Strongly positive off-diagonal pairs usually make
biological sense, e.g. two tumor subclusters, or myoepithelial cells with
DCIS. Remember episode 3.1: colocalization at short range is also exactly
where segmentation bleeding is strongest.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

:::::::::::::::::::::::::::::::::::::::::: callout

## Cell–cell communication

Ligand–receptor methods (e.g. COMMOT, run through Python in OSTA Chapter 23)
go one step further: they ask whether colocalized cells express matching
ligands and receptors. With a targeted panel, check first how many
ligand–receptor pairs are fully covered by the panel genes.

::::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- `hoodscanR` turns distances to nearby cells into per-cell neighborhood
  probabilities.
- Correlating these probabilities gives a cell-type colocalization matrix.
- Entropy and perplexity highlight interfaces and infiltrating cells.

::::::::::::::::::::::::::::::::::::::::::::::::
