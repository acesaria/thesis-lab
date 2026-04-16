# thesis-lab

Reproducible libvirt-based lab for Linux disk and memory forensics experiments.

This repository handles one-time infrastructure setup only: pinned cloud images,
libvirt network/pool setup, and role-based VM creation via cloud-init.

## Repository layout

```
base-images/    distro/release profiles, image files, and vendor checksum files
cloud-init/     per-role user-data, network-config, and VM hardware profiles
libvirt/        declarative XML for isolated network and storage pool
scripts/        setup automation (verify image -> setup infra -> create VM)
notes/          provenance and change/deviation tracking
```

## Prerequisites

```bash
sudo apt install qemu-kvm libvirt-daemon-system virtinst cloud-image-utils
```

Recommended once per host:

```bash
sudo usermod -aG libvirt "$USER"
newgrp libvirt
```

## Quick start

0) Run preflight checks:

```bash
bash scripts/00-preflight.sh
```

1) Put your SSH public key in both role files:
- `cloud-init/lab/user-data`
- `cloud-init/build-isf/user-data`

2) Verify one or more pinned base images:

```bash
bash scripts/01-verify-image.sh base-images/ubuntu/jammy-20260320/jammy-20260320.conf
bash scripts/01-verify-image.sh base-images/ubuntu/noble-20260323/noble-20260323.conf
bash scripts/01-verify-image.sh base-images/debian/trixie-20260413/trixie-20260413.conf
```

3) Create/start the libvirt network and storage pool:

```bash
bash scripts/02-setup-infra.sh
```

4) Inspect available roles/distros:

```bash
bash scripts/03-create-vm.sh --list
```

5) Create VMs:

```bash
bash scripts/03-create-vm.sh lab ubuntu/jammy-20260320
bash scripts/03-create-vm.sh lab ubuntu/noble-20260323
bash scripts/03-create-vm.sh lab debian/trixie-20260413
```

Example build VM:

```bash
bash scripts/03-create-vm.sh build-isf ubuntu/noble-20260323
```

## Current behavior and assumptions

- Base images are treated as immutable after verification (`chmod 444`).
- VM disks are qcow2 overlays on top of the verified base image.
- `lab` role is intentionally minimal (no package install/upgrade at first boot).
- SSH password login is disabled; key-based login only.

## Networking

`forensics-isolated` (defined in `libvirt/forensics-isolated.xml`):
- isolated network (no external forwarding)
- bridge: `virbr-forensics`
- subnet: `192.168.100.0/24`
- DHCP range: `192.168.100.10` to `192.168.100.50`

Role network policy (intentional):
- `lab` role uses `forensics-isolated`.
- `build-isf` role uses `default` to keep outbound internet access.

If your host does not have a `default` libvirt network, define/start it before
creating `build-isf`.

## Operations

- List supported roles/distros:

```bash
bash scripts/03-create-vm.sh --list
```

- Destroy a VM and attached disks/seed media:

```bash
bash scripts/04-destroy-vm.sh <vm-name>
```

- Keep `notes/provenance.md` updated after every successful image verification run.
