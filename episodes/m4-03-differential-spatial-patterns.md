---
title: '4.3 Differential Spatial Patterns Across Samples'
teaching: 10
exercises: 10
---

:::::::::::::::::::::::::::::::::::::: questions

- How do I test whether a gene's spatial pattern changes between conditions?
- How do I avoid pseudo-replication with spatial data?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Set up a multi-sample, multi-condition spatial analysis.
- Run `DESpace`'s differential spatial pattern (DSP) test, globally and per
  domain.
- Explain why the test uses samples, not spots, as replicates.

::::::::::::::::::::::::::::::::::::::::::::::::

## The question

Within one sample, an SVG has a spatial pattern. Across conditions, we ask:
**does the spatial pattern change?** For example, is a gene enriched in one
tissue domain only after injury?

`DESpace`'s `dsp_test()` handles this by pseudo-bulking counts per
**sample × domain** and fitting an `edgeR` model with a condition × domain
interaction. The **samples** are the replicates, not the spots. This is
exactly the design principle from episode 1.2.

## Data

Stereo-seq sections of the regenerating axolotl brain at 2, 10 and 20 days
post injury (DPI), two sections per stage, with Banksy domains computed jointly
across samples ([Wei et al., 2022][wei]).

:::::::::::::::::::::::::::::::::::::::::: caution

## A teaching dataset, not a perfect design

The "samples" here are **serial sections**. Episode 1.2 called these
technical replicates. The workflow is exactly what you would run with one
section per animal; just keep in mind that real studies need independent
animals or donors per condition.

::::::::::::::::::::::::::::::::::::::::::::::::::

```r
library(SpatialExperiment)
library(ggspavis)
library(ggplot2)
library(patchwork)
library(DESpace)
library(edgeR)

ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m4_wei22.rds"))
spe
table(spe$sample_id, spe$condition)
```

```r
plotCoords(spe, annotate = "Banksy_smooth", in_tissue = NULL,
    x_coord = "sdimx", y_coord = "sdimy", y_reverse = FALSE,
    sample_id = "sample_id") +
    theme(legend.key.size = unit(0, "lines")) +
    scale_color_manual(values = unname(pals::trubetskoy()))
```

## Global DSP test

Does a gene's pattern across **all** domains change with condition?

```r
dsp <- dsp_test(spe,
    sample_col = "sample_id",
    condition_col = "condition",
    cluster_col = "Banksy_smooth",
    verbose = TRUE)

dsp_global <- dsp$gene_results
head(dsp_global, 3)
table(dsp_global$FDR <= 0.05)
```

## Domain-specific DSP test

Which genes change their **enrichment in one particular domain**?

```r
dsp_clu <- individual_dsp(spe,
    sample_col = "sample_id",
    condition_col = "condition",
    cluster_col = "Banksy_smooth")

names(dsp_clu)
head(dsp_clu$`2`, 3)
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Plot a DSP gene (10 min)

1. Take the top gene for domain 2 (`dsp_clu$`2`$gene_id[1]`).
2. Plot its expression in each sample with `DESpace::FeaturePlot()`,
   highlighting domain 2. This code loops over samples:

```r
top_dsp <- dsp_clu$`2`$gene_id[1]
ids <- levels(factor(spe$sample_id))
lapply(ids, \(s) {
    p <- FeaturePlot(spe[, spe$sample_id == s],
        feature = top_dsp, platform = "Stereo-seq",
        coordinates = c("sdimx", "sdimy"),
        cluster_col = "Banksy_smooth", cluster = "2",
        diverging = TRUE, low = "gray95", high = "blue")
    free(p[[1]] + ggtitle(s))
}) |> wrap_plots(ncol = 3)
```

3. Does the gene's enrichment in domain 2 rise or fall with days post injury?
4. How many **samples** went into the test? How does that compare with the
   number of **spots**?

:::::::::::::::: solution

Read the trend directly from the per-sample panels, or from a log-CPM plot
of the pseudo-bulk values:

```r
log_cpm <- edgeR::cpm(dsp$estimated_y, log = TRUE)
nms <- colnames(log_cpm)
dat <- data.frame(log_cpm = log_cpm[top_dsp, ],
    domain = sub(".*_", "", nms),
    day = as.numeric(sub("([0-9]+)DPI.*", "\\1", nms)))
ggplot(dat, aes(factor(day), log_cpm, col = domain == "2")) +
    geom_jitter(width = 0.1, size = 2) +
    labs(x = "days post injury", col = "domain 2")

length(unique(spe$sample_id)); ncol(spe)
```

In OSTA, the difference between domain 2 and the other domains is largest at
**2 DPI** and shrinks at later time points.

The test uses only 6 samples (3 stages × 2 sections), even though there are
many thousands of spots. Power comes from **replication at the sample level**.
More spots per sample sharpen each pseudo-bulk estimate but do not replace
extra samples, and here the samples are sections, not independent animals.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Differential spatial pattern tests ask whether a gene's spatial
  distribution changes across conditions.
- `DESpace` pseudo-bulks per sample × domain and fits an `edgeR` model, so
  samples are the replicates.
- Global tests find any pattern change; domain-specific tests find where it
  happens.

::::::::::::::::::::::::::::::::::::::::::::::::

[wei]: https://doi.org/10.1126/science.abp9444
