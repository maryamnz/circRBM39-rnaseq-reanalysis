#!/bin/bash
#SBATCH --job-name=heatmap
#SBATCH --partition=compute_all
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=01:00:00
#SBATCH --output=logs/heatmap_%j.out
#SBATCH --error=logs/heatmap_%j.err

set -euo pipefail

module purge
module load R-bundle-Bioconductor/3.22-foss-2025b-R-4.5.2

# Find repository root automatically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

Rscript scripts/11_heatmap.R

echo "Heatmap SLURM job completed successfully."
