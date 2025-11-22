#!/bin/bash

# Configuración optimizada para RTX 5090 + Ryzen 9950X + 128GB RAM
NUM_GPUS=1
PORT=61002

# Modelo a servir (ajusta según tu necesidad)
MODEL_PATH=${MODEL_PATH:-"miromind-ai/MiroThinker-v1.0-30B"}
# Alternativas:
# MODEL_PATH=miromind-ai/MiroThinker-v1.0-8B
# MODEL_PATH=miromind-ai/MiroThinker-v1.0-72B

# Variables de entorno para optimización de GPU
export CUDA_VISIBLE_DEVICES=0
export PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

# Configuración de KV cache y memoria
# RTX 5090 tiene 24GB VRAM, usamos ~85% para KV cache
KV_CACHE_SIZE=0.85

# Batch size optimizado para RTX 5090
MAX_RUNNING_REQUESTS=256
MAX_TOTAL_TOKENS=262144  # 256K context window

echo "🚀 Lanzando servidor SGLang optimizado para RTX 5090..."
echo "=========================================="
echo "   GPU: RTX 5090 (24GB VRAM)"
echo "   CPU: Ryzen 9950X (32 threads)"
echo "   RAM: 128GB"
echo "=========================================="
echo "   Modelo: $MODEL_PATH"
echo "   Puerto: $PORT"
echo "   KV Cache: ${KV_CACHE_SIZE} (85% de VRAM)"
echo "   Max Running Requests: $MAX_RUNNING_REQUESTS"
echo "   Max Total Tokens: $MAX_TOTAL_TOKENS"
echo "=========================================="

python3 -m sglang.launch_server \
    --model-path $MODEL_PATH \
    --tp $NUM_GPUS \
    --dp 1 \
    --host 0.0.0.0 \
    --port $PORT \
    --trust-remote-code \
    --mem-fraction-static $KV_CACHE_SIZE \
    --max-running-requests $MAX_RUNNING_REQUESTS \
    --max-total-tokens $MAX_TOTAL_TOKENS \
    --enable-torch-compile \
    --cuda-graph-max-bs 128 \
    --disable-radix-cache false \
    --chunked-prefill-size 8192 \
    --schedule-policy lpm
