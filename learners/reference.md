---
title: 'Reference'
---

## Main resource

Crowell H.L., Robinson M.D., Hicks S.C., Weber L.M. *Orchestrating Spatial
Transcriptomics Analysis with Bioconductor* (OSTA), v1.2.2, Bioconductor 3.23.
<https://www.bioconductor.org/books/release/OSTA/>

## Further reading

| Topic (episode) | Reading |
|---|---|
| Spatial domain detection (2.4) | Panwar P., Chen C., Ding S., *et al.*, Hicks S.C., Ghazanfar S. Principles and assumptions underlying domain detection in spatial transcriptomics. *Nat Genet* (2026). <https://doi.org/10.1038/s41588-026-02812-7> |
| Cell-type deconvolution (2.5) | OSTA chapter: *Deconvolution*. <https://www.bioconductor.org/books/release/OSTA/pages/seq-deconvolution.html> |
| Cell-type deconvolution (2.5), benchmark | Li H., Zhou J., Li Z., *et al.* A comprehensive benchmarking with practical guidelines for cellular deconvolution of spatial transcriptomics. *Nat Commun* 14, 1548 (2023). <https://doi.org/10.1038/s41467-023-37168-7> |
| Cell-type deconvolution (2.5), benchmark | Sang-aram C., Browaeys R., Seurinck R., Saeys Y. Spotless, a reproducible pipeline for benchmarking cell type deconvolution in spatial transcriptomics. *eLife* 12, RP88431 (2024). <https://doi.org/10.7554/eLife.88431> |
| Cell-type deconvolution (2.5), review | Gaspard-Boulinc L.C., Gortana L., Walter T., Barillot E., Cavalli F.M.G. Cell-type deconvolution methods for spatial transcriptomics. *Nat Rev Genet* 26, 828–846 (2025). <https://doi.org/10.1038/s41576-025-00845-y> |

## Datasets used

| Episode(s) | Dataset | Source |
|---|---|---|
| 1.3, 2.1–2.4 | Visium, human DLPFC (sample 151673) | Maynard et al. 2021, *Nat Neurosci*, <https://doi.org/10.1038/s41593-020-00787-0> |
| 1.4, 3.x, 4.1–4.2 | Xenium, human breast cancer (rep. 1) | Janesick et al. 2023, *Nat Commun*, <https://doi.org/10.1038/s41467-023-43458-x> |
| 2.5 | Visium + Chromium, human breast cancer | Janesick et al. 2023 (as above) |
| 2.6 | Visium HD, human colorectal cancer | de Oliveira et al. 2025, *Nat Genet*, <https://doi.org/10.1038/s41588-025-02193-3> |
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
