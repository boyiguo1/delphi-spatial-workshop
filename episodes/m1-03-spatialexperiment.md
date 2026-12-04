---
title: '1.3 The SpatialExperiment Class'
teaching: 10
exercises: 10
---

:::::::::::::::::::::::::::::::::::::: questions

- How is spatial data stored in R/Bioconductor?
- Where do the counts, the spot or cell annotations, the coordinates and the
  image live?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Load a Visium dataset stored as a `SpatialExperiment`.
- Access its assays, `rowData`, `colData`, `spatialCoords` and `imgData`.
- Make a first spatial plot with `ggspavis`.

::::::::::::::::::::::::::::::::::::::::::::::::

## One object for everything

Bioconductor stores spatial transcriptomics data in a
[`SpatialExperiment`][spe] (SPE). If you have used `SingleCellExperiment`,
you already know most of it. SPE adds two slots:

- **`spatialCoords`**: an (x, y) matrix with one row per spot or cell.
- **`imgData`**: the histology images and their scale factors.

![The `SpatialExperiment` class. Figure from OSTA, CC BY 4.0.](fig/SpatialExperiment.png){alt="Diagram of the SpatialExperiment class. It extends SingleCellExperiment, which holds rowData (feature metadata), assays (count matrices with features as rows and observations as columns), reducedDims and colData. SpatialExperiment adds spatial metadata columns in colData, a spatialCoords matrix, and imgData for images."}

Rows are **features** (genes). Columns are **observations**: spots, bins or
cells, depending on the platform.

## Load the data

We use one sample (151673) of the human dorsolateral prefrontal cortex (DLPFC)
Visium dataset ([Maynard et al., 2021][maynard]). Its spots are manually
annotated with the six cortical layers plus white matter.

```r
library(SpatialExperiment)
library(ggspavis)
library(ggplot2)
library(patchwork)

ws_data <- Sys.getenv("WS_DATA")
spe <- readRDS(file.path(ws_data, "m1_dlpfc_raw.rds"))
spe
```

## Explore the slots

```r
# assays: gene x spot matrices
assayNames(spe)
dim(counts(spe))
counts(spe)[1:5, 1:5]

# rowData: one row per gene
head(rowData(spe))

# colData: one row per spot
head(colData(spe))

# spatial coordinates (in full-resolution image pixels)
head(spatialCoords(spe))
spatialCoordsNames(spe)

# images
imgData(spe)
```

:::::::::::::::::::::::::::::::::::::::::: callout

## Useful `colData` columns in this dataset

- `in_tissue`: 1 if the spot overlaps tissue, 0 if it lies on background
  glass.
- `array_row`, `array_col`: the spot's position on the Visium grid.
- `ground_truth`: manually annotated cortical layer.
- `cell_count`: number of nuclei per spot, from image segmentation.

::::::::::::::::::::::::::::::::::::::::::::::::::

## A first spatial plot

`ggspavis` provides `ggplot2`-based plots for SPE objects.
`plotVisium()` draws spots on top of the H&E image. `plotCoords()` draws
the coordinates only.

```r
# keep spots over tissue
spe <- spe[, spe$in_tissue == 1]
dim(spe)

plotVisium(spe, annotate = "ground_truth", pal = "libd_layer_colors") |
    plotCoords(spe, annotate = "ground_truth", pal = "libd_layer_colors")
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Plot a gene (5 min)

Plot the raw counts of the oligodendrocyte marker *MOBP* across the tissue.
Where is it highest?

Hint: `plotCoords()` takes `annotate` (a column of `colData` **or** a gene
name), `feature_names` (which `rowData` column holds gene names) and
`assay_name`.

:::::::::::::::: solution

```r
plotCoords(spe, annotate = "MOBP",
    feature_names = "gene_name", assay_name = "counts")
```

*MOBP* is highest in the white matter (WM), which is mostly myelinating
oligodendrocytes. This matches the `ground_truth` layer annotation.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 2: Cells per spot (5 min)

1. How many cells does a typical spot contain? Use `summary()` and `hist()` on
   `spe$cell_count`.
2. How many spots contain **zero** cells? Why might that be?

:::::::::::::::: solution

```r
summary(spe$cell_count)
hist(spe$cell_count, breaks = 30)
sum(spe$cell_count == 0)
```

Most spots contain only a few cells, with a long right tail. Spots with zero
segmented nuclei can occur where nuclei are sparse (e.g. neuropil-rich layer 1)
or where nucleus segmentation missed cells. These spots still capture RNA from
cell processes passing through them. This is why a "spot" is not a
"cell", and why we use deconvolution in Module 2.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- A `SpatialExperiment` is a `SingleCellExperiment` plus `spatialCoords` and
  `imgData`.
- Columns are spots, bins or cells; `colData` holds their annotations.
- `ggspavis::plotVisium()` and `plotCoords()` make quick spatial plots of any
  `colData` column or gene.

::::::::::::::::::::::::::::::::::::::::::::::::

[spe]: https://bioconductor.org/packages/SpatialExperiment
[maynard]: https://doi.org/10.1038/s41593-020-00787-0
