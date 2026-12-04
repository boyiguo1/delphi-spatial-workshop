---
title: '1.4 Example Datasets and Importing Data'
teaching: 5
exercises: 15
---

:::::::::::::::::::::::::::::::::::::: questions

- What files do Visium and Xenium produce?
- How do I read them into a `SpatialExperiment`?
- How does an imaging-based dataset look different from a Visium dataset?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Recognize the key output files of Space Ranger and Xenium Onboard Analysis.
- Know which Bioconductor reader to use for each platform.
- Load and plot a Xenium dataset and compare it with Visium.

::::::::::::::::::::::::::::::::::::::::::::::::

## What the instruments give you

**Visium** (Space Ranger output):

```
outs/
├── filtered_feature_bc_matrix/   # gene x spot counts (spots over tissue)
├── raw_feature_bc_matrix/        # all spots
└── spatial/
    ├── tissue_positions.csv      # spot coordinates
    ├── scalefactors_json.json    # pixel scale factors
    └── tissue_lowres_image.png   # H&E image
```

**Xenium** (Xenium Onboard Analysis output):

```
outs/
├── cell_feature_matrix.h5        # gene x cell counts
├── cells.parquet                 # per-cell metadata (area, centroid)
├── transcripts.parquet           # every detected molecule with x, y, z
├── cell_boundaries.parquet       # segmentation polygons
└── nucleus_boundaries.parquet
```

## Readers

| Platform | Function | Package |
|---|---|---|
| Visium | `TENxVisium(...)` then `import()` | `VisiumIO` |
| Visium HD | `TENxVisiumHD(..., bin_size = "016")` then `import()` | `VisiumIO` |
| Xenium | `readXeniumSXE()` | `SpatialExperimentIO` |
| CosMx | `readCosmxSXE()` | `SpatialExperimentIO` |

For example, OSTA reads a Visium run like this. **Don't run it today**; we use
prepared objects instead.

```r
# NOT RUN in the workshop (shown for reference)
library(VisiumIO)
vis <- TENxVisium(
    spacerangerOut = "path/to/outs",
    processing = "filtered",
    format = "h5",
    images = "lowres") |>
    import()
```

:::::::::::::::::::::::::::::::::::::::::: callout

## Where the workshop data come from

All datasets come from the OSTA book. They are distributed through the
[`STexampleData`][stex] and [`OSTA.data`][ostadata] packages, which download
the files from ExperimentHub and OSF. Your instructor ran this download
**once** and saved each object to `WS_DATA`, so nothing is downloaded during
the workshop. On your own computer, `OSTA.data::OSTA.data_list()` lists
everything that is available.

::::::::::::::::::::::::::::::::::::::::::::::::::

## Load a Xenium dataset

This is a human breast cancer section measured with a 313-gene Xenium panel
([Janesick et al., 2023][janesick]). You will analyze it in Module 3.

```r
library(SpatialExperiment)
library(ggspavis)
library(patchwork)

ws_data <- Sys.getenv("WS_DATA")
xen <- readRDS(file.path(ws_data, "m1_xenium_raw.rds"))
xen
```

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Visium vs. Xenium (10 min)

Load the Visium DLPFC object again (`m1_dlpfc_raw.rds`) and compare it with
`xen`:

1. How many features (rows) and observations (columns) does each have?
2. What are the spatial coordinate names in each?
3. Which per-observation QC columns does Xenium provide that Visium does not?
4. Plot the cell centroids of `xen` with `plotCoords()`. Use `point_size = 0`
   and `y_reverse = FALSE`, because Xenium coordinates have the origin at the
   bottom left.

:::::::::::::::: solution

```r
vis <- readRDS(file.path(ws_data, "m1_dlpfc_raw.rds"))

dim(vis); dim(xen)
spatialCoordsNames(vis); spatialCoordsNames(xen)
names(colData(xen))

plotCoords(xen, point_size = 0, y_reverse = FALSE)
```

1. Visium has about 33,500 genes in about 5,000 spots. Xenium has a few
   hundred genes in well over 100,000 cells: many more observations, many
   fewer features.
2. Visium uses pixel positions in the full-resolution image. Xenium uses cell
   centroids in µm.
3. Xenium has per-cell segmentation metrics such as `cell_area`, plus counts
   from negative-control probes and codewords (`control_probe_counts`,
   `control_codeword_counts`). You will use these for QC in Module 3. Some
   rows of the Xenium object are control probes, not genes
   (`table(rowData(xen)$Type)`).
4. The plot shows the tissue outline traced by individual cells. There is no
   spot grid.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 2 (optional): Which file has the molecules?

You want to study *where inside cells* a transcript sits (subcellular
localization). Which Xenium output file do you need, and why is it not
in the `SpatialExperiment` you just loaded?

:::::::::::::::: solution

`transcripts.parquet`, which lists every molecule's coordinates. Readers
such as `readXeniumSXE(..., addTx = FALSE)` leave it out by default because
it can hold hundreds of millions of rows. The cell-by-gene matrix is enough for
most analyses.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Visium gives a spot × gene matrix plus an image; Xenium gives a cell × gene
  matrix plus cell polygons and molecule positions.
- `VisiumIO` and `SpatialExperimentIO` read vendor outputs into
  `SpatialExperiment`.
- Imaging-based data have far more observations, far fewer genes, and
  cell-level QC metrics.

::::::::::::::::::::::::::::::::::::::::::::::::

[stex]: https://bioconductor.org/packages/STexampleData
[ostadata]: https://bioconductor.org/packages/OSTA.data
[janesick]: https://doi.org/10.1038/s41467-023-43458-x
