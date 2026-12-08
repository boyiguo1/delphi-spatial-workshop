# =============================================================================
# download_data.R
# -----------------------------------------------------------------------------
# Download (only) every raw dataset used in the workshop, without running the
# slow processing in build_checkpoints.R. Files are copied into one folder so
# they can be moved to CHPC or kept offline; the ExperimentHub/BiocFileCache
# caches are also filled, so build_checkpoints.R will not download them again.
#
# Usage:
#   Rscript code/download_data.R [outdir]     # default: data/raw
# =============================================================================

suppressPackageStartupMessages({
    library(STexampleData)
    library(muSpaData)
    library(OSTA.data)
    library(osfr)
})

args <- commandArgs(trailingOnly = TRUE)
outdir <- if (length(args)) args[1] else file.path("data", "raw")
dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
outdir <- normalizePath(outdir)   # OSTA.data_load() changes the working directory
options(timeout = 3600)

done <- function(f) message(sprintf("  %-45s %9.1f MB", basename(f),
    file.size(f) / 2^20))

# ---- ExperimentHub: STexampleData + muSpaData -------------------------------
eh <- c(Visium_humanDLPFC = "STexampleData",
    Janesick_breastCancer_Xenium_rep1 = "STexampleData",
    Wei22_example = "muSpaData")
for (id in names(eh)) {
    f <- file.path(outdir, paste0(id, ".rds"))
    if (file.exists(f)) { done(f); next }
    message("[", eh[[id]], "] ", id)
    obj <- get(id, envir = asNamespace(eh[[id]]))()
    saveRDS(obj, f); done(f); rm(obj); gc()
}

# ---- OSTA.data (OSF, cached via BiocFileCache) ------------------------------
osta <- list(
    Visium_HumanBreast_Janesick   = TRUE,
    Chromium_HumanBreast_Janesick = TRUE,
    VisiumHD_HumanColon_Oliveira  = TRUE,
    Xenium_HumanBreast1_Janesick  = FALSE)   # mol = FALSE, as in build_checkpoints.R
for (id in names(osta)) {
    f <- file.path(outdir, paste0(id, ".zip"))
    if (file.exists(f)) { done(f); next }
    message("[OSTA.data] ", id)
    pa <- OSTA.data_load(id, mol = osta[[id]])
    file.copy(pa, f); done(f)
}

# ---- OSF: IMC pancreas (Damond et al. 2019), used for spicyR ----------------
f <- list.files(outdir, "Damond_noAssays\\.rds$", full.names = TRUE)
if (!length(f)) {
    message("[OSF] Damond_noAssays.rds")
    node <- osf_retrieve_node("https://osf.io/5n4q3/")
    fl <- osf_ls_files(node, path = "zzz", n_max = Inf, pattern = "Damond_noAssays.rds")
    f <- osf_download(fl, path = outdir, conflicts = "skip")$local_path
}
done(f)

message("Done: ", normalizePath(outdir))
