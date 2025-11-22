#!/bin/bash

# Configuración para modelo 72B cuantizado en RTX 5090
NUM_GPUS=1
PORT=61002
MODEL_PATH=${MODEL_PATH:-"miromind-ai/MiroThinker-v1.0-72B"}

export CUDA_VISIBLE_DEVICES=0
export PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

echo "🚀 Lanzando MiroThinker-72B con cuantización..."
echo "=========================================="
echo "   GPU: RTX 5090 (24GB VRAM)"
echo "   Modelo: $MODEL_PATH"
echo "   Cuantización: AWQ/GPTQ (automática)"
echo "   Puerto: $PORT"
echo "=========================================="
echo ""
echo "⚠️  NOTA: Para el modelo 72B, se recomienda usar cuantización"
echo "    Si encuentras errores de memoria, considera usar el modelo 30B"
echo "=========================================="

python3 -m sglang.launch_server \
    --model-path $MODEL_PATH \
    --tp $NUM_GPUS \
    --dp 1 \
    --host 0.0.0.0 \
    --port $PORT \
    --trust-remote-code \
    --quantization awq \
    --mem-fraction-static 0.88 \
    --max-running-requests 128 \
    --max-total-tokens 262144 \
    --enable-torch-compile \
    --cuda-graph-max-bs 64 \
    --disable-radix-cache false \
    --chunked-prefill-size 8192
