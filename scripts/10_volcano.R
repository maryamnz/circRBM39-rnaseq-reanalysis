suppressPackageStartupMessages({
  library(ggplot2)
})

# -----------------------------
# 1. Settings
# -----------------------------

padj_cutoff <- 0.05
lfc_cutoff <- 1
n_label <- 5
n_top <- 20

input_file <- "results/differential_expression/DESeq2_OE_vs_Control.csv"

if (!file.exists(input_file)) {
  stop("Missing file: ", input_file)
}

# -----------------------------
# 2. Read DESeq2 results
# -----------------------------

res <- read.csv(input_file)

# Remove genes without adjusted p-values
res <- res[!is.na(res$padj), ]

# -----------------------------
# 3. Classify significant genes
# -----------------------------

res$status <- "Not significant"

res$status[
  res$padj < padj_cutoff &
  res$log2FoldChange >= lfc_cutoff
] <- "Up"

res$status[
  res$padj < padj_cutoff &
  res$log2FoldChange <= -lfc_cutoff
] <- "Down"

res$status <- factor(
  res$status,
  levels = c("Down", "Not significant", "Up")
)

cat("Upregulated genes:", sum(res$status == "Up"), "\n")
cat("Downregulated genes:", sum(res$status == "Down"), "\n")

# -----------------------------
# 4. Select genes for labeling
# -----------------------------

up_genes <- res[res$status == "Up", ]
down_genes <- res[res$status == "Down", ]

up_genes <- up_genes[order(up_genes$padj), ]
down_genes <- down_genes[order(down_genes$padj), ]

top_up_labels <- head(up_genes$gene_name, n_label)
top_down_labels <- head(down_genes$gene_name, n_label)

# RBM39 is included because it is directly related to the
# circRBM39 overexpression experiment.
label_genes <- unique(c(
  "RBM39",
  top_up_labels,
  top_down_labels
))

res$label <- ifelse(
  !is.na(res$gene_name) &
  res$gene_name %in% label_genes,
  res$gene_name,
  ""
)

cat("Genes labeled on volcano plot:\n")
print(label_genes)

# -----------------------------
# 5. Volcano plot
# -----------------------------

dir.create(
  "results/figures",
  recursive = TRUE,
  showWarnings = FALSE
)

p <- ggplot(
  res,
  aes(
    x = log2FoldChange,
    y = -log10(pmax(padj, .Machine$double.xmin)),
    color = status
  )
) +
  geom_point(alpha = 0.6, size = 1.5) +
  geom_text(
    data = res[res$label != "", ],
    aes(label = label),
    vjust = -0.8,
    size = 3,
    check_overlap = TRUE,
    show.legend = FALSE
  ) +
  geom_vline(
    xintercept = c(-lfc_cutoff, lfc_cutoff),
    linetype = "dashed"
  ) +
  geom_hline(
    yintercept = -log10(padj_cutoff),
    linetype = "dashed"
  ) +
  labs(
    title = "circRBM39 OE vs Control",
    x = "log2 Fold Change",
    y = "-log10 adjusted p-value",
    color = "Status"
  ) +
  theme_bw()

ggsave(
  "results/figures/Volcano_OE_vs_Control.pdf",
  plot = p,
  width = 7,
  height = 6
)

# -----------------------------
# 6. Save top DE gene tables
# -----------------------------

top20_up <- head(up_genes, n_top)
top20_down <- head(down_genes, n_top)

output_columns <- c(
  "Geneid",
  "gene_name",
  "gene_type",
  "baseMean",
  "log2FoldChange",
  "padj"
)

write.csv(
  top20_up[, output_columns],
  "results/differential_expression/Top20_upregulated.csv",
  row.names = FALSE
)

write.csv(
  top20_down[, output_columns],
  "results/differential_expression/Top20_downregulated.csv",
  row.names = FALSE
)

cat("Volcano plot and top-gene tables completed successfully.\n")
