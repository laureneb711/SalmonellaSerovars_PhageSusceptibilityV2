#!/usr/bin/env bash
set -euo pipefail

BUSCO_DIR="results/busco"
RAW_OUT="$BUSCO_DIR/busco_raw_summary.txt"
CLEAN_OUT="$BUSCO_DIR/busco_summary.tsv"

echo "Collecting raw BUSCO summaries..."

# Combine all summary lines
grep -H "C:" "$BUSCO_DIR"/*/short_summary*txt > "$RAW_OUT"

echo "Parsing BUSCO summaries..."

# Write header
echo -e "genome\tC\tS\tD\tF\tM" > "$CLEAN_OUT"

for summary in "$BUSCO_DIR"/*/short_summary*txt
do
    genome=$(basename "$(dirname "$summary")")

    line=$(grep "C:" "$summary")

    C=$(echo "$line" | sed -E 's/.*C:([0-9.]+)%.*/\1/')
    S=$(echo "$line" | sed -E 's/.*S:([0-9.]+)%.*/\1/')
    D=$(echo "$line" | sed -E 's/.*D:([0-9.]+)%.*/\1/')
    F=$(echo "$line" | sed -E 's/.*F:([0-9.]+)%.*/\1/')
    M=$(echo "$line" | sed -E 's/.*M:([0-9.]+)%.*/\1/')

    echo -e "$genome\t$C\t$S\t$D\t$F\t$M" >> "$CLEAN_OUT"
done

echo "Done."
echo "Raw summary:   $RAW_OUT"
echo "Parsed summary: $CLEAN_OUT"