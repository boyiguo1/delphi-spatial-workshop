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

![The Xenium in situ workflow. Tissue sections are fixed and permeabilized
(fresh frozen) or deparaffinized (FFPE); gene-specific probes hybridize to
RNA and are amplified by rolling circle amplification (Xenium v1 or Xenium
Prime assay). On the Xenium Analyzer, fluorescent probes are hybridized,
imaged and removed over many cycles, and each molecule's color sequence
across cycles is decoded into a gene. Figure: [10x Genomics][xenium-workflow].](https://cdn.10xgenomics.com/image/upload/q_auto/f_auto/v1717125490/software-support/Xenium-onboard-analysis/InSitu_workflow_combined.png){width="700px"
alt="Diagram of the 10x Genomics Xenium in situ workflow in two rows. Top row:
sample preparation of fresh frozen or FFPE tissue sections on a slide, then
two alternative assays. Xenium v1: probe hybridization, ligation and primer
hybridization, rolling circle amplification product. Xenium Prime: priming
oligo hybridization, probe hybridization, ligation and amplification,
rolling circle amplification product. Bottom row: optional antibody
staining, the Xenium Analyzer, a cycle of fluorescent probes, probe
hybridization, automated slide imaging and probe removal, a color code
read over cycles 1 to N, and data visualization on a screen."}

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

## Further reading

- **Benchmark:** [Martínez-de-Morentin et al. (2026)][seg-bench], *Nature
  Methods*. Compares 11 image-based, transcript-based and multimodal
  segmentation methods on 15 datasets from 5 technologies and 12 human and
  mouse tissues. No method is best everywhere: performance varies by dataset,
  technology and metric, with trade-offs between capturing every transcript
  and keeping each cell's expression pure. The choice of segmentation changes
  downstream results such as cell-type specificity, transcript contamination
  and ligand-receptor inference. A Nextflow pipeline lets you run the same
  evaluation on your own data.
- **Perspective:** [Chen et al. (2026)][ist-bias], *bioRxiv* (preprint, not
  yet peer reviewed). Sorts the technical biases of imaging spatial
  transcriptomics into experimental sources (such as sample preservation and
  which part of the tissue is sampled) and computational sources (such as
  z-stack registration and stitching fields of view). Shows with public
  datasets how these biases can add up, and proposes a count model that
  describes them together.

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
[xenium-workflow]: https://cdn.10xgenomics.com/image/upload/q_auto/f_auto/v1717125490/software-support/Xenium-onboard-analysis/InSitu_workflow_combined.png
[seg-bench]: https://doi.org/10.1038/s41592-026-03272-x
[ist-bias]: https://doi.org/10.64898/2026.10.16.759529
