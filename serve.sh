#!/usr/bin/env bash
# Inkling 2 Mini, IQ3_S, vision tower, 64k, fp8 KV, reasoning high.
# 4080 Super: use a llama.cpp CUDA 12 build (b12611 or newer).
set -euo pipefail
cd "$(dirname "$0")"

exec llama-server \
  -m models/Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf \
  --mmproj models/mmproj-Inkling-2-Mini-BF16.gguf \
  --alias inkling-2-mini \
  -ngl 99 \
  -c 65536 \
  -ctk f8_e4m3 \
  -ctv f8_e4m3 \
  --reasoning on \
  --reasoning-effort high \
  --temp 0.8 \
  --top-p 1 \
  --host 127.0.0.1 \
  --port 8080
