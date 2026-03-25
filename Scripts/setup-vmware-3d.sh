#!/bin/bash
# Script para configurar aceleración 3D en VMware Workstation/Player
# para GPUs AMD con soporte Vulkan

echo "=== Configurando Aceleración 3D para VMware ==="

# Configuración global de VMware
sudo tee -a /etc/vmware/config << 'EOF'

# ============================================
# Configuración de Aceleración 3D (Vulkan)
# ============================================
# Habilitar renderizado 3D acelerado por GPU
mks.enable3d = "TRUE"
mks.vulkan.enable = "TRUE"
mks.vulkan.preferred = "TRUE"
mks.gl.allowBlacklistedDrivers = "TRUE"

# Memoria de video para VMs (256MB)
svga.vramSize = "268435456"

# Optimizaciones de rendimiento
mks.syncDXVersion = "TRUE"
mks.enableRenderer = "vulkan"
EOF

echo "✓ Configuración global actualizada en /etc/vmware/config"
echo ""
echo "=== Configuración completada ==="
echo ""
echo "Para aplicar en VMs existentes, agrega estas líneas al archivo .vmx de cada VM:"
echo ""
echo '  mks.enable3d = "TRUE"'
echo '  mks.vulkan.enable = "TRUE"'
echo '  svga.graphicsMemoryKB = "262144"'
echo '  svga.vramSize = "268435456"'
echo ""
echo "Nota: Reinicia VMware para aplicar los cambios."
