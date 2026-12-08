#!/usr/bin/env bash
# Convert the merged model (pushed from Colab by models/merge_lora_colab.ipynb) to MLX 4-bit on the Mac.
#
#   bash models/convert_mlx.sh            # convert only -> models/mlx/qwen3-1.7b-id-ms-assistant-4bit
#   bash models/convert_mlx.sh --upload   # convert and upload to the Hub
#
# Needs the venv from README (pip install mlx-lm==0.32.2 transformers==5.24.1).
# Disk: downloads the ~3.4 GB bf16 merged model into ~/.cache/huggingface once and writes ~1 GB of 4-bit weights.
# Delete the bf16 download afterwards with --clean-cache (the 4-bit folder is all the app and eval need).
set -euo pipefail
cd "$(dirname "$0")/.."

MERGED="${MERGED:-vvzzen/qwen3-1.7b-id-ms-assistant-merged}"
OUT="${OUT:-models/mlx/qwen3-1.7b-id-ms-assistant-4bit}"
UPLOAD_REPO="${UPLOAD_REPO:-vvzzen/qwen3-1.7b-id-ms-assistant-mlx-4bit}"
PY=".venv/bin"

upload=0; clean=0
for a in "$@"; do
  case "$a" in
    --upload) upload=1 ;;
    --clean-cache) clean=1 ;;
    *) echo "unknown flag $a"; exit 2 ;;
  esac
done

if [ -d "$OUT" ]; then
  echo "$OUT exists; delete it first to re-convert"; exit 1
fi
mkdir -p "$(dirname "$OUT")"

"$PY/mlx_lm.convert" --model "$MERGED" --mlx-path "$OUT" -q --q-bits 4 --q-group-size 64

du -sh "$OUT"
# Smoke test: one command, greedy, the real system prompt.
"$PY/python" eval/run_mlx_eval.py --model "$OUT" --limit 3 --out "${TMPDIR:-/tmp}/mlx_smoke.jsonl"

# Upload with the hf CLI (mlx_lm.convert --upload-repo calls HfApi.upload_large_folder, which huggingface_hub 2.x removed).
if [ "$upload" = 1 ]; then
  "$PY/hf" upload "$UPLOAD_REPO" "$OUT" . --commit-message "Upload MLX 4-bit conversion"
fi

if [ "$clean" = 1 ]; then
  cache="${HF_HOME:-$HOME/.cache/huggingface}/hub/models--${MERGED//\//--}"
  echo "removing bf16 download $cache"
  rm -rf "$cache"
fi
