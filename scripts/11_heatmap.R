suppressPackageStartupMessages({
  library(DESeq2)
  library(pheatmap)
})

# -----------------------------
# 1. Input files
# -----------------------------

count_file <- "counts/gene_counts.txt"
metadata_file <- "metadata/samples.tsv"
top_up_file <- "results/differential_expression/Top20_upregulated.csv"
top_down_file <- "results/differential_expression/Top20_downregulated.csv"

required_files <- c(
  count_file,
  metadata_file,
  top_up_file,
  top_down_file
)

missing_files <- required_files[!file.exists(required_files)]

if (length(missing_files) > 0) {
  stop(
    "Missing required file(s): ",
    paste(missing_files, collapse = ", ")
  )
}

# -----------------------------
# 2. Read featureCounts output
# -----------------------------

counts <- read.delim(
  count_file,
  comment.char = "#",
  check.names = FALSE
)

count_matrix <- counts[, c(
  "Geneid",
  grep("Aligned.sortedByCoord.out.bam", colnames(counts), value = TRUE)
)]

rownames(count_matrix) <- count_matrix$Geneid
count_matrix$Geneid <- NULL

colnames(count_matrix) <- sub(
  "alignment/(SRR[0-9]+)/.*",
  "\\1",
  colnames(count_matrix)
)

# -----------------------------
# 3. Read metadata
# -----------------------------

metadata <- read.delim(
  metadata_file,
  header = TRUE
)

rownames(metadata) <- metadata$run

if (!all(colnames(count_matrix) %in% rownames(metadata))) {
  stop("Sample names in count matrix and metadata do not match.")
}

metadata <- metadata[colnames(count_matrix), , drop = FALSE]

metadata$condition <- factor(
  metadata$condition,
  levels = c("Control", "circRBM39_OE")
)

# -----------------------------
# 4. Build DESeq2 object and transform counts
# -----------------------------

dds <- DESeqDataSetFromMatrix(
  countData = count_matrix,
  colData = metadata,
  design = ~ condition
)

keep <- rowSums(counts(dds)) >= 10
dds <- dds[keep, ]

vsd <- vst(dds, blind = FALSE)

# -----------------------------
# 5. Read top DE gene tables
# -----------------------------

top_up <- read.csv(top_up_file)
top_down <- read.csv(top_down_file)

selected_genes <- unique(c(
  top_up$Geneid,
  top_down$Geneid
))

selected_genes <- selected_genes[
  selected_genes %in% rownames(vsd)
]

if (length(selected_genes) == 0) {
  stop("No selected genes were found in the transformed count matrix.")
}

# -----------------------------
# 6. Extract expression matrix
# -----------------------------

mat <- assay(vsd)[selected_genes, , drop = FALSE]

gene_labels <- c(
  top_up$gene_name,
  top_down$gene_name
)

names(gene_labels) <- c(
  top_up$Geneid,
  top_down$Geneid
)

row_labels <- gene_labels[rownames(mat)]

row_labels[
  is.na(row_labels) |
  row_labels == ""
] <- rownames(mat)[
  is.na(row_labels) |
  row_labels == ""
]

rownames(mat) <- make.unique(row_labels)

# -----------------------------
# 7. Scale expression by gene
# -----------------------------

mat_scaled <- t(scale(t(mat)))

# -----------------------------
# 8. Column annotation
# -----------------------------

annotation_col <- data.frame(
  condition = metadata$condition
)

rownames(annotation_col) <- rownames(metadata)

# -----------------------------
# 9. Save heatmap
# -----------------------------

dir.create(
  "results/figures",
  recursive = TRUE,
  showWarnings = FALSE
)

pdf(
  "results/figures/Heatmap_Top20_Up_Down.pdf",
  width = 8,
  height = 12
)

pheatmap(
  mat_scaled,
  annotation_col = annotation_col,
  cluster_rows = TRUE,
  cluster_cols = TRUE,
  show_rownames = TRUE,
  show_colnames = TRUE,
  fontsize_row = 8,
  main = "Heatmap of Top 20 Up and Top 20 Down Genes"
)

dev.off()

cat("Heatmap completed successfully.\n")
