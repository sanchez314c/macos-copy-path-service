# Tech Stack

## Runtime Technologies

### macOS Automator Framework

The core delivery mechanism. Automator Quick Actions (formerly Services) are `.workflow` bundles stored in `~/Library/Services/`. When a user right-clicks in Finder and selects a service, the macOS Services framework dispatches to the workflow, which executes its embedded action.

- **Type used:** Quick Action (Services Menu workflow)
- **Workflow type identifier:** `com.apple.Automator.servicesMenu`
- **No Automator.app needed at runtime** — workflows execute via the Services framework directly

### AppleScript (OSA)

Used in the Copy Path service. The workflow embeds an AppleScript action (`/System/Library/Automator/Run AppleScript.action`) whose source is:

```applescript
on run {input, parameters}
    set the clipboard to POSIX path of (item 1 of input)
    return input
end run
```

**Key APIs:**
- `POSIX path of` — converts a file alias to a Unix path string
- `set the clipboard to` — writes to `NSPasteboard`

### Bash

Used in the Run Script service. The workflow embeds a Run Shell Script action (`/System/Library/Automator/Run Shell Script.action`) with `/bin/bash` as the shell. The embedded bash script handles:

- Shebang detection (`head -n1`)
- Extension-based fallback routing
- Executor availability checking (`command -v`)
- Script execution with stdout+stderr capture
- Output display via `osascript display dialog`
- Timestamped logging to `~/Library/Logs/run-script-service.log`

**Also used for:** All install/uninstall scripts and `build-universal.sh`

### plist XML (Apple Property List)

Both `Info.plist` and `document.wflow` are Apple Property List XML files. They define service metadata and workflow structure respectively. The install scripts write these via bash heredocs.

**Validation tool:** `plutil -lint <file>`

### osascript

The `osascript` binary (available in all macOS versions) is used by the Run Script service to display result dialogs:

```bash
osascript -e "display dialog \"output here\" with title \"Script Name\" buttons {\"OK\"}"
```

## Development Tools

No special tools are required. Standard macOS tools are sufficient:

| Tool | Location | Purpose |
|------|----------|---------|
| `bash` | `/bin/bash` | Script execution and install scripts |
| `plutil` | `/usr/bin/plutil` | Plist syntax validation |
| `osascript` | `/usr/bin/osascript` | AppleScript execution from shell |
| `pbs` | `/System/Library/CoreServices/pbs` | Service registry broker |
| Automator.app | `/Applications/Automator.app` | Optional: visual workflow editing |
| Script Editor.app | `/Applications/Utilities/Script Editor.app` | Optional: AppleScript debugging |

## macOS System Frameworks Used

| Framework | Purpose |
|-----------|---------|
| NSServices | Service registration and context menu integration |
| NSPasteboard | Clipboard read/write |
| Automator.framework | Workflow execution engine |
| AppleScript Object Architecture (OSAX) | Finder interaction and file path extraction |
| Foundation.framework | Underlying framework for all the above |

## Supported Script Interpreters (Run Script Service)

These must be pre-installed on the user's machine. They are not bundled:

| Interpreter | Typical Location | macOS Status |
|-------------|-----------------|--------------|
| `python3` | `/usr/bin/python3` | Built-in on macOS 12.3+; Xcode CLT on older |
| `bash` | `/bin/bash` | Always available |
| `node` | `/usr/local/bin/node` | Must install via nvm, Homebrew, or nodejs.org |

## What This Project Does NOT Use

- No Node.js / npm
- No Python packages / pip / conda
- No Homebrew dependencies
- No compiled binaries (Swift, Objective-C, C, Go, Rust, etc.)
- No GUI frameworks beyond built-in macOS dialogs
- No network calls
- No databases or persistent state (only the log file)
- No third-party libraries of any kind
