#!/bin/bash
#SBATCH --job-name=download_reference
#SBATCH --partition=compute_all
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=02:00:00
#SBATCH --output=logs/download_reference_%j.out
#SBATCH --error=logs/download_reference_%j.err

set -euo pipefail

# Find repository root automatically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

mkdir -p reference

# GENCODE release 50, human GRCh38 primary assembly
GENOME_URL="https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_50/GRCh38.primary_assembly.genome.fa.gz"
GTF_URL="https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_50/gencode.v50.primary_assembly.annotation.gtf.gz"

wget -c -O reference/GRCh38.primary_assembly.genome.fa.gz "$GENOME_URL"
wget -c -O reference/gencode.v50.primary_assembly.annotation.gtf.gz "$GTF_URL"

gunzip -kf reference/GRCh38.primary_assembly.genome.fa.gz
gunzip -kf reference/gencode.v50.primary_assembly.annotation.gtf.gz

# Create a compact gene annotation table for downstream analysis
awk -F'\t' '$3=="gene" {
    match($9, /gene_id "([^"]+)"/, a);
    match($9, /gene_name "([^"]+)"/, b);
    match($9, /gene_type "([^"]+)"/, c);
    print a[1] "\t" b[1] "\t" c[1]
}' reference/gencode.v50.primary_assembly.annotation.gtf \
> reference/gencode.v50.gene_annotation.tsv
echo "Reference download completed successfully."
