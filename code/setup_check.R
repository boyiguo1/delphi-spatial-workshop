# =============================================================================
# setup_check.R  --  run this the week BEFORE the workshop
# -----------------------------------------------------------------------------
# In your Open OnDemand RStudio session on CHPC:
#   source("/path/to/shared/spatial-workshop/code/setup_check.R")
# (your instructor will email the exact path)
#
# It checks that (1) R and Bioconductor are the expected versions,
# (2) every workshop package loads, (3) the shared data directory is visible
# and (4) a small dataset loads and plots. If the last line says
# "READY", take a screenshot and send it back with the 3-question form.
# =============================================================================

ok <- TRUE
say <- function(pass, msg) {
    cat(if (pass) "  [ok]   " else "  [FAIL] ", msg, "\n", sep = "")
    if (!pass) ok <<- FALSE
}

cat("\n== 1. Versions ==\n")
say(getRversion() >= "4.6.0", paste("R version", getRversion(), "(need >= 4.6.0)"))
bioc <- tryCatch(as.character(BiocManager::version()), error = function(e) "none")
say(bioc == "3.24", paste("Bioconductor", bioc, "(need 3.24)"))

cat("\n== 2. Packages ==\n")
pkgs <- c(
    # core
    "SpatialExperiment", "SingleCellExperiment", "SummarizedExperiment",
    "ggspavis", "ggplot2", "patchwork", "pheatmap", "pals", "dplyr", "tidyr",
    # Module 2: sequencing-based
    "scrapper", "scuttle", "scater", "SpotSweeper", "BayesSpace", "nnSVG",
    "DESpace", "spacexr", "Banksy",
    # Module 3: imaging-based
    "RANN", "imcRtools", "hoodscanR",
    # Module 4: spatial statistics & multi-sample
    "SpatialFeatureExperiment", "Voyager", "spdep", "spatstat",
    "spatialFDA", "edgeR", "spicyR", "BiocParallel")
missing <- character()
for (p in pkgs) {
    loaded <- suppressWarnings(suppressPackageStartupMessages(
        requireNamespace(p, quietly = TRUE)))
    if (!loaded) missing <- c(missing, p)
}
say(length(missing) == 0, if (length(missing)) paste("missing:", paste(missing, collapse = ", "))
    else paste(length(pkgs), "packages load"))

cat("\n== 3. Shared data ==\n")
ws_data <- Sys.getenv("WS_DATA")
say(nzchar(ws_data), paste0("WS_DATA is set (", ws_data, ")"))
files <- c("m1_dlpfc_raw.rds", "m1_xenium_raw.rds",
    "m2_dlpfc_qc.rds", "m2_dlpfc_pca.rds", "m2_dlpfc_cl.rds",
    "m2_breast_vis.rds", "m2_breast_ref.rds", "m2_breast_rctd_weights.rds",
    "m2_vhd16_roi.rds", "m3_xenium_qc.rds", "m3_xenium_cl.rds",
    "m4_wei22.rds", "m4_damond.rds")
there <- file.exists(file.path(ws_data, files))
say(all(there), if (all(there)) paste(length(files), "checkpoint files found")
    else paste("not found:", paste(files[!there], collapse = ", ")))

cat("\n== 4. Load + plot a small dataset ==\n")
res <- tryCatch({
    suppressPackageStartupMessages({
        library(SpatialExperiment); library(ggspavis) })
    spe <- readRDS(file.path(ws_data, "m1_dlpfc_raw.rds"))
    p <- plotCoords(spe[, spe$in_tissue == 1], annotate = "ground_truth")
    print(p)
    sprintf("loaded %d genes x %d spots and drew a plot", nrow(spe), ncol(spe))
}, error = function(e) paste("error:", conditionMessage(e)))
say(!startsWith(res, "error"), res)

cat("\n== Session ==\n")
cat("  cores available:", parallel::detectCores(), "\n")
cat("  user:", Sys.info()[["user"]], " node:", Sys.info()[["nodename"]], "\n\n")

if (ok) {
    cat(">>> READY  -- take a screenshot of this output and send it in. <<<\n\n")
} else {
    cat(">>> NOT READY -- send a screenshot to the instructors, or come to the\n",
        "    drop-in session. Do not worry: you will be paired with someone. <<<\n\n")
}
