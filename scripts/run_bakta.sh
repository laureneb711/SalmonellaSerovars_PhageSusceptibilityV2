#!/usr/bin/env bash
set -euo pipefail

GENOME_DIR="data/genomes_assembled"
GENOME_LIST="results/high_quality_genomes.txt"
OUTPUT_DIR="results/bakta_annotations"

# --------------------------
# ACTIVATE ENVIRONMENT
# --------------------------

echo "Activating conda environment..."
source ~/miniconda3/etc/profile.d/conda.sh
conda activate salmonella_phages

# --------------------------
# CHECK INPUTS
# --------------------------

if [[ ! -f "$GENOME_LIST" ]]; then
    echo "ERROR: Genome list file not found: $GENOME_LIST"
    exit 1
fi

mkdir -p "$OUTPUT_DIR"

echo "Starting Bakta annotation..."
echo "----------------------------------"

# --------------------------
# RUN ANNOTATION
# --------------------------

while read -r GENOME; do
echo "Reading line: '$GENOME'"
    if [[ -z "$GENOME" ]]; then
        continue
    fi

    FASTA="${GENOME_DIR}/${GENOME}.fna"

    if [[ ! -f "$FASTA" ]]; then
        echo "WARNING: FASTA not found for $GENOME — skipping."
        continue
    fi

    echo "Annotating $GENOME..."

    bakta \
        --db bakta_db/ \
        --output "${OUTPUT_DIR}/${GENOME}" \
        --prefix "${GENOME}" \
         "$FASTA" \
        > "${OUTPUT_DIR}/${GENOME}.log" 2>&1

    echo "$GENOME complete."
    echo "----------------------------------"

done < "$GENOME_LIST"

echo "All annotations complete."