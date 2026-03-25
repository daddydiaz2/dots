# 🚀 GUÍA: Subir tu Configuración a GitHub

## Paso 1: Inicializar el repositorio

```bash
cd ~/arch-hyprland-dots

# Inicializar git
git init

# Configurar tu información (si no lo has hecho)
git config user.email "tu@email.com"
git config user.name "Tu Nombre"
```

## Paso 2: Revisar archivos sensibles ⚠️

**IMPORTANTE**: Antes de subir, revisa que no haya información sensible:

```bash
# Buscar posibles contraseñas o tokens
grep -r "password" config/ 2>/dev/null | grep -v ".git"
grep -r "token" config/ 2>/dev/null | grep -v ".git"
grep -r "secret" config/ 2>/dev/null | grep -v ".git"
grep -r "api_key" config/ 2>/dev/null | grep -v ".git"

# Revisar específicamente:
# - config/mutt/accounts/ (contraseñas de correo)
# - config/msmtp/config (contraseñas SMTP)
# - config/imapnotify/ (credenciales)
# - config/git/config (si tiene tokens)
# - Cualquier archivo con "token", "password", "secret"
```

Si encuentras información sensible, debes:
1. Mover esos archivos a una plantilla (sin datos reales)
2. O agregarlos a .gitignore

## Paso 3: Crear .gitignore

```bash
cat > .gitignore << 'EOF'
# Ignorar archivos sensibles
config/mutt/accounts/
config/msmtp/config
config/imapnotify/*.conf
config/google-chrome/
config/obs-studio/
config/onlyoffice/
config/yay/

# Ignorar caché y temporales
*.log
*.tmp
*.cache
*.bak
*.backup

# Ignorar archivos del sistema
.DS_Store
Thumbs.db

# Ignorar información personal
config/git/config  # Si contiene credenciales
config/transmission/

# No subir archivos grandes
*.mp4
*.mkv
*.iso
*.zip
*.tar.gz
EOF
```

## Paso 4: Agregar y commitear

```bash
# Agregar todo
git add .

# Ver qué se va a subir
git status

# Hacer commit inicial
git commit -m "Initial commit: Arch Linux Hyprland dotfiles

- Hyprland configuration with Catppuccin theme
- Zsh + Starship + custom scripts
- Neovim (LazyVim) setup
- Kitty, Wofi, Mako configs
- Development tools (Docker, .NET, Python, Node, Rust, Go)
- Multimedia (Spotify, MPV, OBS)
- Email configuration (Neomutt)"
```

## Paso 5: Conectar con GitHub y subir

### Opción A: Usando HTTPS

```bash
# Agregar remote
git remote add origin https://github.com/daddydiaz2/dots.git

# Subir a main
git branch -M main
git push -u origin main
```

### Opción B: Usando SSH (recomendado)

Si tienes SSH configurado:

```bash
git remote add origin git@github.com:daddydiaz2/dots.git
git branch -M main
git push -u origin main
```

## Paso 6: Verificar en GitHub

1. Ve a: https://github.com/daddydiaz2/dots
2. Deberías ver todos los archivos:
   - `install.sh`
   - `README.md`
   - `packages/`
   - `config/`
   - `Scripts/`
   - etc.

## Paso 7: Probar la instalación

¡Prueba que funciona! En una VM o máquina nueva:

```bash
curl -fsSL https://raw.githubusercontent.com/daddydiaz2/dots/main/install.sh | bash
```

O descarga primero:

```bash
curl -fsSL https://raw.githubusercontent.com/daddydiaz2/dots/main/install.sh -o install.sh
bash install.sh
```

## 📋 Estructura Final del Repositorio

Tu repo debería verse así:

```
dots/
├── .git/                  # Git interno
├── .gitignore            # Archivos ignorados
├── install.sh            # Script principal ⭐
├── README.md             # Documentación
├── packages/             # Listas de paquetes
│   ├── official.txt
│   ├── aur.txt
│   └── groups/
│       ├── dev.txt
│       ├── multimedia.txt
│       ├── email.txt
│       └── vm.txt
├── config/               # TODOS tus dotfiles
│   ├── hypr/
│   ├── kitty/
│   ├── nvim/
│   ├── zsh/
│   └── ...
├── Scripts/              # Scripts personalizados
├── fonts/                # Fuentes personalizadas
└── scripts/              # Scripts auxiliares
    └── export-dotfiles.sh
```

## 🔄 Actualizar en el futuro

Cuando hagas cambios en tu config:

```bash
cd ~/arch-hyprland-dots

# Exportar cambios actuales
bash scripts/export-dotfiles.sh

# Revisar cambios
git status

# Agregar cambios
git add .

# Commit
git commit -m "Update: descripción de cambios"

# Subir
git push origin main
```

## 🛠️ Solución de Problemas

### Error: "remote already exists"

```bash
git remote remove origin
git remote add origin https://github.com/daddydiaz2/dots.git
```

### Error: "failed to push some refs"

```bash
# Si el repo remoto tiene cambios diferentes
git pull origin main --rebase
git push origin main
```

### Error: "permission denied"

Verifica que tienes acceso al repositorio `daddydiaz2/dots`

## ✅ Checklist Final

Antes de que otros usen tu script, verifica:

- [ ] No hay contraseñas ni tokens en los archivos
- [ ] El README explica bien el proceso
- [ ] Has probado el script en una instalación limpia
- [ ] Las URLs en `install.sh` apuntan a tu repo
- [ ] Los permisos de los scripts son ejecutables (`chmod +x install.sh`)

## 🎉 ¡Listo!

Tu configuración ahora está en GitHub y cualquiera puede instalarla con:

```bash
curl -fsSL https://raw.githubusercontent.com/daddydiaz2/dots/main/install.sh | bash
```

**Nota**: La primera vez que alguien ejecute esto, bajará todo tu repositorio y aplicará tu configuración completa.
