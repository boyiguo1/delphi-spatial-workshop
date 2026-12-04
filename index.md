---
site: sandpaper::sandpaper_site
---

Spatial transcriptomics measures gene expression **and** where in a tissue
that expression happens. This one-day, hands-on workshop teaches you to
analyze spatial transcriptomics data in R with Bioconductor, following the
open book [*Orchestrating Spatial Transcriptomics Analysis with
Bioconductor*][osta] (OSTA, v1.2.2, Bioconductor 3.23).

The day is organized into four modules. Each module is a short lecture
followed by several hands-on episodes that you work through **in pairs**.

| Module | Topic | Platforms and data |
|---|---|---|
| **1. Foundations** | Spatial omics landscape, experimental design, the `SpatialExperiment` class, importing data | Visium DLPFC, Xenium breast |
| **2. Sequencing-based platforms** | Quality control, normalization, spatial domains, spatially variable genes, deconvolution, Visium HD (demo) | Visium DLPFC, Visium breast, Visium HD colon |
| **3. Imaging-based platforms** | Segmentation, cell-level QC, clustering and annotation, neighborhoods, colocalization | Xenium breast |
| **4. Spatial statistics & multi-sample analysis** | Spatial autocorrelation, point patterns, differential spatial patterns, differential colocalization | Xenium breast, Stereo-seq axolotl, IMC pancreas |

By the end of the workshop, you will be able to:

- Describe how sequencing-based and imaging-based spatial platforms differ, and
  what that means for analysis.
- Store, explore and plot spatial data with `SpatialExperiment`.
- Perform spatially-aware quality control on spots and cells.
- Identify spatial domains, spatially variable genes and cell-type mixtures.
- Quantify cell neighborhoods, spatial autocorrelation and point-pattern
  structure.
- Compare spatial patterns across samples and conditions.

:::::::::::::::::::::::::::::::::::::::::: prereq

## Prerequisites

- Working knowledge of R (data frames, functions, installing and loading
  packages, basic `ggplot2`).
- Some familiarity with single-cell RNA-seq analysis (normalization, PCA,
  clustering) is helpful but not required. Your partner can fill gaps.
- A CHPC account and a completed [setup check](learners/setup.md).

::::::::::::::::::::::::::::::::::::::::::::::::::

:::::::::::::::::::::::::::::::::::::::::: callout

## How this workshop runs

- **Pairs.** You work in pairs: one *driver* types, one *navigator* reads
  ahead and spots mistakes. You swap roles at every module.
- **Sticky notes.** Green = "we're done". Red = "we're stuck". The TA and
  instructor walk the room.
- **Checkpoints.** Every episode begins by loading a saved object. If you fall
  behind, run the first code chunk of the next episode and you are caught up.

::::::::::::::::::::::::::::::::::::::::::::::::::

## Acknowledgments

The analysis code, datasets and several figures are adapted from
[OSTA][osta] by Helena L. Crowell, Mark D. Robinson, Stephanie C. Hicks and
Lukas M. Weber, licensed under [CC BY 4.0][ccby]. The lesson layout follows
The Carpentries [Workbench][workbench] and was inspired by the Carpentries
Incubator lesson [Spatial Transcriptomics][incubator-st].

[osta]: https://www.bioconductor.org/books/release/OSTA/
[ccby]: https://creativecommons.org/licenses/by/4.0/
[workbench]: https://carpentries.github.io/workbench/
[incubator-st]: https://carpentries-incubator.github.io/spatial-transcriptomics/
