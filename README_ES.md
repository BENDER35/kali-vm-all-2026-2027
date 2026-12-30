# Kali-VM Build-Script - Guía en Español

_Kali Linux Máquina Virtual (VM) image builder, via `debos` (con `fakemachine` y `KVM`)._

Estos son los mismos [build-scripts](https://gitlab.com/kalilinux/build-scripts) que el equipo de [Kali](https://www.kali.org/) usa para generar las imágenes oficiales de VM de Kali Linux, encontradas en [kali.org/get-kali/](https://www.kali.org/get-kali/).

Para más información, consulta: [kali.org/docs/virtualization/](https://www.kali.org/docs/virtualization/).

## Compilar tu Kali

¡Hoy mismo!

## Requisitos previos

Recomendamos compilar en un host basado en Linux, que coincida con la arquitectura deseada.

Hay varias formas de ponerse listo para usar el script de construcción. Puedes usar ya sea:

- `build.sh` - Compilar directamente desde tu máquina
- `build-in-container.sh` - Compilar desde dentro de un contenedor _(como Docker o Podman)_ <!-- Debería poder usar otros alternativos, pero están sin probar -->

Para que este script funcione, **requerirá KVM**. Sin embargo, no se necesita acceso de superusuario.

La razón por la que KVM es requerido es que la compilación sucede realmente desde dentro de una máquina virtual (VM), que se crea sobre la marcha por la herramienta de construcción [debos](https://github.com/go-debos/debos).

_El `debos` usa [`fakemachine`](https://github.com/go-debos/fakemachine) bajo el capó, que a su vez depende de `QEMU+KVM`._

- - -

### Primeros pasos

Primero instala `git`, y asegúrate de que el repositorio esté clonado localmente:

```console
$ sudo apt-get install --no-install-recommends \
    git ca-certificates
$ git clone https://gitlab.com/kalilinux/build-scripts/kali-vm.git
$ cd ./kali-vm/
```

- - -

Debido a los requisitos de QEMU/KVM, debes ser parte del grupo `kvm`. Puedes comprobarlo haciendo:

```console
$ # No eres parte del grupo
$ grep kvm /etc/group
kvm:x:104:
$ # Eres parte del grupo
$ grep kvm /etc/group
kvm:x:104:kali$
```

Si tu nombre de usuario no aparece en la línea devuelta (por ejemplo, `kali`), significa que no estás en el grupo `kvm`, y debes añadirte tú mismo al mismo. Puedes hacer eso realizando:

```console
$ sudo adduser $USER kvm
```

Luego **cierra sesión e inicia sesión nuevamente** para que el cambio surta efecto. <!-- No cierres la terminal y la vuelvas a abrir, sino que cierre sesión de Xfce! -->

...o

```console
$ newgrp kvm
```

<!-- libvirt == Si usas podman sin root -->

### Compilar desde el Host (Kali)

Para compilar directamente en tu host, con `build.sh`, instala las dependencias de compilación:

```console
$ sudo apt-get install --no-install-recommends \
    debos \
    linux-image-amd64 \
    parted \
    dosfstools e2fsprogs \
    zerofree \
    7zip bmap-tools qemu-utils xz-utils \
    xkb-data
```

<!-- Esto debería coincidir con lo que está en: [Dockerfile](./Dockerfile) & [kali.org/docs/virtualization/](https://www.kali.org/docs/virtualization/)
     Alt: $ sudo apt-get install 7zip debos dosfstools qemu-utils zerofree -->

`xkb-data` es opcional, solo ayuda a validar los ajustes - no ocupa mucho espacio.

Ahora puedes usar `./build.sh`, lo que compilará una imagen de VM de Kali directamente en tu máquina.

### Opciones nuevas

#### Distro family

Puedes seleccionar la familia de distribución a compilar con `-e`/`--distro`:

```console
$ ./build.sh -e debian
$ ./build.sh -e ubuntu
$ ./build.sh -e all
```

Soporte para: `kali`, `debian`, `ubuntu`, `all` (cualquier distribución derivada de Debian)

#### Compresión

Después de la compilación, puedes comprimir el resultado con `-c`/`--compress` y `-f`/`--compress-format`:

```console
$ ./build.sh -c -f 7z
$ ./build.sh -c -f rar
$ ./build.sh -c -f zip  # por defecto
```

#### Sincronización

Sube los cambios a GitHub y GitLab después de la compilación:

```console
$ ./build.sh --sync
```

#### Paquetes flatpak y snap

Puedo instalar paquetes flatpak y snap dentro de la VM:

```console
$ ./build.sh --flatpak
$ ./build.sh --snap
```

#### Paquete de release

Crea un archivo zip y un paquete .deb con el script y archivos de configuración:

```console
$ ./build.sh --package
```

### Opciones clásicas

Las opciones `-D`/`--desktop`, `-v`/`--variant`, `-s`/`--size`, etc., siguen funcionando igual que antes, ahora con soporte para distribuciones Debian y Ubuntu.

Los escritorios disponibles siguen siendo: `xfce`, `e17`, `gnome`, `i3`, `kde`, `lxde`, `mate`, `none`.

### Compilar una imagen de Debian

```console
$ ./build.sh -e debian -D gnome -v vmware
```

### Compilar una imagen de Ubuntu

```console
$ ./build.sh -e ubuntu -D kde -v virtualbox
```

### Compilar con sabor de Ubuntu

```console
$ ./build.sh -e ubuntu -g kubuntu   # KDE Plasma (Kubuntu)
$ ./build.sh -e ubuntu -g xubuntu   # Xfce (Xubuntu)
$ ./build.sh -e ubuntu -g lubuntu   # LXQt (Lubuntu)
$ ./build.sh -e ubuntu -g all       # Todos los sabores de Ubuntu
```

### Compilar con todos los escritorios

```console
$ ./build.sh -e debian -D all       # Instala todos los escritorio
$ ./build.sh -e ubuntu -D all       # Instala todos los escritorios en Ubuntu
```

### Comprimir y añadir flatpak/snap

```console
$ ./build.sh -c -f 7z --flatpak --snap
```

- - -

Para más información y ejemplos, consulta la ayuda:

```console
$ ./build.sh --help
```

### Variantes y formatos

Diferentes variantes de imagen se pueden compilar, dependiendo de qué motor de VM quieras ejecutar la imagen de Kali. La variantedefine principalmente qué paquete extra se instala en la imagen, para añadir soporte para un motor de virtualización en particular. Luego el FORMATO define el formato para el disco virtual, y qué archivos de metadatos producir.

Si no se establece, el formato (`-f`/`--format`) se establece automáticamente según la variante (`-v`/`--variant`). No toda combinación de variante y formato tiene sentido, por lo que la tabla a continuación intenta resumir las combinaciones más comunes.

| variante   | formato    | formato de disco          | metadatos | pack |
| ---------- | ---------- | ------------------------- | --------- | ---- |
| generic    | raw        |       raw (fichero esparcido) |     none |      |
| generic    | ova        |    streamOptimized VMDK |      OVF |  OVA |
| generic    | ovf        |   monolithicSparse VMDK |      OVF |      |
| qemu       | qemu       |                   QCOW2 |     none |      |
| virtualbox | virtualbox |                     VDI |     VBOX |      |
| vmware     | vmware     | 2GbMaxExtentSparse VMDK |      VMX |      |

Las imágenes `generic` vienen con paquetes de virtualización pre-instalados para QEMU, VirtualBox y VMware, por lo que el nombre de "genérico".

Mientras que otras imágenes, que apuntan a un motor de VM en particular, solo vienen con soporte para este motor de virtualización en particular.

Solo el formato `ova` define un contenedor: el resultado de la compilación es un archivo `.ova`, que es un archivo tar. Para otros formatos, la compilación produce archivos separados. Pueden agruparse juntos en un archivo 7z con `-z`/`--zip`.

Hay también un tipo `rootfs`: esto no es una imagen. Es un árbol de sistema de archivos de Kali Linux, sin el kernel y el arrancador, y empaquetado en un archivo `.tar.gz`. El caso de uso principal es reutilizarlo como entrada para compilar una imagen OS, y no está pensado para usarse fuera del sistema de compilación.

#- Guía detallada (ES): [GUIA_DETALLADA_SCRIPT_Y_VIRTUALIZACION_ES.md](GUIA_DETALLADA_SCRIPT_Y_VIRTUALIZACION_ES.md)
- Detailed guide (EN): [DETAILED_SCRIPT_AND_VIRTUALIZATION_GUIDE_EN.md](DETAILED_SCRIPT_AND_VIRTUALIZATION_GUIDE_EN.md)

## Opciones adicionales

Estas opciones amplían el script principal:

- `-e, --distro DISTRO` — familia de distro (`kali`, `debian`, `ubuntu`, o `all` para derivados de Debian)
- `-g, --flavor FLAVOR` — sabor de Ubuntu (`desktop`, `kubuntu`, `xubuntu`, `lubuntu`, `ubuntu-gnome`, `ubuntu-mate`, `all`)
- `--flatpak` / `--snap` — incluye soporte Flatpak/Snap en la imagen
- `-c, --compress` con `--compress-format {zip,7z,rar}` — comprime los artefactos generados
- `--sync` — hace push de la rama actual a los remotos git configurados (`origin`, `github`, `gitlab`)
- `--package` — crea paquetes de release de los scripts (`zip` y `.deb`)
- `--interactive` — solicita interactivamente los valores principales
- `--json-log` — emite líneas de log en formato JSON para eventos clave
- `--health-check` — valida los artefactos y checksums generados al finalizar
- `--config FILE` — carga valores por defecto desde un archivo `clave: valor` (por defecto: `config.yaml`)
- `--dry-run` — resuelve y muestra la configuración, luego sale sin construir
- `--list-targets` — lista distros/versiones/escritorios integrados (Debian/Ubuntu incl. antiguas/EOL, cybersec)
- `--matrix` — construye/dry-run una VM por combinación versión/escritorio
- `--all-versions` — expande todas las versiones integradas de la distro (usar con --matrix)
- `--all-desktops` — expande escritorios (usar con --matrix); usa `-D all` para una imagen con todos los escritorios
- `--digital-cert RUTA` — integra un certificado digital en la VM (`/etc/digital-certificates/`)
- `--low-resource-signing` — crea un perfil de VM de bajos recursos para firma digital (escritorio ligero, menos recursos, paquetes de firma)
- `-V, --script-version` — muestra la versión del script

Ejemplo:

```console
$ ./build.sh --dry-run -e ubuntu -g kubuntu -a arm64 --config mybuild.yaml
$ ./build.sh --package
```

## Configuración de proxy de caché APT

Cuando se compilan imágenes OS, es útil tener un mecanismo de caché para evitar descargar todos los paquetes de Internet una y otra vez. Para este efecto, el script de compilación intenta detectar proxies de caché conocidos que estarían ejecutándose en el host local. Primero se refiere a la configuración APT `Acquire::http::Proxy` del host. Si no está establecido, entonces intenta detectar `apt-cacher-ng` y `squid-deb-proxy` comprobando si un servicio está escuchando en su puerto predeterminado. Este mecanismo no funciona para `approx` (un proxy APT bien conocido), ya que se inicia bajo demanda.

Para anular esta detección, puedes exportar la variable de entorno `http_proxy` tú mismo.

Sin embargo, debes recordar que `debos` realiza la compilación dentro de una máquina virtual QEMU, por lo que `localhost` en el entorno de compilación se refiere a la máquina invitada VM, no al host que ejecuta el script de compilación. Si quieres alcanzar el host desde la VM, usarás: `http://10.0.2.2`.

Para usar un proxy que esté ejecutándose en tu máquina en el puerto `9876`, usa: `export http_proxy=http://10.0.2.2:9876`.

Si quieres asegurarte de que no se use ningún proxy, usa: `$ http_proxy= ./build.sh`.

Alternativamente, puedes configurar un [espejo local de Kali](https://www.kali.org/docs/community/setting-up-a-kali-linux-mirror/).

### Desplegar imagen VM

`-f`/`--format` decide el archivo de salida que obtienes, y cómo se importará.

Si no se establece, la salida se basará en `-v`/`--variant`. La excepción es `generic`, que da el formato `raw` (`*.img`).

| Formato        | Archivo            | Importado con                                                   |
| ------------- | ---------------- | --------------------------------------------------------------- |
| `qemu`        | `.qcow2`         | `qemu-system-x86_64` directamente, o `virt-manager`                |
| `virtualbox`  | `.vdi` + `.vbox` | Abrir la definición de máquina generada `.vbox`                   |
| `vmware`      | `.vmdk` + `.vmx` | Abrir la definición de máquina generada `.vmx`                    |
| `hyperv`      | `.vhdx` + `.ps1` | Ejecutar el `install-vm.bat` generado, que llamó a `create-vm.ps1` |
| `ova` / `ovf` | `.ova` / `.ovf`  | Archivo -> Importar Aplicación                                    |
| `vagrant`     | `.box`           | `vagrant box add`                                                 |
| `raw`         | `.img`           | `dd`, o adjuntar como un disco raw                                |

### Ejecutar en QEMU

Esta compilación se hizo con `-v`/`--variant` qemu, por lo que la salida es un `.qcow2`. La imagen es MBR con `grub-pc`, así que el firmware por defecto (SeaBIOS) la arranca. Solo `-v`/`--variant` hyperv está construido para UEFI.

```console
$ sudo apt-get install --no-install-recommends \
    qemu-system-x86
$ qemu-system-x86_64 \
    -drive file=output/kali-linux-rolling-qemu-amd64.qcow2,format=qcow2,if=virtio \
    -enable-kvm \
    -cpu host \
    -m 4096 \
    -smp cores=4
```

<!-- _NOTE: El default `-v`/`--variant` generic da un `.img` en lugar. Para arrancarlo, cambia el `-drive` a `file=output/kali-linux-rolling-generic-amd64.img,format=raw`._

### Vagrant

Compilado con `-f`/`--format` vagrant, por lo que la salida es un `.box` (que realmente es solo un archivo comprimido hecho a partir de la imagen variant, `metadata.json` y un archivo `Vagrantfile`). Puedes usar las cajas Vagrant preconstruidas [oficiales de HashiCorp](https://portal.cloud.hashicorp.com/vagrant/discover/kalilinux), o construir una propia. Para encender una caja que construiste mismo:

```console
$ vagrant box add --name kali-linux-rolling output/kali-linux-rolling-qemu-amd64.box
$ vagrant init kali-linux-rolling
$ vagrant up
```

Ver:

- [kali.org/docs/virtualization/](https://www.kali.org/docs/virtualization/)
- [kali.org/docs/virtualization/install-vagrant-guest-vm/](https://www.kali.org/docs/virtualization/install-vagrant-guest-vm/)
- [kali.org/docs/virtualization/customizing-kali-vagrant/](https://www.kali.org/docs/virtualization/customizing-kali-vagrant/)

### Depuración

#### Espacio insuficiente en el área de trabajo

Cuando el área de trabajo se llena (es decir, el valor `--scratchsize` es muy bajo), la compilación puede fallar con este tipo de mensaje de error:

```console
[...]: failed to write (No space left on device)
[...]: Cannot write: No space left on device
```

Solución: aumenta el valor de `--scratchsize`. Puedes pasar argumentos a debos después del carácter `--`, así que si necesitas por ejemplo 50G, puedes hacer `$ ./build.sh [...] -- --scratchsize=50G`.
 -->

### Solución de problemas

#### No suficiente espacio en el scratch area

Cuando el área scratch se llena (es decir, el valor `--scratchsize` es muy bajo), la compilación puede fallar con este tipo de mensaje de error:

```console
[...]: failed to write (No space left on device)
[...]: Cannot write: No space left on device
```

Solución: aumenta el valor de `--scratchsize`. Puedes pasar argumentos a debos después del carácter `--`, así que si necesitas por ejemplo 50G, puedes hacer `$ ./build.sh [...] -- --scratchsize=50G`.

#### Obtener una shell en la VM cuando la compilación falla

Cuando depuras fallos de compilación, es conveniente que te lancen a una shell dentro de la VM donde se realiza la compilación. Esto es posible dando la opción `--debug-shell` a debos: `$ ./build.sh [...] -- --debug-shell`.

### Estructura

- `./build.sh` - el punto de entrada principal _(llama a `debos`)_
- `./build-in-container.sh` - envuelve `./build.sh` dentro del entorno de ayuda para compilación usando [`./Dockerfile`](./Dockerfile)
- `./Dockerfile` - el contenedor de ayuda para compilación
- `./main.yaml` - la receta `debos` de nivel superior que realmente invoca _(llama a `./rootfs.yaml` luego `./image.yaml`)_
- `./rootfs.yaml` - la etapa `debootstrap`/instalación de paquetes de la receta
- `./image.yaml` - la etapa de particionamiento/arrancador/exportación de la receta
- `./scripts/` - scripts de ayuda usados (`export-*.sh` por formato, `setup-*.sh`, `finish-install*.sh`, `generate-*.sh`, `zerofree.sh`)
- `./overlays/` - archivos superpuestos directamente sobre el sistema de archivos de la imagen compilada
- `./kali-archive-keyring.gpg` - el keyring de Kali incorporado en la receta para instalación de paquetes

### Información de CI

El pipeline [`./.gitlab-ci.yml`](./.gitlab-ci.yml): <!-- Necesario un runner KVM-capable para compilar las imágenes, que no está disponible con GitLab SaaS -->

- **`lint`** - `shellcheck`/`yamllint`/`hadolint` contra los scripts y Dockerfile
- **`build_push_container`** - compila el contenedor de ayuda [`./Dockerfile`](./Dockerfile) y [lo publica](https://gitlab.com/kalilinux/build-scripts/kali-vm/container_registry)

### Limitaciones conocidas

Hay unas pocas limitaciones conocidas al usar este script de compilación:

- Docker rootless no está probado

Si encuentras algo, [haznos saber](https://gitlab.com/kalilinux/build-scripts/kali-vm/-/work_items)!

---

Build with love by the Kali Linux community.