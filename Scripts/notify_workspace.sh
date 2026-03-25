#!/bin/bash

# Notificación única para los espacios de trabajo
notify_id="workspace_notify"

# Envía la notificación de trabajo
notify_user() {
  # Envía la notificación usando el ID único
  notify-send -h string:x-canonical-private-synchronous:sys-notify -u low -i "workspace" "Espacio de trabajo" "$1" -t 1000

}

# Cambiar de espacio de trabajo
change_workspace() {
  # Aquí debes agregar el comando para cambiar de espacio de trabajo
  # Ejemplo: i3-msg workspace "$1"

  # Llama a notify_user con el nuevo espacio de trabajo
  notify_user "$1"
}

# Comprobar el argumento para cambiar de espacio de trabajo
if [[ $# -eq 1 ]]; then
  change_workspace "$1"
else
  echo "Uso: $0 <nombre_del_workspace>"
fi
