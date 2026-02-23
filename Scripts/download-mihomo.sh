#!/bin/bash

MIHOMO_VERSION="v1.19.0"
MIHOMO_URL="https://github.com/MetaCubeX/mihomo/releases/download/${MIHOMO_VERSION}/mihomo-darwin-amd64-${MIHOMO_VERSION}.zip"
DOWNLOAD_DIR="${SRCROOT}/Resources"
MIHOMO_BINARY="${DOWNLOAD_DIR}/mihomo"

echo "Downloading mihomo ${MIHOMO_VERSION}..."

mkdir -p "${DOWNLOAD_DIR}"

if [ ! -f "${MIHOMO_BINARY}" ]; then
    curl -L -o "${DOWNLOAD_DIR}/mihomo.zip" "${MIHOMO_URL}"
    unzip -o "${DOWNLOAD_DIR}/mihomo.zip" -d "${DOWNLOAD_DIR}"
    mv "${DOWNLOAD_DIR}/mihomo-darwin-amd64-${MIHOMO_VERSION}" "${MIHOMO_BINARY}" 2>/dev/null || true
    rm -f "${DOWNLOAD_DIR}/mihomo.zip"
    chmod +x "${MIHOMO_BINARY}"
fi

echo "mihomo binary ready at ${MIHOMO_BINARY}"
