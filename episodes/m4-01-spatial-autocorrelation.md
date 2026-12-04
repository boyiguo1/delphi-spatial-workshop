---
title: '4.1 Spatial Autocorrelation'
teaching: 10
exercises: 10
---

:::::::::::::::::::::::::::::::::::::: questions

- How do I quantify whether a gene is spatially clustered?
- Where in the tissue is a gene locally clustered?
- Do cell types cluster with themselves more than expected?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Build a spatial weight matrix (a *k*NN graph) with `SpatialFeatureExperiment`.
- Compute global and local Moran's *I* with `Voyager`.
- Use join-count statistics for categorical labels.

::::::::::::::::::::::::::::::::::::::::::::::::

## Lattice data

Spots and cells with fixed positions are **lattice data**. To ask "are
similar values near each other?", we first define *near* with a **spatial
weight matrix**, typically a *k*-nearest-neighbor graph.

[`SpatialFeatureExperiment`][sfe] (SFE) extends `SpatialExperiment` with
geometries and spatial graphs. [`Voyager`][voyager] runs spatial statistics
on SFE objects.

## Setup

```r
library(SpatialExperiment)
library(SpatialFeatureExperiment)
library(Voyager)
library(spdep)
library(ggplot2)
library(BiocParallel)

bp <- MulticoreParam(4)
ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m3_xenium_cl.rds"))   # normalized, clustered
sfe <- toSpatialFeatureExperiment(spe)
rm(spe)
```

## Spatial weight matrix

```r
knn6 <- findSpatialNeighbors(sfe, type = "centroids",
    method = "knearneigh", k = 6)
colGraph(sfe, "knn6") <- knn6
```

## Global Moran's *I*

Moran's *I* is roughly the correlation between a gene's value in a cell and
its average among the cell's neighbors. Values near 1 mean strongly
clustered; 0 means random; negative values mean checkerboard-like.

To keep it quick, we test 50 genes. Drop the `[1:50]` to test the whole
panel.

```r
genes <- rownames(sfe)[rowData(sfe)$Type == "Gene Expression"][1:50]
sfe <- runUnivariate(sfe, type = "moran", features = genes,
    colGraphName = "knn6", BPPARAM = bp)

# the result column is named after the sample, e.g. "moran_Xenium"
mcol <- grep("^moran_", names(rowData(sfe)), value = TRUE)
I <- rowData(sfe)[genes, mcol]
names(I) <- genes
head(sort(I, decreasing = TRUE))
```

```r
top <- names(sort(I, decreasing = TRUE))[1:3]
plotSpatialFeature(sfe, top, ncol = 3)
```

## Local Moran's *I*

Global *I* is one number per gene. **Local** Moran's *I* (a LISA, local
indicator of spatial association) gives one value per cell. It shows
*where* the gene is clustered.

```r
sfe <- runUnivariate(sfe, type = "localmoran", features = top[1],
    colGraphName = "knn6", BPPARAM = bp)
plotLocalResult(sfe, name = "localmoran", features = top[1],
    colGeometryName = "centroids", divergent = TRUE, diverge_center = 0)
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Least clustered genes (5 min)

Which 3 of the 50 genes have the **lowest** Moran's *I*? Plot them. What do
low-*I* genes look like? Are they useful for finding tissue structure?

:::::::::::::::: solution

```r
low <- names(sort(I))[1:3]
I[low]
plotSpatialFeature(sfe, low, ncol = 3)
```

Low-*I* genes are lowly expressed or expressed in scattered single cells with
no regional pattern. They carry little information about tissue structure,
though a gene can be rare *and* biologically important (e.g. a marker of a
sparse cell type).

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

## Join counts for labels

For **categorical** labels (clusters), *join counts* count how often
neighbors share the same label, compared with random labeling.

```r
jc <- joincount.multi(factor(sfe$Banksy), colGraph(sfe, "knn6"))
jc <- jc[order(jc[, "z-value"], decreasing = TRUE), ]
head(jc, 10)
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 2: Read the join counts (5 min)

Rows named like `3:3` are same-cluster joins; rows like `3:7` are
between-cluster joins. Which clusters are most strongly self-clustered?
Name them using `table(sfe$Banksy, sfe$Label)`.

:::::::::::::::: solution

```r
is_same <- sapply(strsplit(rownames(jc), ":"), \(x) length(x) == 2 && x[1] == x[2])
same <- jc[is_same, ]
head(same, 5)
round(100 * prop.table(table(sfe$Banksy, sfe$Label), 1))
```

The most self-clustered clusters (largest z-values) are usually tumor
populations (DCIS, invasive tumor) that grow as compact nests. Immune
clusters tend to be less self-clustered, because they infiltrate between
other cells. This matches the entropy results in episode 3.6.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

:::::::::::::::::::::::::::::::::::::::::: callout

## Bivariate statistics

Lee's *L* (`calculateBivariate(type = "lee")`) asks whether **two** genes are
spatially co-patterned. See OSTA Chapter 32.

::::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Spatial statistics on lattice data start from a spatial weight matrix
  (e.g. *k*NN).
- Global Moran's *I* ranks genes by spatial clustering; local Moran's *I*
  maps where.
- Join counts test whether categorical labels cluster in space.

::::::::::::::::::::::::::::::::::::::::::::::::

[sfe]: https://bioconductor.org/packages/SpatialFeatureExperiment
[voyager]: https://bioconductor.org/packages/Voyager
