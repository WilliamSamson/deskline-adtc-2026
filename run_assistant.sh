#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODEL_FILE="$ROOT_DIR/model/qwen2.5-1.5b-instruct-q4_k_m.gguf"
THREADS="${THREADS:-4}"
CONTEXT_SIZE="${CONTEXT_SIZE:-4096}"
MAX_TOKENS="${MAX_TOKENS:-512}"

usage() {
  printf 'Usage: %s --prompt TEXT | --file PATH | < input.txt\n' "${0##*/}"
}

case "${1:-}" in
  --prompt)
    [[ $# -eq 2 ]] || { usage >&2; exit 2; }
    prompt="$2"
    ;;
  --file)
    [[ $# -eq 2 && -r "$2" ]] || { usage >&2; exit 2; }
    prompt="$(cat -- "$2")"
    ;;
  -h|--help)
    usage
    exit 0
    ;;
  "")
    [[ ! -t 0 ]] || { usage >&2; exit 2; }
    prompt="$(cat)"
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac

[[ -n "${prompt//[[:space:]]/}" ]] || { printf 'Input is empty.\n' >&2; exit 2; }
[[ -f "$MODEL_FILE" ]] || { printf 'Model is missing; run bash download_model.sh first.\n' >&2; exit 1; }
command -v llama-cli >/dev/null 2>&1 || { printf 'llama-cli is not available in PATH.\n' >&2; exit 1; }

system_prompt='You are an offline education operations assistant. Use only the supplied material. Preserve dates, roles, requirements, and uncertainty. Do not invent missing policy or curriculum facts. Return the requested structure directly.'

exec llama-cli \
  --model "$MODEL_FILE" \
  --device none \
  --n-gpu-layers 0 \
  --threads "$THREADS" \
  --threads-batch "$THREADS" \
  --ctx-size "$CONTEXT_SIZE" \
  --predict "$MAX_TOKENS" \
  --temp 0.2 \
  --system-prompt "$system_prompt" \
  --prompt "$prompt" \
  --single-turn \
  --simple-io \
  --no-display-prompt
