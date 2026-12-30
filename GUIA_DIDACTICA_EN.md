# Didactic Guide: Building Virtual Machines with Kali-VM Build-Script

## Introduction

This guide will teach you how to use the `build.sh` script to create virtual machines for Kali Linux, Debian, and Ubuntu with various desktop environments and virtualization variants.

## Preliminary Installation

1. Clone the repository:
   ```bash
   $ git clone https://gitlab.com/kalilinux/build-scripts/kali-vm.git
   $ cd kali-vm
   ```

2. Add your user to the kvm group (required for KVM):
   ```bash
   $ sudo adduser $USER kvm
   $ newgrp kvm
   ```

3. Install the build dependencies:
   ```bash
   $ sudo apt-get install --no-install-recommends \
       debos linux-image-amd64 parted dosfstools e2fsprogs \
       zerofree 7zip bmap-tools qemu-utils xz-utils xkb-data
   ```

## Basic Building

### Build a generic Kali image

```bash
$ ./build.sh
```

### Build with a specific desktop environment

```bash
$ ./build.sh -D gnome          # GNOME
$ ./build.sh -D kde            # KDE Plasma
$ ./build.sh -D xfce           # Xfce
$ ./build.sh -D none           # No graphical environment
```

### Select the variant (virtualization mode)

```bash
$ ./build.sh -v qemu           # QCOW2 format for QEMU
$ ./build.sh -v virtualbox     # VDI format for VirtualBox
$ ./build.sh -v vmware         # VMDK format for VMware
$ ./build.sh -v hyperv         # VHDX format for Hyper-V
$ ./build.sh -v generic        # No specific format (raw)
```

### Disk size

```bash
$ ./build.sh -s 50             # 50 GB
$ ./build.sh -s 100            # 100 GB
```

## New Features

### Select distribution (-e/--distro)

You can build for different distributions:

```bash
$ ./build.sh -e kali           # Kali Linux (default)
$ ./build.sh -e debian         # Debian
$ ./build.sh -e ubuntu         # Ubuntu
$ ./build.sh -e all            # Any Debian-derived distribution
```

### Post-build compression (-c/--compress -f/--compress-format)

Compress the artifacts after building:

```bash
$ ./build.sh -c                # Compress with zip (default)
$ ./build.sh -c -f 7z          # Compress with 7z
$ ./build.sh -c -f rar         # Compress with rar
```

### Sync with GitHub and GitLab (-/--sync)

Push changes to both GitHub and GitLab after building:

```bash
$ ./build.sh --sync            # Sync with both repositories
```

### Install flatpak and snap inside the VM

```bash
$ ./build.sh --flatpak         # Install flatpak and example apps
$ ./build.sh --snap            # Install snap and example apps
```

### Create release package (-/--package)

Create a zip and .deb package with the script and configuration files:

```bash
$ ./build.sh --package         # Create release packages
```

## Practical Examples

### Create a Debian VM with GNOME for VirtualBox

```bash
$ ./build.sh -e debian -D gnome -v virtualbox -s 60
```

### Create a Ubuntu VM with KDE and compress in 7z

```bash
$ ./build.sh -e ubuntu -D kde -v qemu -s 50 -c -f 7z
```

### Create a Ubuntu VM with a specific flavor

```bash
$ ./build.sh -e ubuntu -g kubuntu   # KDE Plasma (Kubuntu)
$ ./build.sh -e ubuntu -g xubuntu   # Xfce (Xubuntu)
$ ./build.sh -e ubuntu -g lubuntu   # LXQt (Lubuntu)
$ ./build.sh -e ubuntu -g all       # All Ubuntu flavors
```

### Build with all desktops

```bash
$ ./build.sh -e debian -D all      # Install all desktops
$ ./build.sh -e ubuntu -D all      # Install all desktops on Ubuntu
```

### Add flatpak support to a build

```bash
$ ./build.sh --flatpak -e ubuntu -D xfce
```

### Build while keeping temporary files

```bash
$ ./build.sh -k                # Keep build temporary files
```

## Additional Tips

- Use `-K same` to inherit the host's keyboard layout
- Use `-L same` to inherit the host's locale
- Use `-Z same` to inherit the host's timezone
- Use `-m` to specify a custom mirror
- Build logs are saved in `${OUT_DIR}/${OUT_FILENAME}.log`

## Troubleshooting

### Insufficient scratch space

If the scratch area fills up during building, increase the size:

```bash
$ ./build.sh --scratchsize 60G
```

### Get shell access inside the VM when building fails

```bash
$ DEBUG=1 ./build.sh -- --debug-shell
```

### OVF format not compatible with VMware ESXi

Check the [related work item](https://gitlab.com/kalilinux/build-scripts/kali-vm/-/work_items/25#note_1301070132) for a workaround.

---

**Built with love by the Kali Linux community.**

## Extra features

The script also supports:
- `--config FILE` to load defaults from a config file.
- `--interactive` to be prompted for main values.
- `--dry-run` to validate/preview the resolved configuration without building.
- `--health-check` to verify generated artifacts and checksums.
- `--json-log` for JSON-formatted log events.
- `--sync` to push the current branch to configured git remotes.
- `--package` to create `zip` and `.deb` release packages of the scripts.
- `-V, --script-version` to print the script version.
