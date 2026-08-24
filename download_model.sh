#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODEL_DIR="$ROOT_DIR/model"
MODEL_FILE="$MODEL_DIR/qwen2.5-1.5b-instruct-q4_k_m.gguf"
PARTIAL_FILE="$MODEL_FILE.partial"
MODEL_URL="https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/qwen2.5-1.5b-instruct-q4_k_m.gguf"
EXPECTED_SIZE="1117320736"
EXPECTED_SHA256="6a1a2eb6d15622bf3c96857206351ba97e1af16c30d7a74ee38970e434e9407e"

verify_model() {
  local file="$1"
  [[ -f "$file" ]] || return 1
  [[ "$(stat -c '%s' "$file")" == "$EXPECTED_SIZE" ]] || return 1
  [[ "$(sha256sum "$file" | awk '{print $1}')" == "$EXPECTED_SHA256" ]] || return 1
  [[ "$(head -c 4 "$file")" == "GGUF" ]] || return 1
}

mkdir -p "$MODEL_DIR"

if verify_model "$MODEL_FILE"; then
  printf 'Verified model already present: %s\n' "$MODEL_FILE"
  exit 0
fi

if [[ -f "$MODEL_FILE" ]]; then
  printf 'Existing model failed integrity checks; preserving it as %s.invalid\n' "$MODEL_FILE" >&2
  mv "$MODEL_FILE" "$MODEL_FILE.invalid"
fi

printf 'Downloading model to %s\n' "$MODEL_FILE"
if command -v curl >/dev/null 2>&1; then
  curl --fail --location --continue-at - --output "$PARTIAL_FILE" "$MODEL_URL"
elif command -v wget >/dev/null 2>&1; then
  wget --continue --output-document="$PARTIAL_FILE" "$MODEL_URL"
else
  printf 'Neither curl nor wget is installed.\n' >&2
  exit 1
fi

if ! verify_model "$PARTIAL_FILE"; then
  printf 'Downloaded model failed integrity checks: %s\n' "$PARTIAL_FILE" >&2
  exit 1
fi

mv "$PARTIAL_FILE" "$MODEL_FILE"
printf 'Downloaded and verified: %s\n' "$MODEL_FILE"
