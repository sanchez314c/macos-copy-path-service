# TODO

Tracked work items for macOS Copy Path Service.

## Planned Features

### Multiple File Selection Support
**Status:** Planned
**Description:** When multiple files are selected in Finder and Copy Path is invoked, copy all paths (one per line, newline-separated) rather than only `item 1 of input`.
**Complexity:** Low — requires changing the AppleScript loop and deciding on separator format.

### Alternative Path Formats
**Status:** Planned
**Description:** Support additional clipboard output formats beyond bare POSIX:
- Shell-escaped (spaces as `\ `, parens as `\(`)
- URL-encoded (`%20` for spaces)
- Quoted string (`"path with spaces"`)
- Relative to home (`~/Documents/file.txt`)

### Keyboard Shortcut Integration
**Status:** Planned
**Description:** Document how to set keyboard shortcuts via System Preferences → Keyboard → Shortcuts → Services. Optionally, provide a helper script that configures the shortcut via `defaults write`.

### System Preferences Integration
**Status:** Possible future work
**Description:** A simple preference pane or menu bar app to toggle path format options without editing plist files. Requires a compiled component (Swift/Objective-C), which is out of scope for the current shell-script-only implementation.

---

## Known Issues

### Multiple File Selection Copies Only First Item
**Severity:** Low
**Status:** Expected behavior (see PRD CP-08 — listed as "Could")
**Workaround:** Copy files one at a time.
**Fix:** Implement multiple file selection support (above).

### Run Script Service Not Visible for .txt Files Without Execute Bit
**Severity:** Low
**Status:** By design — `public.plain-text` is in `NSSendFileTypes` but the service only appears for files matching the file type UTIs. `.txt` files with plain-text type will show Run Script, but without a shebang and without an execute bit, execution will fail.
**Fix:** Improve error messaging for this case.

### Services Disappear After macOS Major Update
**Severity:** Medium
**Status:** Known macOS behavior — major OS updates can reset `~/Library/Services/`
**Workaround:** Re-run install scripts after a major macOS update.

---

## Documentation TODOs

- [ ] Add screenshots of the Finder context menu to README.md
- [ ] Add animated GIF demo showing Copy Path in action
- [ ] Add CI/CD badge (GitHub Actions workflow for script syntax linting)
- [ ] Update FAQ to use `sanchez314c` GitHub username consistently (replace `USERNAME` placeholders)
- [ ] Update QUICK_START and INSTALLATION docs to use `sanchez314c` in curl URLs

---

## Infrastructure TODOs

- [ ] Add GitHub Actions workflow to lint shell scripts with `shellcheck`
- [ ] Add GitHub Actions workflow to validate plist XML syntax
- [ ] Create a `test.sh` script that installs, verifies, and uninstalls services automatically
- [ ] Publish v1.0.0 GitHub Release with the existing CHANGELOG content

---

## Completed

- [x] Core Copy Path service (v1.0.0)
- [x] Core Run Script service (v1.0.0)
- [x] Install and uninstall scripts
- [x] Shebang-based interpreter detection
- [x] Output truncation at 500 characters
- [x] Execution logging to `~/Library/Logs/run-script-service.log`
- [x] MIT license
- [x] Comprehensive documentation (27-file standard)
