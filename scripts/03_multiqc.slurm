#!/bin/bash
#SBATCH --job-name=multiqc_raw
#SBATCH --partition=compute_all
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=01:00:00
#SBATCH --output=logs/multiqc_raw_%j.out
#SBATCH --error=logs/multiqc_raw_%j.err

set -euo pipefail

# Load Conda
module load Miniconda3/24.7.1-0
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate rnaseq_qc

# Find repository root automatically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

# Create MultiQC output directory
mkdir -p results/qc/multiqc

# Summarize all FastQC reports
multiqc \
    results/qc/fastqc \
    --outdir results/qc/multiqc

echo "MultiQC completed successfully."
