#!/bin/bash

# Script para exportar tus dotfiles actuales al repositorio
# Ejecutar desde: ~/arch-hyprland-dots

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/config"

echo "🔄 Exportando dotfiles al repositorio..."
echo ""

# Crear directorios
mkdir -p "$CONFIG_DIR"

# Función para copiar configuraciones
copy_config() {
    local src="$1"
    local dst="$2"
    
    if [[ -e "$src" ]]; then
        echo "✓ Copiando: $(basename "$src")"
        mkdir -p "$dst"
        cp -r "$src"/* "$dst/" 2>/dev/null || cp -r "$src" "$dst/" 2>/dev/null || true
    else
        echo "✗ No encontrado: $src"
    fi
}

# === CONFIGURACIONES DE .config ===
echo "📁 Copiando configuraciones de ~/.config/..."

configs=(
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
    "gtk-4.0"
    "obs-studio"
    "spicetify"
    "dolphin"
    "transmission"
    "onlyoffice"
    "yay"
    "github-copilot"
    "google-chrome"
    "gnome-keyring"
    "systemd"
    "xsettingsd"
    "youtube-dl-gui"
)

for config in "${configs[@]}"; do
    if [[ -d "$HOME/.config/$config" ]]; then
        copy_config "$HOME/.config/$config" "$CONFIG_DIR/$config"
    fi
done

# === ARCHIVOS EN HOME ===
echo ""
echo "🏠 Copiando archivos de configuración de HOME..."

# Zsh
if [[ -f "$HOME/.zshrc" ]]; then
    echo "✓ Copiando: .zshrc"
    mkdir -p "$CONFIG_DIR/zsh"
    cp "$HOME/.zshrc" "$CONFIG_DIR/zsh/zshrc"
fi

if [[ -f "$HOME/.zshenv" ]]; then
    echo "✓ Copiando: .zshenv"
    mkdir -p "$CONFIG_DIR/zsh"
    cp "$HOME/.zshenv" "$CONFIG_DIR/zsh/zshenv"
fi

# Bash
if [[ -f "$HOME/.bashrc" ]]; then
    echo "✓ Copiando: .bashrc"
    mkdir -p "$CONFIG_DIR/bash"
    cp "$HOME/.bashrc" "$CONFIG_DIR/bash/bashrc"
fi

if [[ -f "$HOME/.bash_profile" ]]; then
    echo "✓ Copiando: .bash_profile"
    mkdir -p "$CONFIG_DIR/bash"
    cp "$HOME/.bash_profile" "$CONFIG_DIR/bash/bash_profile"
fi

# X11
if [[ -f "$HOME/.Xresources" ]]; then
    echo "✓ Copiando: .Xresources"
    cp "$HOME/.Xresources" "$CONFIG_DIR/"
fi

# GTK2
if [[ -f "$HOME/.gtkrc-2.0" ]]; then
    echo "✓ Copiando: .gtkrc-2.0"
    cp "$HOME/.gtkrc-2.0" "$CONFIG_DIR/"
fi

# Correo
if [[ -d "$HOME/.config/mutt" ]]; then
    echo "✓ Copiando: mutt"
    copy_config "$HOME/.config/mutt" "$CONFIG_DIR/mutt"
fi

if [[ -f "$HOME/.mbsyncrc" ]]; then
    echo "✓ Copiando: .mbsyncrc"
    cp "$HOME/.mbsyncrc" "$CONFIG_DIR/"
fi

if [[ -f "$HOME/.notmuch-config" ]]; then
    echo "✓ Copiando: .notmuch-config"
    cp "$HOME/.notmuch-config" "$CONFIG_DIR/"
fi

if [[ -d "$HOME/.config/imapnotify" ]]; then
    echo "✓ Copiando: imapnotify"
    copy_config "$HOME/.config/imapnotify" "$CONFIG_DIR/imapnotify"
fi

if [[ -d "$HOME/.config/msmtp" ]]; then
    echo "✓ Copiando: msmtp"
    copy_config "$HOME/.config/msmtp" "$CONFIG_DIR/msmtp"
fi

# Git
if [[ -f "$HOME/.gitconfig" ]]; then
    echo "✓ Copiando: .gitconfig"
    cp "$HOME/.gitconfig" "$CONFIG_DIR/git/config"
fi

# === SCRIPTS PERSONALIZADOS ===
echo ""
echo "📜 Copiando scripts personalizados..."

if [[ -d "$HOME/Scripts" ]]; then
    echo "✓ Copiando: ~/Scripts"
    mkdir -p "$CONFIG_DIR/../Scripts"
    cp -r "$HOME/Scripts"/* "$CONFIG_DIR/../Scripts/" 2>/dev/null || true
fi

# === FUENTES ===
echo ""
echo "🔤 Copiando fuentes personalizadas..."

if [[ -d "$HOME/.local/share/fonts" ]]; then
    echo "✓ Copiando: ~/.local/share/fonts"
    mkdir -p "$CONFIG_DIR/../fonts"
    cp -r "$HOME/.local/share/fonts"/* "$CONFIG_DIR/../fonts/" 2>/dev/null || true
fi

if [[ -d "$HOME/.fonts" ]]; then
    echo "✓ Copiando: ~/.fonts"
    mkdir -p "$CONFIG_DIR/../fonts"
    cp -r "$HOME/.fonts"/* "$CONFIG_DIR/../fonts/" 2>/dev/null || true
fi

# === WALLPAPERS ===
echo ""
echo "🖼️ Copiando wallpapers..."

if [[ -d "$HOME/Wallpapers" ]]; then
    echo "✓ Copiando: ~/Wallpapers"
    mkdir -p "$CONFIG_DIR/../Wallpapers"
    cp -r "$HOME/Wallpapers"/* "$CONFIG_DIR/../Wallpapers/" 2>/dev/null || true
elif [[ -d "$HOME/wallpapers" ]]; then
    echo "✓ Copiando: ~/wallpapers"
    mkdir -p "$CONFIG_DIR/../Wallpapers"
    cp -r "$HOME/wallpapers"/* "$CONFIG_DIR/../Wallpapers/" 2>/dev/null || true
elif [[ -d "$HOME/.config/wallpapers" ]]; then
    echo "✓ Copiando: ~/.config/wallpapers"
    mkdir -p "$CONFIG_DIR/../Wallpapers"
    cp -r "$HOME/.config/wallpapers"/* "$CONFIG_DIR/../Wallpapers/" 2>/dev/null || true
fi

echo ""
echo "✅ Exportación completada!"
echo ""
echo "📊 Resumen:"
echo "   Configuraciones exportadas a: $CONFIG_DIR"
echo "   Scripts exportados a: $CONFIG_DIR/../Scripts"
echo ""
echo "📝 Siguientes pasos:"
echo "   1. Revisa los archivos exportados"
echo "   2. Elimina información sensible (contraseñas, tokens, etc.)"
echo "   3. Sube los cambios a GitHub:"
echo ""
echo "      cd ~/arch-hyprland-dots"
echo "      git add ."
echo "      git commit -m 'Initial dotfiles export'"
echo "      git push origin main"
echo ""
