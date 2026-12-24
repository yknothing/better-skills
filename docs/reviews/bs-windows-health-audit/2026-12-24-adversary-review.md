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

I retested three high-severity issues involving false clean verdicts and one medium-severity timeout issue. One low-severity presentation issue remains. The reader now rejects all seven original contradictory reports. I checked the collector changes statically because Windows PowerShell 5.1 was unavailable.

## Evidence Reviewed

Full manifest receipt `e144d8488d5a3e66e2cff070a59c98a6f42fc3370362e8dd84bf65ea3656aef2` was received and independently verified.

- I recalculated all eleven digests and the manifest receipt with Python `hashlib.sha256`, compared the working files with `git show` at the recorded revision and checked the embedded skill body. The description has 249 characters.
- I read `skills/bs-windows-health-audit/SKILL.md`, both references `finding-severity-rubric.md` and `remediation-playbooks.md`, and both scripts `remote-win-audit.sh` and `win-health-audit.ps1`. I traced the read-only default, privilege restrictions, transport cleanup, grading and separate approval requirement through all three Windows cases in `evaluation/datasets/batch-1-test-prompts.json` and checked the registry entry in `skills.json`.
- I read `tools/peer-review.js`, `tools/test-peer-review-scope.js`, `evaluation/harness/runner.js` and `evaluation/harness/test-runner-scope.js`. Both `node tools/test-peer-review-scope.js` and `node evaluation/harness/test-runner-scope.js` passed. `bash tools/validate.sh skills/bs-windows-health-audit/` passed 16 checks. `node evaluation/harness/runner.js --skill bs-windows-health-audit` reported `EVAL_SCHEMA_ONLY` and behavior `NOT_RUN`.
- I also read `tools/test-windows-report.py` and `tools/test-windows-probes.ps1`. Bash syntax validation passed. All 17 tests passed with `python3 -IB tools/test-windows-report.py`. I exercised the actual embedded reader with additional offline fixtures using `Reports.read_report()`. No SSH, live host, PowerShell fixture execution, remediation or timing measurement was performed.

## Findings

### F1: Nonzero events and failed requests could pass as healthy [HIGH] [RESOLVED]

**Location**: Phase 2 evidence gate and remote-win-audit.sh, check_evidence.
**Exploit scenario**: Submit zero findings with a positive storage, WHEA, SCM, PnP or update failure count. Alternatively report a skipped request without the matching marker or direct HTTP code 000 without a warning. All seven originally yielded a saved healthy report.
**Root cause**: The reader checked summary arithmetic without tying these observations to required findings and skip markers.
**Suggested fix**: Keep the new count and probe checks. All seven cases now exit unsuccessfully without a saved report. I also confirmed rejection of a boolean, negative and floating-point PnP count, an unreported proxied code 000, and unreported recent watchdog and minidump counts. The positive PnP case with a matching P0 passed.

### F2: Missing dump and proxy measurements could look like clean zeros [HIGH] [RESOLVED]

**Location**: Phase 2 evidence gate, GPU and network domains in win-health-audit.ps1, and the remote reader.
**Exploit scenario**: An elevated user cannot enumerate one dump folder, a process starts after the CPU sample, or the TCP table cannot be queried.
**Root cause**: The collector counted suppressed failures as empty arrays and supplied a default CPU percentage.
**Suggested fix**: Retain the new explicit error handling and null values. I exercised both unreadable folders independently with the matching skip marker. In both cases the reader rejected zeros and accepted the appropriate nulls as partial evidence. Static assertions confirmed the null defaults, explicit error handling and missing sample marker in the collector.

### F3: Stream waits could exceed the probe budget [MEDIUM] [RESOLVED]

**Location**: Hard rule on external probe limits and Invoke-BoundedCommand in win-health-audit.ps1.
**Exploit scenario**: A probe exits just within budget while an output stream remains open. Two separate two-second waits could extend the deadline and return empty output as success.
**Root cause**: Process and stream waits had independent budgets.
**Suggested fix**: Retain the shared stopwatch. I asserted that timing starts before process launch, both waits subtract elapsed time, and both streams must finish within the remaining budget before the success branch. The former fixed waits are absent. Verify wall-clock behavior separately on Windows.

### F4: An estimated boot time could support zero recent dumps [HIGH] [RESOLVED]

**Location**: Phase 2 evidence gate and remote-win-audit.sh, validate and check_evidence.
**Exploit scenario**: Set boot_time_exact to false on an otherwise healthy elevated fixture and keep both recent dump counts at zero. This still passed at revision 3892fc7.
**Root cause**: The previous reader checked the skip marker when present but did not require it for an estimated boot time.
**Suggested fix**: Keep the new cross-checks. I retested all 16 combinations of boot precision, the WMI_OS_QUERY_FAILED P1, the unknown-boot marker and null versus zero recent counts on a readable elevated fixture. Only two coherent combinations produced files. The estimated boot case required the warning, the marker and both nulls.

### F5: A proxy endpoint error is absent from the compact summary [LOW] [OPEN]

**Location**: Phase 2 evidence gate and remote-win-audit.sh, Markdown output.
**Exploit scenario**: Set the direct HTTP result to 200 and the proxy response to 503. The reader retains both responses in JSON and prints a healthy host verdict without the unexpected status in compact output.
**Root cause**: The connectivity probe received an HTTP response. The revised instructions require a separate operator note for every non-204 proxy response, but the compact output lists findings and skips only.
**Suggested fix**: Echo the unexpected HTTP status in the compact output as context. Preserve the distinction between an endpoint error and a timeout.

## Verdict

**Verdict**: APPROVED

The observed contradictions now fail closed and the instructions explicitly limit connectivity claims. An operator should inspect the saved JSON for endpoint status. This review covers offline report behavior and static collector checks. Live Windows behavior, runtime deadlines, transport cleanup and human approval remain unverified.
