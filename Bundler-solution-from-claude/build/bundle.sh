#!/bin/bash

# Script Bundler - Combines bash scripts into single executable
# Usage: ./bundle.sh <main_script> <output_file>

set -euo pipefail

MAIN_SCRIPT="$1"
OUTPUT_FILE="$2"
PROCESSED_FILES=()
TEMP_DIR=$(mktemp -d)

cleanup() {
    rm -rf "$TEMP_DIR"
}
trap cleanup EXIT

# Function to extract and process source statements
extract_sources() {
    local file="$1"
    local base_dir="$(dirname "$file")"
    
    # Find all source statements (handle various formats)
    grep -E '^\s*(source|\.)\s+' "$file" | while read -r line; do
        # Extract the sourced file path
        sourced_file=$(echo "$line" | sed -E 's/^\s*(source|\.)\s+["'"'"']?([^"'"'"'\s]+)["'"'"']?.*/\2/')
        
        # Handle relative paths
        if [[ "$sourced_file" != /* ]]; then
            sourced_file="$base_dir/$sourced_file"
        fi
        
        # Resolve the full path
        if [[ -f "$sourced_file" ]]; then
            echo "$(realpath "$sourced_file")"
        else
            echo "Warning: Cannot find sourced file: $sourced_file" >&2
        fi
    done
}

# Function to recursively process a file and its dependencies
process_file() {
    local file="$1"
    local real_path="$(realpath "$file")"
    
    # Skip if already processed
    for processed in "${PROCESSED_FILES[@]}"; do
        if [[ "$processed" == "$real_path" ]]; then
            return
        fi
    done
    
    echo "Processing: $file" >&2
    PROCESSED_FILES+=("$real_path")
    
    # First, process all dependencies
    local sources=($(extract_sources "$file"))
    for source_file in "${sources[@]}"; do
        if [[ -n "$source_file" && -f "$source_file" ]]; then
            process_file "$source_file"
        fi
    done
    
    # Then add this file's content (excluding source statements and shebang)
    echo "# === Content from: $file ===" >> "$TEMP_DIR/bundle.sh"
    sed -E '/^\s*(source|\.)\s+/d; /^#!/d; /^$/N; /^\n$/d' "$file" >> "$TEMP_DIR/bundle.sh"
    echo "" >> "$TEMP_DIR/bundle.sh"
}

# Main bundling logic
main() {
    if [[ ! -f "$MAIN_SCRIPT" ]]; then
        echo "Error: Main script '$MAIN_SCRIPT' not found" >&2
        exit 1
    fi
    
    echo "Bundling script: $MAIN_SCRIPT -> $OUTPUT_FILE"
    
    # Start with shebang
    echo "#!/bin/bash" > "$TEMP_DIR/bundle.sh"
    echo "" >> "$TEMP_DIR/bundle.sh"
    
    # Add bundle metadata
    echo "# Bundled script generated on $(date)" >> "$TEMP_DIR/bundle.sh"
    echo "# Main script: $MAIN_SCRIPT" >> "$TEMP_DIR/bundle.sh"
    echo "" >> "$TEMP_DIR/bundle.sh"
    
    # Process main script and all its dependencies
    process_file "$MAIN_SCRIPT"
    
    # Copy to final location and make executable
    cp "$TEMP_DIR/bundle.sh" "$OUTPUT_FILE"
    chmod +x "$OUTPUT_FILE"
    
    echo "Bundle created successfully: $OUTPUT_FILE"
    echo "Included files:"
    printf '  %s\n' "${PROCESSED_FILES[@]}"
}

# Validate arguments
if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <main_script> <output_file>"
    echo "Example: $0 src/deploy.sh dist/deploy"
    exit 1
fi

main