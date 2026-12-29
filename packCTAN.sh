#!/bin/bash
# Builds the manual and packs the CTAN upload: register-transfer-level.zip
# Needs latexmk (with pdflatex) and zip.
set -euo pipefail

cd "$(dirname "$0")"

PKG_NAME="register-transfer-level"
ZIP_NAME="${PKG_NAME}.zip"

for tool in latexmk zip; do
	if ! command -v "$tool" >/dev/null; then
		echo "packCTAN.sh: '$tool' not found" >&2
		exit 1
	fi
done

# Rebuild the manual so the packed PDF matches the sources. The build runs in
# a temporary directory, so no auxiliary files are left in doc/.
BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT
mkdir -p "$BUILD_DIR/chapters"
(
	cd doc
	latexmk -pdf -interaction=nonstopmode -halt-on-error \
		-outdir="$BUILD_DIR" "${PKG_NAME}.tex"
)
cp "$BUILD_DIR/${PKG_NAME}.pdf" "${PKG_NAME}.pdf"

rm -rf "$PKG_NAME" "$ZIP_NAME"
mkdir -p "$PKG_NAME"

cp README.md LICENSE "${PKG_NAME}.sty" "${PKG_NAME}.pdf" "$PKG_NAME/"
cp -r doc examples "$PKG_NAME/"

# Remove build leftovers and hidden files from the copy.
find "$PKG_NAME" -type f \( \
	-name "*.aux" -o -name "*.log" -o -name "*.out" -o -name "*.toc" \
	-o -name "*.fdb_latexmk" -o -name "*.fls" -o -name "*.listing" \
	-o -name "*.idx" -o -name "*.ind" -o -name "*.ilg" -o -name "*.xml" \
	-o -name "*.gz" -o -name "*.bcf" -o -name "*.bbl" -o -name "*.blg" \
	-o -name ".*" \) -delete

zip -r "$ZIP_NAME" "$PKG_NAME/"
