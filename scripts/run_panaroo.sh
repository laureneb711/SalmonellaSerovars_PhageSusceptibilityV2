#!/usr/bin/env bash
set -euo pipefail

INPUT_GFF_DIR="results/bakta_annotations"
OUTPUT_DIR="results/panaroo"
THREADS="${THREADS:-4}"
CLEAN_MODE="strict"
LOG_DIR="logs"
ENV_NAME="salmonella_phages"

usage() {
    cat <<EOF
Usage: $(basename "$0") [-i INPUT_GFF_DIR] [-o OUTPUT_DIR] [-t THREADS] [-c CLEAN_MODE]

Runs Panaroo on GFF3 files produced by Bakta.

Options:
  -i  Directory to search recursively for *.gff3 files (default: results/bakta_annotations)
  -o  Output directory for Panaroo results (default: results/panaroo)
  -t  Number of CPU threads (default: 4 or THREADS env var)
  -c  Panaroo clean mode: strict|moderate|sensitive (default: strict)
  -h  Show this help message
EOF
}

while getopts ":i:o:t:c:h" opt; do
    case "$opt" in
        i) INPUT_GFF_DIR="$OPTARG" ;;
        o) OUTPUT_DIR="$OPTARG" ;;
        t) THREADS="$OPTARG" ;;
        c) CLEAN_MODE="$OPTARG" ;;
        h)
            usage
            exit 0
            ;;
        *)
            usage
            exit 1
            ;;
    esac
done

if [[ ! -d "$INPUT_GFF_DIR" ]]; then
    echo "ERROR: Input directory not found: $INPUT_GFF_DIR"
    exit 1
fi

mkdir -p "$OUTPUT_DIR" "$LOG_DIR"

LOG_FILE="$LOG_DIR/panaroo_$(date +%Y%m%d_%H%M%S).log"

if [[ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]]; then
    # shellcheck disable=SC1090
    source "$HOME/miniconda3/etc/profile.d/conda.sh"
    conda activate "$ENV_NAME" || true
fi

if ! command -v panaroo >/dev/null 2>&1; then
    echo "ERROR: panaroo not found on PATH. Activate/install it first."
    exit 1
fi

mapfile -t GFF_FILES < <(find "$INPUT_GFF_DIR" -type f -name "*.gff3" | sort)

if [[ ${#GFF_FILES[@]} -lt 2 ]]; then
    echo "ERROR: Need at least 2 GFF3 files for Panaroo. Found ${#GFF_FILES[@]}."
    exit 1
fi

echo "Found ${#GFF_FILES[@]} GFF3 files."
echo "Running Panaroo..."
echo "Log: $LOG_FILE"

panaroo \
    -i "${GFF_FILES[@]}" \
    -o "$OUTPUT_DIR" \
    -t "$THREADS" \
    --clean-mode "$CLEAN_MODE" \
    --remove-invalid-genes \
    > "$LOG_FILE" 2>&1

echo "Panaroo complete. Output: $OUTPUT_DIR"
