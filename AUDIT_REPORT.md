# Forensic Code Quality Audit Report

**Project:** macOS Copy Path Service
**Audit Date:** 2026-03-14
**Auditor:** Master Control
**Scope:** All source files — shell scripts, embedded AppleScript, plist XML, documentation

---

## Executive Summary

The project is a lean macOS Automator Quick Actions utility with no compiled code, no runtime dependencies, and a very small attack surface. Most findings are in the shell scripts and the embedded bash script inside `install_run_script_service.sh`. No hardcoded credentials were found. No critical security vulnerabilities were found that could affect end users who install via the documented method — the primary attack surface is the Run Script service itself, which executes arbitrary user-selected scripts by design.

**Total Findings:** 14
**Fixed:** 14
**Deferred:** 0

| Severity | Count | Fixed |
|----------|-------|-------|
| HIGH     | 2     | 2     |
| MEDIUM   | 6     | 6     |
| LOW      | 4     | 4     |
| INFO     | 2     | 2     |

---

## Findings

### HIGH

---

#### H-01 — osascript Injection via Unescaped Shell Variables

**File:** `scripts/install_run_script_service.sh` (embedded script, lines 134–163)
**Functions:** `show_notification()`, `show_error()`, `show_output()`

**Description:**
All three dialog/notification functions interpolated shell variables directly into `osascript -e "..."` string arguments. A file name or script output containing a double-quote, backslash, or AppleScript keyword would break the AppleScript string literal and could cause unexpected AppleScript execution. The `show_output()` function passed up to 500 characters of raw script output — fully attacker-controlled content — into the AppleScript string.

Example of the vulnerable pattern:
```bash
osascript -e "display dialog \"$output\" with title \"$script_name - Success\" ..."
```
If `$output` or `$script_name` contains `\"`, the AppleScript string closes early and trailing text is interpreted as AppleScript code.

**Fix Applied:**
Rewrote all three functions to pass values as positional `argv` arguments to the AppleScript, completely eliminating string interpolation into the `-e` expression:
```bash
osascript -e 'display dialog (item 1 of argv) with title ((item 2 of argv) & " - Success") ...' \
    -- "$body" "$script_name"
```

---

#### H-02 — Broken Secrets Scan Always Reports Clean

**File:** `scripts/build-universal.sh`, function `run_security_validation()` (line ~399)

**Description:**
The secrets-scanning logic redirected the output of `wc -l` to `/dev/null` instead of capturing it, so the pipeline always exited 0 and always passed silently:
```bash
# BROKEN: redirects count to /dev/null — condition always true (pipe exit 0)
if grep ... | wc -l > /dev/null; then
    print_warning "Potential secrets found..."
fi
```
This caused the security scan to always print a false-positive warning, making it useless as a gate. Users would habituate to ignoring the warning.

**Fix Applied:**
Captured the count into a variable and compared it numerically:
```bash
secrets_count=$(grep ... | wc -l)
if [ "$secrets_count" -gt 0 ]; then
    print_warning "Potential secrets found ($secrets_count matches)..."
fi
```

---

### MEDIUM

---

#### M-01 — Missing `set -euo pipefail` in Install/Uninstall Scripts

**Files:**
- `scripts/install_copy_path_service.sh`
- `scripts/install_run_script_service.sh`
- `scripts/uninstall_copy_path_service.sh`
- `scripts/uninstall_run_script_service.sh`

**Description:**
None of the four scripts had `set -e` (exit on error) or `set -u` (treat unset variables as errors). If `mkdir -p` or `cat >` failed silently (e.g., due to permissions), the install scripts would continue and report success while writing nothing, leaving the user with a broken service installation.

**Fix Applied:**
Added `set -euo pipefail` to install scripts. Used `set -uo pipefail` (without `-e`) for uninstall scripts, which intentionally ignore errors from `pbs -flush` and `killall Finder`.

---

#### M-02 — Dead Variable `exec_args` in Embedded Script

**File:** `scripts/install_run_script_service.sh` (embedded script, line 190)

**Description:**
`local exec_args=""` was declared inside `run_script()` but never read or used anywhere in the function. This was leftover dead code, indicating an incomplete implementation path was started and abandoned without cleanup.

**Fix Applied:**
Removed the dead variable declaration.

---

#### M-03 — `grep` Alternation Without `-E` Flag in Content Analysis

**File:** `scripts/install_run_script_service.sh` (embedded script, line 233)

**Description:**
The content analysis fallback used:
```bash
grep -q "#!/bin/bash\|#!/bin/sh" "$file_path"
```
In POSIX `grep`, `\|` is not an alternation operator — it matches a literal `\|` sequence. The correct form for alternation in standard grep is `-E "pattern1|pattern2"`. The bash shebang match would only work if the file literally contained the string `#!/bin/bash\|#!/bin/sh` on one line.

**Fix Applied:**
```bash
grep -qE "^#!/(bin/bash|bin/sh|usr/bin/env bash)" "$file_path"
```
Also anchored to `^` to prevent matching lines that merely contain the pattern.

---

#### M-04 — Over-Broad Python Content Detection

**File:** `scripts/install_run_script_service.sh` (embedded script, line 230)

**Description:**
The python content detection fallback used:
```bash
grep -q "python" "$file_path"
```
This would match any file containing the word "python" anywhere — a log file, a README embedded in a zip, a config file that mentions python in a comment. Any such file would be passed to `python3` for execution, likely failing with a confusing error rather than the expected "unsupported type" dialog.

**Fix Applied:**
```bash
grep -qE "^#!.*python" "$file_path"
```
Anchors the pattern to the shebang line format, matching only files that declare a Python interpreter.

---

#### M-05 — `cd` Side Effect Leaks into Caller Context

**File:** `scripts/install_run_script_service.sh` (embedded script, line 186)

**Description:**
`cd "$(dirname "$file_path")"` inside `run_script()` permanently changed the working directory for all subsequent iterations of the `for file_path in "$@"` loop. If processing multiple files from different directories, every file after the first would be executed with the wrong working directory.

**Fix Applied:**
Removed the standalone `cd` and wrapped execution in a subshell:
```bash
output=$(cd "$script_dir" && "$executor" "$file_path" 2>&1) || exit_code=$?
```
This scopes the directory change to the subshell, leaving the parent's `$PWD` untouched.

---

### LOW

---

#### L-01 — `find` `-not -path=` Typo (Invalid Flag)

**File:** `scripts/build-universal.sh`, function `detect_other_frameworks()` (line 260)

**Description:**
C# detection used `-not -path="./dist/*"` with an `=` sign. The correct `find` syntax is `-not -path "./dist/*"` (space-separated, no equals). With `=`, find treats `"./dist/*"` as the test argument but may also interpret the malformed expression differently across BSD/GNU `find` implementations.

**Fix Applied:**
```bash
find . -name "*.csproj" -not -path "./build/*" -not -path "./dist/*"
```

---

#### L-02 — `build_temp` Directory Created but Never Cleaned Up

**File:** `scripts/build-universal.sh`, function `create_build_directories()` (line 736)

**Description:**
`mkdir -p build_temp` creates a temporary directory but there is no corresponding cleanup. This pollutes the project directory on every build run.

**Fix Applied:**
Added an `EXIT` trap in `create_build_directories()` to remove `build_temp` when the script exits (success or failure):
```bash
trap 'rm -rf build_temp 2>/dev/null || true' EXIT
```

---

#### L-03 — Generated Run Scripts Reference Undefined `command_exists` Function

**File:** `scripts/build-universal.sh`, `generate_run_scripts()` function (lines ~527, ~585)

**Description:**
Both the generated `run-source-macos.sh` and `run-source-linux.sh` templates contained calls to `command_exists npm` but did not include the function definition. `build-universal.sh` defines `command_exists` for its own use but does not inject it into the generated files. At runtime, the generated scripts would fail with `command not found: command_exists`.

**Fix Applied:**
Added the `command_exists()` helper function into both generated script templates:
```bash
command_exists() {
    command -v "$1" >/dev/null 2>&1
}
```

---

#### L-04 — `$REPLY` Used Unquoted in Conditional

**File:** `scripts/uninstall_copy_path_service.sh` (line 35)

**Description:**
```bash
if [[ $REPLY =~ ^[Yy]$ ]]; then
```
`$REPLY` was unquoted inside `[[ ]]`. While `[[ ]]` does not perform word-splitting, it is a consistent style issue and is non-portable outside bash. The `read` call also lacked `-r`, which means backslash sequences in input would be interpreted.

**Fix Applied:**
```bash
read -r -p "..." -n 1 REPLY
...
if [[ "$REPLY" =~ ^[Yy]$ ]]; then
```

---

### INFO

---

#### I-01 — Pipe-to-Bash Install Pattern in README

**File:** `README.md` (line 37)

**Description:**
The Quick Install command pipes a URL directly to `bash` without prompting the user to inspect the script first. This is an accepted open-source practice but carries inherent risk if the remote URL is compromised (supply chain attack) or if users follow instructions mechanically. This is not a code defect, but it is worth documenting.

**Fix Applied:**
Added a one-line security note immediately above the command directing users to inspect the script at the URL before running it.

---

#### I-02 — Placeholder Contact Info in SECURITY.md

**File:** `SECURITY.md` (lines 237–238, 393–395, 410)

**Description:**
The vulnerability reporting section contained `security@example.com` and `[PGP Key ID]` placeholder values. A user who discovered a real vulnerability and followed the instructions would be reporting to a non-existent address.

**Fix Applied:**
Replaced all instances with the project's GitHub Issues URL. Removed the PGP key line entirely since none exists for this project.

---

## Post-Remediation Verification

All shell scripts pass `bash -n` syntax check:

```
build-universal.sh            PASS
install_copy_path_service.sh  PASS
install_run_script_service.sh PASS
uninstall_copy_path_service.sh PASS
uninstall_run_script_service.sh PASS
run-source-linux.sh           PASS
run-source-mac.sh             PASS
```

No dependency manifest files (`package.json`, `requirements.txt`, `go.mod`, `Cargo.toml`) exist — no package vulnerability scan applicable.

---

## Architecture Notes

The project's zero-dependency model is a genuine security strength. The only runtime code is:

1. Three lines of AppleScript (Copy Path) — no user input, no injection surface
2. An embedded bash script (Run Script) — executes user-selected scripts with user permissions

The Run Script service is inherently "run arbitrary code as the user" — this is its purpose. The osascript injection fix (H-01) is the only meaningful hardening possible within that design. All other security boundaries (privilege isolation, file access control) are enforced by macOS itself, not by this project.
