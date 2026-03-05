#!/usr/bin/env bash
set -u  # no -e so it doesn't crash whole loop

GENOME_DIR="data/genomes_assembled"
GENOME_LIST="results/high_quality_genomes.txt"
OUTPUT_DIR="results/bakta_annotations"
DB="bakta_db/db-light"

source ~/miniconda3/etc/profile.d/conda.sh
conda activate salmonella_phages

mkdir -p "$OUTPUT_DIR"

while read -r GENOME; do

    [[ -z "$GENOME" ]] && continue

    FASTA="${GENOME_DIR}/${GENOME}.fna"
    OUTDIR="${OUTPUT_DIR}/${GENOME}"
    GFF_FILE="${OUTDIR}/${GENOME}.gff3"

    # Skip if already successfully completed
    if [[ -f "$GFF_FILE" ]]; then
        echo "Skipping $GENOME — already annotated."
        continue
    fi

    if [[ ! -f "$FASTA" ]]; then
        echo "WARNING: FASTA not found for $GENOME"
        continue
    fi

    echo "Annotating $GENOME..."

    bakta \
        --db "$DB" \
        --threads 1 \
        --output "$OUTDIR" \
        --prefix "$GENOME" \
        "$FASTA" \
        > "${OUTDIR}.log" 2>&1

    echo "$GENOME finished."
    echo "----------------------------------"

    # Optional: small pause to help memory settle
    sleep 10

done < "$GENOME_LIST"

echo "All possible genomes processed."