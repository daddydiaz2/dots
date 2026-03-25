# 🐧 Arch Linux Hyprland Dotfiles

> **Configuración completa de Hyprland para Arch Linux** - Instalación automatizada con un solo comando

[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?logo=arch-linux&logoColor=white)](https://archlinux.org/)
[![Hyprland](https://img.shields.io/badge/Hyprland-00FFFF?logo=wayland&logoColor=black)](https://hyprland.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

![Screenshot Preview](https://via.placeholder.com/800x450/1e1e2e/cdd6f4?text=Hyprland+Desktop+Preview)

## ✨ Características

- 🎨 **Tema Catppuccin Mocha** - Colores cálidos y modernos
- ⌨️ **Atajos intuitivos** - Optimizados para productividad
- 🚀 **Instalación automatizada** - Un solo comando y listo
- 📦 **Componentes modulares** - Instala solo lo que necesitas
- 💾 **Backup automático** - Tus configs originales quedan a salvo
- 🔧 **Herramientas de desarrollo** - Docker, .NET, Python, Node, Rust, Go
- 📧 **Correo terminal** - Neomutt completo configurado
- 🎬 **Multimedia** - Spotify, MPV, OBS Studio

## 🚀 Instalación Rápida

```bash
curl -fsSL https://raw.githubusercontent.com/daddydiaz2/dots/main/install.sh | bash
```

O si prefieres descargar primero:

```bash
curl -fsSL https://raw.githubusercontent.com/daddydiaz2/dots/main/install.sh -o install.sh
bash install.sh
```

## 📋 Requisitos

- Arch Linux (instalación base)
- Conexión a internet
- Usuario con permisos sudo
- **NO ejecutar como root**

## 🛠️ Qué incluye

### Sistema Base (Siempre instalado)

| Componente | Descripción |
|------------|-------------|
| **Hyprland** | Window manager Wayland |
| **Kitty** | Terminal emulator |
| **Zsh + Starship** | Shell con prompt moderno |
| **Wofi** | Launcher de aplicaciones |
| **Mako** | Notificaciones |
| **Hyprlock** | Bloqueo de pantalla |
| **Swww** | Fondos animados |
| **Ranger** | File manager terminal |

### Opcionales (Elige durante instalación)

#### 💻 Desarrollo
- Docker & Docker Compose
- .NET SDK 8.0
- Python (pyenv, pip, virtualenv)
- Node.js (fnm)
- Go & Rust
- Neovim (LazyVim)
- Lazygit, Lazydocker

#### 🎵 Multimedia
- Spotify + Spicetify
- MPV
- OBS Studio
- Flameshot

#### 📧 Correo
- Neomutt con sincronización
- mbsync, msmtp, notmuch

#### 🖥️ VMs
- VMware Workstation
- QEMU/KVM
- Virt Manager

## ⌨️ Atajos de Teclado Principales

| Atajo | Acción |
|-------|--------|
| `SUPER + ENTER` | Abrir terminal (Kitty) |
| `SUPER + Q` | Cerrar ventana |
| `SUPER + R` | Launcher (Wofi) |
| `SUPER + M` | Menú de salida |
| `SUPER + H` | Mostrar todos los atajos |
| `SUPER + F` | Pantalla completa |
| `SUPER + SHIFT + F` | Flotante |
| `SUPER + ←/→/↑/↓` | Cambiar foco |
| `SUPER + 1-9` | Cambiar workspace |
| `SUPER + SHIFT + 1-9` | Mover ventana a workspace |
| `SUPER + SCROLL` | Cambiar workspace |
| `SUPER + SHIFT + R` | Recargar Hyprland |
| `SUPER + SHIFT + E` | Salir de Hyprland |
| `PRINT` | Screenshot (Flameshot) |

## 📁 Estructura del Repositorio

```
dots/
├── install.sh              # Script principal de instalación
├── README.md               # Este archivo
├── packages/
│   ├── official.txt        # Paquetes oficiales de Arch
│   ├── aur.txt            # Paquetes de AUR
│   └── groups/
│       ├── dev.txt        # Grupo desarrollo
│       ├── multimedia.txt # Grupo multimedia
│       ├── email.txt      # Grupo correo
│       └── vm.txt         # Grupo VMs
├── config/                 # Dotfiles organizados
│   ├── hypr/              # Configuración Hyprland
│   ├── kitty/             # Configuración Kitty
│   ├── nvim/              # Configuración Neovim
│   ├── zsh/               # Configuración Zsh
│   └── ...                # Más configuraciones
└── scripts/               # Scripts auxiliares
```

## 🔧 Personalización

### Cambiar el tema

Los temas están configurados en:
- GTK: `~/.config/gtk-3.0/settings.ini`
- Qt: `~/.config/qt5ct/qt5ct.conf`
- Hyprland: `~/.config/hypr/hyprland.conf`

### Agregar paquetes

Edita los archivos en `packages/`:
- `official.txt` - Paquetes de repositorios oficiales
- `aur.txt` - Paquetes de AUR

### Scripts personalizados

Coloca tus scripts en `~/Scripts/` o `~/.local/bin/`

## 🐛 Solución de Problemas

### Error: "No se puede conectar a AUR"

```bash
# Verificar conexión a internet
ping archlinux.org

# Actualizar mirrors
sudo pacman-mirrors -f && sudo pacman -Syy
```

### Error: "Algún paquete falló"

Esto es normal con AUR. El script continuará con los demás paquetes. Puedes instalar manualmente después:

```bash
yay -S nombre-del-paquete
```

### Hyprland no inicia

```bash
# Verificar errores
Hyprland 2>&1 | tee /tmp/hyprland.log

# Verificar dependencias
ldd $(which Hyprland)
```

### Spicetify no funciona

```bash
sudo chmod a+wr /opt/spotify
sudo chmod a+wr /opt/spotify/Apps -R
spicetify backup apply
```

## 📝 Notas Importantes

- **Backup**: El script crea automáticamente un backup en `~/.config-backup-YYYYMMDD-HHMMSS/`
- **Correo**: La configuración de Neomutt requiere setup manual de cuentas en `~/.config/mutt/accounts/`
- **VMs**: VMware requiere módulos del kernel que se compilan en la primera ejecución

## 🔄 Actualizar Dotfiles

```bash
cd ~/.arch-hyprland-dots
git pull
# Copiar nuevamente las configs que cambiaron
cp -r config/hypr/* ~/.config/hypr/
```

## 📸 Screenshots

*(Próximamente)*

## 🤝 Contribuir

1. Fork el repositorio
2. Crea una rama (`git checkout -b feature/nueva-funcionalidad`)
3. Commit tus cambios (`git commit -am 'Agrega nueva funcionalidad'`)
4. Push a la rama (`git push origin feature/nueva-funcionalidad`)
5. Abre un Pull Request

## 📄 Licencia

MIT License - ver [LICENSE](LICENSE) para más detalles

## 🙏 Créditos

- [Hyprland](https://hyprland.org/) - Window manager
- [Catppuccin](https://catppuccin.com/) - Tema de colores
- [Arch Linux](https://archlinux.org/) - Distribución
- [r/unixporn](https://reddit.com/r/unixporn) - Inspiración

---

<p align="center">
  <b>Made with ❤️ by Daniel Díaz</b><br>
  <a href="https://github.com/daddydiaz1">GitHub</a> •
  <a href="mailto:developer.danieldiaz@gmail.com">Email</a>
</p>
