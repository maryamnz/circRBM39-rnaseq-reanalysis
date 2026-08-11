#!/bin/bash
#SBATCH --job-name=star_index
#SBATCH --partition=high_mem
#SBATCH --cpus-per-task=8
#SBATCH --mem=60G
#SBATCH --time=04:00:00
#SBATCH --output=logs/star_index_%j.out
#SBATCH --error=logs/star_index_%j.err

set -euo pipefail

module load STAR/2.7.11b-GCC-14.3.0

# Find repository root automatically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

mkdir -p reference/STAR_index

STAR \
    --runMode genomeGenerate \
    --runThreadN "$SLURM_CPUS_PER_TASK" \
    --genomeDir reference/STAR_index \
    --genomeFastaFiles reference/GRCh38.primary_assembly.genome.fa \
    --sjdbGTFfile reference/gencode.v50.primary_assembly.annotation.gtf \
    --sjdbOverhang 149

echo "STAR genome index completed successfully."
