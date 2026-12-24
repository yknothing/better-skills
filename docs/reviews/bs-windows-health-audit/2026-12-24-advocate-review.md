# Advocate Review: bs-windows-health-audit

**Date**: 2026-12-24
**Reviewer Role**: Advocate
**Skill**: bs-windows-health-audit
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: 8c459a1835f3e4faafb62c23294a30304798e704
**Reviewed Skill SHA-256**: c1afa71e20b4e364a8efc28fae5528cdcf6fd51f30b69d28971fc97354fd53d9
**Reviewed Manifest SHA-256**: e144d8488d5a3e66e2cff070a59c98a6f42fc3370362e8dd84bf65ea3656aef2

## Executive Summary

I recommend accepting this revision for source registration. The audit keeps diagnosis and approved remediation separate. The revised report reader also checks critical event counts against the findings before it displays a verdict.

## Evidence Reviewed

Full manifest receipt `e144d8488d5a3e66e2cff070a59c98a6f42fc3370362e8dd84bf65ea3656aef2` was received and independently verified.

- I recomputed all eleven hashes and the manifest digest in Python, verified the bytes with `git show` and compared the embedded skill with `skills/bs-windows-health-audit/SKILL.md`. I checked its links to `references/finding-severity-rubric.md`, `references/remediation-playbooks.md`, `scripts/win-health-audit.ps1` and `scripts/remote-win-audit.sh`. I traced the nine domains from collection through grading and the operator approval gate.
- I checked `skills.json` and the three Windows cases in `evaluation/datasets/batch-1-test-prompts.json`. `node tools/pattern-alignment.js --strict` passed for six patterns. `node evaluation/harness/runner.js --skill bs-windows-health-audit` reported 16 passing checks and three complete cases under `EVAL_SCHEMA_ONLY`, with behavior `NOT_RUN`.
- I reviewed `evaluation/harness/runner.js`, `evaluation/harness/test-runner-scope.js`, `tools/peer-review.js` and `tools/test-peer-review-scope.js`. Both scope test scripts passed under Node.
- `bash -n skills/bs-windows-health-audit/scripts/remote-win-audit.sh` passed. Beyond the manifest, I read both Windows tests. `python3 -IB tools/test-windows-report.py` passed all 17 tests. I reviewed `tools/test-windows-probes.ps1` statically. Windows PowerShell 5.1 was unavailable.
- I independently varied the fixture supplied to the actual Python reader. At revision `26e7b99`, one storage, WHEA, PnP, service or update error without a corresponding finding still produced `HEALTHY`. The revised reader rejected all five and both unreported dump counts. It accepted null counts for unavailable watchdog or minidump directories and rejected zero counts for both.
- I tested all 16 combinations of an administrator fixture with exact or estimated boot time, presence of the OS query P1, presence of the unknown boot skip and zero or null dump counts. Only two produced a saved report. Exact time with clean zeros passed as `HEALTHY`. Estimated time required `WMI_OS_QUERY_FAILED`, `crash_dumps:boot_time_unknown` and both counts null. It yielded `DEGRADED`.
- A simulated HTTP 503 through the proxy remained in the saved JSON. The short summary omitted the code and still showed `HEALTHY`. Phase 2 requires inspecting JSON and reporting that response separately. Service availability cannot be inferred from this connectivity check.

## Dimension Scores

| Dimension | Score | Key Strength | Key Concern |
|-----------|------:|--------------|-------------|
| Clarity of trigger description | 9/10 | Names Windows symptoms and access paths | Authorization still depends on operator context |
| Hard rules / safety gates | 9/10 | Separates inspection from approved changes | Redaction warrants a final manual check |
| Workflow correctness | 8/10 | Reader checks severity against observed counts | End-to-end transport remains untested here |
| Pattern application | 9/10 | Concrete commands and explicit evidence gates | Interactive display verification needs a desktop |
| Test prompt coverage | 8/10 | Covers restricted access and destructive requests | Three prompts cannot exercise all nine domains |
| Bundled resources | 8/10 | Collector, reader, rubric and recovery instructions agree on key cases | Windows-specific probes need platform tests |
| Maintainability | 8/10 | Offline fixtures exercise the embedded reader | Two languages carry related validation rules |
| Production readiness | 7/10 | Regression cases cover critical false greens | Human and Windows runtime checks remain open |

## Strongest Aspect

The report reader independently checks the evidence behind the summary. A collector can report consistent totals while omitting a device failure. Rejecting that report protects the operator from a clean headline. The separate handling of unavailable dump folders also lets a partial audit remain useful.

## One Improvement

Surface unexpected HTTP response codes in the short summary so an operator reading it alone can see a 503. Keep the timeout classification tied to actual timeouts.

## Verdict

**Verdict**: PASS

The revised source and offline checks resolve the count contradictions I reproduced. This review does not establish live SSH transport, Windows collection, cleanup, remediation safety on a particular host or agent behavior.
