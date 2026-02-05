#!/bin/bash
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== Running macOS Copy Path Service from source (Linux) ==="

# Fix Electron sandbox permission issue on Linux
sudo sysctl -w kernel.unprivileged_userns_clone=1 2>/dev/null || true

# This is a macOS-only service - display compatibility notice
echo "NOTICE: This service is designed for macOS only."
echo ""
echo "On macOS, use: ./run-source-mac.sh"
echo ""
echo "Available commands:"
echo "  ./scripts/install_copy_path_service.sh  - Install Copy Path service"
echo "  ./scripts/install_run_script_service.sh  - Install Run Script service"
echo "  ./scripts/build-universal.sh             - Build distribution package"
