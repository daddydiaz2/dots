#!/bin/bash

# Script para instalar herramientas de IA: opencode, claude-code, kimi-cli
# Este script se ejecuta como parte de la instalación principal

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

INSTALL_DIR="${1:-$HOME/.arch-hyprland-dots}"
CONFIG_DIR="$HOME/.config"

info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

error() {
    echo -e "${RED}[✗]${NC} $1"
}

# ============================================
# INSTALAR UV (Python Package Manager)
# ============================================
install_uv() {
    info "Instalando uv (Python package manager)..."
    
    if command -v uv &> /dev/null; then
        success "uv ya está instalado ($(uv --version))"
        return
    fi
    
    # Instalar uv con el script oficial
    curl -LsSf https://astral.sh/uv/install.sh | sh
    
    # Añadir al PATH si es necesario
    if [[ -f "$HOME/.local/bin/uv" ]]; then
        export PATH="$HOME/.local/bin:$PATH"
    fi
    
    success "uv instalado correctamente"
}

# ============================================
# INSTALAR KIMI-CLI
# ============================================
install_kimi_cli() {
    info "Instalando kimi-cli..."
    
    if command -v kimi-cli &> /dev/null; then
        success "kimi-cli ya está instalado"
        return
    fi
    
    # Instalar con uv
    uv tool install kimi-cli
    
    success "kimi-cli instalado"
}

# ============================================
# INSTALAR FNM (Node Version Manager)
# ============================================
install_fnm() {
    info "Instalando fnm (Fast Node Manager)..."
    
    if command -v fnm &> /dev/null; then
        success "fnm ya está instalado"
        return
    fi
    
    # Instalar fnm
    curl -fsSL https://fnm.vercel.app/install | bash
    
    # Cargar fnm
    export PATH="$HOME/.local/share/fnm:$PATH"
    eval "$(fnm env)"
    
    success "fnm instalado"
}

# ============================================
# INSTALAR CLAUDE CODE
# ============================================
install_claude() {
    info "Instalando Claude Code..."
    
    if command -v claude &> /dev/null; then
        success "Claude Code ya está instalado"
        return
    fi
    
    # Asegurar que fnm esté disponible
    if ! command -v fnm &> /dev/null; then
        export PATH="$HOME/.local/share/fnm:$PATH"
        eval "$(fnm env 2>/dev/null)" || true
    fi
    
    # Instalar Node LTS si no está instalado
    if ! fnm list | grep -q "v"; then
        info "Instalando Node.js LTS..."
        fnm install --lts
        fnm default lts-latest
    fi
    
    # Instalar claude-code con npm
    npm install -g @anthropic-ai/claude-code
    
    success "Claude Code instalado"
}

# ============================================
# INSTALAR BUN (para opencode)
# ============================================
install_bun() {
    info "Instalando Bun..."
    
    if command -v bun &> /dev/null; then
        success "Bun ya está instalado"
        return
    fi
    
    # Instalar Bun
    curl -fsSL https://bun.sh/install | bash
    
    # Cargar bun
    export PATH="$HOME/.bun/bin:$PATH"
    
    success "Bun instalado"
}

# ============================================
# INSTALAR OPENCODE
# ============================================
install_opencode() {
    info "Instalando OpenCode..."
    
    if [[ -f "$HOME/.opencode/bin/opencode" ]]; then
        success "OpenCode ya está instalado"
        return
    fi
    
    # Crear directorio
    mkdir -p "$HOME/.opencode"
    cd "$HOME/.opencode"
    
    # Crear package.json
    cat > package.json << 'EOF'
{
  "dependencies": {
    "@opencode-ai/plugin": "latest",
    "@kilocode/plugin": "latest"
  }
}
EOF
    
    # Instalar dependencias con bun o npm
    if command -v bun &> /dev/null; then
        bun install
    else
        npm install
    fi
    
    # Crear script wrapper
    mkdir -p "$HOME/.opencode/bin"
    cat > "$HOME/.opencode/bin/opencode" << 'EOF'
#!/bin/bash
export NODE_PATH="$HOME/.opencode/node_modules"
cd "$HOME/.opencode" && node -e "require('@opencode-ai/plugin').run()" "$@"
EOF
    chmod +x "$HOME/.opencode/bin/opencode"
    
    # Crear directorio de config si no existe
    mkdir -p "$CONFIG_DIR/opencode"
    
    cd "$OLDPWD"
    success "OpenCode instalado"
}

# ============================================
# CONFIGURAR HERRAMIENTAS DE IA
# ============================================
setup_ai_configs() {
    info "Configurando herramientas de IA..."
    
    # Copiar configuraciones del repo si existen
    if [[ -d "$INSTALL_DIR/config/opencode" ]]; then
        info "Copiando configuración de OpenCode..."
        mkdir -p "$CONFIG_DIR/opencode"
        cp -r "$INSTALL_DIR/config/opencode"/* "$CONFIG_DIR/opencode/" 2>/dev/null || true
    fi
    
    if [[ -d "$INSTALL_DIR/config/claude" ]]; then
        info "Copiando configuración de Claude..."
        mkdir -p "$HOME/.claude"
        cp -r "$INSTALL_DIR/config/claude"/* "$HOME/.claude/" 2>/dev/null || true
    fi
    
    success "Configuraciones copiadas"
}

# ============================================
# AÑADIR AL PATH
# ============================================
update_shell_config() {
    info "Actualizando configuración de shell..."
    
    # Añadir al .zshrc
    local zshrc="$HOME/.zshrc"
    
    if [[ -f "$zshrc" ]]; then
        # Verificar si ya existe
        if ! grep -q "# AI Tools PATH" "$zshrc" 2>/dev/null; then
            cat >> "$zshrc" << 'EOF'

# AI Tools PATH
export PATH="$HOME/.opencode/bin:$PATH"
export PATH="$HOME/.local/share/fnm:$PATH"
export PATH="$HOME/.bun/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

# FNM
if command -v fnm >/dev/null 2>&1; then
    eval "$(fnm env)"
fi
EOF
            success "Configuración añadida a .zshrc"
        else
            info "Configuración ya existe en .zshrc"
        fi
    fi
    
    # Añadir al .bashrc también
    local bashrc="$HOME/.bashrc"
    if [[ -f "$bashrc" ]] && ! grep -q "# AI Tools PATH" "$bashrc" 2>/dev/null; then
        cat >> "$bashrc" << 'EOF'

# AI Tools PATH
export PATH="$HOME/.opencode/bin:$PATH"
export PATH="$HOME/.local/share/fnm:$PATH"
export PATH="$HOME/.bun/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
EOF
    fi
}

# ============================================
# INSTALACIÓN COMPLETA
# ============================================
main() {
    echo ""
    echo -e "${CYAN}${BOLD}Instalación de Herramientas de IA${NC}"
    echo -e "${BLUE}═══════════════════════════════════${NC}"
    echo ""
    
    # Preguntar cuáles instalar
    read -p "¿Instalar kimi-cli? [Y/n]: " install_kimi
    install_kimi=${install_kimi:-Y}
    
    read -p "¿Instalar Claude Code? [Y/n]: " install_claude
    install_claude=${install_claude:-Y}
    
    read -p "¿Instalar OpenCode? [Y/n]: " install_opencode
    install_opencode=${install_opencode:-Y}
    
    echo ""
    
    # Instalar en orden
    if [[ "$install_kimi" =~ ^[Yy]$ ]]; then
        install_uv
        install_kimi_cli
    fi
    
    if [[ "$install_claude" =~ ^[Yy]$ ]]; then
        install_fnm
        install_claude
    fi
    
    if [[ "$install_opencode" =~ ^[Yy]$ ]]; then
        install_bun
        install_opencode
    fi
    
    # Configuraciones
    setup_ai_configs
    update_shell_config
    
    echo ""
    echo -e "${GREEN}${BOLD}¡Instalación completada!${NC}"
    echo ""
    echo -e "${CYAN}Herramientas instaladas:${NC}"
    command -v kimi-cli >/dev/null && echo "  ✓ kimi-cli"
    command -v claude >/dev/null && echo "  ✓ claude"
    command -v opencode >/dev/null && echo "  ✓ opencode"
    echo ""
    echo -e "${YELLOW}Nota:${NC} Reinicia tu terminal o ejecuta 'source ~/.zshrc' para usar las herramientas"
}

main "$@"
