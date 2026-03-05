#!/usr/bin/env bash 
set -euo pipefail


###
#Script to run basic analyses for Genome Assembly evaluation for Salmonella Phages
#Evaluate the 3 C's as well as we can
#Contiguity - Assembly Stats
#Completeness - BUSCO
#Correctness - no clue!


###Completeness - BUSCO
#install busco 
#mamba install -c conda-forge -c bioconda busco


GENOME_DIR="data/genomes_assembled"
RESULTS_DIR="results"
BUSCO_DIR="$RESULTS_DIR/busco"

mkdir -p "$BUSCO_DIR"

echo "Running BUSCO on genomes..."

if compgen -G "$GENOME_DIR/*.fna" > /dev/null; then

    for genome in "$GENOME_DIR"/*.fna
    do
        base=$(basename "$genome" .fna)
        echo "Processing $base"

        busco \
            -i "$genome" \
            -m genome \
            -l enterobacterales_odb10 \
            --out_path "$BUSCO_DIR" \
            -o "$base" \
            -f
    done

    echo "BUSCO complete."

else
    echo "No .fna files found in $GENOME_DIR"
    exit 1
fi


