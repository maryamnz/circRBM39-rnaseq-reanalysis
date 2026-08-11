#!/bin/bash
#SBATCH --job-name=strandedness
#SBATCH --partition=compute_all
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=02:00:00
#SBATCH --output=logs/strandedness_%j.out
#SBATCH --error=logs/strandedness_%j.err

set -euo pipefail

module load Miniconda3/24.7.1-0
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate rseqc_env

# Find repository root automatically
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

mkdir -p reference/rseqc
mkdir -p results/qc/strandedness

GTF="reference/gencode.v50.primary_assembly.annotation.gtf"
GENEPRED="reference/rseqc/gencode.v50.genePred"
BED="reference/rseqc/gencode.v50.bed"

# Convert GENCODE annotation to BED12 format required by RSeQC
if [[ ! -s "$BED" ]]; then
    gtfToGenePred "$GTF" "$GENEPRED"
    genePredToBed "$GENEPRED" "$BED"
fi

# Infer library strandedness for each sample
while read -r run condition
do
    [[ "$run" == "run" ]] && continue

    BAM="alignment/${run}/${run}_Aligned.sortedByCoord.out.bam"
    OUT="results/qc/strandedness/${run}_infer_experiment.txt"

    if [[ ! -s "$BAM" ]]; then
        echo "ERROR: BAM file missing for $run" >&2
        exit 1
    fi

    echo "Checking strandedness for $run ($condition)"

    infer_experiment.py \
        -r "$BED" \
        -i "$BAM" \
        > "$OUT"

done < metadata/samples.tsv

echo "RSeQC strandedness assessment completed successfully."
