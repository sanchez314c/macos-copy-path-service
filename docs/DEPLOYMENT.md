# Deployment Guide

## Overview

Deployment for macOS Copy Path Service means installing the Automator workflows into a user's `~/Library/Services/` directory. There is no server, no package manager, no signing requirement (services run in user space with standard permissions).

## Single-User Installation

### Automated (Recommended)

```bash
# Via curl (one-liner install)
curl -fsSL https://raw.githubusercontent.com/sanchez314c/macos-copy-path-service/main/scripts/install_copy_path_service.sh | bash
curl -fsSL https://raw.githubusercontent.com/sanchez314c/macos-copy-path-service/main/scripts/install_run_script_service.sh | bash
```

### From Cloned Repository

```bash
git clone https://github.com/sanchez314c/macos-copy-path-service.git
cd macos-copy-path-service
./scripts/install_copy_path_service.sh
./scripts/install_run_script_service.sh
```

## Post-Installation Verification

```bash
# Confirm files were written
ls -la ~/Library/Services/Copy\ Path.workflow/Contents/

# Validate plist syntax
plutil -lint ~/Library/Services/Copy\ Path.workflow/Contents/Info.plist

# Refresh service registry
/System/Library/CoreServices/pbs -flush

# Verify in Finder: right-click any file → Services → Copy Path
```

Allow up to 30 seconds for the Services menu to refresh after installation.

## Enterprise / Multi-User Deployment

For deploying to multiple users on a managed macOS fleet:

```bash
#!/bin/bash
# Deploy to all local user accounts
for user in $(dscl . list /Users | grep -v '^_'); do
    if [ -d "/Users/$user/Library" ]; then
        sudo -u "$user" /path/to/scripts/install_copy_path_service.sh
        sudo -u "$user" /path/to/scripts/install_run_script_service.sh
    fi
done
```

Services are installed per-user in `~/Library/Services/`, not system-wide.

## Updating

To update to a newer version, re-run the install scripts. They overwrite the existing workflow files in place:

```bash
./scripts/install_copy_path_service.sh
./scripts/install_run_script_service.sh
```

Or for a clean update:

```bash
./scripts/uninstall_copy_path_service.sh
./scripts/install_copy_path_service.sh
```

## Uninstallation

```bash
./scripts/uninstall_copy_path_service.sh
./scripts/uninstall_run_script_service.sh
```

What gets removed:
- `~/Library/Services/Copy Path.workflow/` (entire directory)
- `~/Library/Services/Run Script.workflow/` (entire directory)
- `~/Library/Logs/run-script-service.log` (Run Script log file only)

What is NOT removed:
- The repository clone (remove manually)
- Any paths that were copied to your clipboard (ephemeral)

## Installed File Locations

| Path | Purpose |
|------|---------|
| `~/Library/Services/Copy Path.workflow/Contents/Info.plist` | Service registration |
| `~/Library/Services/Copy Path.workflow/Contents/document.wflow` | Automator workflow + AppleScript |
| `~/Library/Services/Run Script.workflow/Contents/Info.plist` | Service registration |
| `~/Library/Services/Run Script.workflow/Contents/document.wflow` | Automator workflow + shell script |
| `~/Library/Logs/run-script-service.log` | Created on first Run Script use |

## macOS Compatibility

| macOS Version | Status |
|---------------|--------|
| macOS 14 (Sonoma) | Tested, supported |
| macOS 13 (Ventura) | Tested, supported |
| macOS 12 (Monterey) | Tested, supported |
| macOS 11 (Big Sur) | Supported |
| macOS 10.15 (Catalina) | Supported |
| macOS 10.6 - 10.14 | Compatibility expected, not actively tested |

Works on both Intel and Apple Silicon (M1/M2/M3) without modification.

## Rollback

The uninstall scripts perform a clean removal. To revert to a specific version:

```bash
# Uninstall current
./scripts/uninstall_copy_path_service.sh

# Check out a previous version
git checkout v1.0.0
./scripts/install_copy_path_service.sh
```

## No Code Signing Required

macOS Automator Quick Actions in `~/Library/Services/` run in user context without requiring Apple Developer code signing or notarization. Gatekeeper does not block user-space services.

If users encounter any Gatekeeper prompts for the install scripts themselves, they can right-click the script → Open, or run via Terminal (`bash ./scripts/install_copy_path_service.sh`).
