#!/bin/bash
#SBATCH --job-name=deseq2
#SBATCH --partition=compute_all
#SBATCH --cpus-per-task=2
#SBATCH --mem=16G
#SBATCH --time=02:00:00
#SBATCH --output=logs/deseq2_%j.out
#SBATCH --error=logs/deseq2_%j.err

set -euo pipefail

module purge
module load R-bundle-Bioconductor/3.22-foss-2025b-R-4.5.2

# Find repository root automatically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

Rscript scripts/09_deseq2.R

echo "DESeq2 SLURM job completed successfully."
