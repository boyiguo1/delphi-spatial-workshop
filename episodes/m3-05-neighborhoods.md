---
title: '3.5 Neighborhood Analysis'
teaching: 10
exercises: 10
---

:::::::::::::::::::::::::::::::::::::: questions

- Who are each cell's neighbors?
- How do I find recurring cellular neighborhoods ("spatial contexts")?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Compare *k*-nearest-neighbor and fixed-radius neighbor searches.
- Build a spatial graph and summarize the cluster composition around every
  cell.
- Cluster cells by neighborhood composition into spatial contexts.

::::::::::::::::::::::::::::::::::::::::::::::::

## Setup

```r
library(SpatialExperiment)
library(ggplot2)
library(patchwork)
library(RANN)
library(imcRtools)

set.seed(1)
ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m3_xenium_cl.rds"))
spe$k <- colLabels(spe)

theme_xy <- list(coord_equal(expand = FALSE), theme_void(),
    theme(panel.background = element_rect(fill = "black")))
```

## Defining neighbors

There are two common definitions:

- ***k*NN**: every cell gets exactly *k* neighbors, however far away they are.
- **Fixed radius**: all cells within *r* µm. Cells in sparse regions may have
  0 neighbors.

```r
k <- 10    # number of neighbors
r <- 50    # radius in um
i <- spe$k == 1    # source cells
j <- spe$k == 4    # target cells
xy <- spatialCoords(spe)

ns_k <- nn2(xy[j, ], xy[i, ], k = k)
all(rowSums(ns_k$nn.idx > 0) == k)          # always k neighbors

ns_r <- nn2(xy[j, ], xy[i, ], k = k, searchtype = "radius", r = r)
range(rowSums(ns_r$nn.idx > 0))             # 0 to k neighbors
```

:::::::::::::::::::::::::::::::::::::::::: callout

## `nn2()` radius search caps at *k*

With `searchtype = "radius"`, `nn2()` still returns at most `k` neighbors. If
cells have more than `k` neighbors within `r`, the extra ones are silently
dropped. Choose `k` large enough (OSTA shows how to test this).

::::::::::::::::::::::::::::::::::::::::::::::::::

## Spatial contexts

`imcRtools` builds a *k*NN graph and counts the clusters among each cell's
neighbors. Clustering these **composition vectors** groups cells that sit in
similar surroundings. These groups are *spatial contexts* (also called
cellular neighborhoods).

```r
sqe <- buildSpatialGraph(spe,
    coords = spatialCoordsNames(spe),
    img_id = "sample_id", type = "knn", k = 10)

sqe <- aggregateNeighbors(sqe,
    colPairName = "knn_interaction_graph",
    aggregate_by = "metadata", count_by = "k")

unlist(sqe$aggregatedNeighbors[1, ])   # composition around cell 1

ctx <- kmeans(sqe$aggregatedNeighbors, centers = 5)
sqe$ctx <- factor(ctx$cluster)
table(sqe$ctx)
```

```r
df <- data.frame(spatialCoords(sqe), colData(sqe))
round(100 * prop.table(table(df$k, df$ctx), 2))    # cluster composition per context

ggplot(df, aes(x_centroid, y_centroid, col = k)) +
    scale_color_manual(values = unname(pals::trubetskoy(nlevels(df$k)))) +
ggplot(df, aes(x_centroid, y_centroid, col = ctx)) +
    scale_color_manual(values = c("blue", "cyan", "gold", "magenta", "maroon")) +
plot_layout(nrow = 1) &
    geom_point(shape = 16, size = 0) & theme_xy &
    guides(col = guide_legend(override.aes = list(size = 2)))
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Interpret the contexts (10 min)

1. Using the composition table, describe each of the 5 contexts in words
   (e.g. "tumor core", "immune-rich stroma"). Use `spe$Label` to translate
   cluster numbers into cell types:
   `table(sqe$ctx, sqe$Label)`.
2. Re-run with `k = 30` neighbors in `buildSpatialGraph()`. Do the contexts
   become larger and smoother, or smaller and noisier?

:::::::::::::::: solution

```r
round(100 * prop.table(table(sqe$ctx, sqe$Label), 1))

sqe30 <- buildSpatialGraph(spe, coords = spatialCoordsNames(spe),
    img_id = "sample_id", type = "knn", k = 30)
sqe30 <- aggregateNeighbors(sqe30, colPairName = "knn_interaction_graph",
    aggregate_by = "metadata", count_by = "k")
sqe30$ctx <- factor(kmeans(sqe30$aggregatedNeighbors, centers = 5)$cluster)

df30 <- data.frame(spatialCoords(sqe30), ctx = sqe30$ctx)
ggplot(df30, aes(x_centroid, y_centroid, col = ctx)) +
    geom_point(shape = 16, size = 0) + theme_xy
```

Typical contexts are tumor-dominated (DCIS or invasive), stroma-dominated,
immune-rich, and mixed tumor–stroma interfaces. With `k = 30`, each cell's
composition is averaged over a larger area, so contexts become **larger and
smoother**. *k* sets the spatial scale of "neighborhood". Choose it to match
the structures you care about.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- *k*NN and fixed-radius searches define neighbors differently; both need
  sensible parameters.
- Summarizing each cell's neighbor composition and clustering it gives spatial
  contexts (cellular neighborhoods).
- The neighborhood size (*k* or *r*) sets the spatial scale of the result.

::::::::::::::::::::::::::::::::::::::::::::::::
