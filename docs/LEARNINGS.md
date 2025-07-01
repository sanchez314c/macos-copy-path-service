# Learnings

Key decisions, discoveries, and lessons captured during the development of macOS Copy Path Service.

## Design Decisions

### Silent Operation for Copy Path

**Decision:** Copy Path does not show a notification after copying.

**Rationale:** Early versions included `display notification` after copying. It was removed because the visual feedback added noise without value — the user's next action (paste) provides immediate confirmation. Services that pop notifications for simple clipboard operations feel intrusive.

**Code evidence:** The install script comment says "without notifications" explicitly.

---

### Intentionally Limited Scope

**Decision:** Copy Path only copies the path of `item 1 of input` (first selected item).

**Rationale:** The simplest implementation that solves the core problem. Multi-file selection adds complexity (what separator? what order? how to handle mixed types?) that is better left to a future iteration with clear user requirements.

**Status:** Multi-file support is listed as a planned feature.

---

### User-Space Only, No Admin Required

**Decision:** Services install to `~/Library/Services/` rather than `/Library/Services/`.

**Rationale:** User-space installation is simpler, safer, and doesn't require `sudo`. It follows Apple's recommended pattern for user-level services. Each user has their own copy of the service, which is fine for a per-user utility.

---

### Shebang-First Detection in Run Script

**Decision:** Run Script checks the shebang line before falling back to file extension.

**Rationale:** Many scripts are correctly identified by their shebang (`#!/usr/bin/env python3`) regardless of extension. A `.txt` file with a Python shebang is still a Python script. Shebang-first is more robust and matches how POSIX systems actually identify script type.

---

### NSMessage Difference Between Services

**Decision:** Copy Path uses `runWorkflowAsService`; Run Script uses `runWorkflowWithInput`.

**Finding:** These are distinct dispatch methods in the NSServices protocol. `runWorkflowAsService` is for Quick Actions that don't need the input passed through. `runWorkflowWithInput` passes the file selection as input to the workflow. Run Script needs the file path, so it uses the latter.

---

## Technical Discoveries

### pbs Service Cache Behavior

macOS caches service registrations through `pbs` (the Services broker daemon). After writing workflow files, the cache must be flushed explicitly:

```bash
/System/Library/CoreServices/pbs -flush 2>/dev/null
killall Finder 2>/dev/null
```

Without this, new services can take up to 30 seconds to appear, or may not appear at all without a Finder restart.

---

### Heredoc Single-Quoting for plist XML

Install scripts use `<< 'EOF'` (single-quoted heredoc) rather than `<< EOF`. This prevents bash from interpreting `$` characters inside the plist XML as variable expansions. Plist files contain strings like `<string>com.apple.finder</string>` which don't contain bash variables, but the single-quote prevents any accidental expansion.

---

### Run Script Working Directory

The Run Script service does `cd "$(dirname "$file_path")"` before executing the script. This means scripts run with their own directory as the working directory, which matches what users expect when they double-click a script. Relative file paths in scripts work correctly.

---

### Output Truncation at 500 Characters

`osascript display dialog` has no practical length limit, but very long output makes the dialog unusable. The 500-character cap with `...` suffix was chosen as a reasonable default that shows enough output to diagnose success/failure without overwhelming the dialog.

---

## What Didn't Work

### Notifications in Copy Path

Tested with `display notification "Path copied" with title "Copy Path"`. The notification appeared reliably but added clutter. Removed in favor of silent operation.

---

### Using `open` to Verify Service Install

`open ~/Library/Services/Copy\ Path.workflow` opens the workflow in Automator but doesn't confirm the service is registered. The reliable verification is `plutil -lint` on the plist files and checking `ls ~/Library/Services/`.

---

## Future Considerations

- **Multiple file selection:** Needs a clear separator format decision (newline, null-byte, tab)
- **Relative path mode:** Would require knowing the "current working directory" which is ambiguous in a Finder context
- **Alternative path formats:** URL-encoded, Windows-style, or shell-escaped variants
- **Preferences UI:** A System Preferences pane or menu bar app to toggle options without editing plist files manually
- **Keyboard shortcuts:** Settable via System Preferences → Keyboard → Shortcuts → Services, but not configurable from within the service itself
