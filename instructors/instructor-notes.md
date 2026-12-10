---
title: 'Instructor Notes'
---

## At a glance

- **Format:** one day, 4 modules, 22 short episodes plus a welcome and a
  wrap-up. Each module starts with a short lecture, then pairs work through
  the episodes' code and challenges.
- **People:** 1 instructor, 1 TA, about 20 learners in about 10 pairs.
- **Compute:** CHPC Open OnDemand RStudio, all learners on one shared
  environment (R 4.6, Bioconductor 3.23), and a node reservation for the day.
- **Data:** every episode starts by `readRDS()`-ing a checkpoint from
  `WS_DATA`. Nothing is downloaded during the workshop.

## Schedule (Friday, December 11)

| Time | Block | Episodes | Notes |
|---|---|---|---|
| 8:30–8:50 | Check-in | — | Pairs sit together; account holder starts a session |
| 8:50–9:05 | **Pairing kickoff** | 0 | Roles slide, intros, session check (green sticky) |
| 9:05–10:15 | **Module 1: Foundations** | 1.1–1.4 | 25 min lecture (1.1–1.2), 45 min hands-on (1.3–1.4) |
| 10:15–10:30 | Break | | |
| 10:30–12:15 | **Module 2: Sequencing-based** | 2.1–2.6 | **Swap drivers.** 2.6 = 15 min instructor demo |
| 12:15–1:00 | Lunch | | |
| 1:00–2:45 | **Module 3: Imaging-based** | 3.1–3.6 | **Swap drivers.** 3.1 is lecture plus think-pair-share |
| 2:45–3:00 | Break | | |
| 3:00–4:15 | **Module 4: Spatial stats & multi-sample** | 4.1–4.4 | **Swap drivers** |
| 4:15–4:50 | Wrap-up | 99 | "Your data" discussion; TA and instructor circulate |
| 4:50–5:00 | Survey | | |

The Workbench schedule on the lesson home page adds up each episode's
`teaching` and `exercises` minutes. The totals per module match the slots
above.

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
| 2.6 | `m2_vhd16_roi.rds` | instructor demo only |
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
