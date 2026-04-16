#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib.sh"

[[ $# -eq 1 ]] || die "usage: $0 <vm-name>"

VM_NAME="$1"

require_cmd virsh

if ! vm_exists "${VM_NAME}"; then
    die "vm not found: ${VM_NAME}"
fi

STATE="$(virsh domstate "${VM_NAME}" 2>/dev/null || true)"
if [[ "${STATE}" == "running" ]]; then
    echo "stopping ${VM_NAME}..."
    virsh destroy "${VM_NAME}"
fi

echo "undefining ${VM_NAME}..."
virsh undefine "${VM_NAME}" --remove-all-storage --nvram || \
    virsh undefine "${VM_NAME}" --remove-all-storage

echo "removed ${VM_NAME}"
