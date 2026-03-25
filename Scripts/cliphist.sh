#!/bin/bash

case $1 in
d)
  cliphist list | wofi --dmenu --prompt "Cliphist" | cliphist delete
  ;;

w)
  if [ "$(echo -e "Clear\nCancel" | wofi --dmenu --prompt "Clear clipboard?")" == "Clear" ]; then
    cliphist wipe
  fi
  ;;

*)
  cliphist list | wofi --dmenu --prompt "Cliphist" | cliphist decode | wl-copy
  ;;
esac
