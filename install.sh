#!/bin/bash

# ╔═══════════════════════════════════════════════════════════════╗
# ║           Arch Linux Hyprland Dotfiles Installer             ║
# ║                    by Daniel Díaz                           ║
# ╚═══════════════════════════════════════════════════════════════╝

set -euo pipefail

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# Variables globales
REPO_URL="https://github.com/daddydiaz2/dots"
REPO_RAW="https://raw.githubusercontent.com/daddydiaz2/dots/main"
INSTALL_DIR="$HOME/.arch-hyprland-dots"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
LOG_FILE="/tmp/arch-hyprland-install.log"

# Flags de instalación
INSTALL_BASE=true
INSTALL_DEV=false
INSTALL_MULTIMEDIA=false
INSTALL_EMAIL=false
INSTALL_VM=false
INSTALL_AI=false

# ============================================
# FUNCIONES DE UTILIDAD
# ============================================

print_header() {
    clear
    echo -e "${CYAN}"
    cat << "EOF"
    _             _       _     _                   _       _ _        
   / \   _ __ ___| |__   | |   (_)_ __  _   ___  __| |     | (_)_ __   
  / _ \ | '__/ __| '_ \  | |   | | '_ \| | | \ \/ / _` |_____| | | '_ \  
 / ___ \| | | (__| | | | | |___| | | | | |_| |>  < (_| |_____| | | | | |
/_/   \_\_|  \___|_| |_| |_____|_|_| |_|\__,_/_/\_\__,_|     |_|_|_| |_|
                                                                        
EOF
    echo -e "${NC}"
    echo -e "${BOLD}Complete Hyprland Configuration for Arch Linux${NC}"
    echo -e "${BLUE}════════════════════════════════════════════════════════════${NC}"
    echo ""
}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

info() {
    echo -e "${BLUE}[INFO]${NC} $1"
    log "[INFO] $1"
}

success() {
    echo -e "${GREEN}[✓]${NC} $1"
    log "[SUCCESS] $1"
}

warning() {
    echo -e "${YELLOW}[!]${NC} $1"
    log "[WARNING] $1"
}

error() {
    echo -e "${RED}[✗]${NC} $1"
    log "[ERROR] $1"
}

ask() {
    local question="$1"
    local default="${2:-Y}"
    
    if [[ "$default" == "Y" ]]; then
        read -p "$question [Y/n]: " response
        response=${response:-Y}
    else
        read -p "$question [y/N]: " response
        response=${response:-N}
    fi
    
    [[ "$response" =~ ^[Yy]$ ]]
}

# ============================================
# VERIFICACIONES INICIALES
# ============================================

check_arch() {
    info "Verificando sistema operativo..."
    
    if [[ ! -f /etc/arch-release ]]; then
        error "Este script está diseñado solo para Arch Linux"
        exit 1
    fi
    
    success "Arch Linux detectado"
}

check_internet() {
    info "Verificando conexión a internet..."
    
    if ! ping -c 1 archlinux.org &> /dev/null; then
        error "No hay conexión a internet"
        exit 1
    fi
    
    success "Conexión a internet OK"
}

check_root() {
    if [[ $EUID -eq 0 ]]; then
        error "No ejecutes este script como root"
        echo "El script pedirá permisos de sudo cuando sea necesario"
        exit 1
    fi
}

check_sudo() {
    info "Verificando permisos sudo..."
    
    if ! sudo -v; then
        error "Se requieren permisos sudo"
        exit 1
    fi
    
    # Mantener sudo activo durante la instalación
    while true; do
        sudo -n true
        sleep 60
        kill -0 "$$" || exit
    done 2>/dev/null &
    
    success "Permisos sudo verificados"
}

# ============================================
# DESCARGA DEL REPOSITORIO
# ============================================

download_repo() {
    info "Descargando configuración..."
    
    if [[ -d "$INSTALL_DIR" ]]; then
        warning "El directorio $INSTALL_DIR ya existe"
        if ask "¿Deseas sobrescribirlo?"; then
            rm -rf "$INSTALL_DIR"
        else
            error "Instalación cancelada"
            exit 1
        fi
    fi
    
    # Intentar clonar con git
    if command -v git &> /dev/null; then
        git clone --depth 1 "$REPO_URL" "$INSTALL_DIR" 2>&1 | tee -a "$LOG_FILE"
    else
        # Fallback: descargar como tarball
        info "Git no encontrado, descargando tarball..."
        curl -fsSL "$REPO_URL/archive/refs/heads/main.tar.gz" -o /tmp/arch-hyprland-dots.tar.gz
        mkdir -p "$INSTALL_DIR"
        tar -xzf /tmp/arch-hyprland-dots.tar.gz -C "$INSTALL_DIR" --strip-components=1
        rm /tmp/arch-hyprland-dots.tar.gz
    fi
    
    success "Configuración descargada en $INSTALL_DIR"
}

# ============================================
# SELECCIÓN DE COMPONENTES
# ============================================

select_components() {
    print_header
    
    echo -e "${BOLD}${CYAN}Selección de Componentes${NC}"
    echo ""
    echo "Elige qué componentes deseas instalar:"
    echo ""
    
    # Base siempre se instala
    echo -e "${GREEN}[SIEMPRE]${NC} Sistema Base (Hyprland, Zsh, Kitty, etc.)"
    echo ""
    
    # Opcionales
    if ask "¿Instalar herramientas de desarrollo? (Docker, .NET, Python, Node, Rust, Go, Neovim, etc.)"; then
        INSTALL_DEV=true
    fi
    
    if ask "¿Instalar aplicaciones multimedia? (Spotify, MPV, OBS, etc.)"; then
        INSTALL_MULTIMEDIA=true
    fi
    
    if ask "¿Instalar configuración de correo? (Neomutt, sincronización)"; then
        INSTALL_EMAIL=true
    fi
    
    if ask "¿Instalar herramientas de VMs? (VMware, virt-manager, etc.)"; then
        INSTALL_VM=true
    fi
    
    if ask "¿Instalar herramientas de IA? (OpenCode, Claude Code, Kimi CLI - LO MÁS IMPORTANTE)"; then
        INSTALL_AI=true
    fi
    
    echo ""
    echo -e "${BOLD}Resumen de instalación:${NC}"
    echo -e "  ${GREEN}✓${NC} Sistema Base"
    [[ "$INSTALL_DEV" == true ]] && echo -e "  ${GREEN}✓${NC} Desarrollo" || echo -e "  ${RED}✗${NC} Desarrollo"
    [[ "$INSTALL_MULTIMEDIA" == true ]] && echo -e "  ${GREEN}✓${NC} Multimedia" || echo -e "  ${RED}✗${NC} Multimedia"
    [[ "$INSTALL_EMAIL" == true ]] && echo -e "  ${GREEN}✓${NC} Correo" || echo -e "  ${RED}✗${NC} Correo"
    [[ "$INSTALL_VM" == true ]] && echo -e "  ${GREEN}✓${NC} VMs" || echo -e "  ${RED}✗${NC} VMs"
    [[ "$INSTALL_AI" == true ]] && echo -e "  ${GREEN}✓${NC} Herramientas IA (OPENCODE, CLAUDE, KIMI)" || echo -e "  ${RED}✗${NC} Herramientas IA"
    
    echo ""
    if ! ask "¿Continuar con la instalación?"; then
        error "Instalación cancelada por el usuario"
        exit 0
    fi
}

# ============================================
# BACKUP
# ============================================

create_backup() {
    info "Creando backup de configuraciones existentes..."
    
    mkdir -p "$BACKUP_DIR"
    
    local configs=(
        "$HOME/.config/hypr"
        "$HOME/.config/kitty"
        "$HOME/.config/nvim"
        "$HOME/.config/zsh"
        "$HOME/.config/wofi"
        "$HOME/.config/mako"
        "$HOME/.config/wlogout"
        "$HOME/.zshrc"
        "$HOME/.zshenv"
        "$HOME/.bashrc"
        "$HOME/.config/starship"
    )
    
    for config in "${configs[@]}"; do
        if [[ -e "$config" ]]; then
            cp -r "$config" "$BACKUP_DIR/" 2>/dev/null || true
        fi
    done
    
    success "Backup creado en: $BACKUP_DIR"
}

# ============================================
# INSTALACIÓN DE PAQUETES
# ============================================

install_yay() {
    if command -v yay &> /dev/null; then
        success "yay ya está instalado"
        return
    fi
    
    info "Instalando yay (AUR helper)..."
    
    sudo pacman -S --needed --noconfirm git base-devel 2>&1 | tee -a "$LOG_FILE"
    
    cd /tmp
    git clone https://aur.archlinux.org/yay-bin.git
    cd yay-bin
    makepkg -si --noconfirm 2>&1 | tee -a "$LOG_FILE"
    cd "$OLDPWD"
    rm -rf /tmp/yay-bin
    
    success "yay instalado correctamente"
}

install_official_packages() {
    info "Instalando paquetes oficiales de Arch Linux..."
    
    local packages_file="$INSTALL_DIR/packages/official.txt"
    
    if [[ ! -f "$packages_file" ]]; then
        error "Archivo de paquetes no encontrado: $packages_file"
        return 1
    fi
    
    # Leer y filtrar paquetes
    local packages=()
    while IFS= read -r line || [[ -n "$line" ]]; do
        # Ignorar líneas vacías y comentarios
        [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
        packages+=("$line")
    done < "$packages_file"
    
    if [[ ${#packages[@]} -eq 0 ]]; then
        warning "No hay paquetes oficiales para instalar"
        return
    fi
    
    echo -e "${CYAN}Paquetes a instalar:${NC} ${#packages[@]}"
    
    if ask "¿Ver lista completa de paquetes?" "N"; then
        echo ""
        printf '%s\n' "${packages[@]}" | column
        echo ""
    fi
    
    if ! ask "¿Proceder con la instalación de paquetes oficiales?"; then
        warning "Saltando instalación de paquetes oficiales"
        return
    fi
    
    # Actualizar primero
    info "Actualizando sistema..."
    sudo pacman -Syu --noconfirm 2>&1 | tee -a "$LOG_FILE"
    
    # Instalar paquetes
    info "Instalando paquetes..."
    if sudo pacman -S --needed --noconfirm "${packages[@]}" 2>&1 | tee -a "$LOG_FILE"; then
        success "Paquetes oficiales instalados"
    else
        error "Algunos paquetes oficiales no se pudieron instalar"
        if ask "¿Continuar de todos modos?" "N"; then
            return
        else
            exit 1
        fi
    fi
}

install_aur_packages() {
    info "Instalando paquetes de AUR..."
    
    local packages_file="$INSTALL_DIR/packages/aur.txt"
    
    if [[ ! -f "$packages_file" ]]; then
        error "Archivo de paquetes AUR no encontrado: $packages_file"
        return 1
    fi
    
    # Leer paquetes AUR
    local packages=()
    while IFS= read -r line || [[ -n "$line" ]]; do
        [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
        packages+=("$line")
    done < "$packages_file"
    
    if [[ ${#packages[@]} -eq 0 ]]; then
        warning "No hay paquetes AUR para instalar"
        return
    fi
    
    echo -e "${CYAN}Paquetes AUR a instalar:${NC} ${#packages[@]}"
    
    if ask "¿Ver lista completa?" "N"; then
        echo ""
        printf '%s\n' "${packages[@]}" | column
        echo ""
    fi
    
    if ! ask "¿Proceder con la instalación de paquetes AUR?"; then
        warning "Saltando instalación de paquetes AUR"
        return
    fi
    
    # Instalar con yay
    if yay -S --needed --noconfirm "${packages[@]}" 2>&1 | tee -a "$LOG_FILE"; then
        success "Paquetes AUR instalados"
    else
        warning "Algunos paquetes AUR fallaron (esto es normal)"
    fi
}

install_optional_groups() {
    # Desarrollo
    if [[ "$INSTALL_DEV" == true ]]; then
        info "Instalando grupo: Desarrollo..."
        if [[ -f "$INSTALL_DIR/packages/groups/dev.txt" ]]; then
            local dev_packages=()
            while IFS= read -r line; do
                [[ -z "$line" || "$line" =~ ^# ]] && continue
                dev_packages+=("$line")
            done < "$INSTALL_DIR/packages/groups/dev.txt"
            
            yay -S --needed --noconfirm "${dev_packages[@]}" 2>&1 | tee -a "$LOG_FILE" || true
        fi
        success "Grupo Desarrollo instalado"
    fi
    
    # Multimedia
    if [[ "$INSTALL_MULTIMEDIA" == true ]]; then
        info "Instalando grupo: Multimedia..."
        if [[ -f "$INSTALL_DIR/packages/groups/multimedia.txt" ]]; then
            local media_packages=()
            while IFS= read -r line; do
                [[ -z "$line" || "$line" =~ ^# ]] && continue
                media_packages+=("$line")
            done < "$INSTALL_DIR/packages/groups/multimedia.txt"
            
            yay -S --needed --noconfirm "${media_packages[@]}" 2>&1 | tee -a "$LOG_FILE" || true
        fi
        success "Grupo Multimedia instalado"
    fi
    
    # Correo
    if [[ "$INSTALL_EMAIL" == true ]]; then
        info "Instalando grupo: Correo..."
        if [[ -f "$INSTALL_DIR/packages/groups/email.txt" ]]; then
            local email_packages=()
            while IFS= read -r line; do
                [[ -z "$line" || "$line" =~ ^# ]] && continue
                email_packages+=("$line")
            done < "$INSTALL_DIR/packages/groups/email.txt"
            
            yay -S --needed --noconfirm "${email_packages[@]}" 2>&1 | tee -a "$LOG_FILE" || true
        fi
        
        warning "Configuración de correo requiere configuración manual"
        echo "Por favor, revisa ~/.config/mutt/ después de la instalación"
        
        success "Grupo Correo instalado"
    fi
    
    # VMs
    if [[ "$INSTALL_VM" == true ]]; then
        info "Instalando grupo: VMs..."
        if [[ -f "$INSTALL_DIR/packages/groups/vm.txt" ]]; then
            local vm_packages=()
            while IFS= read -r line; do
                [[ -z "$line" || "$line" =~ ^# ]] && continue
                vm_packages+=("$line")
            done < "$INSTALL_DIR/packages/groups/vm.txt"
            
            yay -S --needed --noconfirm "${vm_packages[@]}" 2>&1 | tee -a "$LOG_FILE" || true
        fi
        success "Grupo VMs instalado"
    fi
    
    # Herramientas de IA (OPENCODE, CLAUDE, KIMI - LO MÁS IMPORTANTE)
    if [[ "$INSTALL_AI" == true ]]; then
        info "Instalando grupo: Herramientas de IA (OpenCode, Claude Code, Kimi CLI)..."
        
        if [[ -f "$INSTALL_DIR/scripts/install-ai-tools.sh" ]]; then
            bash "$INSTALL_DIR/scripts/install-ai-tools.sh" "$INSTALL_DIR"
        else
            warning "Script de instalación de IA no encontrado"
        fi
        
        success "Grupo Herramientas de IA instalado"
    fi
}

# ============================================
# CONFIGURACIÓN DE DOTFILES
# ============================================

setup_dotfiles() {
    info "Configurando dotfiles..."
    
    local config_src="$INSTALL_DIR/config"
    local config_dst="$HOME/.config"
    
    # Lista de configuraciones a copiar
    local configs=(
        "hypr"
        "kitty"
        "wofi"
        "mako"
        "wlogout"
        "nvim"
        "zsh"
        "starship"
        "ranger"
        "zathura"
        "mpv"
        "btop"
        "fastfetch"
        "flameshot"
        "lazygit"
        "lazydocker"
        "qt5ct"
        "qt6ct"
        "Kvantum"
        "gtk-3.0"
        "opencode"
    )
    
    for dir in "${configs[@]}"; do
        if [[ -d "$config_src/$dir" ]]; then
            info "Copiando configuración: $dir"
            mkdir -p "$config_dst/$dir"
            cp -r "$config_src/$dir"/* "$config_dst/$dir/" 2>/dev/null || true
        fi
    done
    
    # Archivos en home
    if [[ -f "$config_src/zsh/zshrc" ]]; then
        cp "$config_src/zsh/zshrc" "$HOME/.zshrc"
    fi
    
    if [[ -f "$config_src/zsh/zshenv" ]]; then
        cp "$config_src/zsh/zshenv" "$HOME/.zshenv"
    fi
    
    success "Dotfiles configurados"
}

# ============================================
# POST-INSTALACIÓN
# ============================================

post_install() {
    info "Ejecutando tareas post-instalación..."
    
    # Cambiar shell a zsh
    if [[ "$SHELL" != *"zsh"* ]]; then
        if ask "¿Cambiar el shell predeterminado a Zsh?"; then
            chsh -s $(which zsh)
            success "Shell cambiado a Zsh (requiere reinicio de sesión)"
        fi
    fi
    
    # Enable services
    if ask "¿Habilitar servicios del sistema (NetworkManager, Bluetooth, Docker)?"; then
        sudo systemctl enable NetworkManager.service
        sudo systemctl enable bluetooth.service
        
        if [[ "$INSTALL_DEV" == true ]]; then
            sudo systemctl enable docker.service
            sudo usermod -aG docker "$USER"
            success "Usuario añadido al grupo docker"
        fi
        
        success "Servicios habilitados"
    fi
    
    # SDDM (display manager)
    if ask "¿Habilitar SDDM (Display Manager)?"; then
        sudo systemctl enable sddm.service
        success "SDDM habilitado"
    fi
    
    # Spicetify (si se instaló multimedia)
    if [[ "$INSTALL_MULTIMEDIA" == true ]] && command -v spicetify &> /dev/null; then
        info "Configurando Spicetify..."
        sudo chmod a+wr /opt/spotify 2>/dev/null || true
        sudo chmod a+wr /opt/spotify/Apps -R 2>/dev/null || true
        spicetify backup apply 2>/dev/null || true
        success "Spicetify configurado"
    fi
    
    success "Post-instalación completada"
}

# ============================================
# MENÚ FINAL
# ============================================

show_final_info() {
    print_header
    
    echo -e "${GREEN}${BOLD}¡Instalación completada!${NC}"
    echo ""
    echo -e "${CYAN}Información importante:${NC}"
    echo ""
    
    if [[ -d "$BACKUP_DIR" ]]; then
        echo -e "  ${YELLOW}•${NC} Backup de configuraciones anteriores:"
        echo -e "    ${BLUE}$BACKUP_DIR${NC}"
        echo ""
    fi
    
    echo -e "  ${YELLOW}•${NC} Configuración instalada en:"
    echo -e "    ${BLUE}$INSTALL_DIR${NC}"
    echo ""
    
    echo -e "  ${YELLOW}•${NC} Log de instalación:"
    echo -e "    ${BLUE}$LOG_FILE${NC}"
    echo ""
    
    if [[ "$INSTALL_EMAIL" == true ]]; then
        echo -e "  ${YELLOW}•${NC} Configuración de correo requiere setup manual:"
        echo -e "    Edita: ${BLUE}~/.config/mutt/accounts/${NC}"
        echo ""
    fi
    
    echo -e "${CYAN}Próximos pasos:${NC}"
    echo ""
    echo "  1. Reinicia tu sesión para aplicar todos los cambios"
    echo "  2. Al iniciar Hyprland, presiona ${BOLD}SUPER + H${NC} para ver los atajos"
    echo "  3. Ejecuta ${BOLD}fastfetch${NC} para ver la info del sistema"
    echo ""
    
    echo -e "${CYAN}Atajos principales de Hyprland:${NC}"
    echo "  ${BOLD}SUPER + ENTER${NC}  → Terminal (Kitty)"
    echo "  ${BOLD}SUPER + Q${NC}      → Cerrar ventana"
    echo "  ${BOLD}SUPER + R${NC}      → Lanzador (Wofi)"
    echo "  ${BOLD}SUPER + M${NC}      → Menú de salida"
    echo "  ${BOLD}SUPER + H${NC}      → Mostrar atajos"
    echo ""
    
    if ask "¿Deseas reiniciar ahora?"; then
        sudo reboot
    fi
}

# ============================================
# FUNCIÓN PRINCIPAL
# ============================================

main() {
    # Inicializar log
    echo "Iniciando instalación Arch Hyprland Dots" > "$LOG_FILE"
    date >> "$LOG_FILE"
    echo "=======================================" >> "$LOG_FILE"
    
    print_header
    
    # Verificaciones
    check_arch
    check_internet
    check_root
    check_sudo
    
    # Descargar repo
    download_repo
    
    # Selección de componentes
    select_components
    
    # Backup
    if ask "¿Crear backup de configuraciones actuales?"; then
        create_backup
    fi
    
    # Instalación
    install_yay
    install_official_packages
    install_aur_packages
    install_optional_groups
    
    # Configuración
    setup_dotfiles
    
    # Post-instalación
    post_install
    
    # Final
    show_final_info
}

# Manejo de interrupciones
trap 'echo -e "\n${RED}Instalación interrumpida${NC}"; exit 1' INT TERM

# Ejecutar
main "$@"
