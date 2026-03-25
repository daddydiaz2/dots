#!/bin/bash

# Script principal para generar proyecto full-stack con zenity

# Función para mostrar error y salir
error_exit() {
    zenity --error --text="$1" --title="Error"
    exit 1
}

# Verificar que zenity esté instalado
if ! command -v zenity &> /dev/null; then
    echo "Error: zenity no está instalado. Instálalo con: sudo apt install zenity"
    exit 1
fi

# Verificar que yad esté instalado (opcional pero recomendado)
if ! command -v yad &> /dev/null; then
    zenity --info --text="yad no está instalado. Se usará zenity básico. Para mejor experiencia instala yad: sudo apt install yad"
fi

# Diálogo de bienvenida
zenity --info --text="Bienvenido al Generador de Proyectos Full-Stack\n\nEste script creará un proyecto completo con:\n- Frontend: React + ShadCN + Vite\n- Backend: FastAPI + PostgreSQL\n- Docker + Docker Compose\n- Autenticación JWT\n- Sistema de permisos granulares" --title="Generador Full-Stack"

# Configuración del proyecto
PROJECT_NAME=$(zenity --entry --text="Nombre del proyecto:" --entry-text="mi-proyecto" --title="Configuración")
[ $? -ne 0 ] && exit 1
[ -z "$PROJECT_NAME" ] && error_exit "El nombre del proyecto no puede estar vacío"

PROJECT_DIR=$(zenity --file-selection --directory --filename="$HOME/Proyectos/" --title="Seleccionar directorio donde crear el proyecto")
[ $? -ne 0 ] && exit 1

# Verificar si el directorio ya existe
if [ -d "$PROJECT_DIR/$PROJECT_NAME" ]; then
    zenity --question --text="El directorio $PROJECT_DIR/$PROJECT_NAME ya existe. ¿Quieres sobrescribirlo?" --title="Confirmar"
    [ $? -ne 0 ] && exit 1
    rm -rf "$PROJECT_DIR/$PROJECT_NAME"
fi

# Configuración de puertos
BACKEND_PORT=$(zenity --entry --text="Puerto para el backend:" --entry-text="8000" --title="Configuración de Puertos")
[ $? -ne 0 ] && exit 1
[ -z "$BACKEND_PORT" ] && BACKEND_PORT="8000"

FRONTEND_PORT=$(zenity --entry --text="Puerto para el frontend:" --entry-text="3000" --title="Configuración de Puertos")
[ $? -ne 0 ] && exit 1
[ -z "$FRONTEND_PORT" ] && FRONTEND_PORT="3000"

# Configuración del administrador
ADMIN_USERNAME=$(zenity --entry --text="Usuario administrador:" --entry-text="admin" --title="Usuario Administrador")
[ $? -ne 0 ] && exit 1
[ -z "$ADMIN_USERNAME" ] && ADMIN_USERNAME="admin"

ADMIN_EMAIL=$(zenity --entry --text="Email del administrador:" --entry-text="admin@example.com" --title="Usuario Administrador")
[ $? -ne 0 ] && exit 1
[ -z "$ADMIN_EMAIL" ] && ADMIN_EMAIL="admin@example.com"

ADMIN_PASSWORD=$(zenity --password --title="Contraseña del Administrador")
[ $? -ne 0 ] && exit 1
[ -z "$ADMIN_PASSWORD" ] && error_exit "La contraseña no puede estar vacía"

# Confirmar configuración
CONFIRM=$(zenity --list --radiolist --title="Confirmar Configuración" --text="Revisa la configuración:" \
    --column="Seleccionar" --column="Opción" --column="Valor" \
    TRUE "Nombre del proyecto" "$PROJECT_NAME" \
    TRUE "Directorio" "$PROJECT_DIR" \
    TRUE "Puerto Backend" "$BACKEND_PORT" \
    TRUE "Puerto Frontend" "$FRONTEND_PORT" \
    TRUE "Usuario Admin" "$ADMIN_USERNAME" \
    TRUE "Email Admin" "$ADMIN_EMAIL")

[ $? -ne 0 ] && exit 1

# Crear directorio del proyecto
mkdir -p "$PROJECT_DIR/$PROJECT_NAME"

# Barra de progreso
(
echo "10"
echo "# Creando estructura del proyecto..."

# Llamar a los módulos generadores
bash "$(dirname "$0")/generate_structure.sh" "$PROJECT_DIR/$PROJECT_NAME" "$PROJECT_NAME"

echo "30"
echo "# Generando backend..."

bash "$(dirname "$0")/generate_backend.sh" "$PROJECT_DIR/$PROJECT_NAME" "$PROJECT_NAME" "$BACKEND_PORT" "$ADMIN_USERNAME" "$ADMIN_EMAIL" "$ADMIN_PASSWORD"

echo "60"
echo "# Generando frontend..."

bash "$(dirname "$0")/generate_frontend.sh" "$PROJECT_DIR/$PROJECT_NAME" "$PROJECT_NAME" "$FRONTEND_PORT" "$BACKEND_PORT"

echo "80"
echo "# Configurando Docker..."

bash "$(dirname "$0")/generate_docker.sh" "$PROJECT_DIR/$PROJECT_NAME" "$PROJECT_NAME" "$BACKEND_PORT" "$FRONTEND_PORT"

echo "100"
echo "# Proyecto creado exitosamente!"

) | zenity --progress --title="Generando Proyecto" --text="Iniciando..." --percentage=0 --auto-close

# Diálogo final
if zenity --question --text="¡Proyecto '$PROJECT_NAME' creado exitosamente!\n\n¿Quieres abrir el proyecto con VSCode?\n\nPara iniciar manualmente:\ncd '$PROJECT_DIR/$PROJECT_NAME'\ndocker-compose up --build\n\nFrontend: http://localhost:$FRONTEND_PORT\nBackend: http://localhost:$BACKEND_PORT\n\nUsuario admin: $ADMIN_USERNAME\nContraseña: [oculta]" --title="Proyecto Creado" --ok-label="Abrir con VSCode" --cancel-label="Cerrar"; then
    code "$PROJECT_DIR/$PROJECT_NAME"
fi