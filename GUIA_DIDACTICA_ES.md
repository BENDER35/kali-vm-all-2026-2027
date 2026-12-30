# Guía Didáctica: Compilación de Máquinas Virtuales con Kali-VM Build-Script

## Introducción

Esta guía te enseñará a usar el script `build.sh` para crear máquinas virtuales de Kali Linux, Debian y Ubuntu con varios entornos de escritorio y variantes de virtualización.

## Instalación preliminar

1. Clona el repositorio:
   ```bash
   $ git clone https://gitlab.com/kalilinux/build-scripts/kali-vm.git
   $ cd kali-vm
   ```

2. Añade tu usuario al grupo kvm (requerido para KVM):
   ```bash
   $ sudo adduser $USER kvm
   $ newgrp kvm
   ```

3. Instala las dependencias:
   ```bash
   $ sudo apt-get install --no-install-recommends \
       debos linux-image-amd64 parted dosfstools e2fsprogs \
       zerofree 7zip bmap-tools qemu-utils xz-utils xkb-data
   ```

## Compilación básica

### Compilar una imagen genérica de Kali

```bash
$ ./build.sh
```

### Compilar con entorno de escritorio específico

```bash
$ ./build.sh -D gnome          # GNOME
$ ./build.sh -D kde            # KDE Plasma
$ ./build.sh -D xfce           # Xfce
$ ./build.sh -D none           # Sin entorno gráfico
```

### Seleccionar la variante (motor de virtualización)

```bash
$ ./build.sh -v qemu           # Formato QCOW2 para QEMU
$ ./build.sh -v virtualbox     # Formato VDI para VirtualBox
$ ./build.sh -v vmware         # Formato VMDK para VMware
$ ./build.sh -v hyperv         # Formato VHDX para Hyper-V
$ ./build.sh -v generic        # Sin formato específico (raw)
```

### Tamaño del disco

```bash
$ ./build.sh -s 50             # 50 GB
$ ./build.sh -s 100            # 100 GB
```

## Características nuevas

### Seleccionar distribución (-e/--distro)

Puedes compilar para diferentes distribuciones:

```bash
$ ./build.sh -e kali           # Kali Linux (por defecto)
$ ./build.sh -e debian         # Debian
$ ./build.sh -e ubuntu         # Ubuntu
$ ./build.sh -e all            # Cualquier distribución derivada de Debian
```

### Compresión posterior (-c/--compress -f/--compress-format)

Después de compilar, comprime los artefactos:

```bash
$ ./build.sh -c                # Comprimir con zip (predeterminado)
$ ./build.sh -c -f 7z          # Comprimir con 7z
$ ./build.sh -c -f rar         # Comprimir con rar
```

### Sincronizar con GitHub y GitLab (-/--sync)

Sube los cambios tanto a GitHub como a GitLab después de la compilación:

```bash
$ ./build.sh --sync            # Sincronizar con ambos repositorios
```

### Instalar flatpak y snap dentro de la VM

```bash
$ ./build.sh --flatpak         # Instala flatpak y aplicaciones de ejemplo
$ ./build.sh --snap            # Instala snap y aplicaciones de ejemplo
```

### Crear paquete de release (-/--package)

Crea un archivo zip y un paquete .deb con el script y archivos de configuración:

```bash
$ ./build.sh --package         # Crear paquetes de release
```

## Ejemplos prácticos

### Crear una VM de Debian con GNOME para VirtualBox

```bash
$ ./build.sh -e debian -D gnome -v virtualbox -s 60
```

### Crear una VM de Ubuntu con KDE y comprimir en 7z

```bash
$ ./build.sh -e ubuntu -D kde -v qemu -s 50 -c -f 7z
```

### Crear una VM con sabor de Ubuntu

```bash
$ ./build.sh -e ubuntu -g kubuntu   # KDE Plasma (Kubuntu)
$ ./build.sh -e ubuntu -g xubuntu   # Xfce (Xubuntu)
$ ./build.sh -e ubuntu -g lubuntu   # LXQt (Lubuntu)
$ ./build.sh -e ubuntu -g all       # Todos los sabores de Ubuntu
```

### Compilar con todos los escritorios

```bash
$ ./build.sh -e debian -D all      # Instala todos los escritorios
$ ./build.sh -e ubuntu -D all      # Instala todos los escritorios en Ubuntu
```

### Agregar soporte de flatpak a una compilación

```bash
$ ./build.sh --flatpak -e ubuntu -D xfce
```

### Compilar y mantener archivos temporales

```bash
$ ./build.sh -k                # Mantener archivos temporales de compilación
```

## Consejos adicionales

- Usa `-K same` para herdar el diseño del teclado del host
- Usa `-L same` para herdar la configuración regional del host
- Usa `-Z same` para herdar la zona horaria del host
- Usa `-m` para especificar un mirror personalizado
- Los logs de compilación se guardan en `${OUT_DIR}/${OUT_FILENAME}.log`

## Solución de problemas

### Espacio insuficiente en el área scratch

Si el área scratch se llena durante la compilación, aumenta el tamaño:

```bash
$ ./build.sh --scratchsize 60G
```

### Obtener acceso a la shell dentro de la VM cuando falla la compilación

```bash
$ DEBUG=1 ./build.sh -- --debug-shell
```

### Formato OVF no compatible con VMware ESXi

Consulta el [work item relacionado](https://gitlab.com/kalilinux/build-scripts/kali-vm/-/work_items/25#note_1301070132) para un workaround.

---

**Compilado con ayuda de la comunidad de Kali Linux.**

## Funciones extra

El script también soporta:
- `--config FILE` para cargar valores por defecto desde un archivo de configuración.
- `--interactive` para ingresar los valores principales de forma interactiva.
- `--dry-run` para validar/previsualizar la configuración resuelta sin construir.
- `--health-check` para verificar artefactos y checksums generados.
- `--json-log` para eventos de log en formato JSON.
- `--sync` para hacer push de la rama actual a los remotos git configurados.
- `--package` para crear paquetes de release `zip` y `.deb` de los scripts.
- `-V, --script-version` para mostrar la versión del script.
