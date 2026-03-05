#!/usr/bin/env bash 
set - euo pipefail

###
#Script to run basic analyses for Genome Assembly evaluation for Salmonella Phages
#Evaluate the 3 C's as well as we can
#Contiguity - Assembly Stats
#Completeness - BUSCO
#Correctness - no clue!


#Contiguity - Assembly Stats
#mamba install -c conda-forge -c bioconda assembly-stats

GENOME_DIR="data/genomes_assembled"
RESULTS_DIR="results"
OUTPUT_FILE="$RESULTS_DIR/stats.tsv"

mkdir -p "$RESULTS_DIR"

echo "Running assembly-stats..."

#run assembly stats on the raw assemblies -
#store the output in a text file for later use
#-t --> tab delimited output
#-u --> no header line


# Check that genome files exist
if compgen -G "$GENOME_DIR/*.fna" > /dev/null; then

# Get first genome for header extraction
first_genome=$(ls "$GENOME_DIR"/*.fna | head -n 1)



# Write header
assembly-stats -t "$first_genome" | head -n 1 > "$OUTPUT_FILE"

# Append stats for all genomes
assembly-stats -t -u "$GENOME_DIR"/*.fna >> "$OUTPUT_FILE"

echo "Assembly stats complete."
echo "Output written to $OUTPUT_FILE"

else
    echo "No .fna files found in $GENOME_DIR"
    exit 1
fi