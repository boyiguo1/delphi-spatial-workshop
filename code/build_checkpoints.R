# =============================================================================
# build_checkpoints.R
# -----------------------------------------------------------------------------
# Run ONCE, by the instructor, before the workshop, on a CHPC node that has
# internet access (e.g. an Open OnDemand RStudio session or a login node).
#
# It downloads every dataset used in the workshop (ExperimentHub, OSF via
# OSTA.data/osfr) and saves each one -- plus the slow intermediate results --
# as a .rds "checkpoint" in a shared directory. During the workshop, learners
# only ever call readRDS() on these files, so:
#   * compute nodes do not need internet access,
#   * nobody waits on downloads,
#   * anyone who falls behind can re-join at the next episode.
#
# All analysis code is adapted from "Orchestrating Spatial Transcriptomics
# Analysis with Bioconductor" (OSTA) v1.2.2, Bioconductor 3.23, CC BY 4.0,
# https://www.bioconductor.org/books/release/OSTA/
#
# Usage (R 4.6 + Bioc 3.24, the CHPC workshop environment):
#   export WS_DATA=/uufs/chpc.utah.edu/common/home/<UNID>/spatial-workshop/data
#   Rscript build_checkpoints.R            # builds everything
#   Rscript build_checkpoints.R m2 m3      # builds only some modules
#
# Measured runtime (Dec 2026, 12-core laptop, downloads already cached):
# about 7 min in total, peak RAM about 7 GB. Per module: m1/m2 DLPFC ~1 min
# (3 GB), m2 deconvolution ~3 min (6 GB; RCTD is the slow part), m2hd <1 min
# (4 GB), m3 Xenium ~1.5 min (7 GB), m4 ~1 min (4 GB). First-time downloads
# (~1.2 GB) add a few minutes. A 4-core / 16 GB session is enough.
# =============================================================================

suppressPackageStartupMessages({
    library(SpatialExperiment)
    library(STexampleData)
    library(OSTA.data)
    library(scrapper)
    library(scuttle)
    library(SpotSweeper)
    library(BayesSpace)
    library(Banksy)
    library(VisiumIO)
    library(DropletUtils)
    library(spacexr)
    library(muSpaData)
    library(osfr)
    library(BiocParallel)
})

ws_data <- Sys.getenv("WS_DATA", unset = NA)
if (is.na(ws_data)) stop("Set the WS_DATA environment variable to the shared data directory first.")
dir.create(ws_data, recursive = TRUE, showWarnings = FALSE)
out <- function(x, f) {
    # VisiumIO keeps images as file paths into a temp dir (StoredSpatialImage);
    # load them into memory so the checkpoint still plots after the dir is gone.
    if (is(x, "SpatialExperiment") && nrow(imgData(x)))
        imgData(x)$data <- lapply(imgData(x)$data, \(i)
            if (is(i, "LoadedSpatialImage")) i else SpatialImage(imgRaster(i)))
    saveRDS(x, file.path(ws_data, f))
    message(sprintf("  saved %-26s %8.1f MB", f, file.size(file.path(ws_data, f)) / 2^20))
}

args <- commandArgs(trailingOnly = TRUE)
todo <- if (length(args)) args else c("m1", "m2", "m2hd", "m3", "m4")
ncores <- max(1, min(8, parallel::detectCores() - 1))

# -----------------------------------------------------------------------------
# Module 1 + 2: Visium human DLPFC (STexampleData)
# -----------------------------------------------------------------------------
if (any(c("m1", "m2") %in% todo)) {
    message("[M1/M2] Visium DLPFC")
    spe <- Visium_humanDLPFC()
    out(spe, "m1_dlpfc_raw.rds")

    # ---- OSTA ch.11: quality control (global + local outliers) ----
    spe <- spe[, spe$in_tissue == 1]
    is_mito <- grepl("(^MT-)|(^mt-)", rowData(spe)$gene_name)
    spe <- quickRnaQc.se(spe, subsets = list(mito = is_mito))
    spe$qc_lib_size  <- spe$sum < 600
    spe$qc_detected  <- spe$detected < 400
    spe$qc_mito      <- spe$subset.proportion.mito > 0.28
    spe <- localOutliers(spe, metric = "sum", direction = "lower", log = TRUE)
    spe <- localOutliers(spe, metric = "detected", direction = "lower", log = TRUE)
    spe <- localOutliers(spe, metric = "subset.proportion.mito", direction = "higher", log = FALSE)
    spe$global_outliers <- spe$qc_lib_size | spe$qc_detected | spe$qc_mito
    spe$local_outliers  <- spe$sum_outliers | spe$detected_outliers |
        spe$subset.proportion.mito_outliers
    spe$discard <- spe$global_outliers | spe$local_outliers
    spe <- spe[, !spe$discard]
    spe <- spe[rowSums(counts(spe)) > 0, ]
    out(spe, "m2_dlpfc_qc.rds")

    # ---- OSTA ch.12: normalization, HVGs, PCA, UMAP, BayesSpace ----
    set.seed(100)
    spe <- normalizeRnaCounts.se(spe)
    mt <- grepl("^MT-", rowData(spe)$gene_name, ignore.case = TRUE)
    spe <- spe[!mt, ]
    spe <- chooseRnaHvgs.se(spe, top = ceiling(0.1 * nrow(spe)),
        more.var.args = list(use.min.width = TRUE))
    sel <- rownames(spe)[rowData(spe)$hvg]
    spe <- runPca.se(spe, features = sel, number = 50)
    colnames(reducedDim(spe, "PCA")) <- paste0("PC", seq_len(ncol(reducedDim(spe, "PCA"))))
    spe <- runUmap.se(spe, reddim.type = "PCA")
    out(spe, "m2_dlpfc_pca.rds")

    .spe <- spatialPreprocess(spe, skip.PCA = TRUE)
    .spe <- spatialCluster(.spe, nrep = 1000, burn.in = 100, q = 10, d = 20)
    spe$BayesSpace <- factor(.spe$spatial.cluster)
    colLabels(spe) <- spe$BayesSpace
    out(spe, "m2_dlpfc_cl.rds")
    rm(spe, .spe); gc()
}

# -----------------------------------------------------------------------------
# Module 2: deconvolution -- Visium + Chromium human breast (OSTA ch.13)
# -----------------------------------------------------------------------------
if ("m2" %in% todo) {
    message("[M2] Visium breast + Chromium reference (deconvolution)")
    pa <- OSTA.data_load("Visium_HumanBreast_Janesick")
    dir.create(td <- tempfile()); unzip(pa, exdir = td)
    vis <- TENxVisium(spacerangerOut = file.path(td, "outs"),
        processing = "filtered", format = "h5", images = "lowres") |> import()
    df <- read.csv(file.path(td, "annotation.csv"))
    vis$anno <- factor(df$Annotation[match(colnames(vis), df$Barcode)])
    rownames(vis) <- make.unique(rowData(vis)$Symbol)
    counts(vis) <- as(counts(vis), "dgCMatrix")   # realize HDF5-backed counts so saveRDS() works
    vis <- quickRnaQc.se(vis, subsets = list(mt = grepl("^MT-", rownames(vis))))
    vis <- vis[, vis$sum > 1000]
    out(vis, "m2_breast_vis.rds")

    pa <- OSTA.data_load("Chromium_HumanBreast_Janesick")
    dir.create(td <- tempfile()); unzip(pa, exdir = td)
    fs <- list.files(td, full.names = TRUE)
    sce <- read10xCounts(grep("h5$", fs, value = TRUE), col.names = TRUE)
    rownames(sce) <- make.unique(rowData(sce)$Symbol)
    cd <- read.csv(grep("csv$", fs, value = TRUE), row.names = 1)
    lab <- cd$Annotation
    lab[grepl("Hyb", lab)] <- NA
    pat <- c("B Cell" = "B", "T Cell" = "T", "Mac" = "macro", "Mast" = "mast",
        "DCs" = "dendritic", "Peri" = "perivas", "End" = "endo",
        "Str" = "stromal", "Inv" = "tumor", "Myo" = "myoepi")
    for (p in names(pat)) lab[grep(p, lab)] <- pat[p]
    cd$Annogrp <- gsub("\\s", "", lab)
    colData(sce)[names(cd)] <- cd[colnames(sce), ]
    sce <- sce[, !is.na(sce$Annogrp)]
    # Keep at most 500 cells per type (26,031 -> ~5,200 cells; ~790 -> ~160 MB
    # in memory). RCTD only needs per-type mean profiles: compared with the
    # full reference, weights correlate >= 0.995 for every type and 99.3% of
    # spots keep the same top type, while RCTD runs ~40% faster.
    set.seed(1)
    keep <- unlist(lapply(split(seq_len(ncol(sce)), sce$Annogrp),
        \(i) if (length(i) > 500) sample(i, 500) else i))
    sce <- sce[, sort(keep)]
    counts(sce) <- as(counts(sce), "dgCMatrix")   # realize: small enough, avoids HDF5 paths
    out(sce, "m2_breast_ref.rds")

    rctd_data <- createRctd(vis, sce, cell_type_col = "Annogrp")
    res <- runRctd(rctd_data, max_cores = ncores, rctd_mode = "full")
    ws <- assay(res)
    ws <- sweep(ws, 2, colSums(ws), `/`)
    ws_rctd <- data.frame(t(as.matrix(ws)))
    out(ws_rctd, "m2_breast_rctd_weights.rds")
    rm(vis, sce, res, rctd_data); gc()
}

# -----------------------------------------------------------------------------
# Module 2 demo: Visium HD human colon, 16 um bins, one zoomed region (ch.16)
# -----------------------------------------------------------------------------
if ("m2hd" %in% todo) {
    message("[M2] Visium HD colon (16 um, ROI)")
    pa <- OSTA.data_load("VisiumHD_HumanColon_Oliveira")
    dir.create(td <- tempfile()); unzip(pa, exdir = td)
    vhd16 <- TENxVisiumHD(spacerangerOut = td, processing = "filtered",
        format = "h5", images = "lowres", bin_size = "016") |> import()
    rownames(vhd16) <- make.unique(rowData(vhd16)$Symbol)
    vhd16$libsize <- colSums(counts(vhd16))
    vhd16 <- vhd16[, vhd16$libsize > 400]
    # same zoomed region as OSTA ch.16 (central 1/8 x 1/8 box)
    xy <- spatialCoords(vhd16) * scaleFactors(vhd16)
    xs <- range(xy[, 1]); ys <- nrow(imgRaster(vhd16)) - range(xy[, 2])
    box <- c(xs[1] + 4 * diff(xs) / 8, xs[2] - 3 * diff(xs) / 8,
             ys[1] + 3 * diff(ys) / 8, ys[2] - 4 * diff(ys) / 8)
    yy <- nrow(imgRaster(vhd16)) - box[3:4]
    keep <- xy[, 1] > box[1] & xy[, 1] < box[2] & xy[, 2] > yy[1] & xy[, 2] < yy[2]
    vhd16 <- vhd16[, keep]
    counts(vhd16) <- as(counts(vhd16), "dgCMatrix")
    out(vhd16, "m2_vhd16_roi.rds")
    rm(vhd16); gc()
}

# -----------------------------------------------------------------------------
# Module 3 (+ Module 4.1-4.2): Xenium human breast (STexampleData; ch.20-22)
# -----------------------------------------------------------------------------
if ("m3" %in% todo) {
    message("[M3] Xenium breast")
    xen <- Janesick_breastCancer_Xenium_rep1()
    xen$in_tissue <- TRUE
    xen$sample_id <- "Xenium"
    out(xen, "m1_xenium_raw.rds")      # also used in Module 1 and 3.2

    # ---- OSTA ch.20: QC ----
    xen <- quickRnaQc.se(xen, subsets = list())
    nc <- xen$total_counts / xen$cell_area
    ol <- isOutlier(nc, log = TRUE, type = "lower", nmads = 3)
    ex <- ol | xen$control_probe_counts > 0 | xen$control_codeword_counts > 0
    spe <- xen[, !ex]
    rm(xen); gc()

    # cell-type annotations shipped with the OSF copy of this dataset
    pa <- OSTA.data_load("Xenium_HumanBreast1_Janesick", mol = FALSE)
    dir.create(td <- tempfile()); unzip(pa, "annotation.csv", exdir = td)
    df <- read.csv(list.files(td, full.names = TRUE))
    spe$Label <- df$Annotation[match(spe$cell_id, df$Barcode)]
    # ggspavis complains about duplicated coordinate columns in colData
    spe$in_tissue <- 1
    spe$x_centroid <- spe$y_centroid <- NULL
    out(spe, "m3_xenium_qc.rds")

    # ---- OSTA ch.21: normalization, PCA, Banksy, Leiden ----
    set.seed(20000229)
    spe <- normalizeRnaCounts.se(spe)
    spe <- runPca.se(spe, features = rownames(spe), number = 20)
    spe <- computeBanksy(spe, assay_name = "logcounts")
    spe <- runBanksyPCA(spe, npcs = 20, lambda = 0.2)
    reducedDimNames(spe) <- c("PCA_tx", "PCA_sp")
    pcs <- c(Leiden = "PCA_tx", Banksy = "PCA_sp")
    for (k in names(pcs)) {
        spe <- clusterGraph.se(spe, method = "leiden", resolution = 0.7,
            output.name = k, reddim.type = pcs[[k]],
            more.build.args = list(weight.scheme = "jaccard"))
    }
    colLabels(spe) <- spe$Banksy
    # drop the large Banksy neighbour-feature assays to keep the file small
    assays(spe) <- assays(spe)[c("counts", "logcounts")]
    out(spe, "m3_xenium_cl.rds")
    rm(spe); gc()
}

# -----------------------------------------------------------------------------
# Module 4: multi-sample datasets
# -----------------------------------------------------------------------------
if ("m4" %in% todo) {
    message("[M4] Stereo-seq axolotl (DESpace) + IMC pancreas (spicyR)")
    spe <- Wei22_example()
    spatialCoordsNames(spe) <- c("x", "y")
    out(spe, "m4_wei22.rds")

    osf_repo <- osf_retrieve_node("https://osf.io/5n4q3/")
    osf_files <- osf_ls_files(osf_repo, path = "zzz", n_max = Inf,
        pattern = "Damond_noAssays.rds")
    dir.create(td <- tempfile())
    invisible(osf_download(osf_files, path = td))
    spe <- readRDS(file.path(td, list.files(td, ".rds")))
    spe <- spe[, spe$patient_id %in% c(6089, 6180, 6126, 6134, 6228, 6414)]
    out(spe, "m4_damond.rds")
}

message("Done. Files in ", ws_data, ":")
print(data.frame(file = list.files(ws_data),
    MB = round(file.size(list.files(ws_data, full.names = TRUE)) / 2^20, 1)))
