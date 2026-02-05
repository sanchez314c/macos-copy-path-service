#!/bin/bash
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== Running macOS Copy Path Service from source (macOS) ==="

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "ERROR: This service requires macOS"
    echo "Detected OS: $OSTYPE"
    exit 1
fi

echo ""
echo "macOS Copy Path Service - Available Commands:"
echo ""
echo "Installation:"
echo "  ./scripts/install_copy_path_service.sh  - Install Copy Path service"
echo "  ./scripts/install_run_script_service.sh  - Install Run Script service"
echo ""
echo "Uninstallation:"
echo "  ./scripts/uninstall_copy_path_service.sh - Remove Copy Path service"
echo "  ./scripts/uninstall_run_script_service.sh - Remove Run Script service"
echo ""
echo "Building:"
echo "  ./scripts/build-universal.sh             - Build distribution package"
echo ""
echo "After installation, right-click any file in Finder to use the service."
