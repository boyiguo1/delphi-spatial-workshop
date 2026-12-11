---
title: '1.1 The Spatial Omics Landscape'
teaching: 10
exercises: 5
---

:::::::::::::::::::::::::::::::::::::: questions

- What does spatial transcriptomics measure?
- How do sequencing-based and imaging-based platforms differ?
- What does each platform's "unit of measurement" mean for analysis?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Place Visium, Visium HD, Xenium and CosMx into the sequencing- vs.
  imaging-based framework.
- Explain the trade-off between gene coverage and spatial resolution.
- Name the observational unit (spot, bin, cell) for each platform.

::::::::::::::::::::::::::::::::::::::::::::::::

## Expression plus location

Single-cell RNA-seq tells us *what* cells express, but tissue dissociation
throws away *where* those cells were. Spatial transcriptomics keeps the
coordinates. Every measurement comes with an (x, y) position in the tissue,
and often a matching histology image (H&E or immunofluorescence).

Platforms fall into two broad families. For a broader survey of the
technologies, see [Moffitt et al. (2022)][moffitt] and the OSTA chapter on
[spatial omics][osta-omics].

### Sequencing-based platforms

mRNA is captured onto a slide covered in **spatially barcoded** capture
locations. The barcodes are sequenced, and each read is assigned back to the
location it came from.

- **10x Genomics Visium**: about 5,000 *spots*, each 55 µm in diameter, with
  centers 100 µm apart. Each spot usually covers several cells. Visium is the
  commercial successor of the Spatial Transcriptomics method of
  [Ståhl et al. (2016)][stahl].
- **10x Genomics Visium HD**: a continuous grid of 2 × 2 µm squares, usually
  analyzed after *binning* to 8 µm or 16 µm squares, or after segmentation
  into cells ([de Oliveira et al., 2025][oliveira]).
- Others: Stereo-seq ([Chen et al., 2022][stereoseq]), Slide-seq and similar.

**Strength:** the whole transcriptome is measured without choosing genes in
advance. **Weakness:** resolution is set by the capture grid, and one spot
(or bin) can mix several cells.

![Visium slide, capture area with about 5,000 barcoded spots, and the structure of a capture oligo (spatial barcode, UMI, poly(dT)). Figure: 10x Genomics, reproduced in OSTA.](fig/Visium.png){alt="Diagram of a 10x Genomics Visium slide: four capture areas, a zoom into one capture area showing about 5,000 barcoded spots, and a capture oligo made of a partial read 1, a spatial barcode, a UMI and a poly(dT) tail."}

### Imaging-based platforms

Individual RNA molecules are detected *in situ* by repeated rounds of probe
hybridization and imaging. Cells are then **segmented** from the images, and
molecules are assigned to cells.

- **10x Genomics Xenium**: targeted panels of hundreds to thousands of genes
  ([Janesick et al., 2023][janesick]).
- **Bruker CosMx SMI**: targeted panels of about 1,000 or 6,000 genes. Bruker
  now also offers a [whole-transcriptome panel][cosmx] of more than 19,000
  genes, which blurs the line between the two families.
- Others: MERFISH/MERSCOPE ([Chen et al., 2015][merfish]), seqFISH and
  similar.

**Strength:** subcellular resolution; the data are single *cells* (and
single molecules). **Weakness:** only the genes on the panel are measured,
and errors in cell segmentation propagate into every downstream step.

![Xenium in situ workflow: sample preparation, probe hybridization and amplification, then repeated cycles of fluorescent probing and imaging that decode each molecule's gene. Figure: 10x Genomics.](https://cdn.10xgenomics.com/image/upload/q_auto/f_auto/v1717125490/software-support/Xenium-onboard-analysis/InSitu_workflow_combined.png){alt="Diagram of the 10x Genomics Xenium in situ workflow: sample preparation of tissue sections, probe hybridization and rolling circle amplification (Xenium v1 or Xenium Prime assay), then cycles of fluorescent probe hybridization, imaging and probe removal on the Xenium Analyzer, decoding over cycles, and data visualization."}



:::::::::::::::::::::::::::::::::::::::::: callout

## The observational unit changes everything

| Platform | What one column of the count matrix is |
|---|---|
| Visium | a **spot** (about 1 to 10 cells) |
| Visium HD | a **bin** (8 or 16 µm square) or a segmented cell |
| Xenium, CosMx | a **segmented cell** |

Many analysis choices follow from this, for example whether you need
*deconvolution* (Module 2) or *cell-type annotation and neighborhoods*
(Module 3).

::::::::::::::::::::::::::::::::::::::::::::::::::

Spatial *multi-omics* is growing quickly too: spatial proteomics (IMC, CODEX),
chromatin accessibility, and metabolites by mass spectrometry imaging. The
data structures you learn today carry over, but this workshop focuses on
transcriptomics.

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Pick a platform (5 min, discuss in pairs)

For each study, which family would you choose (sequencing or imaging), and why?

1. Discover which genes vary along cortical layers in a postmortem human brain
   region with no prior gene list.
2. Measure how often CD8 T cells sit within 20 µm of tumor cells in 40 FFPE
   biopsies.
3. Map an unknown cell state that you first found in scRNA-seq, using a panel
   built from your scRNA-seq markers.

:::::::::::::::: solution

1. **Sequencing-based** (e.g. Visium). There is no gene list, and layers are
   large structures, so 55 µm spots are fine.
2. **Imaging-based** (e.g. Xenium or CosMx). A 20 µm distance needs
   single-cell resolution, and the cell types can be defined with a targeted
   panel. Both work on FFPE.
3. **Imaging-based** with a custom panel. You already know the markers, and
   single-cell resolution lets you localize individual cells in that state.
   Visium HD is an alternative if you need the whole transcriptome.

There is often no single right answer. Budget, tissue type (FFPE vs. fresh
frozen) and panel availability matter too.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Sequencing-based platforms measure the whole transcriptome on a fixed grid of
  spots or bins; imaging-based platforms measure a targeted panel in segmented
  cells.
- The observational unit (spot, bin or cell) determines which analyses you need.
- Resolution, gene coverage and tissue preservation are the main trade-offs.

::::::::::::::::::::::::::::::::::::::::::::::::

[moffitt]: https://doi.org/10.1038/s41576-022-00515-3
[osta-omics]: https://www.bioconductor.org/books/release/OSTA/pages/bkg-spatial-omics.html
[stahl]: https://doi.org/10.1126/science.aaf2403
[oliveira]: https://doi.org/10.1038/s41588-025-02193-3
[stereoseq]: https://doi.org/10.1016/j.cell.2022.04.003
[janesick]: https://doi.org/10.1038/s41467-023-43458-x
[cosmx]: https://www.brukerspatialbiology.com/
[merfish]: https://doi.org/10.1126/science.aaa6090
