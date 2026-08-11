#!/bin/bash
#SBATCH --job-name=star_align
#SBATCH --partition=high_mem
#SBATCH --cpus-per-task=8
#SBATCH --mem=50G
#SBATCH --time=08:00:00
#SBATCH --output=logs/star_align_%j.out
#SBATCH --error=logs/star_align_%j.err

set -euo pipefail

module load STAR/2.7.11b-GCC-14.3.0
module load SAMtools/1.22.1-GCC-14.3.0

# Find repository root automatically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

mkdir -p alignment

while read -r run condition
do
    # Skip metadata header
    if [[ "$run" == "run" ]]; then
        continue
    fi

    echo "Aligning $run ($condition)"

    R1="raw_data/${run}_1.fastq"
    R2="raw_data/${run}_2.fastq"
    OUTDIR="alignment/${run}"
    BAM="${OUTDIR}/${run}_Aligned.sortedByCoord.out.bam"

    # Make sure both FASTQ files exist
    if [[ ! -s "$R1" || ! -s "$R2" ]]; then
        echo "ERROR: FASTQ files missing for $run" >&2
        exit 1
    fi

    mkdir -p "$OUTDIR"

    # Skip completed alignments
    if [[ -s "$BAM" ]]; then
        echo "$run alignment already exists. Skipping."
        continue
    fi

    STAR \
        --runThreadN "$SLURM_CPUS_PER_TASK" \
        --genomeDir reference/STAR_index \
        --readFilesIn "$R1" "$R2" \
        --outFileNamePrefix "${OUTDIR}/${run}_" \
        --outSAMtype BAM SortedByCoordinate

    # Create BAM index
    samtools index \
        -@ "$SLURM_CPUS_PER_TASK" \
        "$BAM"

    echo "Completed $run"

done < metadata/samples.tsv

echo "All STAR alignments completed successfully."
