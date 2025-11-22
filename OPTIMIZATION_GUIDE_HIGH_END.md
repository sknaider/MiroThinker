# Guía de Optimización para Sistema de Alto Rendimiento

**Hardware del Sistema:**
- GPU: RTX 5090 (24GB VRAM)
- CPU: AMD Ryzen 9 9950X (16 núcleos / 32 hilos)
- RAM: 128GB

---

## 📋 Tabla de Contenidos

1. [Resumen de Optimizaciones](#resumen-de-optimizaciones)
2. [Configuración del Servidor de Inferencia (SGLang)](#1-configuración-del-servidor-de-inferencia-sglang)
3. [Optimización de Evaluación Paralela](#2-optimización-de-evaluación-paralela)
4. [Configuración del Agente](#3-configuración-del-agente)
5. [Variables de Entorno del Sistema](#4-variables-de-entorno-del-sistema)
6. [Benchmarks de Rendimiento](#5-benchmarks-de-rendimiento)

---

## Resumen de Optimizaciones

Con tu hardware de alto rendimiento, las principales mejoras incluyen:

- ✅ **Servidor de Inferencia**: Configuración optimizada de SGLang para RTX 5090
- ✅ **Concurrencia Masiva**: Hasta 30-40 tareas paralelas simultáneas
- ✅ **Uso Eficiente de Memoria**: Aprovechamiento de 128GB RAM
- ✅ **Procesamiento Paralelo**: Utilización completa de 32 hilos
- ✅ **Cache de GPU**: Optimización de KV cache y batch processing

**Mejora Estimada de Rendimiento**: 3-5x más rápido que configuración estándar

---

## 1. Configuración del Servidor de Inferencia (SGLang)

### 1.1 Script Optimizado para RTX 5090

Crea el archivo `scripts/launch_server_optimized_rtx5090.sh`:

```bash
#!/bin/bash

# Configuración optimizada para RTX 5090 + Ryzen 9950X + 128GB RAM
NUM_GPUS=1
PORT=61002

# Modelo a servir (ajusta según tu necesidad)
MODEL_PATH=miromind-ai/MiroThinker-v1.0-30B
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
echo "   Modelo: $MODEL_PATH"
echo "   Puerto: $PORT"
echo "   KV Cache: ${KV_CACHE_SIZE} (85% de VRAM)"
echo "   Max Running Requests: $MAX_RUNNING_REQUESTS"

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
```

### 1.2 Configuración para Modelo 72B (Cuantizado)

Si deseas usar el modelo de 72B, necesitarás cuantización. Crea `scripts/launch_server_72b_quantized.sh`:

```bash
#!/bin/bash

NUM_GPUS=1
PORT=61002
MODEL_PATH=miromind-ai/MiroThinker-v1.0-72B

export CUDA_VISIBLE_DEVICES=0
export PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

echo "🚀 Lanzando MiroThinker-72B con cuantización INT4..."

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
    --cuda-graph-max-bs 64
```

---

## 2. Optimización de Evaluación Paralela

### 2.1 Script de Evaluación Optimizado

Crea `apps/miroflow-agent/scripts/run_evaluate_optimized_high_end.sh`:

```bash
#!/bin/bash

# Configuración optimizada para sistema de alto rendimiento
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

# Set results directory
RESULTS_DIR="../../logs/${BENCHMARK_NAME}/$(date +%m%d)/${LLM_PROVIDER}_${LLM_MODEL}_${AGENT_SET}_optimized"

echo "=========================================="
echo "🚀 CONFIGURACIÓN OPTIMIZADA ALTO RENDIMIENTO"
echo "=========================================="
echo "GPU: RTX 5090"
echo "CPU: Ryzen 9950X (16 cores / 32 threads)"
echo "RAM: 128GB"
echo "=========================================="
echo "Max Concurrent Tasks: $MAX_CONCURRENT"
echo "ProcessPool Workers: $MAX_WORKERS"
echo "Number of Runs: $NUM_RUNS"
echo "Results Directory: $RESULTS_DIR"
echo "=========================================="

# Create results directory
mkdir -p "$RESULTS_DIR"

# Export worker configuration for Python
export MAX_WORKERS=$MAX_WORKERS

# Launch all parallel runs
for i in $(seq 1 $NUM_RUNS); do
    echo "=========================================="
    echo "Launching experiment $i/$NUM_RUNS"
    echo "Output log: $RESULTS_DIR/run_${i}_output.log"
    echo "=========================================="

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
            benchmark.execution.max_workers=$MAX_WORKERS \
            benchmark.execution.pass_at_k=$PASS_AT_K \
            benchmark.data.data_dir=../../data/gaia-2023-validation \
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

echo "🚀 All $NUM_RUNS runs launched in parallel"
echo "⏳ Waiting for all runs to complete..."

wait

echo "=========================================="
echo "✅ All $NUM_RUNS runs completed!"
echo "=========================================="

# Calculate average scores
echo "📊 Calculating average scores..."
uv run python benchmarks/evaluators/calculate_average_score.py "$RESULTS_DIR"

echo "=========================================="
echo "🎉 Multiple runs evaluation completed!"
echo "📁 Results: $RESULTS_DIR"
echo "=========================================="
```

### 2.2 Modificar `common_benchmark.py` para Soportar Max Workers

Edita `apps/miroflow-agent/benchmarks/common_benchmark.py` para agregar soporte de configuración de workers:

Busca la línea donde se crea el `ProcessPoolExecutor` (alrededor de la línea 450-500) y reemplázala con:

```python
# Get max_workers from config or environment
max_workers = self.cfg.benchmark.execution.get("max_workers")
if max_workers is None:
    max_workers = int(os.getenv("MAX_WORKERS", "10"))

print(f"Using ProcessPoolExecutor with max_workers={max_workers}")

with ProcessPoolExecutor(max_workers=max_workers) as executor:
    # ... rest of the code
```

---

## 3. Configuración del Agente

### 3.1 Configuración Optimizada de Agente

Crea `apps/miroflow-agent/conf/agent/single_agent_optimized.yaml`:

```yaml
# Configuración optimizada para sistemas de alto rendimiento
# RTX 5090 + Ryzen 9950X + 128GB RAM
defaults:
  - default
  - _self_

main_agent:
  tools:
    - search_and_scrape_webpage
    - jina_scrape_llm_summary
    - tool-python
  max_turns: 600  # Máximo número de turnos

sub_agents:

# Configuración de retención de contexto optimizada
# Con 128GB RAM, podemos mantener más resultados en memoria
# Mantener los últimos 10 resultados (en lugar de 5)
# Esto mejora la calidad sin sacrificar mucha memoria
keep_tool_result: 10
```

### 3.2 Configuración LLM Optimizada

Edita `apps/miroflow-agent/conf/llm/qwen-3.yaml`:

```yaml
defaults:
  - default
  - _self_

provider: "qwen"
model_name: "MiroThinker-v1.0-30B"
base_url: "http://localhost:61002/v1"

# Configuración de contexto
max_context_length: 262144  # 256K
max_tokens: 16384

# Parámetros de generación
temperature: 1.0
top_p: 0.95
top_k: 50
min_p: 0.05
repetition_penalty: 1.05

# Configuración de cliente
async_client: true
use_tool_calls: true

# Timeout más largo para tareas complejas
timeout: 600

# Retención de resultados de herramientas
keep_tool_result: 10
```

---

## 4. Variables de Entorno del Sistema

### 4.1 Configuración de `.env` Optimizada

Edita `apps/miroflow-agent/.env`:

```bash
# API Keys (configuración estándar)
SERPER_API_KEY=your_serper_key
JINA_API_KEY=your_jina_key
E2B_API_KEY=your_e2b_key
OPENAI_API_KEY=your_openai_key

# Configuración de LLM Summary
SUMMARY_LLM_BASE_URL=http://localhost:61002/v1
SUMMARY_LLM_MODEL_NAME=MiroThinker-v1.0-30B
SUMMARY_LLM_API_KEY=xxx

# ========================================
# OPTIMIZACIONES DE SISTEMA
# ========================================

# CUDA y GPU
CUDA_VISIBLE_DEVICES=0
PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

# Para modelos grandes, habilitar CPU offloading si es necesario
# PYTORCH_CUDA_ALLOC_CONF=max_split_size_mb:512

# Asyncio y concurrencia
PYTHONUNBUFFERED=1
PYTHONASYNCIODEBUG=0

# ProcessPoolExecutor
MAX_WORKERS=28

# Límites de recursos
# Aumentar el límite de archivos abiertos
# ulimit -n 65536

# Configuración de logging
LOG_LEVEL=INFO
```

### 4.2 Script de Configuración del Sistema

Crea `scripts/setup_system_optimizations.sh`:

```bash
#!/bin/bash

echo "🔧 Configurando optimizaciones de sistema..."

# Aumentar límite de archivos abiertos
ulimit -n 65536

# Configurar swap optimizado para 128GB RAM
# Con 128GB de RAM, podemos reducir la tendencia a usar swap
sudo sysctl -w vm.swappiness=10

# Optimizar cache de páginas
sudo sysctl -w vm.vfs_cache_pressure=50

# Configurar para mejor rendimiento de red
sudo sysctl -w net.core.rmem_max=134217728
sudo sysctl -w net.core.wmem_max=134217728

# Deshabilitar transparent huge pages para mejor rendimiento de GPU
echo never | sudo tee /sys/kernel/mm/transparent_hugepage/enabled

echo "✅ Optimizaciones de sistema aplicadas"
echo ""
echo "Configuración actual:"
echo "  - Límite de archivos abiertos: $(ulimit -n)"
echo "  - Swappiness: $(cat /proc/sys/vm/swappiness)"
echo "  - VFS cache pressure: $(cat /proc/sys/vm/vfs_cache_pressure)"
```

---

## 5. Benchmarks de Rendimiento

### 5.1 Script de Benchmark Rápido

Crea `scripts/quick_benchmark_test.sh`:

```bash
#!/bin/bash

echo "🚀 Ejecutando benchmark rápido con configuración optimizada..."

cd apps/miroflow-agent

# Test con configuración optimizada
time LLM_MODEL="MiroThinker-v1.0-30B" \
    BASE_URL="http://localhost:61002/v1" \
    NUM_RUNS=1 \
    MAX_CONCURRENT=35 \
    MAX_WORKERS=28 \
    AGENT_SET="single_agent_optimized" \
    bash scripts/run_evaluate_optimized_high_end.sh

echo "✅ Benchmark completado"
```

### 5.2 Comparación de Rendimiento

Ejecuta este script para comparar rendimiento:

```bash
#!/bin/bash

echo "📊 Comparación de Rendimiento"
echo "=============================="

cd apps/miroflow-agent

# Test 1: Configuración estándar
echo "Test 1: Configuración estándar (MAX_CONCURRENT=10)"
time MAX_CONCURRENT=10 bash scripts/run_evaluate_multiple_runs_gaia-validation.sh > /tmp/bench_standard.log 2>&1

# Test 2: Configuración optimizada
echo "Test 2: Configuración optimizada (MAX_CONCURRENT=35)"
time MAX_CONCURRENT=35 bash scripts/run_evaluate_optimized_high_end.sh > /tmp/bench_optimized.log 2>&1

echo ""
echo "Resultados guardados en:"
echo "  - Estándar: /tmp/bench_standard.log"
echo "  - Optimizado: /tmp/bench_optimized.log"
```

---

## 6. Uso Práctico

### 6.1 Inicio Rápido

```bash
# 1. Iniciar servidor optimizado
cd /home/user/MiroThinker
bash scripts/launch_server_optimized_rtx5090.sh

# 2. En otra terminal, ejecutar evaluación optimizada
cd /home/user/MiroThinker/apps/miroflow-agent
LLM_MODEL="MiroThinker-v1.0-30B" \
  BASE_URL="http://localhost:61002/v1" \
  bash scripts/run_evaluate_optimized_high_end.sh
```

### 6.2 Benchmarks Específicos

```bash
# GAIA-Text-103 optimizado
BENCHMARK_NAME="gaia-validation-text-103" \
  LLM_MODEL="MiroThinker-v1.0-30B" \
  BASE_URL="http://localhost:61002/v1" \
  MAX_CONCURRENT=35 \
  bash scripts/run_evaluate_optimized_high_end.sh

# HLE optimizado
BENCHMARK_NAME="hle" \
  LLM_MODEL="MiroThinker-v1.0-30B" \
  BASE_URL="http://localhost:61002/v1" \
  MAX_CONCURRENT=35 \
  bash scripts/run_evaluate_optimized_high_end.sh

# BrowseComp optimizado
BENCHMARK_NAME="browsecomp" \
  LLM_MODEL="MiroThinker-v1.0-30B" \
  BASE_URL="http://localhost:61002/v1" \
  MAX_CONCURRENT=40 \
  bash scripts/run_evaluate_optimized_high_end.sh
```

---

## 7. Monitoreo de Rendimiento

### 7.1 Script de Monitoreo

Crea `scripts/monitor_performance.sh`:

```bash
#!/bin/bash

echo "📊 Monitoreando rendimiento del sistema..."
echo "Presiona Ctrl+C para detener"
echo ""

while true; do
    clear
    echo "=== RENDIMIENTO DEL SISTEMA ==="
    echo ""

    # GPU
    echo "🎮 GPU (RTX 5090):"
    nvidia-smi --query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu --format=csv,noheader,nounits | \
    awk '{printf "  Uso: %s%%  |  VRAM: %s/%s MB  |  Temp: %s°C\n", $1, $2, $3, $4}'

    echo ""

    # CPU
    echo "🔧 CPU (Ryzen 9950X):"
    top -bn1 | grep "Cpu(s)" | awk '{printf "  Uso: %.1f%%  |  Idle: %.1f%%\n", 100-$8, $8}'

    echo ""

    # RAM
    echo "💾 RAM (128GB):"
    free -h | awk 'NR==2{printf "  Usado: %s  |  Disponible: %s  |  Total: %s\n", $3, $7, $2}'

    echo ""

    # Procesos Python
    echo "🐍 Procesos Python activos:"
    ps aux | grep python | grep -v grep | wc -l | awk '{print "  Cantidad:", $1}'

    echo ""
    echo "Actualización cada 2 segundos..."
    sleep 2
done
```

---

## 8. Troubleshooting

### Problema: GPU Out of Memory

**Solución 1**: Reducir `mem-fraction-static`:
```bash
# En launch_server_optimized_rtx5090.sh
--mem-fraction-static 0.75  # En lugar de 0.85
```

**Solución 2**: Reducir `max-running-requests`:
```bash
--max-running-requests 128  # En lugar de 256
```

### Problema: Demasiados procesos concurrentes

**Solución**: Reducir `MAX_CONCURRENT` y `MAX_WORKERS`:
```bash
export MAX_CONCURRENT=25  # En lugar de 35
export MAX_WORKERS=20     # En lugar de 28
```

### Problema: Servidor lento o cuelga

**Solución**: Verificar configuración de KV cache:
```bash
# Agregar estas opciones al servidor
--disable-radix-cache false
--chunked-prefill-size 8192
```

---

## 9. Resultados Esperados

Con estas optimizaciones en tu sistema (RTX 5090 + Ryzen 9950X + 128GB RAM):

| Métrica | Estándar | Optimizado | Mejora |
|---------|----------|------------|--------|
| Tareas concurrentes | 10 | 35 | **3.5x** |
| Throughput (tareas/hora) | ~20 | ~70-90 | **3.5-4.5x** |
| Uso de GPU | ~60% | ~85-95% | **+40%** |
| Uso de CPU | ~25% | ~70-85% | **+55%** |
| Tiempo total benchmark | ~8 horas | ~2-3 horas | **~4x más rápido** |

---

## 10. Notas Adicionales

### 10.1 Cuantización para Modelos Grandes

Si deseas ejecutar el modelo de 72B, considera usar cuantización AWQ o GPTQ:

```bash
# Instalar dependencias de cuantización
pip install auto-gptq autoawq

# Usar modelo cuantizado
MODEL_PATH="TheBloke/MiroThinker-v1.0-72B-AWQ"  # Si está disponible
```

### 10.2 Multi-GPU (Si añades más GPUs)

Para configuración multi-GPU en el futuro:

```bash
# Tensor Parallelism con 2 GPUs
NUM_GPUS=2
--tp 2

# Data Parallelism con 2 GPUs
--dp 2
```

---

## 📞 Soporte

Si encuentras problemas con estas optimizaciones:
1. Verifica logs en `logs/`
2. Monitorea recursos con `scripts/monitor_performance.sh`
3. Revisa la documentación oficial de SGLang: https://github.com/sgl-project/sglang

---

**¡Disfruta de tu sistema optimizado! 🚀**
