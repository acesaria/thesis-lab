# lib.sh - shared helpers for thesis-lab scripts
# Source this file; do not execute directly.

die() {
    echo "ERROR: $*" >&2
    exit 1
}

warn() {
    echo "WARN: $*" >&2
}

require_cmd() {
    command -v "$1" >/dev/null 2>&1 || die "$1 is required but not installed"
}

source_config() {
    local conf_file="$1"
    [[ -f "${conf_file}" ]] || die "config file not found: ${conf_file}"
    source "${conf_file}"
}

require_vars() {
    local conf_name="$1"
    shift
    local var_name
    for var_name in "$@"; do
        [[ -n "${!var_name:-}" ]] || die "${var_name} not set in ${conf_name}"
    done
}

vm_exists() {
    virsh dominfo "$1" &>/dev/null
}

get_pool_path() {
    virsh pool-dumpxml "$1" 2>/dev/null \
        | grep -oP '<path>\K[^<]+'
}

wait_for_ip() {
    local vm_name="$1"
    local timeout=120
    local interval=5
    local elapsed=0

    echo "Waiting for IP address (timeout ${timeout}s)..."
    while [[ ${elapsed} -lt ${timeout} ]]; do
        local ip
        ip=$(virsh domifaddr "${vm_name}" --source lease 2>/dev/null \
            | awk '/ipv4/ {print $4}' \
            | cut -d'/' -f1)
        if [[ -n "${ip}" ]]; then
            echo "${vm_name}: ${ip}"
            echo "ssh labuser@${ip}"
            return 0
        fi
        sleep ${interval}
        elapsed=$((elapsed + interval))
    done
    echo "TIMEOUT: no IP after ${timeout}s"
    echo "check: virsh domifaddr ${vm_name} --source lease"
    return 1
}
