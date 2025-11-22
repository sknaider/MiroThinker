#!/bin/bash

echo "📊 Monitoreando rendimiento del sistema..."
echo "Presiona Ctrl+C para detener"
echo ""

while true; do
    clear
    echo "=========================================="
    echo "    RENDIMIENTO DEL SISTEMA"
    echo "=========================================="
    echo ""

    # GPU
    echo "🎮 GPU (RTX 5090):"
    if command -v nvidia-smi &> /dev/null; then
        nvidia-smi --query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu,power.draw --format=csv,noheader,nounits | \
        awk '{printf "  Uso GPU: %s%%  |  VRAM: %s/%s MB  |  Temp: %s°C  |  Power: %sW\n", $1, $2, $3, $4, $5}'
    else
        echo "  nvidia-smi no disponible"
    fi

    echo ""

    # CPU
    echo "🔧 CPU (Ryzen 9950X):"
    if command -v top &> /dev/null; then
        top -bn1 | grep "Cpu(s)" | awk '{printf "  Uso: %.1f%%  |  Idle: %.1f%%\n", 100-$8, $8}'
        echo "  Cores activos: $(nproc)"
    else
        echo "  top no disponible"
    fi

    echo ""

    # RAM
    echo "💾 RAM (128GB):"
    free -h | awk 'NR==2{printf "  Usado: %s  |  Disponible: %s  |  Total: %s  |  Uso: %.1f%%\n", $3, $7, $2, ($3/$2)*100}'

    echo ""

    # Procesos Python
    echo "🐍 Procesos Python:"
    PYTHON_PROCS=$(ps aux | grep python | grep -v grep | wc -l)
    echo "  Procesos activos: $PYTHON_PROCS"
    if [ $PYTHON_PROCS -gt 0 ]; then
        echo "  Top 3 por CPU:"
        ps aux | grep python | grep -v grep | sort -k3 -rn | head -3 | awk '{printf "    - %s (CPU: %.1f%%, MEM: %.1f%%)\n", $11, $3, $4}'
    fi

    echo ""

    # Carga del sistema
    echo "⚡ Carga del Sistema:"
    if [ -f /proc/loadavg ]; then
        LOAD=$(cat /proc/loadavg | awk '{print $1, $2, $3}')
        echo "  Load Average (1m, 5m, 15m): $LOAD"
    fi

    echo ""

    # Temperatura CPU (si está disponible)
    if command -v sensors &> /dev/null; then
        echo "🌡️  Temperatura CPU:"
        sensors 2>/dev/null | grep -i "Tctl\|Package" | head -1 | awk '{printf "  %s\n", $0}'
    fi

    echo ""
    echo "=========================================="
    echo "Actualización cada 2 segundos..."
    echo "=========================================="
    sleep 2
done
