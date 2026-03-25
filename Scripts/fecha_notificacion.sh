#!/bin/bash

# Ruta al icono del calendario (ajusta la ruta si es necesario)
icono_calendario="/home/daniel/.config/mako/icons/timer.png"

# Obtener el día de la semana y la fecha en el formato deseado
dia_semana=$(date +"%A")
fecha=$(date +"%d de %B de %Y")
fecha_completa="$dia_semana, $fecha"

# Obtener la hora actual
hora=$(date +"%H:%M")

# Enviar la notificación a Mako usando notify-send con salto de línea
notify-send -i "$icono_calendario" "Fecha" "$fecha_completa\n$hora" -t 10000
