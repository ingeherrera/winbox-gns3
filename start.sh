#!/bin/sh
# Arranque del nodo WinBox para GNS3:
# 1) Si eth0 no tiene IP, le asigna una automática 169.254.x.x (como hace
#    Windows), para que funcione la conexión por MAC sin configurar nada.
# 2) Espera al servidor gráfico de GNS3 y abre Openbox, WinBox y la barra de
#    tareas (con botones para abrir WinBox y una terminal).

IFACE="eth0"

ip_automatica() {
    # Respeta la configuración del usuario: solo actúa si eth0 no tiene IPv4
    if ip -4 addr show dev "$IFACE" 2>/dev/null | grep -q "inet "; then
        return
    fi
    MAC="$(cat "/sys/class/net/$IFACE/address" 2>/dev/null)"
    [ -n "$MAC" ] || return
    # Dirección 169.254.X.Y calculada con la MAC: siempre la misma para este nodo
    B5=$(printf '%d' "0x$(echo "$MAC" | cut -d: -f5)")
    B6=$(printf '%d' "0x$(echo "$MAC" | cut -d: -f6)")
    X=$((B5 % 254 + 1))
    Y=$((B6 % 254 + 1))
    if ip addr add "169.254.$X.$Y/16" dev "$IFACE" 2>/dev/null; then
        echo "IP automática: 169.254.$X.$Y/16 en $IFACE"
    fi
}

ruta_por_defecto() {
    # Sin ruta por defecto, Linux no sabe por dónde enviar la petición de
    # MAC-Winbox. Se agrega con métrica alta para no estorbar a las del usuario.
    if [ -z "$(ip -4 route show default 2>/dev/null)" ]; then
        if ip route add default dev "$IFACE" metric 1000 2>/dev/null; then
            echo "Ruta por defecto agregada por $IFACE"
        fi
    fi
}

vigilar_red() {
    # GNS3 activa la interfaz solo cuando hay un cable conectado, y el cable
    # puede conectarse después de encender el nodo: se revisa cada 5 segundos.
    while true; do
        if [ -e "/sys/class/net/$IFACE" ]; then
            ip_automatica
            ruta_por_defecto
        fi
        sleep 5
    done
}

vigilar_red &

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
sleep 1

# Abre WinBox una vez al arrancar. Para abrir otro, o volver a abrirlo si se
# cierra, está el botón "WinBox" de la barra inferior.
winbox &

# Barra de tareas: si se cae, se vuelve a iniciar. Además mantiene vivo el nodo.
while true; do
    tint2 -c /etc/winbox-gns3/tint2rc
    sleep 1
done
