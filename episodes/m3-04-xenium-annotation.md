---
title: '3.4 Annotating Cell Types'
teaching: 8
exercises: 7
---

:::::::::::::::::::::::::::::::::::::: questions

- Which cell type is each cluster?
- How do I check an annotation against a reference?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Score marker genes for each cluster.
- Name clusters using markers and a reference labeling.
- Recognize clusters that are likely artifacts (e.g. mixed or low-quality).

::::::::::::::::::::::::::::::::::::::::::::::::

## Setup

```r
library(SpatialExperiment)
library(ggspavis)
library(ggplot2)
library(patchwork)
library(pheatmap)
library(scrapper)

ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m3_xenium_cl.rds"))
spe$k <- colLabels(spe)   # Banksy clusters
```

## Marker genes

```r
mgs <- scoreMarkers.se(spe, groups = spe$k)
top <- lapply(mgs, \(df) rownames(df)[df$cohens.d.min.rank <= 3])
top <- unique(unlist(top))

pbs <- aggregateAcrossCells.se(spe[top, ], factors = spe$k, assay.type = "logcounts")
means <- t(t(assay(pbs, "sums")) / pbs$counts)
pheatmap(t(means), scale = "column", fontsize_col = 6)
```

## Compare with the reference labels

```r
tab <- table(cluster = spe$k, label = spe$Label)
round(100 * prop.table(tab, 1))      # % of each cluster in each label
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Name the clusters (7 min)

1. For each cluster, find the reference `Label` it overlaps most, and store
   the result as `spe$k_named`.
2. Check that the top markers make sense for two clusters you know (e.g.
   *EPCAM*/*KRT7* for epithelial or tumor cells, *PTPRC* for immune cells,
   *PECAM1* for endothelial cells).
3. Is any cluster split evenly across several labels? What might it be?

:::::::::::::::: solution

```r
best <- apply(tab, 1, \(x) colnames(tab)[which.max(x)])
best
spe$k_named <- factor(best[as.character(spe$k)])
plotCoords(spe, annotate = "k_named", point_size = 0.1) &
    scale_color_manual(values = unname(pals::trubetskoy())) &
    theme(legend.key.size = unit(0, "lines"))

# top 5 markers of each cluster
lapply(mgs, \(df) head(rownames(df), 5))
```

Most clusters map clearly onto one reference label, and their markers fit
(e.g. epithelial keratins in DCIS and invasive tumor clusters, *PTPRC* in
immune clusters). A cluster spread over several labels is often one of:
cells at **interfaces** with bleeding from neighbors (episode 3.1),
**low-quality** cells with few counts, or a real **intermediate state**
(e.g. "stromal & T cell" hybrids). Check its QC metrics and its location
before giving it a biological name.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

:::::::::::::::::::::::::::::::::::::::::: callout

## Supervised annotation

You can also transfer labels from a scRNA-seq reference, for example with
`SingleR` and a pseudo-bulked Chromium reference restricted to the panel
genes. OSTA Chapter 25 (Xenium workflow) shows this for this dataset.

::::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Combine marker scores, reference labels and spatial plots to annotate
  clusters.
- Mixed clusters are often segmentation or QC artifacts at tissue interfaces.
- Reference-based label transfer (e.g. SingleR) is an alternative to manual
  annotation.

::::::::::::::::::::::::::::::::::::::::::::::::
