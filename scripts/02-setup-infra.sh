#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
source "${SCRIPT_DIR}/lib.sh"

require_cmd virsh

NETWORK_NAME="forensics-isolated"
POOL_NAME="thesis-lab-pool"
NETWORK_XML="${REPO_ROOT}/libvirt/forensics-isolated.xml"
POOL_XML="${REPO_ROOT}/libvirt/thesis-lab-pool.xml"

[[ -f "${NETWORK_XML}" ]] || die "not found: ${NETWORK_XML}"
[[ -f "${POOL_XML}"    ]] || die "not found: ${POOL_XML}"

if virsh net-info "${NETWORK_NAME}" &>/dev/null; then
    echo "network '${NETWORK_NAME}' already defined, skipping"
else
    echo "defining network '${NETWORK_NAME}'..."
    virsh net-define    "${NETWORK_XML}"
    virsh net-autostart "${NETWORK_NAME}"
    virsh net-start     "${NETWORK_NAME}"
    echo "network '${NETWORK_NAME}' created and started"
fi

if virsh pool-info "${POOL_NAME}" &>/dev/null; then
    echo "pool '${POOL_NAME}' already defined, skipping"
else
    POOL_PATH=$(grep -Po '<path>\K[^<]+' "${POOL_XML}")
    echo "creating pool at ${POOL_PATH}..."
    sudo mkdir -p "${POOL_PATH}"
    sudo chown "${USER}:${USER}" "${POOL_PATH}"
    virsh pool-define    "${POOL_XML}"
    virsh pool-build     "${POOL_NAME}"
    virsh pool-autostart "${POOL_NAME}"
    virsh pool-start     "${POOL_NAME}"
    echo "pool '${POOL_NAME}' created at ${POOL_PATH}"
fi
