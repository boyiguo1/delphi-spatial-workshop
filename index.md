---
site: sandpaper::sandpaper_site
---

Spatial transcriptomics measures gene expression **and** where in a tissue
that expression happens. This one-day, hands-on workshop teaches you to
analyze spatial transcriptomics data in R with Bioconductor, following the
open book [*Orchestrating Spatial Transcriptomics Analysis with
Bioconductor*][osta] (OSTA, v1.2.2, Bioconductor 3.23).

The day is organized into three modules, shown in the concept map below. Each module is a short lecture
followed by several hands-on episodes that you work through **in pairs**.

| Module | Topic | Platforms and data |
|---|---|---|
| **1. Foundations** | Spatial omics landscape, experimental design, the `SpatialExperiment` class, importing data | Visium DLPFC, Xenium breast |
| **2. Sequencing-based platforms** | Quality control, normalization, spatial domains, spatially variable genes, deconvolution, Visium HD (demo) | Visium DLPFC, Visium breast, Visium HD colon |
| **3. Imaging-based platforms** | Segmentation, cell-level QC, clustering and annotation, neighborhoods, colocalization | Xenium breast |



## Workshop concept map

This map connects the workshop's two platform workflows. The colored
branches distinguish the sequencing-based and imaging-based analyses; both
depend on sound study design and sample-level replication.

```mermaid
flowchart TB
    D["Study design<br/>Biological question · tissue · replication<br/>Experimental unit vs. observational unit"]
    S["Shared data foundation<br/>SpatialExperiment: counts, annotations,<br/>coordinates and images"]
    P{"Platform and<br/>measurement unit"}
    D --> S --> P

    subgraph SEQ["Sequencing-based • Visium and Visium HD"]
      direction TB
      V1["Spots, bins or segmented cells<br/>Whole-transcriptome measurements"]
      V2["Quality control<br/>Global metrics + local outliers"]
      V3["Normalize → HVGs / SVGs (nnSVG) → PCA"]
      V4["Spatial domains<br/>BayesSpace / Banksy · markers · DESpace"]
      V5["Deconvolution<br/>Reference profiles → cell-type proportions"]
      V1 --> V2 --> V3 --> V4
      V4 --> V5
    end

    subgraph IMG["Imaging-based • Xenium and CosMx"]
      direction TB
      I1["Molecules → segmented cells<br/>Targeted gene panels"]
      I2["Cell quality control<br/>Counts per area · negative controls"]
      I3["Normalize → PCA → clustering<br/>Leiden / Banksy"]
      I4["Cell-type annotation<br/>Markers · reference labels · location"]
      I5["Neighborhoods<br/>kNN or fixed radius → spatial contexts"]
      I6["Colocalization<br/>Shared neighborhoods · tissue interfaces"]
      I1 --> I2 --> I3 --> I4 --> I5 --> I6
    end

    P --> V1
    P --> I1

    G["Guiding principles<br/>Inspect tissue and plot results in space<br/>Check segmentation, references and neighborhood scale<br/>Use independent samples or patients for condition-level inference"]
    V5 --> G
    I6 --> G

    classDef foundation fill:#e8e4fa,stroke:#6552a3,color:#201a38,stroke-width:2px
    classDef decision fill:#fff0c7,stroke:#a77513,color:#392900,stroke-width:2px
    classDef seq fill:#dceefa,stroke:#337da8,color:#102c3d
    classDef imaging fill:#e0f3e7,stroke:#39835a,color:#153523
    classDef principle fill:#f9dfe3,stroke:#a94959,color:#3b1720,stroke-width:2px
    class D,S foundation
    class P decision
    class V1,V2,V3,V4,V5 seq
    class I1,I2,I3,I4,I5,I6 imaging
    class G principle
```


By the end of the workshop, you will be able to:

- Describe how sequencing-based and imaging-based spatial platforms differ, and
  what that means for analysis.
- Store, explore and plot spatial data with `SpatialExperiment`.
- Perform spatially-aware quality control on spots and cells.
- Identify spatial domains, spatially variable genes and cell-type mixtures.
- Quantify cell neighborhoods and colocalization of cell types.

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
