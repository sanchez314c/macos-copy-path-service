# Build and Compile Guide

## Overview

macOS Copy Path Service has no compiled components. There is no binary to build, no Node modules to install, and no Python environment to configure. The deliverable is shell scripts that write XML plist files.

The `scripts/build-universal.sh` script exists as a general-purpose build utility that auto-detects project type. For this project specifically, it detects no recognized compiled stack and primarily serves to generate platform-specific run scripts.

## What "Building" Means Here

Running the services involves writing two XML files per service into `~/Library/Services/`. The install scripts are the build step.

```bash
# Install both services (equivalent to "build + install")
./scripts/install_copy_path_service.sh
./scripts/install_run_script_service.sh
```

## build-universal.sh

The universal build script auto-detects tech stack and applies a build pipeline.

### Usage

```bash
./scripts/build-universal.sh
```

### Options

| Flag | Effect |
|------|--------|
| `--detect-only` | Print detected stack without building |
| `--help` | Show help text |
| `CONTINUE_ON_ERROR=true` | Environment variable — continue past failures |

### Detection Order

1. Electron (checks `package.json` for electron dependency + main key)
2. Python (checks for `.py` files, `requirements.txt`, `setup.py`, `pyproject.toml`)
3. Swift (checks for `.swift` files, `Package.swift`, `.xcodeproj`)
4. Go (`*.go`, `go.mod`)
5. Rust (`*.rs`, `Cargo.toml`)
6. Java (`*.java`, `pom.xml`, `build.gradle`)
7. C# (`*.cs`, `*.csproj`)

For this project (shell scripts only), detection will not match any of these and the script will report it could not detect a supported stack.

### What It Generates

When a compatible stack is detected, the script produces:

- `run-source-mac.sh` — macOS launch script
- `run-source-linux.sh` — Linux launch script
- `run-source-windows.bat` — Windows launch batch file

These are already present in the repository root.

## Generated Run Scripts

The run scripts in the repo root are pre-generated. They are shell/batch wrappers to launch the project from source:

| Script | Platform | Purpose |
|--------|----------|---------|
| `run-source-mac.sh` | macOS | Launch from source on macOS |
| `run-source-linux.sh` | Linux | Launch from source on Linux |
| `run-source-windows.bat` | Windows | Launch from source on Windows |

These scripts check for npm/node dependencies (inherited from the generic template) and are not strictly needed for this project since there are no runtime dependencies.

## Verifying Installation

After running the install scripts:

```bash
# Confirm workflow directories exist
ls -la ~/Library/Services/Copy\ Path.workflow/Contents/
ls -la ~/Library/Services/Run\ Script.workflow/Contents/

# Validate plist syntax
plutil -lint ~/Library/Services/Copy\ Path.workflow/Contents/Info.plist
plutil -lint ~/Library/Services/Run\ Script.workflow/Contents/Info.plist

# Check Automator workflow version
/usr/bin/plutil -p ~/Library/Services/Copy\ Path.workflow/Contents/document.wflow | grep AMApplicationVersion
```

## Distribution Package

To create a distributable archive of the project:

```bash
cd /path/to/macos-copy-path-service
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
zip -r "macos-copy-path-service_${TIMESTAMP}.zip" . \
    --exclude ".git/*" \
    --exclude "archive/*" \
    --exclude "*.backup.*"
```

The archive is self-contained. Recipients clone/extract and run the install scripts directly.
