#!/bin/bash
set -euo pipefail


# Get directory where script lives
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( dirname "$SCRIPT_DIR" )"
# download_genomes.sh
# -------------------
# This script downloads genome assemblies from NCBI using a list of GCF_ or GCA_ accession numbers from file "cleaned_accession.txt"
#extracts FASTA files for downstream analysis.

##################
#ACKNOWLEDGEMENT THAT CHATGPT WAS USED TO ASSIST IN CREATING THIS FILE
#Run from project root folder
# Usage: bash download_genomes.sh
##################


# Requirements: NCBI Datasets CLI tool (https://www.ncbi.nlm.nih.gov/datasets/docs/v2/download-and-install/)
#Installed in local conda environment
#mamba install -c conda-forge ncbi-datasets-cli

###See environment.yml for environment details

# Prior to running, accession file was Cleaned to remove carriage returns and empty lines
 #cat assembly_accessions.txt | tr -d '\r' | sed '/^$/d' > cleaned_accession.txt

# Define input file (each line = one valid accession like GCF_000006945.2)
INPUT_FILE="$PROJECT_ROOT/data/accession_files/cleaned_accession.txt"

# Define output directory for downloaded files
OUTPUT_DIR="$PROJECT_ROOT/data/downloads"
RAW_FASTA_DIR="$PROJECT_ROOT/data/genomes_assembled"

# Create folders if they don't exist
mkdir -p "$OUTPUT_DIR"
mkdir -p "$RAW_FASTA_DIR"

 

# Step 1: Download (if needed)
if [[ -f "$OUTPUT_DIR/genomes.zip" ]]; then
    echo "genomes.zip already exists. Skipping download."
else
    echo "Downloading assemblies listed in $INPUT_FILE..."
    datasets download genome accession \
        --inputfile "$INPUT_FILE" \
        --include genome \
        --filename "$OUTPUT_DIR/genomes.zip"
fi

# Step 2: Unzip (always safe to redo)
echo "Unzipping downloaded genomes..."
unzip -o -q "$OUTPUT_DIR/genomes.zip" -d "$OUTPUT_DIR"

# Step 3: Extract FASTAs
echo "Extracting .fna files..."

rm -f "$RAW_FASTA_DIR"/*.fna
find "$OUTPUT_DIR" -name "*.fna" -exec cp {} "$RAW_FASTA_DIR" \;

echo "Done! FASTA files are in: $RAW_FASTA_DIR"

