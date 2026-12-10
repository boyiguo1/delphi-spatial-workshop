---
title: 'Instructor Notes'
---

## At a glance

- **Format:** one day, 4 modules, 22 short episodes plus a welcome and a
  wrap-up. Each module starts with a short lecture, then pairs work through
  the episodes' code and challenges. **In person we teach Modules 1–3 and
  skip 2.6 (Visium HD demo) and Module 4.** They stay on the site for
  self-study.
- **People:** 1 instructor, 1 TA, about 20 learners in about 10 pairs.
- **Compute:** CHPC Open OnDemand RStudio, all learners on one shared
  environment (R 4.6, Bioconductor 3.23), and a node reservation for the day.
- **Data:** every episode starts by `readRDS()`-ing a checkpoint from
  `WS_DATA`. Nothing is downloaded during the workshop.

## Schedule (Friday, December 11)

9:00–4:30, with a 1-hour lunch and two 10-minute breaks. Each slot is the
episode's `teaching` + `exercises` minutes plus any hands-on time added. The
hands-on prompts only use steps that take seconds: **do not rerun BayesSpace,
nnSVG, RCTD or Banksy** during free time. Pairs that are behind use the added
time to catch up instead. That is what it is for.

| Time | Block | Episodes | Hands-on time added |
|---|---|---|---|
| 9:00–9:15 | **Welcome & pairing** | 0 | — Roles, intros, session check (green sticky). Do not move on until every pair is green. |
| 9:15–9:45 | **Module 1: Foundations** (lecture) | 1.1–1.2 | — Short lecture with the two pair discussions already in the episodes. |
| 9:45–10:05 | Module 1 (hands-on) | 1.3 | — |
| 10:05–10:30 | Module 1 (hands-on) | 1.4 | **+5 min, explore the Xenium object.** Run `names(colData(xen))` and `head(rownames(xen))`, then colour `plotCoords(xen, ...)` by a `colData` column or by a panel gene of your choice. Compare `dim(vis)` and `dim(xen)`: what is a column in each? |
| 10:30–10:40 | *Break* | | |
| 10:40–11:00 | **Module 2: Sequencing-based** (**swap drivers**) | 2.1 | — |
| 11:00–11:15 | Module 2 | 2.2 | — |
| 11:15–11:40 | Module 2 | 2.3 | **+3 min, more PCs in space.** Add `PC3` and `PC4` to `colData` the same way as PC1/PC2 and map them. Which PC still looks like the cortical layers, and which looks like noise? |
| 11:40–12:05 | Module 2 | 2.4 | **+4 min, Leiden resolution.** Rerun the (fast) Leiden `clusterGraph.se()` with `resolution = 0.2` and `1.0`, then `table()` against `ground_truth`. Does any resolution recover the layers as well as BayesSpace? |
| 12:05–12:30 | Module 2 + **Module 2 sandbox** | 2.5 | **+13 min sandbox.** After 2.5, pick one: **(a)** in 2.5, look at `summary(apply(ws_rctd, 1, max))`. How "pure" are the spots? Map the max proportion with `plotCoords()`. **(b)** In 2.4, map the 4th–6th genes in `res_DESpace` (same code as Challenge 2; they are *ERMN*, *MBP*, *MAG*, all white matter). Only if `res_DESpace` is still in the session: rerunning `svg_test()` takes about 2 min. **(c)** In 2.1, try `subset.proportion.mito > 0.2` and map the spots you would lose. Are they in one layer? **Behind?** Finish 2.3–2.5 instead. |
| 12:30–1:30 | *Lunch* | | |
| 1:30–1:45 | **Module 3: Imaging-based** (**swap drivers**) | 3.1 | — Lecture plus think-pair-share. |
| 1:45–2:05 | Module 3 | 3.2 | — |
| 2:05–2:25 | Module 3 | 3.3 | — |
| 2:25–2:45 | Module 3 | 3.4 | **+5 min, name your own clusters.** Use the marker heatmap and `lapply(mgs, \(df) head(rownames(df), 5))` to give 3–4 clusters your own names, then check them against `best`. Where do you and the reference labels disagree? |
| 2:45–2:55 | *Break* | | |
| 2:55–3:15 | Module 3 | 3.5 | — |
| 3:15–3:35 | Module 3 | 3.6 | **+5 min, map one neighbourhood.** Each cluster's neighbourhood probability is a column of `colData(sqe)`, named by cluster (`colnames(grp)`: `"1"`, `"10"`, …). In the episode's `df`, `data.frame()` renames them to `X1`, `X10`, …. The most colocalized pair from `which(cor == max(...))` is clusters 4 and 11. Map one with `ggplot(df, aes(x_centroid, y_centroid, col = X4)) + geom_point(size = 0.5) + coord_equal()`. |
| 3:35–3:50 | **Module 3 sandbox** | 3.3–3.6 | **+15 min sandbox.** Pick one: **(a)** in 3.5, rerun `kmeans()` on `sqe$aggregatedNeighbors` with `centers = 3` and `8`. Do contexts split or merge in a sensible way? **(b)** In 3.3, move the `in_box` zoom window to another part of the tissue (coordinates run about 0–7500 in *x* and 0–5500 in *y*) and compare Leiden and Banksy there. **(c)** In 3.4, map a marker gene from your own field with `plotCoords(spe, annotate = "<gene>")`, if it is on the panel. **Behind?** Finish 3.5–3.6 instead. |
| 3:50–4:25 | **Wrap-up** | 99 | — "Your data" discussion in pairs, then share. TA and instructor circulate. |
| 4:25–4:30 | Survey | | |

Learners can arrive from 8:45 to sit with their pair and start a session, so
that 9:00 starts on time.

The Workbench schedule on the lesson home page adds up each episode's
`teaching` and `exercises` minutes. It still includes 2.6 and Module 4 and
does not include the hands-on time added above, so use this table, not the
home page, on the day.

## Pairing

- **Before the day:** after the setup-check deadline (Wed 12/9), the TA forms
  pairs in two passes:
  1. Match every learner without a working session with one who has one.
  2. Mix scRNA-seq experience (none with some or a lot).
  
  With an odd number, make one group of three. Print the pair list and number
  the seats.
- **Kickoff (episode 0):** 3 min on roles, 7 min of introductions, 5 min
  session check. Do not start Module 1 until every pair shows green.
- **The less-experienced partner drives first.** Swap at every module
  boundary; say it out loud at the start of each module.
- **No password sharing.** The pair works on the account holder's laptop and
  swaps seats.

## Running the room with one TA

- **Sticky notes:** red = stuck, green = done. The TA walks the room; the
  instructor watches the notes and the clock.
- **Question channel:** a Teams/Slack channel (or shared doc) for quick
  questions, monitored by the TA during hands-on.
- **Pause points:** about every 15–20 min of hands-on. If 3 or more pairs
  have the same problem, fix it once on the projector.
- **Catch-up rule:** any pair more than one episode behind skips to the next
  episode's **Setup** chunk. Every Setup chunk loads a checkpoint.

## Checkpoints and fallbacks

| Episode | Loads | If slow or broken, load instead |
|---|---|---|
| 0, 1.3, 2.1, 2.2 | `m1_dlpfc_raw.rds` | — |
| 1.4, 3.2 | `m1_xenium_raw.rds` | — |
| 2.3 | `m2_dlpfc_qc.rds` | — |
| 2.4 | `m2_dlpfc_pca.rds` | `m2_dlpfc_cl.rds` (skips BayesSpace) |
| 2.5 | `m2_breast_vis.rds`, `m2_breast_ref.rds`, `m2_breast_rctd_weights.rds` | RCTD is never run live |
| 2.6 | `m2_vhd16_roi.rds` | self-study (skipped in person) |
| 3.3 | `m3_xenium_qc.rds` | `m3_xenium_cl.rds` (skips Leiden) |
| 3.4–3.6, 4.1, 4.2 | `m3_xenium_cl.rds` | — |
| 4.3 | `m4_wei22.rds` | — |
| 4.4 | `m4_damond.rds` | — |

**Steps to time in the dry run (Tue 12/8).** Record the wall time of each on
a learner-sized session:

- `spatialCluster()` (2.4)
- `nnSVG()` (2.3)
- `clusterGraph.se()` on Xenium (3.3)
- `buildSpatialGraph()` / `aggregateNeighbors()` (3.5)
- `findNearCells()` / `scanHoods()` (3.6)
- `toSpatialFeatureExperiment()` and `runUnivariate()` (4.1)
- `calcCrossMetricPerFov()` (4.2)
- `dsp_test()` / `individual_dsp()` (4.3)
- `spicy()` (4.4)

Any step over about 3 minutes becomes "load the checkpoint" or an instructor
demo.

## Prep checklist

| When | Task |
|---|---|
| **Thu 12/3** | Email CHPC: accounts, node reservation for 12/11, shared environment in OnDemand (see below). Collect uNIDs. Brief the TA. |
| **Fri 12/4** | Pull the container; run `code/build_checkpoints.R` into the shared `WS_DATA` directory; make it group-readable. Start timing. |
| **Mon 12/7** | Render or publish the lesson site. Generate the notebooks (`python3 code/make_notebooks.py`). Send the setup-check email with the three-question form. |
| **Tue 12/8** | TA does a full dry run on a test account; fill in the timing table; convert slow steps to checkpoints. |
| **Wed 12/9** | Setup-check deadline. Run the 30-min drop-in. TA forms pairs. |
| **Thu 12/10** | Check the reservation; start one session from a test account; print the pair list; get sticky notes. |

## CHPC environment

The OSTA authors publish the container they use to build the book.
It contains R 4.6, Bioconductor 3.23 and every package the book uses:

```bash
# on a CHPC node (the module name may differ; check `module spider apptainer`)
module load apptainer
apptainer pull osta-3.23.sif docker://ghcr.io/lmweber/deps:RELEASE_3_23
```

Ask CHPC for the quickest way to make that image the R environment of the
OnDemand **RStudio Server** app for the reservation. If that is not possible
in time, the fallback is a shared R library built with CHPC's R module and
`BiocManager::install(version = "3.23")`, using the package list in
`learners/setup.md`.

Build the checkpoints from inside the same environment, on a node **with
internet access**:

```bash
export WS_DATA=/path/to/shared/spatial-workshop/data
apptainer exec osta-3.23.sif Rscript code/build_checkpoints.R
# or one part at a time: ... build_checkpoints.R m2 m3
chmod -R g+rX "$(dirname "$WS_DATA")"
```

The full build takes about 7 minutes (plus a few minutes for first-time
downloads, ~1.2 GB) and peaks at about 7 GB of RAM, so a 4-core / 16 GB
session is enough.

**Alternative: upload prebuilt checkpoints.** If the 13 `.rds` files (~520 MB)
were already built elsewhere with the same R/Bioconductor versions, copy them
instead of rebuilding:

```bash
WS_ROOT=/uufs/chpc.utah.edu/common/home/<UNID>/spatial-workshop  # your CHPC home
HOST=UNID@notchpeak.chpc.utah.edu

ssh "$HOST" "mkdir -p '$WS_ROOT'/{data,code,notebooks}"

# checkpoints built with Bioc 3.24 (data/checkpoints/, built with 3.23, also works)
rsync -av data/checkpoints-3.24/ "$HOST:$WS_ROOT/data/"
rsync -av code/setup_check.R code/run_all_code.R "$HOST:$WS_ROOT/code/"
rsync -av --exclude='*-solutions.qmd' notebooks/ "$HOST:$WS_ROOT/notebooks/"

# then make it readable by the learners. They are not in your Unix group, so
# open it to all CHPC users ("o"); the home directory itself only gets "x"
# (enter, not list), so the rest of it stays private
ssh "$HOST" "chmod o+x \$HOME && chmod -R o+rX '$WS_ROOT'"
```

To fetch only the raw datasets (no processing), run `Rscript code/download_data.R`.

Copy `code/` next to `data/` in the shared directory, so learners can run
`setup_check.R` from `$(dirname WS_DATA)/code/`.

**Sizing:** start with 4 cores and 32 GB per session, and adjust after the
timing test. The Xenium object (more than 100,000 cells) drives memory use in
Modules 3–4.

## Building the lesson site

Episodes are plain Markdown (`.md`), so `sandpaper::build_lesson()` renders
the site **without** running R code or needing the Bioconductor packages.
Learners run the code in RStudio. To show outputs on the site later, rename
episodes to `.Rmd` and change the code fences to `{r}` chunks once the
environment can render them.

```r
# install.packages(c("sandpaper", "varnish", "pegboard", "tinkr"),
#   repos = c("https://carpentries.r-universe.dev", getOption("repos")))
sandpaper::build_lesson()   # preview locally
```

To publish, push to GitHub and enable GitHub Pages for the `gh-pages`
branch. The Workbench GitHub Actions build it automatically.

## Credits

Analysis code and datasets are adapted from OSTA v1.2.2 (CC BY 4.0). Keep the
attribution in `index.md` and in the figure captions.
