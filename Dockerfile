# WinBox para GNS3
# WinBox 4 nativo para Linux (sin Wine) + herramientas de red, para usarse como
# nodo en laboratorios MikroTik. GNS3 inyecta el servidor gráfico y el VNC
# cuando el nodo usa la consola "vnc", así que la imagen no trae VNC propio.
#
# WinBox NO viene incluido en este repositorio: se descarga del sitio oficial
# de MikroTik al construir la imagen, y su uso está sujeto a los términos de
# MikroTik (https://mikrotik.com/download).

FROM debian:bookworm-slim

# Versión de WinBox. Las versiones publicadas están en
# https://mikrotik.com/download/winbox
# Se puede cambiar al construir:  --build-arg WINBOX_VERSION=4.6
ARG WINBOX_VERSION=4.5
ARG WINBOX_URL=https://download.mikrotik.com/routeros/winbox/${WINBOX_VERSION}/WinBox_Linux.zip

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8

# 1) Librerías gráficas que pide WinBox 4 (Qt sobre X11/xcb)
# 2) Openbox (gestor de ventanas), tint2 (barra de tareas) y xterm (terminal)
# 3) Herramientas de red para practicar y para las pruebas del verificador
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl unzip \
        libxcb1 libxcb-cursor0 libxcb-icccm4 libxcb-image0 libxcb-keysyms1 \
        libxcb-randr0 libxcb-render-util0 libxcb-shape0 libxcb-shm0 \
        libxcb-sync1 libxcb-xfixes0 libxcb-xinerama0 libxcb-xkb1 \
        libxkbcommon0 libxkbcommon-x11-0 libgl1 libegl1 \
        libfontconfig1 libfreetype6 libdbus-1-3 fonts-dejavu-core \
        openbox tint2 xterm x11-utils \
        iproute2 iputils-ping traceroute mtr-tiny dnsutils \
        netcat-openbsd tcpdump python3 \
    && rm -rf /var/lib/apt/lists/*

# Descarga WinBox desde el sitio oficial de MikroTik
RUN mkdir -p /opt/winbox \
    && curl -fsSL "$WINBOX_URL" -o /tmp/winbox.zip \
    && unzip -q /tmp/winbox.zip -d /opt/winbox \
    && rm /tmp/winbox.zip \
    && WB="$(find /opt/winbox -type f -name 'WinBox' | head -n 1)" \
    && test -n "$WB" \
    && chmod +x "$WB" \
    && ln -sf "$WB" /usr/local/bin/winbox \
    && echo "$WINBOX_VERSION" > /opt/winbox/VERSION

COPY start.sh /usr/local/bin/start.sh
COPY terminal /usr/local/bin/terminal
COPY tint2rc /etc/winbox-gns3/tint2rc
RUN chmod +x /usr/local/bin/start.sh /usr/local/bin/terminal

# GNS3 guarda los volúmenes de Docker dentro de la carpeta del proyecto:
# así se conservan las sesiones y ajustes de WinBox entre reinicios del nodo.
VOLUME ["/root/.local/share/MikroTik"]

LABEL org.opencontainers.image.title="WinBox para GNS3" \
      org.opencontainers.image.description="WinBox 4 nativo y herramientas de red para laboratorios MikroTik en GNS3" \
      org.opencontainers.image.source="https://github.com/ingeherrera/winbox-gns3"

CMD ["/usr/local/bin/start.sh"]
