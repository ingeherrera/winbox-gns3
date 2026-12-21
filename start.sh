#!/bin/sh
# Arranque de la estación: espera a que GNS3 tenga listo el servidor gráfico,
# abre el gestor de ventanas y mantiene WinBox abierto.

# Por si el entorno no define DISPLAY
: "${DISPLAY:=:0}"
export DISPLAY

# Espera hasta 60 segundos a que el servidor gráfico responda
i=0
until xdpyinfo >/dev/null 2>&1; do
    i=$((i + 1))
    if [ "$i" -ge 60 ]; then
        echo "No hay servidor gráfico. ¿El nodo usa la consola VNC?"
        # Deja el contenedor vivo para poder entrar por la terminal
        exec sleep infinity
    fi
    sleep 1
done

openbox &

# Si el usuario cierra WinBox, se vuelve a abrir a los 2 segundos
while true; do
    winbox
    sleep 2
done
