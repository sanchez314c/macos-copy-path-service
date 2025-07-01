# Product Requirements Document

## Product Name

macOS Copy Path Service

## Version

1.0.0

## Problem Statement

macOS Finder does not natively expose a file's full path in an easily copyable form. Developers and power users frequently need a file's POSIX path to:

- Navigate to a directory in Terminal (`cd /path/to/dir`)
- Open a file in a code editor from the command line
- Reference a file in configuration, scripts, or documentation
- Perform file operations with `cp`, `mv`, `git`, etc.

The common workaround is to drag a file into an open Terminal window, which is slow and requires Terminal to already be open. Another approach is Finder's "Get Info" panel, which shows the path but requires manually typing it out.

A second related problem: developers often need to quickly execute a script file they are working on without switching to Terminal, navigating to the directory, and invoking the interpreter manually.

## Goals

1. **Copy Path:** Add a "Copy Path" option to Finder's right-click context menu that copies the selected item's full POSIX path to the clipboard in a single click.

2. **Run Script:** Add a "Run Script" option to Finder's right-click context menu for script files that executes the script and displays output in a dialog.

## Non-Goals

- System-wide path display modifications
- Path history or bookmarking
- GUI preferences panel (out of scope for v1.0)
- Integration with any third-party app (no APIs, no webhooks)
- Windows or Linux support (macOS-only)

## Requirements

### Copy Path Service

| ID | Priority | Requirement |
|----|----------|-------------|
| CP-01 | Must | Appear in Finder context menu under Services |
| CP-02 | Must | Copy the POSIX path of the selected file or folder to clipboard |
| CP-03 | Must | Work with any file type and folders |
| CP-04 | Must | Require no administrator privileges to install |
| CP-05 | Must | Not display any notification or dialog (silent operation) |
| CP-06 | Should | Work with files on external drives and network shares |
| CP-07 | Should | Handle paths with spaces and Unicode characters |
| CP-08 | Could | Support multiple selected files (paths separated by newline) |

### Run Script Service

| ID | Priority | Requirement |
|----|----------|-------------|
| RS-01 | Must | Appear in Finder context menu under Services for script files |
| RS-02 | Must | Support Python scripts (`.py`) via `python3` |
| RS-03 | Must | Support Bash scripts (`.sh`, `.bash`) via `bash` |
| RS-04 | Must | Display script output in a dialog box |
| RS-05 | Must | Display exit code and error output on failure |
| RS-06 | Should | Support Node.js scripts (`.js`) via `node` |
| RS-07 | Should | Detect interpreter from shebang line |
| RS-08 | Should | Log all executions to `~/Library/Logs/run-script-service.log` |
| RS-09 | Could | Support Perl and Ruby scripts |

### Installation

| ID | Priority | Requirement |
|----|----------|-------------|
| IN-01 | Must | Install via a single shell script |
| IN-02 | Must | No dependencies beyond standard macOS tools |
| IN-03 | Must | Provide clean uninstallation |
| IN-04 | Must | Work on macOS 10.6 or later |
| IN-05 | Should | One-liner curl install option |
| IN-06 | Could | Support enterprise mass deployment |

## Success Metrics

- Installation completes in under 30 seconds
- Copy Path executes in under 200ms
- Run Script surfaces output within the script's own execution time plus <500ms overhead
- Zero background processes after service use
- Total install size under 10KB

## Constraints

- Must use only built-in macOS components (no Homebrew, no npm, no pip)
- Must not require code signing or notarization
- Must not transmit data to any network endpoint
- Must operate entirely in user context (no privileged operations)

## Out of Scope (v1.0)

- Keyboard shortcut configuration (users can set via System Preferences)
- Relative path formats
- Custom path format templates
- Path history
- iCloud or sync integration
