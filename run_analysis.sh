#!/bin/bash

REPO_PATH="$1"
if [ -z "$REPO_PATH" ]; then
  echo "Error: No repository path provided."
  echo "Usage: $0 /path/to/repo"
  exit 1
fi

echo "Code Hotspot Analysis script started."
echo "Analyzing repository at $REPO_PATH"

# Alias for code-maat jar
maat() {
  java -jar /app/code-maat/code-maat.jar "$@"
}

# Use /output for all generated files so they are accessible on the host
OUTPUT_DIR="/output"
mkdir -p "$OUTPUT_DIR"

# STEP 1: gather GIT logs
GIT_LOG_FILE="$OUTPUT_DIR/gitlog.txt"
git -C "$REPO_PATH" log --all --numstat --date=short \
  --pretty=format:'--%h--%ad--%aN' --no-renames \
  --since="1 year ago" -- src/**/*.java > "$GIT_LOG_FILE"
echo "Git log (last 1 year, src/*.java) extracted to $GIT_LOG_FILE"

# STEP 2: find frequency of change
REVISIONS_CSV="$OUTPUT_DIR/repo_revisions.csv"
maat -l "$GIT_LOG_FILE" -c git2 -a revisions > "$REVISIONS_CSV"
echo "Revisions analysis written to $REVISIONS_CSV"

# STEP 3: run complexity analysis (using line of code as metric)
CLOC_CSV="$OUTPUT_DIR/repo_complexity.csv"
(cd "$REPO_PATH" && cloc src --include-lang=Java --unix --by-file --csv --quiet --report-file="$CLOC_CSV")
echo "Line count analysis (Java in src, relative paths) written to $CLOC_CSV"

# Merge revisions and complexity data
MERGED_CSV="$OUTPUT_DIR/merged_comp_freqs.csv"
python3 /app/maat-scripts/merge/merge_comp_freqs.py "$REVISIONS_CSV" "$CLOC_CSV" > "$MERGED_CSV"
echo "Merged data written to $MERGED_CSV"

# Generate hotspots JSON using maat-scripts
HOTSPOTS_JSON="$OUTPUT_DIR/hotspots.json"
python3 /app/maat-scripts/transform/csv_as_enclosure_json.py \
  --structure "$CLOC_CSV" \
  --weights "$REVISIONS_CSV" > "$HOTSPOTS_JSON"
echo "Hotspots JSON written to $HOTSPOTS_JSON"

# Copy hotspots.json to the HTML directory for visualization
cp "$HOTSPOTS_JSON" /app/maat-scripts/transform/hotspots.json

# Copy the HTML page and its JS dependencies to the output folder for export
cp /app/maat-scripts/transform/crime-scene-hotspots.html "$OUTPUT_DIR/crime-scene-hotspots.html"
cp -r /app/maat-scripts/transform/d3 "$OUTPUT_DIR/d3"

echo "HTML page and JS dependencies copied to $OUTPUT_DIR for export."

# Serve the HTML and JSON using Python's HTTP server
cd /app/maat-scripts/transform
python3 -m http.server 8000

tail -f /dev/null