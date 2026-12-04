---
title: '2.5 Spatially Variable Genes'
teaching: 8
exercises: 7
---

:::::::::::::::::::::::::::::::::::::: questions

- Which genes vary across space, and how is that different from HVGs?
- When should I test for SVGs with or without domain labels?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Explain the difference between HVGs, cluster markers (DEGs) and spatially
  variable genes (SVGs).
- Run a label-free SVG test (`nnSVG`) and a domain-based test (`DESpace`).
- Compare the top genes from each approach.

::::::::::::::::::::::::::::::::::::::::::::::::

## Setup

```r
library(SpatialExperiment)
library(ggspavis)
library(ggplot2)
library(patchwork)
library(scrapper)
library(nnSVG)
library(DESpace)

set.seed(123)
ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m2_dlpfc_cl.rds"))  # with BayesSpace domains
```

## Three ways to rank genes

| Approach | Question | Uses coordinates? | Needs labels? |
|---|---|---|---|
| **HVGs** | Which genes vary more than expected by chance? | No | No |
| **DEGs / markers** | Which genes differ between clusters? | No | Yes |
| **SVGs** | Which genes have spatially structured expression? | **Yes** | `nnSVG`: no; `DESpace`: yes (domains) |

## `nnSVG`: label-free SVGs

[`nnSVG`][nnsvg] fits a Gaussian process for each gene and tests whether a
spatial covariance term improves the fit. It is accurate but slow on large
datasets. Here we **subsample 100 spots** and filter genes strictly, so it
runs in seconds. Skip both shortcuts in a real analysis.

```r
sub <- spe[, sample(ncol(spe), 100)]
sub <- filter_genes(sub,
    filter_genes_ncounts = 10,   # at least 10 counts in
    filter_genes_pcspots = 3)    # at least 3% of spots
sub <- normalizeRnaCounts.se(sub)

set.seed(123)
sub <- nnSVG(sub)

res_nnSVG <- rowData(sub)
table(res_nnSVG$padj <= 0.05)
head(res_nnSVG[order(res_nnSVG$rank), c("gene_name", "LR_stat", "prop_sv", "padj")])
```

## `DESpace`: SVGs using spatial domains

[`DESpace`][despace] uses the spatial domains as a summary of space. It tests
whether a gene's expression changes **across domains**. It is fast and works
on all spots.

```r
res <- svg_test(spe, cluster_col = "BayesSpace")
res_DESpace <- res$gene_results
head(res_DESpace)
table(res_DESpace$FDR <= 0.05)
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Plot the top SVGs (7 min)

1. Take the top 3 genes from `nnSVG` (by `rank`) and the top 3 from
   `DESpace` (first rows of `res_DESpace`). `DESpace` reports Ensembl
   IDs in `gene_id`, so convert them to symbols.
2. Plot each gene's `logcounts` in space with `plotCoords()`.
3. Do both methods find layer-like patterns? Is any gene a known DLPFC
   marker (e.g. *MOBP*, *SNAP25*)?

:::::::::::::::: solution

```r
top_nn <- res_nnSVG$gene_name[order(res_nnSVG$rank)][1:3]

idx <- match(res_DESpace$gene_id[1:3], rowData(spe)$gene_id)
top_ds <- rowData(spe)$gene_name[idx]

gs <- c(top_nn, top_ds)
lapply(gs, \(g) plotCoords(spe, annotate = g, feature_names = "gene_name",
    assay_name = "logcounts", point_size = 1/3) + ggtitle(g)) |>
    wrap_plots(nrow = 2) &
    scale_color_gradientn(colors = pals::parula())
```

Both methods return genes with clear laminar or white-matter patterns.
`DESpace` finds genes that change *between* the BayesSpace domains, so it
inherits any errors in those domains. `nnSVG` needs no labels and can find
gradients *within* a domain, but it scales poorly (hence the subsampling
here).

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- HVGs ignore space; SVGs explicitly test for spatial structure.
- `nnSVG` is label-free (Gaussian process) but slow; `DESpace` is fast but
  depends on the domain labels you give it.
- Always look at the top genes in space.

::::::::::::::::::::::::::::::::::::::::::::::::

[nnsvg]: https://bioconductor.org/packages/nnSVG
[despace]: https://bioconductor.org/packages/DESpace
