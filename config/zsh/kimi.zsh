#!/bin/zsh
# ============================================
# Kimi CLI Integration for Zsh
# https://github.com/moonshot-ai/kimi-cli
# ============================================

# Verificar que kimi está instalado
(( $+commands[kimi] )) || return

# --------------------------------------------
# Alias básicos
# --------------------------------------------

alias k='kimi'
alias kk='kimi --continue'              # Continuar sesión anterior
alias kn='kimi'                          # Nueva sesión
alias kt='kimi --thinking'               # Modo thinking

# --------------------------------------------
# Funciones útiles
# --------------------------------------------

# Preguntar a Kimi sobre un archivo
kcat() {
    [[ -z "$1" ]] && { echo "Uso: kcat <archivo> [pregunta]"; return 1 }
    local file="$1"
    shift
    local question="${*:-Explica este archivo}"
    
    [[ ! -f "$file" ]] && { echo "Error: Archivo '$file' no existe"; return 1 }
    
    kimi "Lee el archivo $file y $question"
}

# Kimi con el contenido de un comando
kask() {
    [[ -z "$1" ]] && { echo "Uso: kask '<comando>' [pregunta]"; return 1 }
    local cmd="$1"
    shift
    local question="${*:-Explica esto}"
    local output=$(eval "$cmd" 2>&1)
    
    kimi "Comando: $cmd
\`\`\`
$output
\`\`\`
$question"
}

# Kimi con contexto de git
kgit() {
    git rev-parse --git-dir &>/dev/null || { echo "No es un repo git"; return 1 }
    
    local question="${*:-Resume los cambios recientes}"
    local git_log=$(git log --oneline -10 2>/dev/null)
    local git_status=$(git status -s 2>/dev/null)
    local git_branch=$(git branch --show-current 2>/dev/null)
    
    kimi "Git context (rama: $git_branch):

Commits recientes:
\`\`\`
$git_log
\`\`\`

Estado:
\`\`\`
$git_status
\`\`\`

$question"
}

# Explicar error del último comando
kfix() {
    local last_exit=$?
    local last_cmd=$(fc -ln -1 | sed 's/^[[:space:]]*//')
    
    if [[ $last_exit -eq 0 ]]; then
        echo "✓ El último comando fue exitoso (no hay error que arreglar)"
        return 0
    fi
    
    kimi "Este comando falló (código $last_exit):
\`\`\`
$last_cmd
\`\`\`

Explica el error y cómo solucionarlo."
}

# Kimi con contexto del directorio actual
khere() {
    local question="${*:-Describe este proyecto}"
    local files=$(ls -la 2>/dev/null | head -20)
    local readme=$(cat README* 2>/dev/null | head -30)
    
    kimi "Directorio: $(pwd)

Archivos:
\`\`\`
$files
\`\`\`

${readme:+README preview:
\`\`\`
$readme
\`\`\`
}
$question"
}

# --------------------------------------------
# Widget: Alt+K para consultar sobre el comando actual
# --------------------------------------------

_kimi_widget() {
    local buffer_content="$BUFFER"
    
    if [[ -z "$buffer_content" ]]; then
        # Si no hay comando, abrir kimi normal
        BUFFER=""
        zle accept-line
        kimi
    else
        # Si hay comando, consultar sobre él
        BUFFER=""
        zle accept-line
        kimi "Explica este comando de zsh:
\`\`\`
$buffer_content
\`\`\`

¿Qué hace y hay alguna mejora posible?"
    fi
}

zle -N _kimi_widget
bindkey '\ek' _kimi_widget  # Alt+K

# --------------------------------------------
# Autocompletado para funciones
# --------------------------------------------

compdef '_files' kcat 2>/dev/null

# vim:ft=zsh
