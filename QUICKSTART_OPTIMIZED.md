# 🚀 Inicio Rápido - Sistema Optimizado

**Tu Sistema**: RTX 5090 + Ryzen 9950X (32 threads) + 128GB RAM

---

## ⚡ Inicio Rápido (3 Pasos)

### 1️⃣ Configurar Sistema
```bash
cd /home/user/MiroThinker
bash scripts/setup_system_optimizations.sh
```

### 2️⃣ Iniciar Servidor Optimizado
```bash
# Para MiroThinker-v1.0-30B (Recomendado)
bash scripts/launch_server_optimized_rtx5090.sh

# O para MiroThinker-v1.0-72B (Requiere cuantización)
# bash scripts/launch_server_72b_quantized.sh
```

### 3️⃣ Ejecutar Evaluación Optimizada
```bash
cd apps/miroflow-agent

# Ejemplo: GAIA Validation
LLM_MODEL="MiroThinker-v1.0-30B" \
  BASE_URL="http://localhost:61002/v1" \
  bash scripts/run_evaluate_optimized_high_end.sh
```

---

## 📊 Benchmarks Disponibles

```bash
cd apps/miroflow-agent

# GAIA-Text-103 (optimizado)
BENCHMARK_NAME="gaia-validation-text-103" \
  LLM_MODEL="MiroThinker-v1.0-30B" \
  BASE_URL="http://localhost:61002/v1" \
  bash scripts/run_evaluate_optimized_high_end.sh

# HLE (optimizado)
BENCHMARK_NAME="hle" \
  LLM_MODEL="MiroThinker-v1.0-30B" \
  BASE_URL="http://localhost:61002/v1" \
  bash scripts/run_evaluate_optimized_high_end.sh

# BrowseComp (optimizado - mayor concurrencia)
BENCHMARK_NAME="browsecomp" \
  MAX_CONCURRENT=40 \
  LLM_MODEL="MiroThinker-v1.0-30B" \
  BASE_URL="http://localhost:61002/v1" \
  bash scripts/run_evaluate_optimized_high_end.sh
```

---

## 🔧 Parámetros de Optimización

Las configuraciones optimizadas automáticamente configuran:

- **MAX_CONCURRENT**: 35 tareas simultáneas (3.5x más que estándar)
- **MAX_WORKERS**: 28 workers de ProcessPool (vs 10 estándar)
- **keep_tool_result**: 10 resultados en memoria (vs 5 estándar)
- **KV Cache**: 85% de VRAM (20.4GB de 24GB)
- **Max Running Requests**: 256 (batch processing óptimo)

### Ajustar Manualmente

```bash
# Para tareas muy intensivas en red
MAX_CONCURRENT=40 MAX_WORKERS=30 bash scripts/run_evaluate_optimized_high_end.sh

# Para conservar recursos
MAX_CONCURRENT=25 MAX_WORKERS=20 bash scripts/run_evaluate_optimized_high_end.sh
```

---

## 📈 Monitoreo

```bash
# Monitoreo en tiempo real
bash scripts/monitor_performance.sh

# Verificar progreso de evaluación
cd apps/miroflow-agent
python benchmarks/check_progress/check_progress_gaia-validation.py ../../logs/gaia-validation/
```

---

## 🎯 Resultados Esperados

Con estas optimizaciones:

| Métrica | Estándar | Optimizado | Mejora |
|---------|----------|------------|--------|
| **Tareas Concurrentes** | 10 | 35 | **3.5x** |
| **Throughput** | ~20/hora | ~70-90/hora | **3.5-4.5x** |
| **Uso GPU** | ~60% | ~85-95% | **+40%** |
| **Tiempo Total** | ~8 horas | ~2-3 horas | **~4x más rápido** |

---

## 🛠️ Troubleshooting Rápido

### GPU Out of Memory
```bash
# Reducir mem-fraction-static en launch_server_optimized_rtx5090.sh
# Línea 20: KV_CACHE_SIZE=0.75  # En lugar de 0.85
```

### Demasiados Procesos
```bash
# Reducir concurrencia
MAX_CONCURRENT=25 MAX_WORKERS=20 bash scripts/run_evaluate_optimized_high_end.sh
```

### Servidor Lento
```bash
# Verificar logs del servidor
# Reiniciar servidor con configuración más conservadora
```

---

## 📚 Documentación Completa

Para detalles completos, ver: **[OPTIMIZATION_GUIDE_HIGH_END.md](OPTIMIZATION_GUIDE_HIGH_END.md)**

---

## ✅ Checklist

- [ ] Sistema configurado con `setup_system_optimizations.sh`
- [ ] Servidor SGLang iniciado en puerto 61002
- [ ] Variables de entorno configuradas en `apps/miroflow-agent/.env`
- [ ] Script de evaluación ejecutándose
- [ ] Monitoreo activo con `monitor_performance.sh`

---

**¡Buen rendimiento! 🚀**
