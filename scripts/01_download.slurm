#!/bin/bash
#SBATCH --job-name=sra_download
#SBATCH --partition=compute_all
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=06:00:00
#SBATCH --output=logs/sra_download_%j.out
#SBATCH --error=logs/sra_download_%j.err

set -euo pipefail

# Load SRA Toolkit
module load SRA-Toolkit/3.2.1-gompi-2025b

# Find the repository root automatically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

# Create output directories if needed
mkdir -p raw_data logs

# Download and convert each SRA run listed in the metadata file
while read -r run condition
do
    # Skip the header row
    if [[ "$run" == "run" ]]; then
        continue
    fi

    echo "Processing $run ($condition)"

    # Skip samples that have already been converted successfully
    if [[ -s "raw_data/${run}_1.fastq" && -s "raw_data/${run}_2.fastq" ]]; then
        echo "$run already exists. Skipping."
        continue
    fi

    prefetch "$run"

    fasterq-dump "$run" \
        --split-files \
        -e "$SLURM_CPUS_PER_TASK" \
        --outdir raw_data

    echo "Completed $run"

done < metadata/samples.tsv

echo "All SRA downloads completed successfully."
