#!/usr/bin/env bash

# Common utilities for JSON processing scripts
# Source this file in other scripts: source utils.sh

set -euo pipefail

# Validate that a file exists
validate_input_file() {
  local file="$1"
  if [[ ! -f "$file" ]]; then
    echo "❌ Input file not found: $file" >&2
    exit 1
  fi
}

# Setup output file handling with temp file support
# Usage: setup_output_file INPUT_FILE OUTPUT_FILE
# Sets global variables: FINAL_OUTPUT, TMP_FILE (if needed)
setup_output_file() {
  local input_file="$1"
  local output_file="$2"
  
  # Create temp file if input and output are the same
  if [[ "$input_file" == "$output_file" ]]; then
    TMP_FILE="$(mktemp)"
    FINAL_OUTPUT="$TMP_FILE"
  else
    FINAL_OUTPUT="$output_file"
  fi
}

# Finalize output file (move temp file if needed)
# Usage: finalize_output_file INPUT_FILE OUTPUT_FILE
finalize_output_file() {
  local input_file="$1"
  local output_file="$2"
  
  # Overwrite original if needed
  if [[ "$input_file" == "$output_file" && -n "${TMP_FILE:-}" ]]; then
    mv "$TMP_FILE" "$input_file"
  fi
}

# Validate that a parameter is not empty
validate_required_param() {
  local param_value="$1"
  local param_name="$2"
  
  if [[ -z "$param_value" ]]; then
    echo "❌ $param_name must be provided." >&2
    exit 1
  fi
}

# Validate that a number is a positive integer
validate_positive_integer() {
  local value="$1"
  local param_name="$2"
  
  if ! [[ "$value" =~ ^[0-9]+$ ]]; then
    echo "❌ $param_name must be a positive integer. Got: $value" >&2
    exit 1
  fi
}

# Clean up temp file on script exit
cleanup_temp_file() {
  if [[ -n "${TMP_FILE:-}" && -f "$TMP_FILE" ]]; then
    rm -f "$TMP_FILE"
  fi
}

# Set up cleanup trap
setup_cleanup_trap() {
  trap cleanup_temp_file EXIT
}
