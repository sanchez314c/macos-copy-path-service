# Workflow

## User Workflows

### Copy Path Workflow

```
1. User selects a file or folder in Finder
2. User right-clicks → Services → Copy Path
3. macOS Services framework dispatches to Copy Path.workflow
4. Automator executes the Run AppleScript action
5. AppleScript reads POSIX path of item 1 of input
6. Path is written to system clipboard (NSPasteboard)
7. User pastes the path wherever they need it (no notification, silent)
```

**Result:** `/Users/username/path/to/selected/file.ext` is on the clipboard, ready to paste.

### Run Script Workflow

```
1. User selects a script file (.py, .sh, .js, etc.) in Finder
2. User right-clicks → Services → Run Script
3. macOS Services framework dispatches to Run Script.workflow
4. Automator executes the Run Shell Script action
5. Bash script detects interpreter via shebang → extension → executable bit
6. Script runs in the script's own directory (cd to dirname)
7. stdout+stderr captured; truncated to 500 chars if longer
8. Result dialog shown via osascript display dialog
9. Activity logged to ~/Library/Logs/run-script-service.log
```

**Result:** Script output (or error) appears in a modal dialog.

---

## Development Workflow

### Making a Change

```
1. Read the relevant install script (scripts/install_*.sh)
2. Edit the embedded plist XML or AppleScript/bash content
3. Uninstall the current version: ./scripts/uninstall_copy_path_service.sh
4. Install the updated version: ./scripts/install_copy_path_service.sh
5. Wait 30s or run: /System/Library/CoreServices/pbs -flush && killall Finder
6. Test manually in Finder
7. Update CHANGELOG.md under [Unreleased]
8. Commit with a descriptive message
```

### Adding a New Service

```
1. Copy an existing install script as template
2. Update: service name, bundle ID, NSMessage, NSSendFileTypes
3. Replace the ActionParameters script content
4. Create matching uninstall script
5. Test full install/use/uninstall cycle
6. Document in AGENTS.md, docs/API.md, CHANGELOG.md
7. Open PR with test results
```

### Releasing a Version

```
1. Move [Unreleased] items in CHANGELOG.md to a new version section
2. Update VERSION_MAP.md with release date
3. Tag the commit: git tag vX.Y.Z
4. Push tag: git push origin vX.Y.Z
5. Create GitHub release with changelog notes
```

---

## Service Execution Flow (Technical)

### Copy Path — Detailed

```
Finder (user right-click)
  → NSServices framework (pbs broker)
    → Automator Quick Action: Copy Path.workflow
      → Run AppleScript action
        → AppleScript handler: on run {input, parameters}
          → POSIX path of (item 1 of input)  [file alias → string]
          → set the clipboard to <path string>
          → return input
      ← Workflow completes
    ← NSServices framework (no return value needed)
  ← Finder continues normally
User pastes clipboard content elsewhere
```

### Run Script — Detailed

```
Finder (user right-click on script file)
  → NSServices framework (pbs broker)
    → Automator Quick Action: Run Script.workflow
      → Run Shell Script action (inputMethod=1: as arguments)
        → bash script receives file path as $1 (and $@ for multi-file)
        → log_message "Run Script Service started"
        → For each file_path in "$@":
            → Check file exists and is readable
            → cd to dirname of file
            → shebang = head -n1 of file
            → Match shebang → set executor (python3/bash/node)
            → Fallback: extension → executable bit → content grep
            → Validate executor exists in PATH
            → show_notification "Starting..." (osascript display notification)
            → Execute: output=$($executor "$file_path" 2>&1); exit_code=$?
            → Truncate output to 500 chars if needed
            → show_output dialog (success or failure icon)
            → log_message "Script completed with exit code: $exit_code"
        → log_message "Run Script Service completed"
      ← Workflow completes
    ← NSServices framework
  ← Finder continues normally
```

---

## File Lifecycle

### Install

```
scripts/install_copy_path_service.sh
  → mkdir -p ~/Library/Services/Copy Path.workflow/Contents/
  → write Info.plist (NSServices registration)
  → write document.wflow (AppleScript workflow)
  → /System/Library/CoreServices/pbs -flush
  → killall Finder
```

### Uninstall

```
scripts/uninstall_copy_path_service.sh
  → rm -rf ~/Library/Services/Copy Path.workflow/
  → /System/Library/CoreServices/pbs -flush
  → optional: killall Finder (user prompted)
```

### Log File (Run Script only)

```
Created: First time Run Script service executes a script
Location: ~/Library/Logs/run-script-service.log
Format: HH:MM:SS - message
Removed: scripts/uninstall_run_script_service.sh deletes it
```
