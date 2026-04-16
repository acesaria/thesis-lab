#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
source "${SCRIPT_DIR}/lib.sh"

echo "== thesis-lab preflight =="

for cmd in virsh virt-install qemu-img cloud-localds curl realpath grep awk; do
    require_cmd "${cmd}"
done

echo "tools: ok"

NETWORK_XML="${REPO_ROOT}/libvirt/forensics-isolated.xml"
POOL_XML="${REPO_ROOT}/libvirt/thesis-lab-pool.xml"
[[ -f "${NETWORK_XML}" ]] || die "missing ${NETWORK_XML}"
[[ -f "${POOL_XML}" ]] || die "missing ${POOL_XML}"

source_config "${REPO_ROOT}/cloud-init/lab/role.conf"
require_vars "cloud-init/lab/role.conf" DISK_SIZE RAM_MB VCPUS NETWORK_NAME
[[ "${NETWORK_NAME}" == "forensics-isolated" ]] \
    || die "lab role must use NETWORK_NAME=forensics-isolated"

source_config "${REPO_ROOT}/cloud-init/build-isf/role.conf"
require_vars "cloud-init/build-isf/role.conf" DISK_SIZE RAM_MB VCPUS NETWORK_NAME
[[ "${NETWORK_NAME}" == "default" ]] \
    || die "build-isf role must use NETWORK_NAME=default"

echo "role network policy: ok"

for role in lab build-isf; do
    role_dir="${REPO_ROOT}/cloud-init/${role}"
    [[ -f "${role_dir}/user-data" ]] || die "missing ${role_dir}/user-data"
    [[ -f "${role_dir}/network-config" ]] || die "missing ${role_dir}/network-config"
done

echo "cloud-init files: ok"

while IFS= read -r conf; do
    source_config "${conf}"
    require_vars "${conf}" IMAGE_FILE IMAGE_URL SUMS_URL DISTRO_ID OS_VARIANT
done < <(find "${REPO_ROOT}/base-images" -name '*.conf' -type f | sort)

echo "image profiles: ok"

if virsh net-info forensics-isolated >/dev/null 2>&1; then
    echo "libvirt network forensics-isolated: present"
else
    warn "libvirt network forensics-isolated not defined yet (run scripts/02-setup-infra.sh)"
fi

if virsh net-info default >/dev/null 2>&1; then
    echo "libvirt network default: present"
else
    warn "libvirt network default not defined; build-isf VM will fail until available"
fi

if virsh pool-info thesis-lab-pool >/dev/null 2>&1; then
    echo "libvirt pool thesis-lab-pool: present"
else
    warn "libvirt pool thesis-lab-pool not defined yet (run scripts/02-setup-infra.sh)"
fi

echo "preflight completed"
