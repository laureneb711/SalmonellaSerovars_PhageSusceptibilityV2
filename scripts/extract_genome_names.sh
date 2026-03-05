#!/usr/bin/env bash
set -euo pipefail

OUT="results/genome_name_map.tsv"
echo -e "genome\torganism" > "$OUT"

for file in data/genomes_assembled/*.fna
do
    genome=$(basename "$file" .fna)
    header=$(grep -m 1 "^>" "$file")
    
    # Remove leading >
    header=${header#>}
    
    # Extract organism name (everything after accession)
    organism=$(echo "$header" | cut -d' ' -f2- | cut -d',' -f1)

    echo -e "$genome\t$organism" >> "$OUT"
done