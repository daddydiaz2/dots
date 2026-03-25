#!/bin/bash

# Selecciona la imagen a redimensionar
IMAGE_PATH=$(zenity --file-selection --title="Selecciona la imagen a redimensionar" --file-filter="*.png;*.jpg;*.jpeg;*.bmp;*.gif")
if [ -z "$IMAGE_PATH" ]; then
  zenity --error --text="No seleccionaste ninguna imagen."
  exit 1
fi

# Solicita el nuevo ancho
NEW_WIDTH=$(zenity --entry --title="Nuevo Ancho" --text="Ingresa el nuevo ancho (en píxeles):")
if ! [[ "$NEW_WIDTH" =~ ^[0-9]+$ ]]; then
  zenity --error --text="Por favor, ingresa un número válido para el ancho."
  exit 1
fi

# Solicita el nuevo alto
NEW_HEIGHT=$(zenity --entry --title="Nuevo Alto" --text="Ingresa el nuevo alto (en píxeles):")
if ! [[ "$NEW_HEIGHT" =~ ^[0-9]+$ ]]; then
  zenity --error --text="Por favor, ingresa un número válido para el alto."
  exit 1
fi

# Selecciona el directorio donde guardar la nueva imagen
SAVE_PATH=$(zenity --file-selection --directory --title="Selecciona el directorio para guardar la imagen redimensionada")
if [ -z "$SAVE_PATH" ]; then
  zenity --error --text="No seleccionaste ningún directorio."
  exit 1
fi

# Crea el nombre de la nueva imagen
BASE_NAME=$(basename "$IMAGE_PATH")
NEW_IMAGE_NAME="${BASE_NAME%.*}_resized.${BASE_NAME##*.}"
FINAL_PATH="$SAVE_PATH/$NEW_IMAGE_NAME"

# Redimensiona la imagen usando ImageMagick
if command -v convert &>/dev/null; then
  convert "$IMAGE_PATH" -resize "${NEW_WIDTH}x${NEW_HEIGHT}" "$FINAL_PATH"
  zenity --info --text="La imagen se ha redimensionado y guardado como:\n$FINAL_PATH"
else
  zenity --error --text="ImageMagick no está instalado. Por favor, instálalo para usar este script."
  exit 1
fi
