# Provenance

Last updated: 2026-04-16

This document tracks pinned base-image metadata, expected checksums from vendor
checksum manifests, and host virtualization environment details.

## Pinned image profiles

### Ubuntu 22.04 LTS (Jammy) — release 20260320

| Field | Value |
|---|---|
| Profile file | `base-images/ubuntu/jammy-20260320/jammy-20260320.conf` |
| Image file | `ubuntu-22.04-server-cloudimg-amd64-disk-kvm.img` |
| Source URL | https://cloud-images.ubuntu.com/releases/jammy/release-20260320/ubuntu-22.04-server-cloudimg-amd64-disk-kvm.img |
| Checksum manifest | https://cloud-images.ubuntu.com/releases/jammy/release-20260320/SHA256SUMS |
| Expected SHA256 | `f7173eb7137b4f0ebeaea8fffe68ecdab1e3c787bde1fd8dfdf27103554332b3` |
| Verification script | `scripts/01-verify-image.sh` |
| Local verification status | Not logged in this file yet |

### Ubuntu 24.04 LTS (Noble) — release 20260323

| Field | Value |
|---|---|
| Profile file | `base-images/ubuntu/noble-20260323/noble-20260323.conf` |
| Image file | `noble-server-cloudimg-amd64.img` |
| Source URL | https://cloud-images.ubuntu.com/noble/20260323/noble-server-cloudimg-amd64.img |
| Checksum manifest | https://cloud-images.ubuntu.com/noble/20260323/SHA256SUMS |
| Expected SHA256 | `6e7016f2c9f4d3c00f48789eb6b9043ba2172ccc1b6b1eaf3ed1e29dd3e52bb3` |
| Verification script | `scripts/01-verify-image.sh` |
| Local verification status | Not logged in this file yet |

### Debian 13 (Trixie) — build 20260413-2447

| Field | Value |
|---|---|
| Profile file | `base-images/debian/trixie-20260413/trixie-20260413.conf` |
| Image file | `debian-13-genericcloud-amd64-20260413-2447.qcow2` |
| Source URL | https://cloud.debian.org/images/cloud/trixie/20260413-2447/debian-13-genericcloud-amd64-20260413-2447.qcow2 |
| Checksum manifest | https://cloud.debian.org/images/cloud/trixie/20260413-2447/SHA512SUMS |
| Expected SHA512 | `3d020c868339c8387f6f40f63e6b5ccb6174e6f2963510cb51cacfd6618244e96549d1b60b3d629df3963cb5350c6dfaf5cf34998301aa578b9d455a76d3c434` |
| Verification script | `scripts/01-verify-image.sh` |
| Local verification status | Not logged in this file yet |

## Host environment snapshot

Captured on 2026-04-16 from this host:

| Field | Value |
|---|---|
| Host OS | Linux (Mint 22.3 host context) |
| libvirt (compiled/using) | 10.0.0 |
| libvirt API | QEMU 10.0.0 |
| Running hypervisor | QEMU 8.2.2 |
| `qemu-system-x86_64` | QEMU emulator version 8.2.2 (Debian 1:8.2.2+ds-0ubuntu1.16) |
| KVM availability | `/dev/kvm exists`; `KVM acceleration can be used` |

## Verification log (local runs)

Add one line per successful `scripts/01-verify-image.sh` run.

| Date | Profile | Local computed hash | Verified by | Notes |
|---|---|---|---|---|
| 2026-04-16 | Documentation baseline | Not yet recorded | N/A | Added pinned expected hashes and host snapshot |

## Baseline deviations

Track any non-trivial change to role cloud-init or VM definitions that could affect
forensics reproducibility.

| Date | Area | Change | Reason | Commit |
|---|---|---|---|---|
| 2026-04-16 | Docs | Replaced template placeholders with concrete pinned metadata | Establish auditable baseline | Uncommitted working tree |
