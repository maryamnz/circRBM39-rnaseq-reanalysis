#!/bin/bash
#SBATCH --job-name=volcano
#SBATCH --partition=compute_all
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=00:30:00
#SBATCH --output=logs/volcano_%j.out
#SBATCH --error=logs/volcano_%j.err

set -euo pipefail

module purge
module load R-bundle-Bioconductor/3.22-foss-2025b-R-4.5.2

# Find repository root automatically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

Rscript scripts/10_volcano.R

echo "Volcano SLURM job completed successfully."
