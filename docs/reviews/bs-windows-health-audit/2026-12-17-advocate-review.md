# Gate 2 Advocate Review — `bs-windows-health-audit`

- **Date:** 2026-12-17
- **Reviewer:** Fresh-context subagent (`research`, L2)
- **Verdict:** `PASS_WITH_NOTES` (all notes resolved prior to commit)

## Strengths

- **Operational realism**: Captures genuine Windows 10/11 failure modes—hybrid-GPU WDDM major-version mismatch (`PCI\` physical adapters), post-boot-scoped `WATCHDOG`/`Minidump` dumps, true dynamic CPU frequency (`PercentProcessorPerformance`) + Win11 Modern Overlay Power Mode (`ActiveOverlayAcPowerScheme`), live blackhole system proxy probing (`curl.exe --ssl-no-revoke -x`), `WHEA-Logger` & storage I/O errors, WinNAT excluded TCP port conflicts, Event Log health, and deduplicated crash-loop detection.
- **Strict read-only default**: `scripts/win-health-audit.ps1` performs zero system mutations (`mode: "read-only"`), isolates all 9 domains in `try/catch` with `Stopwatch` timings, and enforces hard timeouts via `.NET [System.Diagnostics.Process]` and `-OperationTimeoutSec 5`.
- **Safe SSH transport**: `scripts/remote-win-audit.sh` uploads the auditor to the SSH user's private `AppData\Local\Temp` via `scp`, runs it via `-EncodedCommand` wrapper + `-File`, validates JSON, enforces `chmod 600` on `--out-json`, and unconditionally deletes the remote script via `trap cleanup EXIT`.
- **Honest provenance & false-green prevention**: Explicitly distinguishes `ok`, `partial`, `error`, `skipped_nonadmin`, `skipped_session0`, `skipped_gpu_wake`, `timeout`, and `unavailable` rather than reporting unexecuted checks as clean zeros.
- **Pattern alignment & progressive disclosure**: Concise `standard`-tier `SKILL.md` with `<HARD-GATE id="audit-evidence-complete">` and `<HARD-GATE id="operator-approval-before-mutation">`, 6/6 verified patterns, and grading/remediation separated into `references/`.

## Notes Addressed Before Commit

1. Aligned `summary.verdict` with `references/finding-severity-rubric.md` so any `domain_errors > 0` emits `P1` `DOMAIN_PROBE_ERROR` and blocks `HEALTHY`.
2. Treated `nvidia-smi` timeouts symmetrically with `vulkaninfo` timeouts (`P0` `NVIDIA_SMI_HUNG`), plus `P1` findings on direct NCSI, Tailscale, and CIM timeouts.
3. Switched remote temp directory from shared `C:\Temp` to per-user private `AppData\Local\Temp` with cryptographic run IDs and OpenSSH 9+ SFTP compatibility.
4. Centralized `Redact-Text` inside `Add-Finding` and across all probe/stderr/path outputs.
5. Added SSH keepalives (`ServerAliveInterval=10`, `ServerAliveCountMax=3`) and removed unused `-IncludeSession1Display` switch.
6. Added null guards on `$ae.Message` and documented `HKCU` user hive scope in `provenance` and the rubric.
