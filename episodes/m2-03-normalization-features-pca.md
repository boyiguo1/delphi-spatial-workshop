---
title: '2.3 Normalization, Feature Selection and PCA'
teaching: 8
exercises: 5
---

:::::::::::::::::::::::::::::::::::::: questions

- How do I make spots with different library sizes comparable?
- Which genes should go into dimensionality reduction?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Compute log-normalized counts with library size factors.
- Select highly variable genes (HVGs).
- Run PCA and UMAP, and look at PCs in space.

::::::::::::::::::::::::::::::::::::::::::::::::

## Setup: load the post-QC checkpoint

```r
library(SpatialExperiment)
library(ggspavis)
library(ggplot2)
library(patchwork)
library(scrapper)

set.seed(100)
ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m2_dlpfc_qc.rds"))
dim(spe)
```

## Normalization

We use **library size normalization**: divide each spot's counts by a size
factor proportional to its total counts, then take `log2(x + 1)`. This is the
same approach as in scRNA-seq.

```r
spe <- normalizeRnaCounts.se(spe)
summary(sizeFactors(spe))
assayNames(spe)
```

:::::::::::::::::::::::::::::::::::::::::: callout

## Size factors can carry biology

In spatial data, library size is partly biological: denser or more active
regions yield more counts. Library size normalization removes some of that
signal. *Spatially aware* normalization methods exist, such as SpaNorm. In
practice, simple log-normalization is still a strong default for clustering.

::::::::::::::::::::::::::::::::::::::::::::::::::

## Highly variable genes

Mitochondrial genes are often highly variable for technical reasons, so we
remove them first. Then we keep the top 10% of genes by biological variance.

```r
mt <- grepl("^MT-", rowData(spe)$gene_name, ignore.case = TRUE)
spe <- spe[!mt, ]

spe <- chooseRnaHvgs.se(spe,
    top = ceiling(0.1 * nrow(spe)),
    more.var.args = list(use.min.width = TRUE))

rd <- rowData(spe)
plot(rd$means, rd$variances,
    xlab = "mean (log-expr)", ylab = "variance (log-expr)")
o <- order(rd$means)
lines(rd$means[o], rd$fitted[o], col = "dodgerblue")

sel <- rownames(spe)[rd$hvg]
length(sel)
```

## PCA and UMAP

```r
spe <- runPca.se(spe, features = sel, number = 50)
colnames(reducedDim(spe, "PCA")) <- paste0("PC", seq_len(50))
spe <- runUmap.se(spe, reddim.type = "PCA")
reducedDimNames(spe)
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Principal components in space (5 min)

Copy PC1 and PC2 into `colData` and plot them with `plotCoords()`. Does
either PC look like the cortical layers?

:::::::::::::::: solution

```r
pcs <- reducedDim(spe, "PCA")
spe$PC1 <- pcs[, "PC1"]
spe$PC2 <- pcs[, "PC2"]

(plotCoords(spe, annotate = "PC1") | plotCoords(spe, annotate = "PC2")) &
    scale_color_gradientn(colors = pals::jet())
```

The top PCs show smooth, layered gradients across the cortex, typically with
white matter vs. gray matter on PC1. Even though PCA knows nothing about
coordinates, the main axes of expression variation are spatially organized
in this tissue. This is what makes spatial domain detection (next episode)
work.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Log-library size normalization is a robust default, but library size can
  carry spatial biology.
- Remove mitochondrial genes, select HVGs, then run PCA (and UMAP for
  visualization).
- Plotting PCs in space is a quick check that the signal is spatially
  structured.

::::::::::::::::::::::::::::::::::::::::::::::::
