# Development Guide

## Overview

macOS Copy Path Service has zero runtime dependencies. The entire project is shell scripts that write XML plist files into `~/Library/Services/`. No compilation, no package managers, no build tools required.

## Repository Layout

```
macos-copy-path-service/
├── scripts/
│   ├── install_copy_path_service.sh    # Writes Info.plist + document.wflow for Copy Path
│   ├── uninstall_copy_path_service.sh  # Removes ~/Library/Services/Copy Path.workflow
│   ├── install_run_script_service.sh   # Writes Info.plist + document.wflow for Run Script
│   ├── uninstall_run_script_service.sh # Removes ~/Library/Services/Run Script.workflow
│   └── build-universal.sh              # Auto-detects project type, generates run scripts
├── docs/                               # All documentation
├── archive/                            # Archived/displaced files
└── README.md
```

## Development Environment

**Requirements:**
- macOS 10.6 or later
- Standard shell (`/bin/bash`)
- No additional tools needed

**Recommended:**
- macOS 12+ for testing
- Access to both Intel and Apple Silicon hardware for compatibility checks

## Working with the Services

### How the Services Are Built

Each install script writes two XML files inside `~/Library/Services/<Name>.workflow/Contents/`:

1. **`Info.plist`** — Registers the service with macOS `NSServices`. Specifies the menu item name, which application context it appears in (`com.apple.finder`), and which file types trigger it.

2. **`document.wflow`** — The Automator workflow definition. Contains the embedded AppleScript (Copy Path) or shell script (Run Script) as a string inside the `ActionParameters` key.

### Copy Path Core Logic

The entire Copy Path implementation is three lines of AppleScript embedded in the wflow XML:

```applescript
on run {input, parameters}
    set the clipboard to POSIX path of (item 1 of input)
    return input
end run
```

### Run Script Core Logic

The Run Script service embeds a bash script in the wflow. The detection priority is:

1. Shebang line (`head -n1`) — matches `python`, `bash/sh`, `env python`, `env bash`
2. File extension — `py` → `python3`, `sh`/`bash` → `bash`, `js` → `node`
3. Executable bit with no match — direct execution
4. Content grep for known patterns
5. Fail with error dialog

Output is capped at 500 characters and shown via `osascript display dialog`. All activity is logged to `~/Library/Logs/run-script-service.log`.

### Service Registration Keys

| Key | Copy Path | Run Script |
|-----|-----------|------------|
| `CFBundleIdentifier` | `com.apple.Automator.Copy Path` | `com.apple.Automator.Run Script` |
| `NSMessage` | `runWorkflowAsService` | `runWorkflowWithInput` |
| `NSSendFileTypes` | `public.item` (all) | `public.unix-executable`, `public.shell-script`, `public.python-script`, `com.netscape.javascript-source`, `public.plain-text` |
| `NSRequiredContext` | `com.apple.finder` | `com.apple.finder` |

## Making Changes

### Modifying Copy Path Behavior

Edit `scripts/install_copy_path_service.sh`. The AppleScript source lives in the `<key>source</key>` `<string>` block inside `ActionParameters`. After editing, reinstall:

```bash
./scripts/uninstall_copy_path_service.sh
./scripts/install_copy_path_service.sh
```

### Modifying Run Script Behavior

Edit `scripts/install_run_script_service.sh`. The shell script lives in the `COMMAND_STRING` key inside `ActionParameters`. The script receives file paths as positional arguments (`"$@"`).

### Refreshing Services After Changes

macOS caches service registrations. After reinstalling:

```bash
/System/Library/CoreServices/pbs -flush 2>/dev/null
killall Finder 2>/dev/null
```

Wait up to 30 seconds before testing.

## Testing

There is no automated test suite. All testing is manual.

### Copy Path Test Checklist

```bash
# 1. Install
./scripts/install_copy_path_service.sh

# 2. Verify files exist
ls -la ~/Library/Services/Copy\ Path.workflow/Contents/

# 3. Validate plist
plutil -lint ~/Library/Services/Copy\ Path.workflow/Contents/Info.plist

# 4. Functional test
# Right-click any file in Finder → Services → Copy Path
# Open Terminal, run: pbpaste
# Confirm the POSIX path of the file is in the output

# 5. Test uninstall
./scripts/uninstall_copy_path_service.sh
ls ~/Library/Services/  # Copy Path.workflow should be gone
```

### Run Script Test Checklist

```bash
# Create a minimal test script
echo 'print("hello from python")' > /tmp/test_rs.py

# Install the service
./scripts/install_run_script_service.sh

# Right-click /tmp/test_rs.py in Finder → Services → Run Script
# A dialog should appear showing: hello from python

# Check the log
cat ~/Library/Logs/run-script-service.log
```

### Edge Cases to Test

- Files with spaces in the path
- Files with Unicode characters in name
- Files on external drives (USB/Thunderbolt)
- Files on network shares (if available)
- Script files with no execute bit set
- Script files with wrong extension (relies on shebang detection)
- Very long paths (>255 characters)

## Adding a New Service

1. Copy `scripts/install_copy_path_service.sh` as a template
2. Change the service name, bundle identifier, and `NSSendFileTypes`
3. Replace the AppleScript in `ActionParameters` with your logic
4. Create a matching uninstall script based on `uninstall_copy_path_service.sh`
5. Test the full install → use → uninstall cycle
6. Update `AGENTS.md`, `docs/API.md`, and `CHANGELOG.md`

## Style Conventions

- Shell scripts: use `#!/bin/bash`, `set -e` at the top for critical scripts
- Heredocs: use `'EOF'` (single-quoted) to prevent variable expansion in plist XML
- Error messages: print to stdout with emoji prefix for visual scanning
- No global variables unless necessary; scope variables with `local`

## Debugging

```bash
# Watch macOS Automator logs in real time
log stream --predicate 'subsystem contains "com.apple.automator"'

# Check service broker activity
log show --predicate 'subsystem contains "com.apple.ServicesMenu"' --last 1h

# Validate workflow XML
plutil -lint ~/Library/Services/Copy\ Path.workflow/Contents/Info.plist
plutil -lint ~/Library/Services/Copy\ Path.workflow/Contents/document.wflow

# Inspect current pbs service registrations
/System/Library/CoreServices/pbs -dump_pboard
```

## Do Not

- Add runtime dependencies (no npm, pip, conda). Zero dependencies is a feature.
- Add `display notification` to Copy Path — it is intentionally silent.
- Modify `NSRequiredContext` to remove the Finder restriction without explicit user request.
- Use `--dev` flags in install scripts — those flags are not implemented.
- Delete `~/Library/Services/` contents without user confirmation.
