#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/lib.sh"

[[ $# -eq 1 ]] || die "usage: $0 <image.conf>
example: $0 base-images/ubuntu/jammy-20260320.conf"

CONF_FILE="$1"
source_config "${CONF_FILE}"
require_vars "${CONF_FILE}" IMAGE_FILE SUMS_URL

require_cmd curl

IMAGE_DIR="$(dirname "$(realpath "${CONF_FILE}")")"
IMAGE_PATH="${IMAGE_DIR}/${IMAGE_FILE}"

# derive algorithm and command from the SUMS filename (SHA256SUMS or SHA512SUMS)
SUMS_FILE="$(basename "${SUMS_URL}")"
SUMS_PATH="${IMAGE_DIR}/${SUMS_FILE}"
ALGO="$(echo "${SUMS_FILE}" | sed 's/SUMS//' | tr '[:upper:]' '[:lower:]')"
HASH_CMD="${ALGO}sum"

[[ -f "${IMAGE_PATH}" ]] || die "image not found: ${IMAGE_PATH}
download: curl -L -o ${IMAGE_PATH} ${IMAGE_URL}"

require_cmd "${HASH_CMD}"

echo "fetching ${SUMS_FILE}..."
curl -fsSL "${SUMS_URL}" -o "${SUMS_PATH}" || die "failed to fetch ${SUMS_URL}"

EXPECTED=$(grep "${IMAGE_FILE}" "${SUMS_PATH}" | cut -d' ' -f1) || true
[[ -n "${EXPECTED}" ]] || die "${IMAGE_FILE} not listed in ${SUMS_FILE}"

echo "computing ${ALGO}..."
ACTUAL=$("${HASH_CMD}" "${IMAGE_PATH}" | cut -d' ' -f1)

if [[ "${EXPECTED}" == "${ACTUAL}" ]]; then
    echo "ok: ${ACTUAL}"
else
    echo "mismatch"
    echo "expected: ${EXPECTED}"
    echo "actual:   ${ACTUAL}"
    exit 1
fi

chmod 444 "${IMAGE_PATH}"
echo "base image set read-only"