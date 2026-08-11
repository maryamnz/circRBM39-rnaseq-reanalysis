#!/bin/bash
#SBATCH --job-name=featurecounts
#SBATCH --partition=compute_all
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=02:00:00
#SBATCH --output=logs/featurecounts_%j.out
#SBATCH --error=logs/featurecounts_%j.err

set -euo pipefail

module load Miniconda3/24.7.1-0
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate rnaseq_qc

# Find repository root automatically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

mkdir -p counts

# Build BAM list directly from sample metadata
bam_files=()

while read -r run condition
do
    if [[ "$run" == "run" ]]; then
        continue
    fi

    bam="alignment/${run}/${run}_Aligned.sortedByCoord.out.bam"

    if [[ ! -s "$bam" ]]; then
        echo "ERROR: BAM file missing for $run" >&2
        exit 1
    fi

    bam_files+=("$bam")

done < metadata/samples.tsv

# Gene-level counting
# -s 0 = unstranded library, determined using RSeQC infer_experiment.py
featureCounts \
    -T "$SLURM_CPUS_PER_TASK" \
    -p \
    --countReadPairs \
    -s 0 \
    -t exon \
    -g gene_id \
    -a reference/gencode.v50.primary_assembly.annotation.gtf \
    -o counts/gene_counts.txt \
    "${bam_files[@]}"

echo "featureCounts completed successfully."
