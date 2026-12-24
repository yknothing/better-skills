# Gate 2 — Peer Review Prompt: Adversary

You are the **adversary reviewer** for the `bs-windows-health-audit` skill. Your job is to break it: find ways the skill produces wrong output, fails on edge cases, contradicts itself, has bypassable safety gates, or makes the agent worse off than no skill at all. Be ruthless.

## How to use this prompt

1. Read the SKILL.md content below in full.
2. Produce a markdown review and save it to:
   `docs/reviews/bs-windows-health-audit/2026-12-24-adversary-review.md`
3. Use the **required structure** below — the validator (`tools/peer-review.js check`) will reject reviews missing required sections.

## Deep composite review scope

Do not review only the embedded SKILL.md. Read every file in this manifest plus the actual command outputs you cite. The manifest binds the requested scope; it does not claim the files are correct.

**Scope Contract Version**: 1
**Reviewed Revision to record**: 8c459a1835f3e4faafb62c23294a30304798e704
**Reviewed Skill SHA-256 to record**: c1afa71e20b4e364a8efc28fae5528cdcf6fd51f30b69d28971fc97354fd53d9
**Reviewed Manifest SHA-256 to record**: e144d8488d5a3e66e2cff070a59c98a6f42fc3370362e8dd84bf65ea3656aef2

- `evaluation/datasets/batch-1-test-prompts.json` — `508aac9ba2b9ae61fa0cb482de14de63015ed6bd61b794b03cf685a8626e2020`
- `evaluation/harness/runner.js` — `ee6e871ad26230c4073ba72151f1d6f5862c7c05074ba756bfe9b5e4e509f8f8`
- `evaluation/harness/test-runner-scope.js` — `eaa773a660417049759c7e8831444a2ec5e6f73174487662018d6c2f556e879c`
- `skills.json` — `eb4a14e5d56045240ba858396d7d08dfe2712f25929c196b15dacdfd6b590791`
- `skills/bs-windows-health-audit/SKILL.md` — `c1afa71e20b4e364a8efc28fae5528cdcf6fd51f30b69d28971fc97354fd53d9`
- `skills/bs-windows-health-audit/references/finding-severity-rubric.md` — `48d85277215fe5b6b6b27f1c9831c7e5c0be492b4d76dfc8119d87098cac34b8`
- `skills/bs-windows-health-audit/references/remediation-playbooks.md` — `19ac3a716f36b333fc442bd1d5c5f1f8e15c9191c3c1e7d0a407245949f8f13a`
- `skills/bs-windows-health-audit/scripts/remote-win-audit.sh` — `cc5060df396d70c3ab4112cc9ffd922641db9f8cd237d84866d5491983bef5f0`
- `skills/bs-windows-health-audit/scripts/win-health-audit.ps1` — `1c9a0c130e065581953443aebad609d46bea26046f736f0ba51a964cf5698a58`
- `tools/peer-review.js` — `702587f408de2ff13cd994288e2b9a5da3ee2833ee9076c8ea1642670676307d`
- `tools/test-peer-review-scope.js` — `4dc00dffb1d46b4feafc43a9c3819dbfe8c134921afd3795bcfe5ba3709eb3d8`

## Required structure

```markdown
# Adversary Review: bs-windows-health-audit

**Date**: 2026-12-24
**Reviewer Role**: Adversary
**Skill**: bs-windows-health-audit
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: 8c459a1835f3e4faafb62c23294a30304798e704
**Reviewed Skill SHA-256**: c1afa71e20b4e364a8efc28fae5528cdcf6fd51f30b69d28971fc97354fd53d9
**Reviewed Manifest SHA-256**: e144d8488d5a3e66e2cff070a59c98a6f42fc3370362e8dd84bf65ea3656aef2

## Summary

(2-4 sentences: how many issues, of what severity, and the worst-case impact.)

## Evidence Reviewed

Full manifest receipt `e144d8488d5a3e66e2cff070a59c98a6f42fc3370362e8dd84bf65ea3656aef2` was received and independently verified.

(Then list the files and commands actually examined or rerun.)

Do not use raw HTML blocks anywhere in the review.

## Findings

### F1: <short title> [CRITICAL] [OPEN]

**Location**: <section / line range in SKILL.md>
**Exploit scenario**: <how a user could trigger the failure>
**Root cause**: <what in the skill design enables it>
**Suggested fix**: <concrete change>

### F2: <short title> [HIGH] [OPEN]

(...repeat the structure for each finding...)

(Every finding heading must end with exactly one severity tag [CRITICAL|HIGH|MEDIUM|LOW] and one status tag [OPEN|RESOLVED]. Use [OPEN] by default. Use [RESOLVED] only after retesting a previously reported issue. Any [OPEN] CRITICAL, HIGH, or MEDIUM finding forbids APPROVED. At least one finding must be present; if you genuinely find none, add one [LOW] [RESOLVED] finding that states the reviewed attack surface and why no issue survived.)

## Verdict

**Verdict**: <one of: REQUIRES_CHANGES / NEEDS_IMPROVEMENT / APPROVED>

(One paragraph rationale.)
```

## SKILL content under review

```markdown
---
name: bs-windows-health-audit
# tier: standard
description: Use when inspecting, auditing, or troubleshooting a local or remote Windows 10/11 PC or laptop for slow boot, GPU/display faults, external monitor no-signal, loud fans/high CPU, crash loops, driver/PnP errors, or proxy/TLS/VPN/LAN network anomalies.
---

# Windows Health & Network Audit

Run deterministic, read-only, locale-independent health and network inspections on Windows 10/11 hosts before changing drivers, services, power plans, display topology, or proxy configs. Report missing evidence before interpreting counts. Remote runs upload a temporary script and attempt cleanup on exit. Configuration changes require separate approval.

***

## Bundled resources

Load supporting files only when their phase or condition is active:

- [scripts/win-health-audit.ps1](./scripts/win-health-audit.ps1) — read-only, locale-independent Windows PowerShell 5.1 JSON auditor covering 9 system/network domains with hard per-probe timeouts and best-effort redaction (Phase 1–2).
- [scripts/remote-win-audit.sh](./scripts/remote-win-audit.sh) — Bash SSH runner using `scp` + `a short PowerShell wrapper` + `trap` cleanup to avoid Windows `cmd.exe` 8191-char and GBK stdin corruption (Phase 2).
- [references/finding-severity-rubric.md](./references/finding-severity-rubric.md) — deterministic `P0`/`P1`/`P2`/`OK` grading rules and false-green prevention matrix (Phase 3).
- [references/remediation-playbooks.md](./references/remediation-playbooks.md) — pre-flight-gated remediation playbooks for GPU/WDDM, external displays, fan/power tuning, boot blockers, and dead/blackhole proxies (Phase 4, only after operator approval).

***

## HARD RULES — read before any process step

Violating any rule below is a failure of the skill. No exceptions.

- **Read-only by default.** Never modify registry keys, services, drivers, power schemes, firewall profiles, or display configs during an audit pass. Separate diagnosis from remediation with an explicit approval gate.
- **Never trust localized CLI scraping.** On non-English Windows, parsing text from `powercfg`, `netsh`, `w32tm`, or `manage-bde` silently breaks. Use CIM, Registry GUIDs, and typed PowerShell cmdlets (`Get-CimInstance`, `Get-BitLockerVolume`, `Get-NetConnectionProfile`, `Get-MpComputerStatus`) as implemented in `scripts/win-health-audit.ps1`.
- **Bound every external probe.** GPU tools (`vulkaninfo`, `nvidia-smi`), network probes (`curl`), and VPN CLIs can hang indefinitely on wedged drivers or blackhole proxies. Enforce hard timeouts (`<= 8s`) and `-OperationTimeoutSec 5` on CIM queries; treat timeouts as active findings, never silent skips.
- **Never emit false greens.** Always inspect `is_admin` and `session_id` provenance. Report `skipped_nonadmin`, `skipped_session0`, or `skipped_gpu_wake` explicitly — never present an unexecuted check as `0` errors.
- **Transport scripts safely over SSH.** Never pipe long or non-ASCII scripts through Windows `cmd.exe` (`-EncodedCommand` for full scripts hits the 8191-char limit; stdin pipes corrupt UTF-8 on GBK locales). Upload via `scp` into the SSH user's private `AppData\Local\Temp` directory and invoke the uploaded file with a short wrapper, attempt cleanup on exit and report any failure.
- **Redact secrets before output.** Never print proxy passwords, subscription URLs, Tailscale auth URLs/tokens, or private credentials in reports, logs, or commits. Report only the presence of proxy and PAC settings. Curl probes isolate proxy variables in the child process. Skip network checks unless direct and configured routes are both permitted. Pass `--redact` (SSH runner) or `-Redact` (local PowerShell) when sharing reports externally.
- **Pre-flight before any mutation or reboot.** Before applying any fix from [references/remediation-playbooks.md](./references/remediation-playbooks.md), verify BitLocker status, create a rollback backup, confirm remote SSH survival (`sshd` Automatic), and refuse requests to skip Phase 2 or run destructive remote actions (remote DDU, simultaneous dual-GPU removal, or remote BIOS/SecureBoot/BitLocker changes) without physical recovery access.

## Anti-Patterns — named so you recognize them

- **"Single-command SSH one-liner"** — Cramming multi-line PowerShell into quoted SSH `-Command` strings, triggering GBK mojibake, truncated stdout, or silent failures.
- **"False-green Session 0 check"** — Calling `QueryDisplayConfig` or `DisplaySwitch` directly from SSH Session 0, getting `ACCESS_DENIED` or empty output, and concluding displays are fine.
- **"Base-clock blindness"** — Reading `Win32_Processor.CurrentClockSpeed` (which reports static base clock) and missing a CPU stuck in constant turbo boost (`% Processor Performance > 110%`) under a "Best Performance" Win11 overlay.
- **"Proxy port is open, so proxy works"** — Checking only `Test-NetConnection 127.0.0.1:PORT` and missing a live blackhole proxy that accepts TCP connections yet times out 100% of HTTPS requests, or a proxy core (`verge-mihomo`) burning 70% CPU in a `tcp-concurrent` CDN socket storm while still returning HTTP 204.
- **"Reboot and pray"** — Triggering a remote reboot without checking BitLocker protection, `sshd` StartType, pending driver locks, or unsaved interactive desktop windows.
- **"Fixing everything at once"** — Upgrading iGPU, dGPU, chipset, and proxy in one unverified batch so regressions cannot be attributed or rolled back.

## Pattern Notes

- **hard-rules-first**: Safety, read-only default, locale independence, timeout bounds, and redaction rules precede every workflow step.
- **anti-pattern-pre-naming**: Real Windows remote-audit failure modes (Session 0 false greens, GBK piping, blackhole proxies, base-clock blindness) are named up front.
- **precise-commands**: Deterministic runner commands (`remote-win-audit.sh`, `win-health-audit.ps1`) replace vague "check the logs" instructions.
- **verification-rules**: Every finding maps to deterministic `P0`/`P1`/`P2` thresholds and explicit post-fix re-verification gates.
- **progressive-disclosure**: Severity rubrics and remediation playbooks stay in `references/` until grading or approved remediation begins.
- **self-review-checklist**: Final checklist blocks incomplete or unsafe handoffs before reporting to the operator.

***

## Workflow Overview

```text
Phase 1: SCOPE & ACCESS  ──▶  Phase 2: READ-ONLY AUDIT  ──▶  Phase 3: GRADE & REPORT
                                                                      │
                                                    (operator approval gate)
                                                                      ▼
                                               Phase 4: GATED REMEDIATION & RE-AUDIT
```

***

## Phase 1: SCOPE & ACCESS — Verify Target Reachability

Confirm target connection path (local PowerShell vs direct LAN SSH vs SSH ProxyJump `-J`) and constraints (battery-powered laptop → pass `--skip-gpu-wake`; external sharing → pass `--redact`).

If SSH fails with `banner exchange` timeout while TCP port 22 connects and ICMP/SMB fail, report the connection failure. Check power state and connectivity before attributing it to a driver.

## Phase 2: READ-ONLY AUDIT — Run Bundled Auditor

Execute the bundled read-only script across all 9 domains (`os_boot_servicing`, `hardware_storage_bus`, `memory_cpu_thermals_power`, `services_startup_stability`, `drivers_pnp`, `gpu_display_multimedia`, `security_updates`, `network_proxy_tls`, `remote_access`):

Run from the directory containing this loaded `SKILL.md`. Use its own scripts, even when another copy is installed. The SSH runner invokes Windows PowerShell 5.1. PowerShell 7 compatibility requires separate validation.

- **Remote host (from macOS/Linux via SSH):**
  ```bash
  bash ./scripts/remote-win-audit.sh \
    --host "$SSH_HOST" --redact --skip-net --skip-gpu-wake \
    --out-json "$(mktemp -d)/win-audit.json"
  ```
  Set `SSH_HOST` to the approved alias. Remove `--skip-net` only if both direct and proxy checks are permitted. Keep `--skip-gpu-wake` on battery. Website failures alone do not establish a proxy timeout. Use `--jump` for an approved bastion.

- **Local Windows host (PowerShell):**
  ```powershell
  powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\scripts\win-health-audit.ps1 -Redact -SkipNetworkProbes -SkipGpuWake
  ```

<HARD-GATE id="audit-evidence-complete">
Do not diagnose root causes or propose fixes until the JSON audit completes (or any unreachable/timed-out domain is explicitly recorded with its exact failure reason). Inspect `provenance.is_admin`, `provenance.session_id`, and every domain's `status` before interpreting zero counts. Report which storage providers were checked. HTTP probes measure connectivity only. Report unexpected HTTP statuses separately, including any non-204 proxy response. A 503 cannot establish service health or a proxy timeout. A null count or incomplete EDID is unknown. Only flag unsupported DCI 4K when complete active display evidence excludes that exact mode.
</HARD-GATE>

## Phase 3: GRADE & REPORT — Classify Findings Honestly

Load [references/finding-severity-rubric.md](./references/finding-severity-rubric.md) and produce a concise operator report:

1. **Verdict & Provenance**: Host verdict (`CRITICAL` / `DEGRADED` / `HEALTHY_WITH_NOTES` / `HEALTHY`), OS build, uptime, privilege level, and any `skipped_*` checks.
2. **Prioritized Findings (`P0` → `P1` → `P2`)**: Group related symptoms into root-cause chains (e.g., dead/blackhole system proxy → Schannel `0x80092013` + Windows Update `#20` + VPN disconnect; WDDM 3.1/3.2 mismatch → `vulkaninfo` hang + `WATCHDOG` dumps).
3. **Phased Remediation Proposal**: Order fixes from safest/reversible (power plan, proxy, crashing services, Fast Startup) to deeper driver/display changes, stating rollback path and reboot requirement up front.

<HARD-GATE id="operator-approval-before-mutation">
Stop after Phase 3 and obtain explicit operator approval before modifying any system state, disabling services, changing network profiles, installing drivers, or triggering a reboot.
</HARD-GATE>

## Phase 4: GATED REMEDIATION & RE-AUDIT (Only After Approval)

Load [references/remediation-playbooks.md](./references/remediation-playbooks.md) and execute approved fixes in isolated, reversible tiers:

1. Run the **Pre-Flight Safety Gate** (backup directory, BitLocker check, `sshd` AutoStart check).
2. Apply one tier at a time (e.g., Hygiene & Proxy → Display CCD → Power/Fan → Driver tier).
3. Re-run `scripts/remote-win-audit.sh` (or `win-health-audit.ps1`) after each tier and after any reboot to prove:
   - Target `P0`/`P1` findings cleared on fresh evidence;
   - Zero newly introduced `ErrorDeviceCount`, `PROCESS_CRASH_LOOP`, `WATCHDOG` dumps, or broken network/SSH paths;
   - For GPU/display fixes, verify stability **after interactive desktop logon**, not only at Session 0 boot.

***

## Self-Review Checklist

Before delivering any audit or post-fix report, verify every box:

- [ ] Default run performed zero mutations (`mode: "read-only"`) and cleaned up remote temporary scripts.
- [ ] Every external probe (`vulkaninfo`, `nvidia-smi`, `curl`, `tailscale`, CIM) ran with a hard timeout; timeouts were reported as findings, not hidden.
- [ ] Non-admin (`skipped_nonadmin`), Session 0 (`skipped_session0`), or battery (`skipped_gpu_wake`) omissions were disclosed explicitly instead of reported as clean zeros.
- [ ] No proxy credentials, subscription URLs, auth tokens, or personal secrets appear in command output, saved artifacts, or final prose.
- [ ] If remediation ran, backups were verified first and fresh post-fix audit evidence proved both resolution and zero regressions.

```
