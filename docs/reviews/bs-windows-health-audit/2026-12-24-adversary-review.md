# Adversary Review: bs-windows-health-audit

**Date**: 2026-12-24
**Reviewer Role**: Adversary
**Skill**: bs-windows-health-audit
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: 38b93de1d057df18f491e5cdecbcaabc603fb220
**Reviewed Skill SHA-256**: 84299eda649c646fd9f8ac800c36289514c5c215ed4a6b5fa9cf71219dafad67
**Reviewed Manifest SHA-256**: 641f4d346c0da2c3b33687921e2fb3d9eff453b9cef4ca7f30a7cffd1f4e40e1

## Summary

I verified fixes to four high-severity issues and two medium-severity issues within the offline review scope. The last change stops an unavailable listener query from being treated as positive evidence of a dead proxy. A live Windows check remains outstanding.

## Evidence Reviewed

Full manifest receipt `641f4d346c0da2c3b33687921e2fb3d9eff453b9cef4ca7f30a7cffd1f4e40e1` was received and independently verified.

- I compared all eleven files to their Git blobs with `git show` and independently recomputed each SHA-256 digest and the complete receipt in Python. Both JSON files parsed. The four JavaScript files passed `node --check`.
- I checked `skills/bs-windows-health-audit/SKILL.md` against the bundled `references/finding-severity-rubric.md`, `references/remediation-playbooks.md`, `scripts/remote-win-audit.sh` and `scripts/win-health-audit.ps1`. The wrapper passed `bash -n`.
- `skills.json` and `evaluation/datasets/batch-1-test-prompts.json` register the skill and three prompts. `node evaluation/harness/runner.js --skill bs-windows-health-audit` reported 16 passing Gate 1 checks and three complete prompts. The scope in `evaluation/harness/runner.js` and `evaluation/harness/test-runner-scope.js` is EVAL_SCHEMA_ONLY. Behavior is NOT_RUN.
- `tools/peer-review.js` and `tools/test-peer-review-scope.js` supply the review contract. I also ran `python3 -IB tools/test-windows-report.py` as supplemental evidence outside the manifest. Seven offline tests passed. The suite runs the embedded Python reader and inspects PowerShell source.
- No host audit, PowerShell collector, SSH, network probe or remediation was run. Windows behavior, prompt adherence and recovery remain unverified.

## Findings

### F1: Missing evidence produced a clean summary [HIGH] [RESOLVED]

**Location**: SKILL.md Phase 2 and remote-win-audit.sh validate function.
**Exploit scenario**: A report with an empty domain map previously produced a clean result.
**Root cause**: The reader accepted the presence of two keys and supplied zero counts.
**Suggested fix**: Require all nine domains, provenance, status and skip consistency, and matching severity counts and verdict. I confirmed the offline tests reject empty, duplicate and contradictory inputs and retain an explicitly partial result.

### F2: Failure output and report writes were unsafe [HIGH] [RESOLVED]

**Location**: SKILL.md Phase 2 and remote-win-audit.sh JSON reader and output block.
**Exploit scenario**: Malformed output disclosed a private marker. A pre-existing file or symlink could be overwritten.
**Root cause**: Raw diagnostics reached stderr and report creation allowed truncation.
**Suggested fix**: Suppress raw diagnostics and use exclusive creation with private permissions. Offline tests verified the marker stayed hidden, existing destinations stayed intact and the new file mode was 0600.

### F3: Failed PnP and event queries could look clean [HIGH] [RESOLVED]

**Location**: SKILL.md hard rules and win-health-audit.ps1 Get-AuditEvents, Invoke-Domain and drivers_pnp.
**Exploit scenario**: A denied query yielded the same empty list as an executed probe with no matching records.
**Root cause**: Query failures were suppressed before counting results.
**Suggested fix**: Propagate failed queries to the domain error handler and distinguish an empty event selection. Static checks and source review confirmed the stop policy for PnP and explicit NoMatchingEventsFound handling. I did not exercise Windows permissions.

### F4: The battery flag and timeout ceiling did not cover all advertised tools [MEDIUM] [RESOLVED]

**Location**: SKILL.md hard rules and win-health-audit.ps1 GPU probes and timeout parameter.
**Exploit scenario**: A battery audit could launch Vulkan enumeration despite the skip flag. A caller could request a 120-second probe.
**Root cause**: Only one GPU tool honored the flag and both argument validators exceeded the documented maximum.
**Suggested fix**: Guard Vulkan and NVIDIA enumeration and cap the configurable probe timeout at eight seconds. I verified both guards and the argument limits statically. Actual hardware wake state and total runtime remain unmeasured.

### F5: Proxy and PAC values could expose private data [HIGH] [RESOLVED]

**Location**: SKILL.md line 33 and win-health-audit.ps1 lines 136–142, 1066–1102, 1125–1130 and 1179–1192.
**Exploit scenario**: A PAC URL with a private path or authenticated endpoint could appear in a report or process argument. Inherited settings could also change the route being measured.
**Root cause**: Redacting a few recognized patterns left other components untouched. The runner previously accepted a raw configured URL.
**Suggested fix**: Retain only configuration presence, restrict endpoints, skip unsupported inputs and isolate curl configuration. I checked the restricted host and port expression, the skip reason, removal of child proxy variables, and both curl option lists. The offline privacy contract passed. The report remains private and requires manual inspection before sharing.

### F6: Failed listener queries can raise a critical proxy finding [MEDIUM] [RESOLVED]

**Location**: SKILL.md Phase 2, win-health-audit.ps1 lines 1105–1118 and 1185–1186.
**Exploit scenario**: On a restricted account, a nonterminating error during listener enumeration can return no objects. This previously set proxyAlive to false, emitted DEAD_SYSTEM_PROXY and skipped the proxied request that might contradict it.
**Root cause**: The previous collector suppressed enumeration errors and cast the result to a Boolean before establishing whether the query succeeded.
**Suggested fix**: Distinguish successful empty enumeration from a failed query. On failure, retain unknown status, record a skipped check and allow a separately permitted bounded probe. I traced all three outcomes in source and reran the static listener regression. A matching port yields true. A successful enumeration with no match yields false and can trigger DEAD_SYSTEM_PROXY. A failed query preserves null, records proxy_listener:unavailable and leaves a bounded request eligible when permitted. The regression inspects the source and does not exercise a Windows network stack.

## Verdict

**Verdict**: APPROVED

The local candidate meets the reviewed offline contract. Human sign-off and live Windows checks of permissions, probe timeouts, redaction and transport cleanup remain pending. This review grants no permission to run a host audit or apply a remediation.
