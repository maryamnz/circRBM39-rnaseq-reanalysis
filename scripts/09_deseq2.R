suppressPackageStartupMessages({
  library(DESeq2)
  library(ggplot2)
})

# -----------------------------
# 1. Input files
# -----------------------------

count_file <- "counts/gene_counts.txt"
metadata_file <- "metadata/samples.tsv"
annotation_file <- "reference/gencode.v50.gene_annotation.tsv"

if (!file.exists(count_file)) stop("Missing file: ", count_file)
if (!file.exists(metadata_file)) stop("Missing file: ", metadata_file)
if (!file.exists(annotation_file)) stop("Missing file: ", annotation_file)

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

# Convert BAM paths to SRA run IDs
colnames(count_matrix) <- sub(
  "alignment/(SRR[0-9]+)/.*",
  "\\1",
  colnames(count_matrix)
)

# -----------------------------
# 3. Read sample metadata
# -----------------------------

metadata <- read.delim(
  metadata_file,
  header = TRUE
)

rownames(metadata) <- metadata$run

# Verify that metadata and count matrix contain the same samples
if (!all(colnames(count_matrix) %in% rownames(metadata))) {
  stop("Sample names in count matrix and metadata do not match.")
}

metadata <- metadata[colnames(count_matrix), , drop = FALSE]

metadata$condition <- factor(
  metadata$condition,
  levels = c("Control", "circRBM39_OE")
)

# -----------------------------
# 4. Filter low-count genes
# -----------------------------

keep <- rowSums(count_matrix) >= 10
count_matrix <- count_matrix[keep, ]

cat("Genes retained after filtering:", nrow(count_matrix), "\n")

# -----------------------------
# 5. Create and run DESeq2 model
# -----------------------------

dds <- DESeqDataSetFromMatrix(
  countData = count_matrix,
  colData = metadata,
  design = ~ condition
)

dds <- DESeq(dds)

# -----------------------------
# 6. PCA
# -----------------------------

vsd <- vst(dds, blind = FALSE)

dir.create(
  "results/figures",
  recursive = TRUE,
  showWarnings = FALSE
)

pca_data <- plotPCA(
  vsd,
  intgroup = "condition",
  returnData = TRUE
)

write.csv(
  pca_data,
  "results/figures/PCA_coordinates.csv"
)

percentVar <- round(100 * attr(pca_data, "percentVar"))

p <- ggplot(
  pca_data,
  aes(
    x = PC1,
    y = PC2,
    color = condition,
    label = name
  )
) +
  geom_point(size = 4) +
  geom_text(vjust = -1, show.legend = FALSE) +
  xlab(paste0("PC1: ", percentVar[1], "% variance")) +
  ylab(paste0("PC2: ", percentVar[2], "% variance")) +
  labs(
    color = "Condition",
    title = "PCA: circRBM39 OE vs Control"
  ) +
  theme_bw()

ggsave(
  "results/figures/PCA_OE_vs_Control.pdf",
  plot = p,
  width = 7,
  height = 5
)

# -----------------------------
# 7. Differential expression
# circRBM39 OE versus Control
# -----------------------------

res <- results(
  dds,
  contrast = c(
    "condition",
    "circRBM39_OE",
    "Control"
  )
)

res <- res[order(res$padj), ]

# -----------------------------
# 8. Add GENCODE gene annotation
# -----------------------------

res_df <- as.data.frame(res)
res_df$Geneid <- rownames(res_df)

annotation <- read.delim(
  annotation_file,
  header = FALSE,
  col.names = c("Geneid", "gene_name", "gene_type")
)

idx <- match(res_df$Geneid, annotation$Geneid)

res_df$gene_name <- annotation$gene_name[idx]
res_df$gene_type <- annotation$gene_type[idx]

res_df <- res_df[, c(
  "Geneid",
  "gene_name",
  "gene_type",
  "baseMean",
  "log2FoldChange",
  "lfcSE",
  "stat",
  "pvalue",
  "padj"
)]

# -----------------------------
# 9. Save results
# -----------------------------

dir.create(
  "results/differential_expression",
  recursive = TRUE,
  showWarnings = FALSE
)

write.csv(
  res_df,
  "results/differential_expression/DESeq2_OE_vs_Control.csv",
  row.names = FALSE
)

print(summary(res))

cat("DESeq2 analysis completed successfully.\n")
