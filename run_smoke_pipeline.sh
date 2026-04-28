#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
OUTPUT_ROOT="${OUTPUT_ROOT:-$SCRIPT_DIR/smoke_outputs_full_pipeline}"
OUTPUT_DIR="$OUTPUT_ROOT/smoke_run_$TIMESTAMP"
PYTHON_BIN="${PYTHON_BIN:-/home/nidhi/miniconda3/envs/td_gs_atari/bin/python}"
HEATMAP_SEED="${HEATMAP_SEED:-1}"

mkdir -p "$OUTPUT_DIR"

echo "Output directory: $OUTPUT_DIR"
echo "[1/3] Running smoke benchmark grid search, then final smoke comparison"
"$PYTHON_BIN" main.py train \
  --output-dir "$OUTPUT_DIR" \
  --grid-search \
  --seeds 1 \
  --total-agent-steps 2000 \
  --learning-starts 100 \
  --target-update-interval 200 \
  --train-frequency 4 \
  --batch-size 32 \
  --replay-capacity 5000 \
  --evaluation-episodes 1 \
  --heatmap-batch-size 24 \
  --sgd-lr-values 1e-4 \
  --proposed-gamma-base-values 1e-4 \
  --proposed-alpha-values 0.05 \
  --proposed-rho-values 1.0 \
  --grad-clip-sgd-lr-values 1e-4 \
  --grad-clip-sgd-clip-values 1.0 \
  --rmsprop-layernorm-lr-values 2.5e-4

echo "[2/3] Building summaries and bar plots"
"$PYTHON_BIN" main.py bars --run-summary-csv "$OUTPUT_DIR/run_summary.csv" --output-dir "$OUTPUT_DIR"

echo "[3/3] Building grouped heatmaps"
"$PYTHON_BIN" main.py heatmaps --run-summary-csv "$OUTPUT_DIR/run_summary.csv" --output-dir "$OUTPUT_DIR" --seed "$HEATMAP_SEED"

echo "Smoke pipeline finished successfully"
echo "Results saved to: $OUTPUT_DIR"