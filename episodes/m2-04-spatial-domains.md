---
title: '2.4 Spatial Domains and Marker Genes'
teaching: 8
exercises: 7
---

:::::::::::::::::::::::::::::::::::::: questions

- How do I find spatial domains, i.e. regions with shared expression
  profiles?
- How does spatially-aware clustering differ from standard clustering?
- Which genes define each domain?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Run spatially-aware clustering with `BayesSpace`.
- Compare spatial domains with non-spatial clusters and the manual
  annotation.
- Score marker genes for each domain.

::::::::::::::::::::::::::::::::::::::::::::::::

## Setup

```r
library(SpatialExperiment)
library(ggspavis)
library(ggplot2)
library(patchwork)
library(pheatmap)
library(scrapper)
library(BayesSpace)

set.seed(100)
ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m2_dlpfc_pca.rds"))  # normalized + PCA
```

## Spatially-aware clustering with BayesSpace

[`BayesSpace`][bayesspace] clusters spots with a Bayesian model whose prior
encourages **neighboring spots to share a label**. The result is smoother,
more contiguous domains than you get from clustering on expression alone.

```r
.spe <- spatialPreprocess(spe, skip.PCA = TRUE)       # reuse our PCs
.spe <- spatialCluster(.spe, nrep = 1000, burn.in = 100, q = 10, d = 20)
spe$BayesSpace <- factor(.spe$spatial.cluster)
table(spe$BayesSpace)
```

:::::::::::::::::::::::::::::::::::::::::: instructor

`spatialCluster()` with `nrep = 1000` takes about 1–3 minutes per session.
If the room is behind, or the timing test was slow, have everyone load the
result instead:

```r
spe <- readRDS(file.path(ws_data, "m2_dlpfc_cl.rds"))
```

::::::::::::::::::::::::::::::::::::::::::::::::::

```r
plotCoords(spe, annotate = "ground_truth", pal = "libd_layer_colors") +
    ggtitle("Manual annotation") |
plotCoords(spe, annotate = "BayesSpace", pal = unname(pals::trubetskoy())) +
    ggtitle("BayesSpace (q = 10)")

table(spe$BayesSpace, spe$ground_truth, useNA = "ifany")
```

## Marker genes

`scoreMarkers.se()` compares each domain against all others and returns
effect sizes (e.g. Cohen's *d*) for every gene.

```r
mgs <- scoreMarkers.se(spe, groups = spe$BayesSpace)
top <- lapply(mgs, \(df) rownames(df)[df$cohens.d.min.rank <= 2])
top <- unique(unlist(top))
length(top)

# average expression per domain, as a heatmap
pbs <- aggregateAcrossCells.se(spe[top, ],
    factors = spe$BayesSpace, assay.type = "logcounts")
means <- t(t(assay(pbs, "sums")) / pbs$counts)
mtx <- t(means)
colnames(mtx) <- rowData(pbs)$gene_name
pheatmap(mtx, scale = "column")
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Does spatial information help? (7 min)

Cluster the same PCs **without** spatial information, using a shared
nearest-neighbor graph and Leiden:

```r
spe <- clusterGraph.se(spe, num.neighbors = 20, method = "leiden",
    resolution = 0.5, reddim.type = "PCA", output.name = "Leiden")
```

Then plot `Leiden` next to `BayesSpace`. Which result looks more like the
manually annotated layers, and why?

:::::::::::::::: solution

```r
plotCoords(spe, annotate = "Leiden", pal = unname(pals::trubetskoy())) +
    ggtitle("Leiden (non-spatial)") |
plotCoords(spe, annotate = "BayesSpace", pal = unname(pals::trubetskoy())) +
    ggtitle("BayesSpace")
table(spe$Leiden, spe$ground_truth)
```

Leiden clusters capture the main expression differences, but they tend to be
"salt-and-pepper": neighboring spots often get different labels. BayesSpace's
spatial prior smooths labels across neighbors, so its domains are more
contiguous and line up better with the cortical layers. The cost is a
stronger model assumption: small or thin structures can get smoothed away.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 2 (optional): Plot a marker

Pick one gene from `colnames(mtx)` that the heatmap marks as specific to one
domain, and plot its `logcounts` in space. Does it match the domain?

:::::::::::::::: solution

```r
plotCoords(spe, annotate = "MBP", feature_names = "gene_name",
    assay_name = "logcounts") &
    scale_color_gradientn(colors = rev(hcl.colors(9, "Rocket")))
```

For example, *MBP* and *PLP1* mark white matter, and *SNAP25* and *NRGN*
mark neuron-rich gray matter.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Spatial domains are groups of spots with similar expression *and*
  locations.
- Spatially-aware clustering (BayesSpace, Banksy and others) gives more
  contiguous domains than non-spatial graph clustering.
- Marker scoring and spatial plots show what each domain is.

::::::::::::::::::::::::::::::::::::::::::::::::

[bayesspace]: https://bioconductor.org/packages/BayesSpace
