#!/bin/bash

MIHOMO_VERSION="v1.19.20"
MIHOMO_BASE_URL="https://github.com/MetaCubeX/mihomo/releases/download/${MIHOMO_VERSION}"

ARCH=$(uname -m)
case "${ARCH}" in
    x86_64)
        MIHOMO_ARCH="amd64"
        ;;
    arm64)
        MIHOMO_ARCH="arm64"
        ;;
    *)
        echo "Unsupported architecture: ${ARCH}"
        exit 1
        ;;
esac

MIHOMO_FILE="mihomo-darwin-${MIHOMO_ARCH}-${MIHOMO_VERSION}.gz"
MIHOMO_URL="${MIHOMO_BASE_URL}/${MIHOMO_FILE}"

if [ -z "${SRCROOT}" ]; then
    SRCROOT="$(cd "$(dirname "$0")/.." && pwd)"
fi

DOWNLOAD_DIR="${SRCROOT}/Resources"
MIHOMO_BINARY="${DOWNLOAD_DIR}/mihomo"

echo "============================================"
echo "Downloading mihomo ${MIHOMO_VERSION}"
echo "============================================"
echo "System Architecture: ${ARCH}"
echo "Mihomo Architecture: ${MIHOMO_ARCH}"
echo "Project root: ${SRCROOT}"
echo "Download directory: ${DOWNLOAD_DIR}"
echo "Download URL: ${MIHOMO_URL}"
echo ""

mkdir -p "${DOWNLOAD_DIR}"

if [ -f "${MIHOMO_BINARY}" ]; then
    echo "mihomo already exists at ${MIHOMO_BINARY}"
    echo "Delete it to re-download"
    exit 0
fi

echo "Downloading..."
curl -L -o "${DOWNLOAD_DIR}/${MIHOMO_FILE}" "${MIHOMO_URL}"

echo "Extracting..."
gunzip -f "${DOWNLOAD_DIR}/${MIHOMO_FILE}"

EXTRACTED_FILE="${DOWNLOAD_DIR}/mihomo-darwin-${MIHOMO_ARCH}-${MIHOMO_VERSION}"
if [ -f "${EXTRACTED_FILE}" ]; then
    mv "${EXTRACTED_FILE}" "${MIHOMO_BINARY}"
    chmod +x "${MIHOMO_BINARY}"
else
    echo "Error: Extracted file not found: ${EXTRACTED_FILE}"
    ls -la "${DOWNLOAD_DIR}"
    exit 1
fi

echo ""
echo "============================================"
echo "Download complete!"
echo "mihomo binary ready at: ${MIHOMO_BINARY}"
echo "============================================"
