# Detailed guide: script, virtualization, and hypervisors

This guide explains in detail how `build.sh` works in this repository, what each layer does (CLI script, Debos, YAML recipes, install/export scripts), and how it relates to hardware virtualization, BIOS/UEFI, libre firmware, and VM platforms.

## 1. What this project does

This project builds virtual machine images (and also `rootfs.tar.gz`) from reproducible recipes. It does not install a system manually: it bootstraps a system from packages and exports it to the requested VM format.

Main components:
- `build.sh`: main orchestrator (CLI, validation, distro profiles, matrix, dry-run, packaging).
- `main.yaml`: main Debos recipe; wires `rootfs.yaml` and `image.yaml`.
- `rootfs.yaml`: builds the base system (debootstrap + packages + config).
- `image.yaml`: partitions disk, installs kernel/bootloader, configures swap, installs VM support, exports image.
- `scripts/`: install/cleanup/export scripts.
- `overlays/`: files copied into the target system.
- `config.yaml`: example default config.

## 2. How `build.sh` works (internal flow)

### 2.1 Startup
1. Defines defaults (`DEFAULT_*`) for arch, distro, suite, desktop, memory, size, etc.
2. Reads environment variables (preconfiguration).
3. Pre-scans `--config` before full argument parsing.
4. Loads config (`key: value` or `key=value`) for allowed keys only.

### 2.2 Argument parsing
- Normalizes `--option=value`.
- Supports build/VM/packaging/sync/matrix/diagnostic options.
- `--dry-run` resolves and prints config without building.
- `--list-targets` prints built-in catalogs.
- `--matrix` runs combinations (version/desktop).

### 2.3 Distro profile resolution
`build.sh` resolves a profile by `-e/--distro`:
- family (`debian`, `ubuntu`, `kali`)
- default mirror
- default keyring
- APT components
- default kernel package
- desktop metapackage pattern/family

Built-in profiles: `kali`, `debian`, `ubuntu`, `parrot`, `backbox` (plus generic mode for any Debian-derived ID with mirror/suite/keyring overrides).

### 2.4 Validation
- Validates arch, format, variant, swap, hostname, username/password.
- For Kali it validates Kali branches; for Debian/Ubuntu it accepts suites/codenames (including old/EOL) passed via `-b`.
- Maps Ubuntu flavors (`kubuntu`, `xubuntu`, etc.) to desktop/metapackage selection.

### 2.5 Output naming
The filename includes distro, version/suite, variant, desktop and arch to avoid matrix collisions:
`<distro>-linux-<version>-<variant>-<desktop>-<arch>`

### 2.6 Debos execution
`build.sh` calls `debos` with `-t` variables (arch, branch, mirror, keyring, pkg_prefix, components, kernel_package, etc.) and `main.yaml`.
- Creates output dir.
- Captures logs.
- Can compress (`-z`), health-check (`--health-check`), git sync (`--sync`), and package scripts (`--package`).

## 3. How recipes work

### 3.1 `main.yaml`
- If building from an existing rootfs, unpacks it.
- Otherwise runs `rootfs.yaml`.
- If variant is not `rootfs`, runs `image.yaml`.
- If variant is `rootfs`, packs the tarball.

### 3.2 `rootfs.yaml`
- `debootstrap`: creates base system using mirror/suite/components/keyring.
- Runs preseed/base packages/locale/timezone/hostname scripts.
- Installs core packages by family (Kali uses Kali metapackages; Debian/Ubuntu use base packages).
- Installs desktop:
  - Kali: `kali-linux-desktop-*` / groups.
  - Debian: `task-*-desktop`.
  - Ubuntu: `ubuntu-desktop`, `kubuntu-desktop`, etc.
- Creates user, applies final settings, cleans up.

### 3.3 `image.yaml`
- Partitions image (MBR or GPT/UEFI).
- Mounts filesystem and configures swap.
- Installs kernel/bootloader (`linux-image-*`/`linux-image-generic` depending on profile).
- Installs per-variant virtualization support.
- Finalizes config (APT sources forced only for Kali by design).
- Exports to requested format.

## 4. Useful modes for your goal

### 4.1 One VM per version and desktop (one file per combination)
```bash
./build.sh -e debian --all-versions --all-desktops --matrix --dry-run
./build.sh -e ubuntu --all-versions --all-desktops --matrix --dry-run
```

### 4.2 One VM with all desktops together
```bash
./build.sh -e debian -b bookworm -D all
./build.sh -e ubuntu -b noble -D all
```

### 4.3 One VM per version with all desktops together
```bash
./build.sh -e debian --all-versions -D all --matrix --dry-run
```

### 4.4 Cybersecurity (Debian/Ubuntu-based)
```bash
./build.sh -e kali -b kali-rolling -D xfce --dry-run
./build.sh -e parrot -b lory -D mate --dry-run
./build.sh -e backbox -b noble -D xfce --dry-run
```

Note: “all old/EOL versions” are listed for selection/matrix; archived releases may require archive mirrors and specific keyring/settings. The script supports overrides (`--mirror`, `--keyring`, `--components`, `--config`).

## 5. Hardware-level virtualization

Modern virtualization relies on CPU extensions:
- Intel VT-x (VMX)
- AMD-V (SVM)

The CPU runs the guest in isolated execution modes while the hypervisor controls memory, devices, and privileges. Without VT-x/AMD-V, some hypervisors are slow (emulation) or cannot run 64-bit guests properly.

Key components:
- CPU: virtualization instructions + SLAT (EPT/NPT) for performance.
- RAM: assigned to VM; overcommit can cause swapping.
- Disk: virtual image (raw/qcow2/vdi/vmdk).
- Network: NAT/bridge.
- VM firmware: legacy BIOS (SeaBIOS) or UEFI (OVMF).

## 6. BIOS, UEFI, libre firmware

### 6.1 Legacy BIOS (SeaBIOS/CSM)
- MBR boot.
- Typical flow: firmware -> MBR bootloader -> kernel.
- Simple and highly compatible with old systems.

### 6.2 UEFI
- Boots from ESP (FAT32) and `.efi` loaders.
- Supports GPT, Secure Boot (platform-dependent), NVRAM.
- In VMs commonly provided by OVMF.

### 6.3 Libre BIOS/firmware
- **coreboot**: libre firmware that initializes hardware; usually loads a payload.
- **Libreboot**: coreboot distribution focused on freedom (fewer blobs, less hardware support).
- **SeaBIOS**: common legacy BIOS payload with coreboot/QEMU.
- **TianoCore/OVMF**: UEFI implementation used in virtualization.

In this script: `-v hyperv` forces UEFI; other variants may use BIOS/UEFI depending on environment.

## 7. Hypervisors and formats

The script/exporters support:
- **QEMU/KVM** (`-f qemu`, `.qcow2`): best for Linux/KVM.
- **VirtualBox** (`-f virtualbox`, `.vdi`): cross-platform desktop hypervisor.
- **VMware** (`-f vmware`, `.vmdk/.vmx`): Workstation/Player/ESXi (depending on format).
- **Hyper-V** (`-f hyperv`, `.vhdx`): Windows/Hyper-V.
- **OVF/OVA** (`-f ovf/ova`): interchange across hypervisors.
- **Raw** (`-f raw`): generic image.
- **Vagrant** (`-f vagrant`): Vagrant box workflow.

Other platforms (format usage):
- **libvirt/virt-manager/GNOME Boxes/Proxmox**: usually QCOW2 or RAW.
- **UTM (macOS)**: QEMU-based.
- **Xen**: needs compatible image/kernel (often raw/qcow2 + specific config).

If a specific exporter is missing, add `scripts/export-<format>.sh` and register the format in `build.sh` (`SUPPORTED_FORMATS`) and format/variant logic.
