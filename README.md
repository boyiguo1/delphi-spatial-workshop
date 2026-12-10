# Spatial Transcriptomics Data Analysis with Bioconductor (DELPHI workshop)

A one-day, hands-on workshop in [Carpentries Workbench][workbench] format,
based on [*Orchestrating Spatial Transcriptomics Analysis with
Bioconductor*][osta] (OSTA v1.2.2, Bioconductor 3.23).

## Structure

| Module | Episodes |
|---|---|
| Welcome | `00-welcome-and-pairing.md` |
| 1. Foundations | `m1-01` … `m1-04` |
| 2. Sequencing-based (Visium, Visium HD) | `m2-01` … `m2-06` |
| 3. Imaging-based (Xenium) | `m3-01` … `m3-06` |
| 4. Spatial stats & multi-sample | `m4-01` … `m4-04` |
| Wrap-up | `99-wrap-up.md` |

## Repository layout

```
config.yaml                  lesson config and episode order
index.md                     landing page
episodes/                    one file per episode (+ fig/): .Rmd if it has code, else .md
learners/setup.md            CHPC setup and setup check for learners
learners/reference.md        datasets and glossary
instructors/instructor-notes.md   schedule, pairing, checkpoints, prep checklist
profiles/learner-profiles.md
code/build_checkpoints.R     instructor: download data and build all .rds checkpoints (~7 min, ~7 GB RAM)
code/download_data.R         instructor: download the raw datasets only (~1.2 GB, into data/raw)
code/setup_check.R           learners: verify environment and data
code/make_notebooks.py       generate notebooks/module-*.qmd from the episodes
code/build_site.R            render the lesson site, executing the episode code
notebooks/                   one Quarto notebook per module (exercise chunks empty)
```

## Quick start (instructor)

1. Get the environment: R 4.6 and Bioconductor 3.24, with the packages
   listed in `learners/setup.md` (`BiocManager::install(version = "3.24")`).
2. Build the data: `WS_DATA=/shared/path/data Rscript code/build_checkpoints.R`.
3. Regenerate the notebooks after you edit episodes:
   `python3 code/make_notebooks.py`.
4. Build the site: `Rscript code/build_site.R`. Episodes with code are
   `.Rmd` files and are executed, so this needs the workshop environment and
   the checkpoints (`WS_DATA`, default `data/checkpoints`). Only episodes
   whose source changed are re-run: a full build takes several minutes, a
   one-episode edit well under a minute. For live preview while editing, run
   `Sys.setenv(WS_DATA = "data/checkpoints"); options(sandpaper.use_renv =
   FALSE); sandpaper::serve()`, which re-renders each episode as you save it.
5. Check that all workshop code runs on a computer:
   `Rscript code/run_all_code.R`. It runs every episode's code in order and
   stops at the first error. After you edit episodes, regenerate it with
   `Rscript code/make_all_code.R`.

See `instructors/instructor-notes.md` for the full run-of-show.

## License

Lesson text: CC BY 4.0. Code and datasets adapted from OSTA by H.L. Crowell,
M.D. Robinson, S.C. Hicks and L.M. Weber (CC BY 4.0).

[workbench]: https://carpentries.github.io/workbench/
[osta]: https://www.bioconductor.org/books/release/OSTA/
