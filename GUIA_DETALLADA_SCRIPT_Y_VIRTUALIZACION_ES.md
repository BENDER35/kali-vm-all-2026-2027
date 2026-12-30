# Guía detallada: script, virtualización y virtualizadores

Esta guía explica de forma pormenorizada cómo funciona `build.sh` en este repositorio, qué hace cada capa (script, Debos, recetas YAML, scripts de instalación/exportación) y cómo se relaciona con la virtualización a nivel de hardware, BIOS/UEFI, firmware libre y los distintos virtualizadores.

## 1. Qué hace este proyecto

Este proyecto genera imágenes de máquinas virtuales (y también `rootfs.tar.gz`) a partir de recetas reproducibles. No instala un sistema "a mano": construye el sistema desde un bootstrap de paquetes y luego lo exporta al formato de VM deseado.

Piezas principales:
- `build.sh`: orquestador principal (CLI, validación, perfiles de distro, matriz, dry-run, empaquetado).
- `main.yaml`: receta Debos principal; conecta `rootfs.yaml` e `image.yaml`.
- `rootfs.yaml`: crea el sistema base (debootstrap + paquetes + configuración).
- `image.yaml`: particiona disco, instala kernel/bootloader, configura swap, instala soporte de virtualización y exporta imagen.
- `scripts/`: scripts de instalación, limpieza y exportación.
- `overlays/`: archivos copiados al sistema.
- `config.yaml`: ejemplo de configuración por defecto.

## 2. Cómo funciona `build.sh` (flujo interno)

### 2.1 Carga inicial
1. Define valores por defecto (`DEFAULT_*`) para arquitectura, distro, suite, escritorio, memoria, tamaño, etc.
2. Lee variables de entorno (permite preconfigurar por entorno).
3. Preescanea `--config` para cargar un archivo de configuración antes del parseo completo.
4. Carga config (`key: value` o `key=value`) solo para claves permitidas.

### 2.2 Parseo de argumentos
- Normaliza `--opcion=valor`.
- Acepta opciones de build, VM, empaquetado, sync, matriz y diagnóstico.
- `--dry-run` no construye: resuelve y muestra configuración.
- `--list-targets` muestra catálogos integrados.
- `--matrix` ejecuta combinaciones (version/escritorio).

### 2.3 Resolución de perfil de distro
`build.sh` resuelve un perfil según `-e/--distro`:
- familia (`debian`, `ubuntu`, `kali`)
- mirror por defecto
- keyring por defecto
- componentes APT
- kernel por defecto
- tipo de metapaquetes de escritorio

Perfiles integrados: `kali`, `debian`, `ubuntu`, `parrot`, `backbox` (y modo genérico para IDs Debian-derivados con mirror/suite/keyring).

### 2.4 Validación
- Valida arquitectura, formato, variante, swap, hostname, usuario/contraseña.
- Para Kali valida ramas Kali; para Debian/Ubuntu permite suites/codenames (incluidas versiones antiguas/EOL) indicadas por `-b`.
- Mapea sabores Ubuntu (`kubuntu`, `xubuntu`, etc.) a escritorio/metapaquete.

### 2.5 Generación de nombre de salida
El nombre incluye distro, versión/suite, variante, escritorio y arquitectura, para evitar colisiones en matrices:
`<distro>-linux-<version>-<variant>-<desktop>-<arch>`

### 2.6 Ejecución de Debos
`build.sh` invoca `debos` con variables `-t` (arch, branch, mirror, keyring, pkg_prefix, components, kernel_package, etc.) y la receta `main.yaml`.
- Crea directorio de salida.
- Guarda log.
- Puede comprimir (`-z`), chequear salud (`--health-check`), sincronizar git (`--sync`) y empaquetar scripts (`--package`).

## 3. Cómo funcionan las recetas

### 3.1 `main.yaml`
- Si se construye desde rootfs existente, lo desempaqueta.
- Si no, ejecuta `rootfs.yaml`.
- Si la variante no es `rootfs`, ejecuta `image.yaml`.
- Si la variante es `rootfs`, empaqueta el tarball.

### 3.2 `rootfs.yaml`
- `debootstrap`: crea el sistema base usando mirror/suite/componentes/keyring.
- Ejecuta scripts de preseed/paquetes base/locale/timezone/hostname.
- Instala paquetes núcleo según familia (Kali usa metapaquetes Kali; Debian/Ubuntu usan paquetes base).
- Instala escritorio:
  - Kali: `kali-linux-desktop-*` / grupos.
  - Debian: `task-*-desktop`.
  - Ubuntu: `ubuntu-desktop`, `kubuntu-desktop`, etc.
- Crea usuario, aplica ajustes finales y limpia.

### 3.3 `image.yaml`
- Particiona imagen (MBR o GPT/UEFI).
- Monta filesystem y configura swap.
- Instala kernel/bootloader (`linux-image-*`/`linux-image-generic` según perfil).
- Instala soporte de virtualización por variante.
- Finaliza configuración (y fuentes APT solo en Kali por seguridad).
- Exporta al formato solicitado.

## 4. Modos útiles para tu objetivo

### 4.1 Una VM por versión y escritorio (un archivo por combinación)
```bash
./build.sh -e debian --all-versions --all-desktops --matrix --dry-run
./build.sh -e ubuntu --all-versions --all-desktops --matrix --dry-run
```

### 4.2 Una VM con todos los escritorios juntos
```bash
./build.sh -e debian -b bookworm -D all
./build.sh -e ubuntu -b noble -D all
```

### 4.3 Una VM por versión con todos los escritorios juntos
```bash
./build.sh -e debian --all-versions -D all --matrix --dry-run
```

### 4.4 Cybersec (Debian/Ubuntu-based)
```bash
./build.sh -e kali -b kali-rolling -D xfce --dry-run
./build.sh -e parrot -b lory -D mate --dry-run
./build.sh -e backbox -b noble -D xfce --dry-run
```

Nota: “todas las versiones antiguas (EOL)” están listadas para selección/matriz; las versiones archivadas pueden requerir `--mirror` de archivo y keyrings/ajustes específicos. El script soporta override (`--mirror`, `--keyring`, `--components`, `--config`).

## 5. Virtualización a nivel de hardware

La virtualización moderna se apoya en extensiones de CPU:
- Intel VT-x (VMX)
- AMD-V (SVM)

La CPU permite ejecutar un “guest” con aislamiento, mientras el hipervisor controla memoria, dispositivos y privilegios. Sin VT-x/AMD-V, algunos hipervisores solo funcionan lento (emulación) o no funcionan para 64-bit.

Componentes clave:
- CPU: instrucciones de virtualización + SLAT (EPT/NPT) para rendimiento.
- RAM: se asigna a la VM; la sobreasignación puede causar swap.
- Disco: imagen virtual (raw/qcow2/vdi/vmdk).
- Red: NAT/bridge.
- Firmware VM: BIOS legacy (SeaBIOS) o UEFI (OVMF).

## 6. BIOS, UEFI, BIOS libres

### 6.1 BIOS legacy (SeaBIOS/CSM)
- Arranque MBR.
- Flujo típico: firmware -> bootloader en MBR -> kernel.
- Más simple, muy compatible con sistemas viejos.

### 6.2 UEFI
- Arranque por partición ESP (FAT32) y cargadores `.efi`.
- Soporta GPT, Secure Boot (según plataforma) y NVRAM.
- En VMs se usa normalmente OVMF.

### 6.3 BIOS/firmware libres
- **coreboot**: firmware libre que inicializa hardware; suele cargar un payload.
- **Libreboot**: distribución de coreboot con enfoque de libertad (menos blobs, menos hardware soportado).
- **SeaBIOS**: payload BIOS legacy común con coreboot/QEMU.
- **TianoCore/OVMF**: implementación UEFI usada en virtualización.

En este script: `-v hyperv` fuerza UEFI; otras variantes pueden usar BIOS/UEFI según entorno.

## 7. Virtualizadores y formatos

El script/exportadores soportan:
- **QEMU/KVM** (`-f qemu`, `.qcow2`): ideal Linux/KVM.
- **VirtualBox** (`-f virtualbox`, `.vdi`): escritorio multiplataforma.
- **VMware** (`-f vmware`, `.vmdk/.vmx`): Workstation/Player/ESXi (según formato).
- **Hyper-V** (`-f hyperv`, `.vhdx`): Windows/Hyper-V.
- **OVF/OVA** (`-f ovf/ova`): intercambio entre hipervisores.
- **Raw** (`-f raw`): imagen genérica.
- **Vagrant** (`-f vagrant`): box para flujo Vagrant.

Otros virtualizadores (uso por formato):
- **libvirt/virt-manager/GNOME Boxes/Proxmox**: normalmente QCOW2 o RAW.
- **UTM (macOS)**: usa QEMU.
- **Xen**: requiere imagen/kernel compatible (normalmente raw/qcow2 + config específica).

Si falta un exportador específico, se puede crear un script `scripts/export-<formato>.sh` y registrar el formato en `build.sh` (SUPPORTED_FORMATS) y en la lógica de formato/variante.
