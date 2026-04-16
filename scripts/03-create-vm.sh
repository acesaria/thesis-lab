#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
source "${SCRIPT_DIR}/lib.sh"

list_available() {
    echo "roles:"
    for d in "${REPO_ROOT}/cloud-init"/*/; do
        echo "  $(basename "$d")"
    done
    echo ""
    echo "distros:"
    find "${REPO_ROOT}/base-images" -name "*.conf" | while read -r f; do
        rel="${f#${REPO_ROOT}/base-images/}"
        dir="$(dirname "$rel")"
        echo "  ${dir}"
    done
}

if [[ $# -eq 0 ]] || [[ "${1:-}" == "--list" ]]; then
    list_available
    exit 0
fi

[[ $# -eq 2 ]] || die "usage: $0 <role> <distro-path>
example: $0 lab ubuntu/jammy-20260320
         $0 build-isf debian/trixie-20260413"

ROLE="$1"
DISTRO_PATH="$2"

ROLE_DIR="${REPO_ROOT}/cloud-init/${ROLE}"
[[ -d "${ROLE_DIR}" ]] || die "role not found: ${ROLE_DIR}"

ROLE_CONF="${ROLE_DIR}/role.conf"
source_config "${ROLE_CONF}"

DISTRO_CONF_DIR="${REPO_ROOT}/base-images/${DISTRO_PATH}"
DISTRO_CONF="${DISTRO_CONF_DIR}/$(basename "${DISTRO_PATH}").conf"
source_config "${DISTRO_CONF}"

require_vars "${ROLE_CONF}" DISK_SIZE RAM_MB VCPUS NETWORK_NAME
require_vars "${DISTRO_CONF}" DISTRO_ID OS_VARIANT IMAGE_FILE

VM_NAME="${ROLE}-${DISTRO_ID}"
IMAGE_PATH="${DISTRO_CONF_DIR}/${IMAGE_FILE}"
[[ -f "${IMAGE_PATH}" ]] || die "base image not found: ${IMAGE_PATH}
run: bash scripts/01-verify-image.sh ${DISTRO_CONF}"

require_cmd virsh
require_cmd virt-install
require_cmd qemu-img
require_cmd cloud-localds

POOL_NAME="thesis-lab-pool"
virsh pool-info "${POOL_NAME}" >/dev/null 2>&1 \
    || die "pool '${POOL_NAME}' not found. run 02-setup-infra.sh first"

POOL_PATH=$(get_pool_path "${POOL_NAME}")
[[ -n "${POOL_PATH}" ]] || die "could not resolve pool path"

DISK="${POOL_PATH}/${VM_NAME}.qcow2"
SEED_ISO="${POOL_PATH}/${VM_NAME}-seed.iso"

if vm_exists "${VM_NAME}"; then
    echo "vm '${VM_NAME}' already exists, skipping"
    exit 0
fi

TMPDIR=$(mktemp -d)
trap 'rm -rf "${TMPDIR}"' EXIT

cat > "${TMPDIR}/meta-data" << EOF
instance-id: ${VM_NAME}
local-hostname: ${VM_NAME}
EOF

echo "creating overlay disk..."
qemu-img create -f qcow2 \
    -b "$(realpath "${IMAGE_PATH}")" \
    -F qcow2 \
    "${DISK}" "${DISK_SIZE}"

echo "building seed ISO..."
cloud-localds \
    --network-config "${ROLE_DIR}/network-config" \
    "${SEED_ISO}" \
    "${ROLE_DIR}/user-data" \
    "${TMPDIR}/meta-data"

echo "creating vm '${VM_NAME}' (${VCPUS} vCPU, ${RAM_MB} MB, ${DISK_SIZE})..."
virt-install \
    --name       "${VM_NAME}" \
    --memory     "${RAM_MB}" \
    --vcpus      "${VCPUS}" \
    --disk       "path=${DISK},format=qcow2,bus=virtio" \
    --disk       "path=${SEED_ISO},format=raw,bus=virtio,readonly=on" \
    --network    "network=${NETWORK_NAME},model=virtio" \
    --os-variant "${OS_VARIANT}" \
    --import \
    --graphics   none \
    --console    "pty,target_type=virtio" \
    --noautoconsole

wait_for_ip "${VM_NAME}"