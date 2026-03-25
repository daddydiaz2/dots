#!/bin/bash

# ╔═══════════════════════════════════════════════════════════════╗
# ║    Arch Linux Hyprland Dotfiles Installer (PRIVATE REPO)     ║
# ╚═══════════════════════════════════════════════════════════════╝

# USO PARA REPOSITORIO PRIVADO:
# 1. Descarga este script manualmente desde GitHub web
# 2. Ejecuta: bash install-private.sh

set -euo pipefail

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'
BOLD='\033[1m'

REPO_URL="git@github.com:daddydiaz2/dots.git"
REPO_HTTPS="https://github.com/daddydiaz2/dots"
INSTALL_DIR="$HOME/.arch-hyprland-dots"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
LOG_FILE="/tmp/arch-hyprland-install.log"

# Flags
INSTALL_BASE=true
INSTALL_DEV=false
INSTALL_MULTIMEDIA=false
INSTALL_EMAIL=false
INSTALL_VM=false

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

check_ssh_github() {
    info "Verificando acceso SSH a GitHub..."
    
    if ! ssh -T git@github.com -o BatchMode=yes 2>&1 | grep -q "successfully"; then
        error "No se puede conectar a GitHub vía SSH"
        echo ""
        echo -e "${YELLOW}Debes configurar tu SSH key con GitHub:${NC}"
        echo "1. Genera una key: ssh-keygen -t ed25519 -C 'tu@email.com'"
        echo "2. Copia la key: cat ~/.ssh/id_ed25519.pub"
        echo "3. Agrégala en GitHub: https://github.com/settings/keys"
        echo "4. Prueba: ssh -T git@github.com"
        echo ""
        exit 1
    fi
    
    success "Acceso SSH a GitHub verificado"
}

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
    
    if ! ping -c 1 github.com &> /dev/null; then
        error "No hay conexión a internet"
        exit 1
    fi
    
    success "Conexión a internet OK"
}

check_root() {
    if [[ $EUID -eq 0 ]]; then
        error "No ejecutes este script como root"
        exit 1
    fi
}

check_sudo() {
    info "Verificando permisos sudo..."
    
    if ! sudo -v; then
        error "Se requieren permisos sudo"
        exit 1
    fi
    
    while true; do
        sudo -n true
        sleep 60
        kill -0 "$$" || exit
    done 2>/dev/null &
    
    success "Permisos sudo verificados"
}

clone_private_repo() {
    info "Clonando repositorio privado..."
    
    if [[ -d "$INSTALL_DIR" ]]; then
        warning "El directorio $INSTALL_DIR ya existe"
        if ask "¿Eliminar y clonar de nuevo?"; then
            rm -rf "$INSTALL_DIR"
        else
            error "Instalación cancelada"
            exit 1
        fi
    fi
    
    # Intentar clonar vía SSH
    if git clone "$REPO_URL" "$INSTALL_DIR" 2>&1 | tee -a "$LOG_FILE"; then
        success "Repositorio clonado correctamente"
    else
        error "No se pudo clonar el repositorio"
        echo ""
        echo -e "${YELLOW}Posibles causas:${NC}"
        echo "1. El repositorio es privado y no tienes acceso SSH configurado"
        echo "2. No tienes permisos en el repositorio daddydiaz2/dots"
        echo ""
        echo -e "${CYAN}Soluciones:${NC}"
        echo "• Configura SSH: https://docs.github.com/es/authentication/connecting-to-github-with-ssh"
        echo "• O haz el repo público en: $REPO_HTTPS/settings"
        echo "• O descarga el zip manualmente desde GitHub"
        exit 1
    fi
}

select_components() {
    print_header
    
    echo -e "${BOLD}${CYAN}Selección de Componentes${NC}"
    echo ""
    echo "Elige qué componentes deseas instalar:"
    echo ""
    
    echo -e "${GREEN}[SIEMPRE]${NC} Sistema Base (Hyprland, Zsh, Kitty, etc.)"
    echo ""
    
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
    
    echo ""
    echo -e "${BOLD}Resumen de instalación:${NC}"
    echo -e "  ${GREEN}✓${NC} Sistema Base"
    [[ "$INSTALL_DEV" == true ]] && echo -e "  ${GREEN}✓${NC} Desarrollo" || echo -e "  ${RED}✗${NC} Desarrollo"
    [[ "$INSTALL_MULTIMEDIA" == true ]] && echo -e "  ${GREEN}✓${NC} Multimedia" || echo -e "  ${RED}✗${NC} Multimedia"
    [[ "$INSTALL_EMAIL" == true ]] && echo -e "  ${GREEN}✓${NC} Correo" || echo -e "  ${RED}✗${NC} Correo"
    [[ "$INSTALL_VM" == true ]] && echo -e "  ${GREEN}✓${NC} VMs" || echo -e "  ${RED}✗${NC} VMs"
    
    echo ""
    if ! ask "¿Continuar con la instalación?"; then
        error "Instalación cancelada por el usuario"
        exit 0
    fi
}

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
    )
    
    for config in "${configs[@]}"; do
        if [[ -e "$config" ]]; then
            cp -r "$config" "$BACKUP_DIR/" 2>/dev/null || true
        fi
    done
    
    success "Backup creado en: $BACKUP_DIR"
}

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
        error "Archivo de paquetes no encontrado"
        return 1
    fi
    
    local packages=()
    while IFS= read -r line || [[ -n "$line" ]]; do
        [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
        packages+=("$line")
    done < "$packages_file"
    
    echo -e "${CYAN}Paquetes a instalar:${NC} ${#packages[@]}"
    
    if ask "¿Ver lista completa?" "N"; then
        printf '%s\n' "${packages[@]}" | column
    fi
    
    if ! ask "¿Proceder con instalación?"; then
        return
    fi
    
    info "Actualizando sistema..."
    sudo pacman -Syu --noconfirm 2>&1 | tee -a "$LOG_FILE"
    
    info "Instalando paquetes..."
    if sudo pacman -S --needed --noconfirm "${packages[@]}" 2>&1 | tee -a "$LOG_FILE"; then
        success "Paquetes oficiales instalados"
    else
        error "Algunos paquetes fallaron"
        ask "¿Continuar de todos modos?" "N" || exit 1
    fi
}

install_aur_packages() {
    info "Instalando paquetes de AUR..."
    
    local packages_file="$INSTALL_DIR/packages/aur.txt"
    
    if [[ ! -f "$packages_file" ]]; then
        error "Archivo de paquetes AUR no encontrado"
        return 1
    fi
    
    local packages=()
    while IFS= read -r line || [[ -n "$line" ]]; do
        [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
        packages+=("$line")
    done < "$packages_file"
    
    echo -e "${CYAN}Paquetes AUR:${NC} ${#packages[@]}"
    
    if ! ask "¿Proceder?"; then
        return
    fi
    
    yay -S --needed --noconfirm "${packages[@]}" 2>&1 | tee -a "$LOG_FILE" || warning "Algunos AUR fallaron"
}

install_optional_groups() {
    if [[ "$INSTALL_DEV" == true && -f "$INSTALL_DIR/packages/groups/dev.txt" ]]; then
        info "Instalando grupo: Desarrollo..."
        local dev_packages=()
        while IFS= read -r line; do
            [[ -z "$line" || "$line" =~ ^# ]] && continue
            dev_packages+=("$line")
        done < "$INSTALL_DIR/packages/groups/dev.txt"
        yay -S --needed --noconfirm "${dev_packages[@]}" 2>&1 | tee -a "$LOG_FILE" || true
        success "Desarrollo instalado"
    fi
    
    if [[ "$INSTALL_MULTIMEDIA" == true && -f "$INSTALL_DIR/packages/groups/multimedia.txt" ]]; then
        info "Instalando grupo: Multimedia..."
        local media_packages=()
        while IFS= read -r line; do
            [[ -z "$line" || "$line" =~ ^# ]] && continue
            media_packages+=("$line")
        done < "$INSTALL_DIR/packages/groups/multimedia.txt"
        yay -S --needed --noconfirm "${media_packages[@]}" 2>&1 | tee -a "$LOG_FILE" || true
        success "Multimedia instalado"
    fi
    
    if [[ "$INSTALL_EMAIL" == true && -f "$INSTALL_DIR/packages/groups/email.txt" ]]; then
        info "Instalando grupo: Correo..."
        local email_packages=()
        while IFS= read -r line; do
            [[ -z "$line" || "$line" =~ ^# ]] && continue
            email_packages+=("$line")
        done < "$INSTALL_DIR/packages/groups/email.txt"
        yay -S --needed --noconfirm "${email_packages[@]}" 2>&1 | tee -a "$LOG_FILE" || true
        warning "Configuración de correo requiere setup manual"
        success "Correo instalado"
    fi
    
    if [[ "$INSTALL_VM" == true && -f "$INSTALL_DIR/packages/groups/vm.txt" ]]; then
        info "Instalando grupo: VMs..."
        local vm_packages=()
        while IFS= read -r line; do
            [[ -z "$line" || "$line" =~ ^# ]] && continue
            vm_packages+=("$line")
        done < "$INSTALL_DIR/packages/groups/vm.txt"
        yay -S --needed --noconfirm "${vm_packages[@]}" 2>&1 | tee -a "$LOG_FILE" || true
        success "VMs instalado"
    fi
}

setup_dotfiles() {
    info "Configurando dotfiles..."
    
    local config_src="$INSTALL_DIR/config"
    local config_dst="$HOME/.config"
    
    local configs=(
        "hypr" "kitty" "wofi" "mako" "wlogout" "nvim" "zsh"
        "starship" "ranger" "zathura" "mpv" "btop" "fastfetch"
        "flameshot" "lazygit" "lazydocker" "qt5ct" "qt6ct"
        "Kvantum" "gtk-3.0"
    )
    
    for dir in "${configs[@]}"; do
        if [[ -d "$config_src/$dir" ]]; then
            info "Copiando: $dir"
            mkdir -p "$config_dst/$dir"
            cp -r "$config_src/$dir"/* "$config_dst/$dir/" 2>/dev/null || true
        fi
    done
    
    [[ -f "$config_src/zsh/zshrc" ]] && cp "$config_src/zsh/zshrc" "$HOME/.zshrc"
    [[ -f "$config_src/zsh/zshenv" ]] && cp "$config_src/zsh/zshenv" "$HOME/.zshenv"
    
    success "Dotfiles configurados"
}

post_install() {
    info "Ejecutando post-instalación..."
    
    if [[ "$SHELL" != *"zsh"* ]]; then
        if ask "¿Cambiar shell a Zsh?"; then
            chsh -s $(which zsh)
            success "Shell cambiado (requiere reinicio)"
        fi
    fi
    
    if ask "¿Habilitar servicios (NetworkManager, Bluetooth, Docker)?"; then
        sudo systemctl enable NetworkManager.service
        sudo systemctl enable bluetooth.service
        [[ "$INSTALL_DEV" == true ]] && sudo systemctl enable docker.service
        [[ "$INSTALL_DEV" == true ]] && sudo usermod -aG docker "$USER"
        success "Servicios habilitados"
    fi
    
    if ask "¿Habilitar SDDM?"; then
        sudo systemctl enable sddm.service
        success "SDDM habilitado"
    fi
    
    if [[ "$INSTALL_MULTIMEDIA" == true ]] && command -v spicetify &>/dev/null; then
        info "Configurando Spicetify..."
        sudo chmod a+wr /opt/spotify 2>/dev/null || true
        sudo chmod a+wr /opt/spotify/Apps -R 2>/dev/null || true
        spicetify backup apply 2>/dev/null || true
        success "Spicetify configurado"
    fi
    
    success "Post-instalación completada"
}

show_final_info() {
    print_header
    
    echo -e "${GREEN}${BOLD}¡Instalación completada!${NC}"
    echo ""
    echo -e "${CYAN}Información importante:${NC}"
    echo ""
    [[ -d "$BACKUP_DIR" ]] && echo -e "  Backup: ${BLUE}$BACKUP_DIR${NC}"
    echo -e "  Config: ${BLUE}$INSTALL_DIR${NC}"
    echo -e "  Log: ${BLUE}$LOG_FILE${NC}"
    echo ""
    
    if [[ "$INSTALL_EMAIL" == true ]]; then
        echo -e "  ${YELLOW}•${NC} Configura correo en: ~/.config/mutt/accounts/"
        echo ""
    fi
    
    echo -e "${CYAN}Próximos pasos:${NC}"
    echo "  1. Reinicia tu sesión"
    echo "  2. Presiona SUPER + H para ver atajos"
    echo ""
    
    echo -e "${CYAN}Atajos principales:${NC}"
    echo "  SUPER + ENTER → Terminal"
    echo "  SUPER + Q → Cerrar ventana"
    echo "  SUPER + R → Lanzador"
    echo "  SUPER + H → Ayuda"
    echo ""
    
    ask "¿Deseas reiniciar ahora?" && sudo reboot
}

main() {
    echo "Instalación Arch Hyprland Dots (Private Repo)" > "$LOG_FILE"
    date >> "$LOG_FILE"
    
    print_header
    
    # Verificaciones especiales para repo privado
    check_arch
    check_internet
    check_root
    check_sudo
    check_ssh_github  # Verificar SSH antes de clonar
    
    clone_private_repo
    select_components
    ask "¿Crear backup?" && create_backup
    
    install_yay
    install_official_packages
    install_aur_packages
    install_optional_groups
    setup_dotfiles
    post_install
    show_final_info
}

trap 'echo -e "\n${RED}Instalación interrumpida${NC}"; exit 1' INT TERM

main "$@"
