#!/bin/bash

echo "🔧 Configurando optimizaciones de sistema para alto rendimiento..."
echo ""

# Aumentar límite de archivos abiertos
echo "📁 Configurando límites de archivos abiertos..."
ulimit -n 65536

# Configurar swap optimizado para 128GB RAM
# Con 128GB de RAM, podemos reducir la tendencia a usar swap
echo "💾 Optimizando configuración de swap..."
sudo sysctl -w vm.swappiness=10 2>/dev/null || echo "  (requiere sudo, saltando)"

# Optimizar cache de páginas
echo "📄 Optimizando cache de páginas..."
sudo sysctl -w vm.vfs_cache_pressure=50 2>/dev/null || echo "  (requiere sudo, saltando)"

# Configurar para mejor rendimiento de red
echo "🌐 Optimizando configuración de red..."
sudo sysctl -w net.core.rmem_max=134217728 2>/dev/null || echo "  (requiere sudo, saltando)"
sudo sysctl -w net.core.wmem_max=134217728 2>/dev/null || echo "  (requiere sudo, saltando)"

# Deshabilitar transparent huge pages para mejor rendimiento de GPU
echo "🎮 Optimizando configuración de GPU..."
echo never | sudo tee /sys/kernel/mm/transparent_hugepage/enabled 2>/dev/null || echo "  (requiere sudo, saltando)"

echo ""
echo "✅ Optimizaciones de sistema aplicadas"
echo ""
echo "=========================================="
echo "Configuración actual:"
echo "=========================================="
echo "  - Límite de archivos abiertos: $(ulimit -n)"
if [ -f /proc/sys/vm/swappiness ]; then
    echo "  - Swappiness: $(cat /proc/sys/vm/swappiness)"
fi
if [ -f /proc/sys/vm/vfs_cache_pressure ]; then
    echo "  - VFS cache pressure: $(cat /proc/sys/vm/vfs_cache_pressure)"
fi
echo "=========================================="
echo ""
echo "💡 Estas optimizaciones mejorarán el rendimiento del sistema"
echo "   para cargas de trabajo intensivas de IA y procesamiento paralelo."
echo ""
