#!/bin/bash

iDIR="$HOME/.config/mako/icons/" # Ajusta la ruta a donde están tus iconos

# Obtener Volumen del Micrófono
get_mic_volume() {
  volume=$(pamixer --default-source --get-volume)
  echo "$volume"
}

# Obtener icono del micrófono
get_mic_icon() {
  current=$(get_mic_volume)
  if [[ "$current" -eq "0" ]]; then
    echo "$iDIR/microphone-mute.png"
  else
    echo "$iDIR/microphone.png"
  fi
}

# Notificación con el icono correspondiente
notify_mic() {
  notify-send -h string:x-canonical-private-synchronous:mic-notify -u low -i "$(get_mic_icon)" "Mic Volume: $(get_mic_volume)%"
}

# Aumentar Volumen del Micrófono
inc_mic_volume() {
  pamixer --default-source -i 5 && notify_mic
}

# Disminuir Volumen del Micrófono
dec_mic_volume() {
  pamixer --default-source -d 5 && notify_mic
}

# Silenciar o Activar el Micrófono
toggle_mic_mute() {
  if [ "$(pamixer --default-source --get-mute)" == "false" ]; then
    pamixer --default-source -m && notify-send -h string:x-canonical-private-synchronous:mic-notify -u low -i "$iDIR/microphone-mute.png" "Mic Muted"
  else
    pamixer --default-source -u && notify-send -h string:x-canonical-private-synchronous:mic-notify -u low -i "$(get_mic_icon)" "Mic Unmuted"
  fi
}

# Ejecutar según el argumento pasado
if [[ "$1" == "up" ]]; then
  inc_mic_volume
elif [[ "$1" == "down" ]]; then
  dec_mic_volume
elif [[ "$1" == "mute" ]]; then
  toggle_mic_mute
else
  echo "Uso: $0 {up|down|mute}"
  exit 1
fi
