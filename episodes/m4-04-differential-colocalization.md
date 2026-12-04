---
title: '4.4 Differential Colocalization'
teaching: 8
exercises: 7
---

:::::::::::::::::::::::::::::::::::::: questions

- Do two cell types sit closer together in disease than in health?
- How do I test colocalization across many images and patients?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Compute pairwise colocalization per image with `spicyR`.
- Test for colocalization differences between conditions.
- Interpret a colocalization heatmap and boxplot.

::::::::::::::::::::::::::::::::::::::::::::::::

## From one image to a cohort

Episodes 3.6 and 4.2 measured colocalization within **one** sample. With a
cohort, we want to know whether colocalization **differs between
conditions**. As in 4.3, the inference must respect the hierarchy:
cells are nested in images, and images are nested in patients.

[`spicyR`][spicyr] computes a *K*-function-based colocalization statistic
for every pair of cell types in every image. It then tests for condition
differences with (mixed) linear models, weighting images by their
reliability.

## Data

Imaging mass cytometry (IMC) of human pancreas from donors who are
non-diabetic, at type 1 diabetes onset, or with long-duration disease
([Damond et al., 2019][damond]). Six patients, many images each.

```r
library(SpatialExperiment)
library(spicyR)
library(ggplot2)

ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m4_damond.rds"))
spe

stages <- c("Non-diabetic", "Onset", "Long-duration")
spe$patient_stage <- factor(spe$patient_stage, stages)
spe$cell_type <- factor(spe$cell_type)
table(spe$patient_id, spe$patient_stage)
length(unique(spe$image_name))
```

## Test

To save time, we drop a few abundant cell types.

```r
ids <- setdiff(levels(spe$cell_type),
    c("endothelial", "alpha", "acinar", "ductal", "unknown"))
.spe <- spe[, spe$cell_type %in% ids]

res <- spicy(
    cells = .spe,
    condition = "patient_stage",
    imageID = "image_name",
    cellType = "cell_type",
    window = "square",
    cores = 4)

head(topPairs(res))
signifPlot(res)
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Cytotoxic T cells and beta cells (7 min)

Type 1 diabetes is an autoimmune attack on insulin-producing **beta cells**.

1. Is the pair `Tc` (cytotoxic T cells) → `beta` among the top pairs?
2. Draw its per-image values by stage with `spicyBoxPlot()`.
3. In which stage are Tc cells most colocalized with beta cells? Does that
   make biological sense?

:::::::::::::::: solution

```r
topPairs(res, n = 10)
spicyBoxPlot(res, from = "Tc", to = "beta") + ylim(c(-50, 50))
```

Tc and beta cells are significantly more colocalized at **onset**, when the
autoimmune attack on islets is active. In OSTA's example images, Tc cells
even infiltrate islets at onset. In non-diabetic tissue, the two types are
dispersed. The boxplot shows image-level values. The test accounts for
images being nested in patients, so a handful of patients, not thousands of
cells, set the strength of the evidence.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

:::::::::::::::::::::::::::::::::::::::::: callout

## Functional data analysis of spatial curves

`spatialFDA` (episode 4.2) can also test whole *K* or *G* curves between
conditions, using functional additive models (`crossSpatialInference()`).
This shows *at which distances* colocalization changes. See OSTA Chapter 36.

::::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Differential colocalization compares cell-type co-occurrence across
  conditions.
- `spicyR` summarizes each image with a *K*-function statistic and tests
  conditions with patient-aware models.
- Hierarchical designs (cells in images in patients) need sample-level
  inference.

::::::::::::::::::::::::::::::::::::::::::::::::

[spicyr]: https://bioconductor.org/packages/spicyR
[damond]: https://doi.org/10.1016/j.cmet.2018.11.014
