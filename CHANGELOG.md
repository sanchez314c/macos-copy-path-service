# Changelog

All notable changes to the macOS Copy Path Service project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Planned
- Multiple file selection support
- Alternative path formats (relative, escaped)
- Keyboard shortcuts
- System Preferences integration

## [1.0.3] - 2026-03-14

### Security
- **H-01 FIXED**: Eliminated osascript injection in Run Script service — `show_notification`, `show_error`, and `show_output` now pass all values as AppleScript `argv` arguments instead of interpolating them into `-e` strings (prevents AppleScript injection via crafted file names or script output)
- **H-02 FIXED**: Fixed broken secrets scan in `build-universal.sh` that always reported clean — `wc -l` output was redirected to `/dev/null` instead of being captured, making the condition always pass

### Fixed
- **M-01**: Added `set -euo pipefail` to all four install/uninstall scripts so failures abort immediately rather than silently succeeding
- **M-02**: Removed dead variable `exec_args` in embedded Run Script bash code
- **M-03**: Fixed `grep` alternation in content analysis — changed `grep -q "#!/bin/bash\|#!/bin/sh"` to `grep -qE "^#!/(bin/bash|bin/sh|usr/bin/env bash)"` (POSIX `\|` is not alternation)
- **M-04**: Tightened over-broad python content detection from `grep -q "python"` to `grep -qE "^#!.*python"` (prevents any file containing the word "python" from being passed to `python3`)
- **M-05**: Fixed `cd` side effect in `run_script()` — replaced standalone `cd` with subshell execution `$(cd "$script_dir" && ...)` so multi-file processing retains correct working directory
- **L-01**: Fixed `find` `-not -path=` typo in `build-universal.sh` (C# detection) — `=` is not valid `find` syntax
- **L-02**: Added `trap 'rm -rf build_temp ...' EXIT` in `build-universal.sh` to clean up temporary build directory
- **L-03**: Added missing `command_exists()` function definition to both generated run script templates (`run-source-macos.sh`, `run-source-linux.sh`)
- **L-04**: Added `-r` flag to `read` in `uninstall_copy_path_service.sh` and quoted `"$REPLY"` in conditional

### Documentation
- **I-01**: Added security review note above pipe-to-bash install command in README
- **I-02**: Replaced placeholder `security@example.com` and `[PGP Key ID]` in SECURITY.md with actual GitHub Issues URL
- Added `AUDIT_REPORT.md` with full forensic audit findings and fix documentation

## [1.0.2] - 2026-03-14

### Added
- `tests/` directory with `.gitkeep` for future test scripts
- `legacy/` directory with `.gitkeep` for archival of old versions
- `.gitkeep` in `resources/icons/` to track empty directory
- `AGENTS.md` synced to match `CLAUDE.md` content per compliance protocol

### Fixed
- All `.sh` files verified executable with `chmod +x`
- OS junk files (`.DS_Store`, `._*`, `Thumbs.db`) swept from repository

## [1.0.1] - 2026-03-14

### Added
- `CODE_OF_CONDUCT.md` — project-appropriate contributor conduct guidelines
- `.github/ISSUE_TEMPLATE/bug_report.md` — structured bug report template
- `.github/ISSUE_TEMPLATE/feature_request.md` — structured feature request template
- `.github/PULL_REQUEST_TEMPLATE.md` — PR checklist with manual testing requirements
- `docs/DEVELOPMENT.md` — complete development guide covering architecture, testing, and conventions
- `docs/API.md` — canonical API reference documenting both services, all scripts, and macOS framework interfaces
- `docs/BUILD_COMPILE.md` — build guide explaining the shell-script-only delivery model
- `docs/DEPLOYMENT.md` — single-user and enterprise deployment, update, and rollback procedures
- `docs/TECHSTACK.md` — complete technology inventory (Automator, AppleScript, Bash, plist XML, osascript)
- `docs/WORKFLOW.md` — user and developer workflow diagrams with technical execution traces
- `docs/LEARNINGS.md` — design decisions, technical discoveries, and what did not work
- `docs/PRD.md` — product requirements with prioritized feature table and success metrics
- `docs/TODO.md` — tracked planned features, known issues, and completed items

### Moved to Archive
- `docs/API_REFERENCE.md` → `archive/docs_API_REFERENCE_*.md` (replaced by `docs/API.md`)
- `docs/USER_GUIDE.md` → `archive/docs_USER_GUIDE_*.md` (content incorporated into standard docs)

## [1.0.0] - 2025-01-15

### Added
- Initial release of Copy Path service
- One-click installation script
- Right-click context menu integration
- POSIX path copying to clipboard
- Clean operation (no notifications)
- Comprehensive documentation
- MIT License
- GitHub repository structure

### Features
- **Instant path copying** - Right-click → Copy Path → Done
- **Universal compatibility** - Works with files and folders
- **Zero overhead** - No background processes
- **Native integration** - Built with macOS Automator
- **Easy installation** - Single script setup
- **Clean uninstall** - Complete removal option

### Technical Details
- Built using macOS Automator Quick Actions
- AppleScript for clipboard integration
- Service installed to `~/Library/Services/`
- Compatible with macOS 10.6+
- File size: < 10KB
- Installation time: < 30 seconds

### Documentation
- Comprehensive README with installation guide
- Detailed troubleshooting documentation
- Contributing guidelines for open source collaboration
- MIT License for unrestricted use
- Changelog for version tracking

### Testing
- Verified on macOS Monterey through Sequoia
- Tested with files, folders, and special characters
- Installation and uninstallation verified
- Cross-platform compatibility confirmed

---

## Version History

### Pre-release Development
- **2025-01-15**: Project conception and initial development
- **2025-01-15**: First working prototype with notifications
- **2025-01-15**: Removed notifications for clean operation
- **2025-01-15**: Created installation script
- **2025-01-15**: Added comprehensive documentation
- **2025-01-15**: Structured for GitHub release

---

## How to Read This Changelog

- **Added** for new features
- **Changed** for changes in existing functionality
- **Deprecated** for soon-to-be removed features
- **Removed** for now removed features
- **Fixed** for any bug fixes
- **Security** in case of vulnerabilities

## Contributing to the Changelog

When contributing to this project, please:
1. Add your changes to the `[Unreleased]` section
2. Follow the format above
3. Include the date when the version is released
4. Move items from `[Unreleased]` to the new version section

## Links

- [GitHub Repository](https://github.com/sanchez314c/macos-copy-path-service)
- [Issues](https://github.com/sanchez314c/macos-copy-path-service/issues)
- [Releases](https://github.com/sanchez314c/macos-copy-path-service/releases)