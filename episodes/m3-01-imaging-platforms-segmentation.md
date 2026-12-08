---
title: '3.1 Imaging-based Platforms and Segmentation'
teaching: 12
exercises: 3
---

:::::::::::::::::::::::::::::::::::::: questions

- How do imaging-based platforms turn molecules into a cell-by-gene matrix?
- What goes wrong with cell segmentation, and why does it matter downstream?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Describe how Xenium segments cells.
- Explain "spatial bleeding" and how it biases cell types and differential
  expression.
- List the main consequences of a targeted gene panel.

::::::::::::::::::::::::::::::::::::::::::::::::

Module 2 worked with spots and bins, where the measurement unit is fixed by
the slide. In this module, the unit is a **cell**, and cells are not given
by the instrument. They are inferred from images. Before we analyze Xenium
data, it helps to understand how that inference works, because its errors
carry into every result in this module: QC, clusters, annotations and
neighborhoods.

## From molecules to cells

Imaging-based platforms detect individual RNA molecules *in situ*. To get a
cell-by-gene matrix, the instrument must decide **which cell each molecule
belongs to**. This is cell segmentation.

On **10x Genomics Xenium**, nuclei are first segmented from a DAPI stain.
Nuclei are the easiest structures to see, but most of a cell's RNA is in the
cytoplasm, outside the nucleus. The hard part is finding where each cell
ends. Each cell boundary is then taken from one of these sources, in order of
priority:

1. **Boundary stain**: cell-surface antibodies (e.g. E-cadherin, CD45).
2. **Interior stain**: nuclear expansion to the edge of an 18S rRNA interior
   stain.
3. **Nuclear expansion**: a fixed distance (5 µm since v2.0; 15 µm
   before), or until it meets another cell.

The OSTA chapter on [segmentation][osta-seg] describes these steps and the
alternatives in more detail.

![Stains and multi-model cell segmentation on Xenium. Figure: 10x Genomics, reproduced in OSTA.](fig/img-seg_Xenium.jpeg){alt="Left: three stain types (nuclear in blue, interior in yellow, boundary in magenta). Right: three segmentation approaches. A boundary stain outlines cells directly, including anucleate and multinucleate cells. Interior stain plus expansion grows from the nucleus to the edge of the interior stain. Nuclear expansion grows each nucleus by 5 micrometres or until another cell boundary is reached."}

The order reflects how much direct evidence each source gives. A boundary
stain shows the membrane itself. An interior stain shows where the cytoplasm
is. Nuclear expansion is a guess based on distance alone. In practice one
dataset mixes all three, depending on how well each cell's stains worked.

You are not limited to the vendor's segmentation. Other tools re-segment from images or transcripts, e.g. Cellpose (image;
[Stringer et al., 2021][cellpose]), Baysor (transcripts, optionally with an
image prior; [Petukhov et al., 2022][baysor]) and Proseg (transcripts;
[Jones et al., 2025][proseg]).

## Spatial bleeding

Segmentation is never perfect. Molecules from one cell get assigned to its
neighbor, especially at cell edges and above or below in *z*, because a
section is a slice through 3D tissue.

Bleeding is not random noise. It follows the tissue's layout: a cell picks up
RNA from whatever cell types surround it. This makes it easy to mistake for
biology, because biology also follows the tissue's layout. Consequences:

- **"Impossible" co-expression**: e.g. T-cell markers in tumor cells next to
  T cells.
- **Biased differential expression**: a gene "up-regulated" in fibroblasts
  near tumor may simply be tumor RNA that bled into them.
- Even perfect 2D segmentation would not remove overlap along *z*.

Post-hoc correction methods exist, e.g. cellAdmix
([Mitchel et al., 2026][celladmix]), SPLIT ([Bilous et al., 2025][split]) and
FastReseg ([Wu et al., 2024][fastreseg]). The main lesson is still to
**interpret neighbor-driven signals carefully**.

## Targeted panels

The second big difference from Visium is that only a chosen set of genes is
measured. The panel is designed before the experiment, often for a specific
tissue or question, and that choice shapes the analysis.

- You measure only the panel's genes (hundreds to a few thousand). Normalize
  with care, because a few highly expressed panel genes can dominate library
  size, and library size can reflect cell type
  ([Atta et al., 2024][atta]; [Bhuva et al., 2024][bhuva]).
- Standard HVG selection matters less, because every gene was chosen to be
  informative. OSTA runs PCA on all panel genes (see
  [intermediate processing][osta-imgproc]).
- Annotation depends on whether the panel contains markers for each cell type
  you care about.

:::::::::::::::::::::::::::::::::::::::::: callout

## Negative controls

Xenium panels include **negative-control probes** (target no gene) and
**unused codewords**. Counts on these estimate background noise per cell. A
cell with control counts is a candidate for removal, as we will do next.

::::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Think-pair-share (3 min)

In a Xenium breast tumor, you find a cluster of "macrophages" that also
express the epithelial marker *EPCAM* at low levels. List two explanations,
and one way to tell them apart.

:::::::::::::::: solution

1. **Segmentation bleeding**: macrophages pressed against tumor cells pick
   up tumor transcripts.
2. **Biology**: macrophages that have phagocytosed epithelial material, or a
   doublet-like hybrid state.

To tell them apart, check whether *EPCAM* signal in these cells rises with
**proximity to tumor cells** (neighborhood analysis, episode 3.5). Look at
the **molecule positions** inside the cell polygons (edge vs. center). Or
compare with a scRNA-seq reference, where dissociated cells cannot bleed.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

## Putting it together

Imaging-based platforms detect individual molecules and then assign them to
cells by segmenting the images, starting from nuclei and expanding outwards
using membrane stains, interior stains or a fixed distance. Every
segmentation is imperfect. Molecules from neighboring cells bleed into each
other, in the plane and along *z*. Bleeding produces co-expression that
looks biological and can bias differential expression between cells in
different neighborhoods. Combined with a targeted panel, this means the
analysis steps you know from scRNA-seq still apply, but each needs a little
extra care. The next episodes go through them in turn.

::::::::::::::::::::::::::::::::::::: keypoints

- Imaging-based data are only as good as their cell segmentation.
- Bleeding between neighboring cells can create spurious co-expression and
  biased differential expression.
- Targeted panels change normalization, feature selection and annotation.

::::::::::::::::::::::::::::::::::::::::::::::::

[osta-seg]: https://www.bioconductor.org/books/release/OSTA/pages/img-segmentation.html
[cellpose]: https://doi.org/10.1038/s41592-020-01018-x
[baysor]: https://doi.org/10.1038/s41587-021-01044-w
[proseg]: https://doi.org/10.1038/s41592-025-02697-0
[celladmix]: https://doi.org/10.1038/s41588-025-02497-4
[split]: https://doi.org/10.1101/2025.04.23.649965
[fastreseg]: https://doi.org/10.1101/2024.12.05.627051
[atta]: https://doi.org/10.1186/s13059-024-03303-w
[bhuva]: https://doi.org/10.1186/s13059-024-03241-7
[osta-imgproc]: https://www.bioconductor.org/books/release/OSTA/pages/img-intermediate-processing.html
