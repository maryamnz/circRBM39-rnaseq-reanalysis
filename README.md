# circRBM39 RNA-seq Reanalysis

Reproducible bulk RNA-seq reanalysis of public paired-end sequencing data comparing **circRBM39 overexpression (circRBM39_OE)** with **Control** samples in MDA-MB-231 cells.

This project demonstrates an end-to-end RNA-seq workflow on an HPC cluster, including raw-read retrieval, quality control, alignment, gene-level quantification, differential expression analysis, and visualization.

## Dataset

Four public RNA-seq runs were analyzed:

| Run | Condition |
|---|---|
| SRR32369873 | circRBM39_OE |
| SRR32369874 | circRBM39_OE |
| SRR32369875 | Control |
| SRR32369876 | Control |

Sample information is stored in:

`metadata/samples.tsv`

Raw FASTQ files are not included in this repository. They can be reproduced from the public SRA accessions using `scripts/01_download.slurm`.

## Data source

This project reanalyzes publicly available RNA-seq data from the NCBI Gene Expression Omnibus (GEO).

- GEO Series: GSE289776
- BioProject: PRJNA1224764
- SRA Study: SRP564377
- Study title: Identification of circRBM39 as a tumor suppressor in breast cancer
- Cell line analyzed here: MDA-MB-231
- Conditions analyzed here: circRBM39 overexpression and Control

The original GEO series contains additional samples. This reanalysis focuses only on the four poly(A)+ RNA-seq libraries corresponding to the circRBM39 overexpression and control experiment.

## Key results

- Raw reads showed high sequence quality and minimal adapter contamination, so no trimming was required.
- STAR uniquely mapped approximately 94% of reads across all four samples.
- featureCounts assigned approximately 80% of input read pairs to genes.
- PCA showed strong separation between circRBM39 overexpression and Control samples, with PC1 explaining approximately 96% of the variance.
- RBM39 showed increased gene-level expression in the circRBM39_OE condition (log2 fold change ≈ 1.78).
- Differential expression results were summarized using PCA, volcano plots, top-gene tables, and a clustered expression heatmap.

## Workflow

```mermaid
flowchart TD
    A[SRA accessions] --> B[FASTQ download]
    B --> C[FastQC]
    C --> D[MultiQC]
    D --> E[STAR alignment]
    E --> F[RSeQC strandedness check]
    F --> G[featureCounts]
    G --> H[DESeq2]
    H --> I[PCA]
    H --> J[Volcano plot]
    H --> K[Top DE genes]
    K --> L[Expression heatmap]


```
## Reference genome

- Genome: human GRCh38 primary assembly
- Annotation: GENCODE release 50
- Read layout: paired-end
- Read length: 150 bp
- STAR `sjdbOverhang`: 149
- Library strandedness: unstranded

Reference files are downloaded reproducibly using:

`scripts/04_download_reference.slurm`

Large genome, annotation, STAR index, FASTQ, and BAM files are excluded from version control.

## Quality control

FastQC and MultiQC were used to evaluate raw sequencing quality.

The libraries showed high per-base sequence quality, low adapter content, and consistent quality profiles across samples. Based on these QC results, no trimming was performed before alignment.

The MultiQC report is available in:

`results/qc/multiqc/multiqc_report.html`

## Alignment

Reads were aligned to the GRCh38 primary assembly using STAR.

Unique alignment rates were approximately 94% across all four libraries:

| Sample | Condition | Unique alignment |
|---|---|---:|
| SRR32369873 | circRBM39_OE | 94.14% |
| SRR32369874 | circRBM39_OE | 93.89% |
| SRR32369875 | Control | 94.34% |
| SRR32369876 | Control | 94.37% |

Alignment statistics are summarized in:

`results/qc/star_alignment_summary.tsv`

## Library strandedness

RSeQC `infer_experiment.py` was used to assess library strandedness.

The four libraries showed approximately equal support for the two possible strand orientations, indicating an unstranded library.

The reproducible strandedness workflow is provided in:

`scripts/07_infer_strandedness.slurm`

## Gene-level quantification

Gene-level counts were generated with featureCounts using GENCODE exon annotations.

Paired-end fragments were counted using an unstranded model (`-s 0`), based on the RSeQC strandedness assessment.

Approximately 80% of input read pairs were assigned to genes across all four samples.

Assignment statistics are summarized in:

`results/qc/featurecounts_assignment_summary.tsv`

## Differential expression

Differential expression was performed with DESeq2 using the comparison:

`circRBM39_OE vs Control`

Therefore:

- positive log2 fold change = higher expression in circRBM39_OE
- negative log2 fold change = higher expression in Control

Genes with fewer than 10 total reads across all samples were removed before differential expression analysis.

For downstream visualization and top-gene selection, differentially expressed genes were defined as:

`adjusted p-value < 0.05` and `|log2FoldChange| >= 1`

Full differential expression results are stored in:

`results/differential_expression/DESeq2_OE_vs_Control.csv`

## PCA

Variance-stabilized expression values were used for principal component analysis.

PC1 explained approximately **96% of the variance** and clearly separated the circRBM39 overexpression samples from the Control samples.

The PCA output is stored in:

`results/figures/PCA_OE_vs_Control.pdf`

## Volcano plot

The volcano plot summarizes fold change and statistical significance for the circRBM39_OE versus Control comparison.

RBM39 is labeled together with reproducibly selected top upregulated and downregulated genes.

Significance criteria:

- adjusted p-value < 0.05
- absolute log2 fold change >= 1

Output:

`results/figures/Volcano_OE_vs_Control.pdf`

## Top differentially expressed genes

The top 20 upregulated and top 20 downregulated genes were ranked by adjusted p-value after applying the significance thresholds above.

Tables are stored in:

`results/differential_expression/Top20_upregulated.csv`

`results/differential_expression/Top20_downregulated.csv`

## Heatmap

The heatmap contains the top 20 upregulated and top 20 downregulated genes.

Variance-stabilized expression values were scaled independently for each gene before hierarchical clustering.

Because each row is scaled separately, heatmap colors represent relative expression patterns within each gene rather than absolute expression differences between genes.

Output:

`results/figures/Heatmap_Top20_Up_Down.pdf`

## Repository structure

```text
circRBM39-rnaseq-reanalysis/
├── metadata/
│   └── samples.tsv
├── scripts/
│   ├── 01_download.slurm
│   ├── 02_fastqc.slurm
│   ├── 03_multiqc.slurm
│   ├── 04_download_reference.slurm
│   ├── 05_star_index.slurm
│   ├── 06_star_align.slurm
│   ├── 07_infer_strandedness.slurm
│   ├── 08_featurecounts.slurm
│   ├── 09_deseq2.R
│   ├── 09_deseq2.slurm
│   ├── 10_volcano.R
│   ├── 10_volcano.slurm
│   ├── 11_heatmap.R
│   └── 11_heatmap.slurm
├── environment/
│   ├── rnaseq_qc.yml
│   ├── rseqc.yml
│   └── software_versions.tsv
├── results/
│   ├── differential_expression/
│   ├── figures/
│   └── qc/
├── docs/
├── .gitignore
└── README.md
## Software and environments

Major software used in this workflow includes:

- SRA Toolkit
- FastQC
- MultiQC
- STAR
- SAMtools
- RSeQC
- featureCounts
- R
- DESeq2
- ggplot2
- pheatmap

Exact versions used in the analysis are recorded in:

`environment/software_versions.tsv`

Conda environments are documented in:

`environment/rnaseq_qc.yml`

`environment/rseqc.yml`

## Reproducibility

The workflow is designed for execution with SLURM on an HPC system.

Scripts use relative project paths instead of user-specific absolute paths.

Large sequencing files, reference files, STAR indices, and BAM files are generated locally and excluded from version control.

Because the workflow begins with public SRA accessions, the raw sequencing data can be retrieved reproducibly without storing FASTQ files on GitHub.

## Interpretation note

This workflow performs conventional gene-level bulk RNA-seq analysis.

Although the experimental condition is labeled `circRBM39_OE`, featureCounts gene-level quantification does not specifically measure circular RNA back-splice junctions.

A dedicated circRNA analysis would require circRNA-specific detection and junction-level quantification methods.

## Project purpose

This repository demonstrates a reproducible end-to-end bulk RNA-seq workflow including public-data retrieval, quality control, HPC job management, read alignment, gene quantification, differential expression analysis, and visualization.


## License

Code and workflow materials in this repository are released under the MIT License. See `LICENSE`.

The original sequencing data are publicly available through NCBI GEO/SRA and remain subject to the terms and attribution requirements of the original data source.
