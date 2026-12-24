# Gate 2 Adversary Review — `bs-windows-health-audit`

- **Date:** 2026-12-17
- **Reviewer:** Fresh-context subagent (`research`, L2)
- **Verdict:** `PASS_WITH_FIXES` (all 6 P0 findings, 10 P1 findings, and key P2/P3 findings fixed and live-verified prior to commit)

## Findings & Resolution

| ID | Severity | Finding | Resolution |
|----|----------|---------|------------|
| P0-1 | P0 | Remote command injection & SSH option injection in `remote-win-audit.sh` (`--lookback-hours`, `--host -oProxyCommand=...`) | Added strict integer range validation, SSH target allowlist rejecting leading `-` and shell metacharacters, `--` separators in `ssh`/`scp`, `$# -ge 2` arg checks, and UTF-16LE `-EncodedCommand` wrapper. |
| P0-2 | P0 | Hardcoded `C:\Temp` broke non-admin accounts, OpenSSH 9+ SFTP `scp`, and risked shared-dir TOCTOU | Moved remote temp upload to per-user private `AppData/Local/Temp/<run-id>.ps1` with `secrets.token_hex(6)` run ID and `UPLOADED=1` cleanup guard; verified live on Windows OpenSSH. |
| P0-3 | P0 | Non-admin & PS 7+ false greens (`WATCHDOG`/`Minidump` ACLs, `Get-PhysicalDisk`, `root\wmi`, `Get-ComputerRestorePoint`) | Added `Invoke-CimSafe`, gated admin-only probes on `$isAdmin` and cmdlet availability, emitted explicit `skipped_nonadmin`/`unavailable` markers, and propagated `skipped` arrays + `partial` domain status. |
| P0-4 | P0 | `summary.verdict` could return `HEALTHY` when domains threw errors with 0 findings | `Invoke-Domain` now emits `P1` `DOMAIN_PROBE_ERROR` on exceptions and `summary.verdict` checks `domain_errors > 0`. |
| P0-5 | P0 | `Add-Finding` and `http_probes` bypassed `Redact-Text`, leaking internal proxy IPs/stderr | Centralized `Redact-Text` inside `Add-Finding` (`summary` + `evidence`) and applied it to `http_probes`, `w32time_server`, `error_devices`, and exceptions. |
| P0-6 | P0 | Playbook 5 used invalid WinINET `ProxyOverride` `..` range syntax | Replaced with valid semicolon-delimited prefixes and documented PAC/proxy-rule guidance for CIDR ranges like `100.64.0.0/10`. |
| P1-1..10 | P1 | Unflagged probe timeouts (`nvidia-smi`/NCSI/`tailscale`/CIM), `.NET #1026`+`#1000` crash double-counting, `$os` null dereference, multi-scheme/WinHTTP/PAC/WinNAT/DNS proxy gaps, `CM_PROB_DISABLED` P0 false positive, redaction coverage (`tskey-*`, query tokens, IPv6, user/host), unused `-IncludeSession1Display`, SSH keepalive/`mktemp`/`0600`/JSON decode hardening, `tailscale.health` `[null]` & pipe drain bounds, SMART `ReadErrorsUncorrected` & `>=70C` NVMe temp alerts | Fixed all 10 P1 findings in `win-health-audit.ps1`, `remote-win-audit.sh`, and `finding-severity-rubric.md`; verified on live Windows 11 host (zero CLIXML noise via `$ProgressPreference='SilentlyContinue'`, `PERM=600`, clean remote cleanup). |
| P2-1..8 | P2 | `PCI\` physical GPU filter, EDID cross-check on DCI 4K, Event Log health, failing Scheduled Tasks (with unsigned hex benign-code filtering), BitLocker suspended alert, PS 5.1 null/char guards, `Checkpoint-Computer` PS 7+/24h caveat, explicit refusal clause in `SKILL.md` | Applied all P2 hardening updates across scripts, `SKILL.md`, and `references/`. |

## Public Privacy & Registration Verification

- **Public Leak Guard**: `0` blocking findings, `0` warnings across all skill, review, and metadata files.
- **Gates 1, 3, 4**: Re-verified after all fixes (`validate.sh`, `pattern-alignment.js --strict`, `check-patterns.sh`, `evaluation/harness/runner.js`).
