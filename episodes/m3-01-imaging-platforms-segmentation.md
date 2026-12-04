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

## From molecules to cells

Imaging-based platforms detect individual RNA molecules *in situ*. To get a
cell-by-gene matrix, the instrument must decide **which cell each molecule
belongs to**. This is cell segmentation.

On **10x Genomics Xenium**, nuclei are first segmented from a DAPI stain.
Each cell boundary is then taken from one of these sources, in order of
priority:

1. **Boundary stain**: cell-surface antibodies (e.g. E-cadherin, CD45).
2. **Interior stain**: nuclear expansion to the edge of an 18S rRNA interior
   stain.
3. **Nuclear expansion**: a fixed distance (5 µm since v2.0), or until it
   meets another cell.

![Stains and multi-model cell segmentation on Xenium. Figure: 10x Genomics, reproduced in OSTA.](fig/img-seg_Xenium.jpeg){alt="Left: three stain types (nuclear in blue, interior in yellow, boundary in magenta). Right: three segmentation approaches. A boundary stain outlines cells directly, including anucleate and multinucleate cells. Interior stain plus expansion grows from the nucleus to the edge of the interior stain. Nuclear expansion grows each nucleus by 5 micrometres or until another cell boundary is reached."}

Other tools re-segment from images or transcripts, e.g. Cellpose (image),
Baysor (image plus transcripts) and Proseg (transcripts).

## Spatial bleeding

Segmentation is never perfect. Molecules from one cell get assigned to its
neighbor, especially at cell edges and above or below in *z*, because a
section is a slice through 3D tissue. Consequences:

- **"Impossible" co-expression**: e.g. T-cell markers in tumor cells next to
  T cells.
- **Biased differential expression**: a gene "up-regulated" in fibroblasts
  near tumor may simply be tumor RNA that bled into them.
- Even perfect 2D segmentation would not remove overlap along *z*.

Post-hoc correction methods exist (e.g. cellAdmix, SPLIT, FastReseg), but the
main lesson is to **interpret neighbor-driven signals carefully**.

## Targeted panels

- You measure only the panel's genes (hundreds to a few thousand). Normalize
  with care, because a few highly expressed panel genes can dominate library
  size.
- Standard HVG selection matters less, because every gene was chosen to be
  informative. OSTA runs PCA on all panel genes.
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

::::::::::::::::::::::::::::::::::::: keypoints

- Imaging-based data are only as good as their cell segmentation.
- Bleeding between neighboring cells can create spurious co-expression and
  biased differential expression.
- Targeted panels change normalization, feature selection and annotation.

::::::::::::::::::::::::::::::::::::::::::::::::
