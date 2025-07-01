# API Reference

Technical reference for macOS Copy Path Service and Run Script Service.

## Service Registration Interface

Both services register with macOS through the `NSServices` mechanism in `Info.plist`.

### Copy Path Service

**Bundle ID:** `com.apple.Automator.Copy Path`
**Location:** `~/Library/Services/Copy Path.workflow/`
**NSMessage:** `runWorkflowAsService`

#### Info.plist Keys

| Key | Value | Description |
|-----|-------|-------------|
| `CFBundleIdentifier` | `com.apple.Automator.Copy Path` | Bundle identifier |
| `CFBundleName` | `Copy Path` | Display name |
| `CFBundleShortVersionString` | `1.0` | Version |
| `NSMenuItem.default` | `Copy Path` | Menu item label |
| `NSMessage` | `runWorkflowAsService` | Dispatch method |
| `NSRequiredContext.NSApplicationIdentifier` | `com.apple.finder` | Restricts to Finder only |
| `NSSendFileTypes` | `["public.item"]` | Accepts any file or folder |

#### Input

The workflow receives a list of file system objects from Finder's selection via the Automator `input` parameter. The AppleScript accesses `item 1 of input` as a file alias.

#### Core AppleScript

```applescript
on run {input, parameters}
    set the clipboard to POSIX path of (item 1 of input)
    return input
end run
```

**Output:** Writes a POSIX path string to the system clipboard (`NSPasteboard`). Returns `input` unchanged. Produces no visible output or notification.

---

### Run Script Service

**Bundle ID:** `com.apple.Automator.Run Script`
**Location:** `~/Library/Services/Run Script.workflow/`
**NSMessage:** `runWorkflowWithInput`

#### Info.plist Keys

| Key | Value | Description |
|-----|-------|-------------|
| `CFBundleIdentifier` | `com.apple.Automator.Run Script` | Bundle identifier |
| `CFBundleName` | `Run Script` | Display name |
| `CFBundleShortVersionString` | `1.0` | Version |
| `NSMenuItem.default` | `Run Script` | Menu item label |
| `NSMessage` | `runWorkflowWithInput` | Dispatch method |
| `NSRequiredContext.NSApplicationIdentifier` | `com.apple.finder` | Restricts to Finder only |
| `NSSendFileTypes` | See below | Accepted file types |

#### Accepted File Types

```
public.unix-executable
public.shell-script
public.python-script
com.netscape.javascript-source
public.plain-text
```

#### Script Detection Algorithm

The embedded shell script determines interpreter in this order:

1. **Shebang detection** — reads first line with `head -n1`
   - `#!.*python` → `python3`
   - `#!/bin/bash` or `#!/bin/sh` → `bash`
   - `#!/usr/bin/env python` → `python3`
   - `#!/usr/bin/env bash` → `bash`
2. **Extension fallback**
   - `.py` → `python3`
   - `.sh`, `.bash` → `bash`
   - `.js` → `node`
3. **Executable bit** — runs directly with no interpreter prefix
4. **Content analysis** — grep for `python` or `#!/bin/bash` patterns

#### Output Behavior

- Script stdout+stderr are captured and displayed via `osascript display dialog`
- Output is truncated to 500 characters with `...` suffix
- Exit code 0: dialog with note icon ("Script executed successfully!")
- Exit code non-0: dialog with caution icon ("Script failed with exit code N")
- All executions are logged to `~/Library/Logs/run-script-service.log` with timestamps

#### Log Format

```
HH:MM:SS - Attempting to run: /path/to/script.py
HH:MM:SS - Detected Python script via shebang
HH:MM:SS - Executing: python3 /path/to/script.py
HH:MM:SS - Script completed with exit code: 0
```

---

## Installation Script Interface

### install_copy_path_service.sh

**Usage:** `./scripts/install_copy_path_service.sh`

**Actions:**
1. Creates `~/Library/Services/Copy Path.workflow/Contents/`
2. Writes `Info.plist` with NSServices registration
3. Writes `document.wflow` with AppleScript action
4. Calls `/System/Library/CoreServices/pbs -flush` to refresh service registry
5. Calls `killall Finder` to restart Finder

**Exit codes:**
- `0` — success
- Non-zero — directory creation or file write failed

---

### install_run_script_service.sh

**Usage:** `./scripts/install_run_script_service.sh`

**Actions:**
1. Creates `~/Library/Services/Run Script.workflow/Contents/`
2. Writes `Info.plist` with NSServices registration
3. Writes `document.wflow` with Run Shell Script action embedding the detection/execution script
4. Prints usage instructions

**Exit codes:**
- `0` — success
- Non-zero — failure

---

### uninstall_copy_path_service.sh

**Usage:** `./scripts/uninstall_copy_path_service.sh`

**Actions:**
1. Checks if `~/Library/Services/Copy Path.workflow` exists
2. Removes it with `rm -rf`
3. Calls `pbs -flush` to refresh service registry
4. Prompts user to optionally restart Finder

---

### uninstall_run_script_service.sh

**Usage:** `./scripts/uninstall_run_script_service.sh`

**Actions:**
1. Removes `~/Library/Services/Run Script.workflow` if it exists
2. Removes `~/Library/Logs/run-script-service.log` if it exists

---

### build-universal.sh

**Usage:** `./scripts/build-universal.sh [--detect-only] [--help]`

Auto-detecting build system. Scans the project directory and identifies the tech stack (Electron, Python, Swift, Go, Rust, Java, C#). Generates platform run scripts (`run-source-mac.sh`, `run-source-linux.sh`, `run-source-windows.bat`).

**Flags:**
- `--detect-only` — Print detected stack without building
- `--help` — Show help text

**Environment variables:**
- `CONTINUE_ON_ERROR=true` — Do not halt on non-zero step exit codes

---

## macOS Framework APIs Used

| API | Purpose |
|-----|---------|
| `NSServices` / `pbs` | Service registration and discovery |
| `NSPasteboard` / `set the clipboard to` | Clipboard write |
| `POSIX path of` (AppleScript) | File alias to Unix path conversion |
| `osascript display dialog` | Modal output display |
| `com.apple.Automator.servicesMenu` | Workflow type identifier |
| `/System/Library/CoreServices/pbs -flush` | Force service refresh |

---

## Clipboard Output Format

Copy Path writes a plain UTF-8 string in POSIX format:

```
/Users/username/path/to/selected/file.ext
```

- No trailing newline
- No quoting or escaping
- Absolute path from filesystem root
- Works with files, folders, symlinks, hidden files, and special characters
