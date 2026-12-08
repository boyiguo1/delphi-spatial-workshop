---
title: '1.2 Experimental Design'
teaching: 10
exercises: 5
---

:::::::::::::::::::::::::::::::::::::: questions

- What can go wrong between the biopsy and the count matrix?
- What counts as a replicate in a spatial study?
- Why can't I treat every spot or cell as an independent sample?

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: objectives

- Recognize common tissue artifacts and how they show up in the data.
- Distinguish biological, experimental and observational units.
- Identify pseudo-replication in a proposed design.

::::::::::::::::::::::::::::::::::::::::::::::::

## From tissue to data

Every step between collecting tissue and getting a count matrix can leave a
mark on the data. This episode follows the OSTA chapter on
[experimental design][osta-design], which covers each step in more detail.

- **Collection and fixation.** Delayed fixation causes hypoxic stress
  signatures. Rough handling causes "crush" artifacts.
- **Sectioning.** Folds, tears and "knife chatter" create local hot or cold
  spots. Module 2 shows how to detect these with *local* QC.
- **Fresh frozen (FF) vs. FFPE.** FF usually has better RNA integrity. FFPE
  preserves morphology and is the clinical standard, but it fragments RNA, so
  it needs probe-based capture chemistry ([Hedegaard et al., 2014][hedegaard]).
  For FFPE, DV200, the percentage of RNA fragments longer than 200
  nucleotides ([Matsubara et al., 2020][dv200]), is often a better quality
  metric than the RNA integrity number (RIN; [Schroeder et al., 2006][rin]).

:::::::::::::::::::::::::::::::::::::::::: callout

## Look at the H&E first

Histology QC (H&E, DAPI) is often the most informative QC step. It shows
tissue orientation and necrotic or artifact-rich regions, and it helps you
choose regions of interest. Look at the image *before* you look at the counts.

::::::::::::::::::::::::::::::::::::::::::::::::::

## Units of analysis

| Unit | Definition | Example |
|---|---|---|
| **Biological unit (BU)** | What you want to generalize to | a donor, a mouse |
| **Experimental unit (EU)** | Smallest thing independently assigned to a condition | usually a donor or tissue block |
| **Observational unit (OU)** | What is actually measured | a spot, a bin, a cell |

When you compare conditions (e.g. control vs. disease), your sample size *N*
is the number of **EUs**, not the number of spots or cells. Treating
10 million cells from 4 donors as *N* = 10 million is
**pseudo-replication** ([Lazic, 2010][lazic]). It produces tiny p-values
that don't generalize. In single-cell data, methods that aggregate cells per
sample before testing ("pseudo-bulk") control false discoveries much better
than methods that treat cells as replicates ([Squair et al., 2021][squair]).
Module 4 returns to this with multi-sample methods that test at the sample
level.

Other design points:

- **Randomize samples across slides and batches.** Don't put all controls on
  slide 1 and all cases on slide 2.
- **Serial sections are technical replicates.** They improve precision for one
  donor but do not increase *N*.
- **Know your structure size in advance.** Cortical layers, tumor nests and
  lymphoid aggregates have typical sizes. Pick the platform and field of view
  to capture them.

::::::::::::::::::::::::::::::::::::: challenge

## Challenge 1: Spot the problem (5 min, discuss in pairs)

A lab plans this study:

> "We will run Visium on 2 slides. Slide A has 4 sections from **one** control
> mouse; slide B has 4 sections from **one** knockout mouse. That's about
> 20,000 spots per group, so we will have plenty of power to find genes that
> differ between knockout and control."

What are the two biggest problems, and how would you fix them on the same
budget of 8 capture areas?

:::::::::::::::: solution

1. **Pseudo-replication.** There is one mouse per group, so *N* = 1 vs. 1.
   The 20,000 spots are observational units, not replicates. **Fix:** use
   4 control and 4 knockout mice, one section each.
2. **Confounding with slide.** Genotype is perfectly confounded with slide
   (batch), so any slide effect looks like a genotype effect. **Fix:** put
   2 control and 2 knockout sections on *each* slide.

:::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::::::::::::::

::::::::::::::::::::::::::::::::::::: keypoints

- Tissue handling and sectioning leave artifacts you will meet again in QC.
- The replicate for comparing conditions is the donor or animal (the
  experimental unit), not the spot or cell.
- Randomize conditions across slides and batches.

::::::::::::::::::::::::::::::::::::::::::::::::

[osta-design]: https://lmweber.org/OSTA/pages/bkg-exp-design.html
[hedegaard]: https://doi.org/10.1371/journal.pone.0098187
[dv200]: https://doi.org/10.1155/2020/9349132
[rin]: https://doi.org/10.1186/1471-2199-7-3
[lazic]: https://doi.org/10.1186/1471-2202-11-5
[squair]: https://doi.org/10.1038/s41467-021-25960-2
