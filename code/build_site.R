# Render the lesson site, executing the code in every .Rmd episode.
#
#   Rscript code/build_site.R                          # run from the lesson root
#   WS_DATA=/shared/path/data Rscript code/build_site.R
#
# Needs the workshop environment (R 4.6, Bioconductor 3.23; see
# code/setup_check.R) and the checkpoints from code/build_checkpoints.R.
# WS_DATA defaults to data/checkpoints in this repository. sandpaper only
# re-renders episodes whose source changed since the last build; a full
# build takes several minutes.

ws <- Sys.getenv("WS_DATA")
if (!nzchar(ws)) {
    ws <- normalizePath("data/checkpoints", mustWork = FALSE)
    Sys.setenv(WS_DATA = ws)
}
if (!file.exists(file.path(ws, "m1_dlpfc_raw.rds")))
    stop("No checkpoints in WS_DATA = '", ws, "'. ",
         "Run code/build_checkpoints.R first, or set WS_DATA.")
message("WS_DATA = ", ws)

# Use the packages already installed (the workshop container) instead of
# letting sandpaper build its own renv library for the lesson.
options(sandpaper.use_renv = FALSE)

sandpaper::build_lesson(preview = FALSE)
