#!/bin/bash

# Usage: ./convert.sh file.org   or   ./convert.sh file.md
# On macOS, you can also use the .command wrapper for drag-and-drop.
# Generates both a PDF (for preview) and a .tex file (for conference submission).

if [ -z "$1" ]; then
    echo "Usage: $0 <file.org | file.md>"
    echo "Drag and drop an .org or .md file onto this script to convert it to PDF."
    read -p "Press any key to exit..." -n 1 -r
    exit 1
fi

# Validate that the input file exists
if [ ! -f "$1" ]; then
    echo "Error: File not found: $1"
    read -p "Press any key to exit..." -n 1 -r
    exit 1
fi

# Validate that the input file is .org or .md
case "$1" in
    *.org|*.md) ;;
    *)
        echo "Error: '$1' is not a supported file type."
        echo "Please provide a .org or .md file."
        read -p "Press any key to exit..." -n 1 -r
        exit 1
        ;;
esac

FILE_NAME=$(basename "$1")
# Resolve to absolute path so output lands next to the input file
INPUT_PATH="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
OUTPUT_PDF="${INPUT_PATH%.*}.pdf"
OUTPUT_TEX="${INPUT_PATH%.*}.tex"
FILE_DIR="$(dirname "$INPUT_PATH")"

echo "Building PDF and LaTeX from $FILE_NAME..."

# Check if Pandoc is installed
if ! command -v pandoc &> /dev/null; then
    echo "Error: Pandoc is not installed or not in PATH."
    echo "Please install it from https://pandoc.org/installing.html"
    read -p "Press any key to exit..." -n 1 -r
    exit 1
fi

# Check if xelatex is installed
if ! command -v xelatex &> /dev/null; then
    echo "Error: xelatex not found."
    echo "Please install a TeX distribution:"
    echo "  macOS:  brew install --cask mactex-no-gui"
    echo "  Linux:  sudo apt install texlive-xetex  (or your distro's equivalent)"
    read -p "Press any key to exit..." -n 1 -r
    exit 1
fi

# Change to the file's directory so relative paths (bib, images) resolve
cd "$FILE_DIR"

# Check if a referenced .bib file exists
# Org-mode uses #+bibliography:, Markdown uses bibliography: in YAML frontmatter
BIB_FILE=$(grep -m1 -iE '^(\+#|#+)?bibliography:' "$INPUT_PATH" | sed 's/^[#+ ]*bibliography:[[:space:]]*//')
if [ -n "$BIB_FILE" ] && [ ! -f "$BIB_FILE" ]; then
    echo "Warning: Bibliography file '$BIB_FILE' not found in $FILE_DIR"
    echo "         Citations may not render correctly."
    echo ""
fi

# Build shared pandoc arguments
SHARED_ARGS=(--citeproc --resource-path="$FILE_DIR")

# Auto-detect a .csl file in the same directory for citation styling
CSL_FILE=$(find "$FILE_DIR" -maxdepth 1 -name '*.csl' -print -quit 2>/dev/null)
if [ -n "$CSL_FILE" ]; then
    echo "Using citation style: $(basename "$CSL_FILE")"
    SHARED_ARGS+=(--csl="$CSL_FILE")
fi

# Generate PDF
echo ""
echo "[1/2] Generating PDF..."
pandoc "$INPUT_PATH" -o "$OUTPUT_PDF" --pdf-engine=xelatex "${SHARED_ARGS[@]}"
PDF_OK=$?

# Generate standalone LaTeX
echo "[2/2] Generating LaTeX..."
pandoc "$INPUT_PATH" -o "$OUTPUT_TEX" --standalone "${SHARED_ARGS[@]}"
TEX_OK=$?

echo ""
if [ $PDF_OK -eq 0 ] && [ $TEX_OK -eq 0 ]; then
    echo "Success!"
    echo "  PDF:   $OUTPUT_PDF"
    echo "  LaTeX: $OUTPUT_TEX"
    # Auto-open the PDF
    if [ "$(uname)" = "Darwin" ]; then
        open "$OUTPUT_PDF"
    elif command -v xdg-open &> /dev/null; then
        xdg-open "$OUTPUT_PDF"
    fi
elif [ $PDF_OK -ne 0 ]; then
    echo "Error: PDF generation failed. Check your file and LaTeX installation."
    if [ $TEX_OK -eq 0 ]; then
        echo "  (LaTeX file was generated successfully: $OUTPUT_TEX)"
    fi
    read -p "Press any key to exit..." -n 1 -r
else
    echo "PDF generated successfully: $OUTPUT_PDF"
    echo "Error: LaTeX generation failed."
    read -p "Press any key to exit..." -n 1 -r
fi
