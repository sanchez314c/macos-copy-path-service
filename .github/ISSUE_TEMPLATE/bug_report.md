---
name: Bug Report
about: Report something that isn't working correctly
title: '[BUG] '
labels: bug
assignees: sanchez314c
---

## Describe the Bug

A clear description of what is broken and what you expected instead.

## Steps to Reproduce

1.
2.
3.

## Expected Behavior

What should have happened.

## Actual Behavior

What actually happened. Include any error messages or unexpected output.

## System Information

```
macOS version (sw_vers):
Service version (from CHANGELOG or install script):
Hardware (Intel / Apple Silicon):
```

## Service Status

```bash
# Paste output of:
ls -la ~/Library/Services/
plutil -lint ~/Library/Services/Copy\ Path.workflow/Contents/Info.plist
```

## Console Output

If applicable, paste relevant lines from Console.app filtered to "automator" or "copy path".

## Additional Context

Anything else that might be relevant: file types tested, network drives, permissions, etc.
