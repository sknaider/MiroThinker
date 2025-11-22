#!/bin/bash

# Script de evaluación optimizado para sistema de alto rendimiento
# RTX 5090 + Ryzen 9950X + 128GB RAM

# Parse environment variables
LLM_MODEL=${LLM_MODEL:-"MiroThinker-v1.0-30B"}
BASE_URL=${BASE_URL:-"http://localhost:61002/v1"}
BENCHMARK_NAME=${BENCHMARK_NAME:-"gaia-validation"}

# Parámetros de configuración optimizados para alto rendimiento
NUM_RUNS=${NUM_RUNS:-8}
LLM_PROVIDER=${LLM_PROVIDER:-"qwen"}
AGENT_SET=${AGENT_SET:-"single_agent_optimized"}
MAX_CONTEXT_LENGTH=${MAX_CONTEXT_LENGTH:-262144}

# 🚀 OPTIMIZACIÓN CRÍTICA: Incrementar concurrencia masivamente
# Con 32 hilos y 128GB RAM, podemos manejar 30-40 tareas simultáneas
MAX_CONCURRENT=${MAX_CONCURRENT:-35}

# ProcessPoolExecutor workers - usar todos los cores disponibles
# Ryzen 9950X tiene 16 cores / 32 threads
MAX_WORKERS=${MAX_WORKERS:-28}

PASS_AT_K=${PASS_AT_K:-1}
TEMPERATURE=${TEMPERATURE:-1.0}
API_KEY=${API_KEY:-"xxx"}

# Determinar directorio de datos basado en el benchmark
DATA_DIR="../../data/gaia-2023-validation"
case $BENCHMARK_NAME in
    "gaia-validation")
        DATA_DIR="../../data/gaia-2023-validation"
        ;;
    "gaia-validation-text-103")
        DATA_DIR="../../data/gaia-2023-validation"
        ;;
    "hle")
        DATA_DIR="../../data/hle"
        ;;
    "hle-text-2158")
        DATA_DIR="../../data/hle"
        ;;
    "hle-text-500")
        DATA_DIR="../../data/hle"
        ;;
    "browsecomp")
        DATA_DIR="../../data/browsecomp"
        ;;
    "browsecomp_zh")
        DATA_DIR="../../data/browsecomp_zh"
        ;;
    "webwalkerqa")
        DATA_DIR="../../data/webwalkerqa"
        ;;
    "frames")
        DATA_DIR="../../data/frames"
        ;;
    "xbench_deepsearch")
        DATA_DIR="../../data/xbench_deepsearch"
        ;;
    *)
        echo "⚠️  Advertencia: Benchmark desconocido '$BENCHMARK_NAME', usando directorio por defecto"
        ;;
esac

# Set results directory
RESULTS_DIR="../../logs/${BENCHMARK_NAME}/$(date +%m%d)/${LLM_PROVIDER}_${LLM_MODEL}_${AGENT_SET}_optimized"

echo "=========================================="
echo "🚀 CONFIGURACIÓN OPTIMIZADA ALTO RENDIMIENTO"
echo "=========================================="
echo "Hardware:"
echo "  - GPU: RTX 5090 (24GB VRAM)"
echo "  - CPU: Ryzen 9950X (16 cores / 32 threads)"
echo "  - RAM: 128GB"
echo ""
echo "Configuración:"
echo "  - Max Concurrent Tasks: $MAX_CONCURRENT"
echo "  - ProcessPool Workers: $MAX_WORKERS"
echo "  - Number of Runs: $NUM_RUNS"
echo "  - Benchmark: $BENCHMARK_NAME"
echo "  - Agent Set: $AGENT_SET"
echo ""
echo "Resultados:"
echo "  - Directory: $RESULTS_DIR"
echo "=========================================="

# Create results directory
mkdir -p "$RESULTS_DIR"

# Export worker configuration for Python
export MAX_WORKERS=$MAX_WORKERS

# Launch all parallel runs
for i in $(seq 1 $NUM_RUNS); do
    echo ""
    echo "=========================================="
    echo "🚀 Launching experiment $i/$NUM_RUNS"
    echo "=========================================="
    echo "Output log: $RESULTS_DIR/run_${i}_output.log"
    echo ""

    RUN_ID="run_$i"

    # Run experiment (background execution)
    (
        uv run python benchmarks/common_benchmark.py \
            benchmark=$BENCHMARK_NAME \
            benchmark.data.metadata_file="standardized_data.jsonl" \
            llm=qwen-3 \
            llm.provider=$LLM_PROVIDER \
            llm.model_name=$LLM_MODEL \
            llm.base_url=$BASE_URL \
            llm.async_client=true \
            llm.temperature=$TEMPERATURE \
            llm.max_context_length=$MAX_CONTEXT_LENGTH \
            llm.api_key=$API_KEY \
            benchmark.execution.max_tasks=null \
            benchmark.execution.max_concurrent=$MAX_CONCURRENT \
            benchmark.execution.pass_at_k=$PASS_AT_K \
            benchmark.data.data_dir=$DATA_DIR \
            agent=$AGENT_SET \
            hydra.run.dir=${RESULTS_DIR}/$RUN_ID \
            2>&1 | tee "$RESULTS_DIR/${RUN_ID}_output.log"

        if [ $? -eq 0 ]; then
            echo "✅ Run $i completed successfully"
        else
            echo "❌ Run $i failed!"
        fi
    ) &

    sleep 1
done

echo ""
echo "=========================================="
echo "🚀 All $NUM_RUNS runs launched in parallel"
echo "=========================================="
echo "⏳ Waiting for all runs to complete..."
echo ""

wait

echo ""
echo "=========================================="
echo "✅ All $NUM_RUNS runs completed!"
echo "=========================================="
echo ""

# Calculate average scores
echo "📊 Calculating average scores..."
uv run python benchmarks/evaluators/calculate_average_score.py "$RESULTS_DIR"

echo ""
echo "=========================================="
echo "🎉 Multiple runs evaluation completed!"
echo "=========================================="
echo "📁 Results location: $RESULTS_DIR"
echo "📄 Individual logs: $RESULTS_DIR/run_*_output.log"
echo "=========================================="
