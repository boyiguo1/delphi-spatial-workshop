---
title: 'Reference'
---

## Main resource

Crowell H.L., Robinson M.D., Hicks S.C., Weber L.M. *Orchestrating Spatial
Transcriptomics Analysis with Bioconductor* (OSTA), v1.2.2, Bioconductor 3.23.
<https://www.bioconductor.org/books/release/OSTA/>

## Datasets used

| Episode(s) | Dataset | Source |
|---|---|---|
| 1.3, 2.1–2.5 | Visium, human DLPFC (sample 151673) | Maynard et al. 2021, *Nat Neurosci*, <https://doi.org/10.1038/s41593-020-00787-0> |
| 1.4, 3.x, 4.1–4.2 | Xenium, human breast cancer (rep. 1) | Janesick et al. 2023, *Nat Commun*, <https://doi.org/10.1038/s41467-023-43458-x> |
| 2.6 | Visium + Chromium, human breast cancer | Janesick et al. 2023 (as above) |
| 2.7 | Visium HD, human colorectal cancer | de Oliveira et al. 2025, *Nat Genet*, <https://doi.org/10.1038/s41588-025-02193-3> |
| 4.3 | Stereo-seq, axolotl brain regeneration | Wei et al. 2022, *Science*, <https://doi.org/10.1126/science.abp9444> |
| 4.4 | IMC, human pancreas (type 1 diabetes) | Damond et al. 2019, *Cell Metab*, <https://doi.org/10.1016/j.cmet.2018.11.014> |

## Glossary

Spot
:   A Visium capture location, 55 µm in diameter with centers 100 µm apart.
    It usually contains several cells.

Bin
:   A square aggregate of Visium HD's 2 µm capture squares (e.g. 8 µm or
    16 µm).

Observational unit
:   The entity a measurement is taken on (spot, bin or cell). It is not the
    replicate for comparisons between conditions.

Experimental unit
:   The smallest entity independently assigned to a condition (usually a
    donor, animal or tissue block). It sets the sample size *N*.

Pseudo-replication
:   Treating observational units (spots, cells) or serial sections as
    independent replicates, which inflates significance.

`SpatialExperiment`
:   The Bioconductor class for spatial data: a `SingleCellExperiment` plus
    `spatialCoords` and `imgData`.

Segmentation
:   Delineating cell or nucleus boundaries in images, then assigning
    molecules to cells.

Spatial bleeding
:   Transcripts from one cell wrongly assigned to a neighbor because of
    imperfect segmentation, including overlap along *z*.

Local outlier
:   A spot or cell whose QC metric is extreme relative to its spatial
    neighbors (e.g. from `SpotSweeper`).

Spatial domain
:   A contiguous tissue region with a shared expression profile, found by
    spatially-aware clustering.

Spatially variable gene (SVG)
:   A gene whose expression shows spatial structure beyond what is expected
    by chance.

Deconvolution
:   Estimating the cell-type proportions within a spot from a single-cell
    reference.

Banksy
:   A clustering method that augments each cell's expression with its
    neighbors'. `lambda` sets the balance between cell type and domain.

Spatial context (cellular neighborhood)
:   A group of cells with similar cell-type composition in their
    surroundings.

Moran's *I*
:   A measure of spatial autocorrelation. It is high when similar values sit
    near each other.

LISA
:   Local indicator of spatial association; a per-location version of a
    global statistic, such as local Moran's *I*.

Complete spatial randomness (CSR)
:   The null model for point patterns: points placed independently and
    uniformly.

Ripley's *K* / *G* function
:   *K*: the expected number of points within distance *r* (scaled by
    intensity). *G*: the distribution of nearest-neighbor distances.

Differential spatial pattern (DSP)
:   A change in a gene's spatial distribution between conditions.
