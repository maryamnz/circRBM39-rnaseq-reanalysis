#!/bin/bash
#SBATCH --job-name=fastqc_raw
#SBATCH --partition=compute_all
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=04:00:00
#SBATCH --output=logs/fastqc_raw_%j.out
#SBATCH --error=logs/fastqc_raw_%j.err

set -euo pipefail

# Load Conda
module load Miniconda3/24.7.1-0
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate rnaseq_qc

# Find repository root automatically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

# Create QC output directory
mkdir -p results/qc/fastqc

# Run FastQC on all paired-end FASTQ files
fastqc \
    --threads "$SLURM_CPUS_PER_TASK" \
    --outdir results/qc/fastqc \
    raw_data/*.fastq

echo "FastQC completed successfully."
