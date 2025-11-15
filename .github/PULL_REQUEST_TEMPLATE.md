# Pull Request

## Summary

What does this PR do? One or two sentences.

## Related Issue

Closes # (issue number, if applicable)

## Type of Change

- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Refactor / code cleanup
- [ ] Other (describe):

## Changes Made

List the specific files and what changed in each.

## Testing

Manual testing is required for this project (no automated test suite).

- [ ] Ran `./scripts/install_copy_path_service.sh` on macOS — no errors
- [ ] Right-clicked a file in Finder, "Copy Path" appeared in Services menu
- [ ] Copy Path correctly wrote the POSIX path to clipboard
- [ ] Ran `./scripts/install_run_script_service.sh` (if applicable)
- [ ] Right-clicked a `.py` or `.sh` file, "Run Script" appeared and executed
- [ ] Ran `./scripts/uninstall_copy_path_service.sh` — clean removal confirmed
- [ ] Validated plist syntax: `plutil -lint ~/Library/Services/Copy\ Path.workflow/Contents/Info.plist`

## macOS Versions Tested

- [ ] macOS 14 (Sonoma)
- [ ] macOS 13 (Ventura)
- [ ] macOS 12 (Monterey)
- [ ] Other:

## Checklist

- [ ] Code follows the shell style conventions used in existing scripts
- [ ] Documentation updated if behavior changed
- [ ] No new runtime dependencies introduced
- [ ] CHANGELOG.md updated under `[Unreleased]`
