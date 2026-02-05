# Version Map

This document tracks the version organization of the macOS Copy Path Service project.

## Active Version

| Version | Status | Location | Release Date |
|---------|--------|----------|--------------|
| **1.0.0** | 🟢 Active | `/` (repository root) | 2025-01-15 |

## Version Structure

This repository uses a **flat version structure**:
- The active version lives at the repository root
- No version subfolders (v1.0.0/, etc.) at the root level
- Git tags and branches are used for version tracking
- Historical versions are available via git history

## Installation Scripts

| Script | Purpose | Location |
|--------|---------|----------|
| `install_copy_path_service.sh` | Install Copy Path service | `scripts/` |
| `install_run_script_service.sh` | Install Run Script service | `scripts/` |
| `uninstall_copy_path_service.sh` | Remove Copy Path service | `scripts/` |
| `uninstall_run_script_service.sh` | Remove Run Script service | `scripts/` |
| `build-universal.sh` | Build distribution package | `scripts/` |

## Installed Service Locations

When installed, services are placed in:
- `~/Library/Services/Copy Path.workflow/`
- `~/Library/Services/Run Script.workflow/`

## Version History

See [CHANGELOG.md](CHANGELOG.md) for detailed version history and changes.

## Git Tags

Version releases are tagged in git with format: `vX.Y.Z`

Example:
```bash
git tag v1.0.0
git push origin v1.0.0
```

---

**Project Maintainer:** Jason (sanchez314c)
**Repository:** https://github.com/sanchez314c/macos-copy-path-service
