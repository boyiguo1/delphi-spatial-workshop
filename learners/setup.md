---
title: Setup
---

Everything in this workshop runs on the University of Utah's
[Center for High Performance Computing (CHPC)][chpc]. You do **not** need to
install R or any packages on your laptop. You only need a laptop with a web
browser and a working CHPC account.

## Before the workshop (do this by Wednesday, December 9)

### 1. Log in to Open OnDemand

1. Go to the CHPC Open OnDemand portal: <https://ondemand.chpc.utah.edu>.
2. Sign in with your uNID and password.

If you cannot sign in, your account may not be active yet. Email the
instructors with your uNID. If it is not ready in time, you will be paired with
someone who has a working session, so you can still take part fully.

### 2. Start an RStudio session

1. In Open OnDemand, choose **Interactive Apps → RStudio Server**.
2. Use the settings your instructor emailed you (account, partition, number of
   cores, memory, and the workshop R environment).
3. Click **Launch**, wait for the session to start, then click
   **Connect to RStudio Server**.

### 3. Point R at the workshop data

All workshop datasets are already prepared in a shared folder, so you never
download anything during the workshop. Tell R where that folder is by running
this **once** in the RStudio console. Replace the path with the one in the
instructor email:

```r
cat('WS_DATA="/path/to/shared/spatial-workshop/data"\n',
    file = "~/.Renviron", append = TRUE)
```

Then restart R (**Session → Restart R**) and check:

```r
Sys.getenv("WS_DATA")
```

### 4. Run the setup check

```r
source(file.path(dirname(Sys.getenv("WS_DATA")), "code", "setup_check.R"))
```

The script checks versions, packages and data, then draws a small plot. The
last line should read **READY**. Take a screenshot of the output and send it
back with the three-question form from the instructor email:

1. Did `setup_check.R` print "READY"? (yes / no / no account yet)
2. Experience analyzing scRNA-seq data: none / some / a lot
3. Will you bring a laptop? (yes / no)

We use your answers to form pairs.

:::::::::::::::::::::::::::::::::::::::::: callout

## What if the check fails?

Don't worry, and don't spend hours on it. Send the screenshot to the
instructors, or come to the 30-minute drop-in session on Wednesday,
December 9. Every pair will have at least one working session on the day.

::::::::::::::::::::::::::::::::::::::::::::::::::

## On the day

- Bring a charged laptop and arrive by **8:30 am** so you have time to start a
  session before the pairing kickoff at 8:50.
- Sit with your partner (the pair list is posted at the door).
- Each episode shows code you type into an R script in RStudio. You can also
  open the module notebooks (`notebooks/module-*.qmd`) that the instructor
  shares; they contain the same code with empty exercise chunks.

## Software used (for reference)

The workshop environment is the container image the OSTA authors use to build
their book (`ghcr.io/lmweber/deps:RELEASE_3_23`): **R 4.6** and
**Bioconductor 3.23**, with every package the book uses. To set up the same
environment on your own computer after the workshop, use that image, or
install R 4.6 and then:

```r
install.packages("BiocManager")
BiocManager::install(version = "3.23")
BiocManager::install(c(
    "SpatialExperiment", "STexampleData", "OSTA.data", "ggspavis", "scrapper",
    "scuttle", "scater", "SpotSweeper", "BayesSpace", "nnSVG", "DESpace",
    "spacexr", "Banksy", "VisiumIO", "SpatialExperimentIO", "DropletUtils",
    "imcRtools", "hoodscanR", "SpatialFeatureExperiment", "Voyager",
    "spatialFDA", "spicyR", "muSpaData", "edgeR", "BiocParallel",
    "ggplot2", "patchwork", "pheatmap", "pals", "dplyr", "tidyr", "RANN",
    "spdep", "spatstat", "osfr"))
```

[chpc]: https://www.chpc.utah.edu/
