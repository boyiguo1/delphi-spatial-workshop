---
title: 'Wrap-up and Next Steps'
teaching: 10
exercises: 25
---

:::::::::::::::::::::::::::::::::::::: questions

- What did we cover, and how do the pieces fit together?
- Where do I go next for my own data?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Map your own study onto the workflow from today.
- Know where to find methods we did not cover.

::::::::::::::::::::::::::::::::::::::::::::::::

## The workflow in one picture

| Step | Sequencing-based (spots, bins) | Imaging-based (cells) | Episode |
|---|---|---|---|
| Import | `VisiumIO` | `SpatialExperimentIO` | 1.4 |
| QC | global + local (`SpotSweeper`) | counts per area, negative controls | 2.1–2.2, 3.2 |
| Normalize, reduce | log-normalize, HVGs, PCA | log-normalize, PCA on all panel genes | 2.3, 3.3 |
| Cluster | spatial domains (`BayesSpace`, `Banksy`) | cell types (Leiden, `Banksy`) | 2.4, 3.3 |
| Interpret | SVGs, deconvolution | annotation, neighborhoods, colocalization | 2.5–2.6, 3.4–3.6 |
| Spatial statistics | Moran's *I*, join counts | point patterns (*K*, *G*) | 4.1–4.2 |
| Across samples | differential spatial patterns | differential colocalization | 4.3–4.4 |

## Topics we did not cover (all in OSTA)

- **Cross-platform analysis**: registering Xenium and Visium sections of the
  same tissue, and imputing unmeasured genes (OSTA Part 6).
- **Python interoperability**: moving between `SpatialExperiment` and
  `AnnData`/`SpatialData` with `anndataR` and `reticulate` (OSTA Chapter 8).
- **Cell–cell communication**, **subcellular analysis**, **image analysis**
  and **deep learning** (OSTA Chapters 23, 24, 33, 34).
- **Gene set signatures** in space (OSTA Chapter 31).

::::::::::::::::::::::::::::::::::::: discussion

## Your data (25 min, pairs, then share)

With your partner, sketch the analysis plan for one of your own (planned or
existing) spatial datasets:

1. Platform and observational unit (spot, bin, cell)?
2. What is your experimental unit, and how many do you have per condition?
3. Which QC steps from today apply, and what tissue-specific biology might a
   QC threshold remove by mistake?
4. Which two analyses from Modules 2–4 answer your main biological question?
5. What would you need that we did not cover?

The instructor and TA will walk around. Bring questions about your data.

::::::::::::::::::::::::::::::::::::::::::::::::

## Resources

- OSTA book: <https://www.bioconductor.org/books/release/OSTA/>
- Bioconductor support site: <https://support.bioconductor.org>
- Bioconductor spatial packages:
  <https://bioconductor.org/packages/release/BiocViews.html#___Spatial>
- Workshop survey: *(link provided on the day)*

::::::::::::::::::::::::::::::::::::: keypoints

- The same `SpatialExperiment`-based toolkit covers Visium, Visium HD and
  Xenium. The observational unit decides which steps you need.
- Spatially-aware QC, clustering and statistics avoid mistaking tissue
  structure for noise, and vice versa.
- Comparisons across conditions need sample-level replication.

::::::::::::::::::::::::::::::::::::::::::::::::
