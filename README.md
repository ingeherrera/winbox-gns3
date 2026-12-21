# winbox-gns3

Nodo de **WinBox 4 nativo para Linux** para usar dentro de tus laboratorios
MikroTik en **GNS3**. Funciona como la PC del administrador: la conectas a los 
dispositivos MikroTik del laboratorio, haces doble clic y se abre WinBox. Como está en la misma
red que los routers, funcionan **MAC-Winbox** y el **descubrimiento de vecinos**.

Trae además herramientas de red para practicar: `ping`, `traceroute`, `mtr`,
`dig`, `nc`, `tcpdump` y `python3`.

> **Importante:** este repositorio **no incluye WinBox**. La imagen lo descarga
> del sitio oficial de MikroTik cuando la construyes en tu propia GNS3 VM, y su
> uso está sujeto a los términos de MikroTik (https://mikrotik.com/download).
> Este proyecto es independiente y no está afiliado a MikroTik.

---

## Requisitos

- GNS3 con la **GNS3 VM** (la VM ya trae Docker; no necesitas instalar Docker
  ni WSL en Windows).
- Internet en la GNS3 VM la primera vez.

## Instalación (2 pasos)

### Paso 1. Construye la imagen en tu GNS3 VM

Abre la terminal de la GNS3 VM (opción **Shell** del menú de la VM, o por SSH
con el usuario `gns3` y contraseña `gns3`) y pega:

```bash
docker build -t ingeherrera/winbox:4.5 https://github.com/ingeherrera/winbox-gns3.git#main
```

Tarda unos minutos. Al terminar, comprueba que la imagen existe:

```bash
docker images ingeherrera/winbox
```

**Si el comando falla con un error sobre `git`**, usa esta alternativa, que
descarga el repositorio sin necesitar git:

```bash
curl -L https://github.com/ingeherrera/winbox-gns3/archive/refs/heads/main.tar.gz | tar xz
cd winbox-gns3-main
docker build -t ingeherrera/winbox:4.5 .
```

### Paso 2. Importa el nodo en GNS3

1. Descarga winbox-4.5.gns3a: en este repositorio, haz clic en el archivo y luego en el botón Download raw file (el ícono de descarga, arriba a la derecha), o abre https://raw.githubusercontent.com/ingeherrera/winbox-gns3/main/winbox-4.5.gns3a y guárdalo con Ctrl + S.
2. En GNS3: **File > Import appliance** y elige el archivo.
3. Instálalo en el servidor **GNS3 VM**.

El nodo **WinBox-4.5** aparece entre los dispositivos finales.

> Construye la imagen (paso 1) **antes** de arrastrar el nodo a un proyecto.
> Si no existe, GNS3 intentará descargarla de Docker Hub y dará un error.

## Uso

1. Arrastra **WinBox-4.5** al proyecto y conéctalo al switch o al router.
2. Enciende el nodo y haz **doble clic**: se abre WinBox. Ya puedes entrar al
   router por su dirección MAC, aunque todavía no tenga IP.

**No necesitas configurar la red del nodo.** Si `eth0` no tiene IP, el nodo se
asigna una automática del rango `169.254.x.x` (como hace Windows cuando no hay
DHCP), suficiente para la conexión por MAC y el descubrimiento de vecinos.

**Si quieres una IP propia** (por ejemplo, para entrar por IP o hacer ping),
apaga el nodo y usa **clic derecho > Edit config**:

```
auto eth0
iface eth0 inet static
    address 192.168.88.10
    netmask 255.255.255.0
    gateway 192.168.88.1
```

O `iface eth0 inet dhcp` si el router entrega DHCP. Si configuras tu propia IP,
el nodo la respeta y no agrega la automática.
3. Enciende el nodo y haz **doble clic**: se abre WinBox.

Si cierras WinBox, se vuelve a abrir solo a los 2 segundos. Las sesiones y
ajustes de WinBox se guardan dentro del proyecto de GNS3.

**Si WinBox no abre:** en la GNS3 VM, `docker ps -a` muestra el contenedor y
`docker logs <id>` el error.

