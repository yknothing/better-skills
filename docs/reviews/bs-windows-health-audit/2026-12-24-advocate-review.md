# Advocate Review: bs-windows-health-audit

**Date**: 2026-12-24
**Reviewer Role**: Advocate
**Skill**: bs-windows-health-audit
**HUMAN_VERIFIED**: false
**Scope Contract Version**: 1
**Reviewed Revision**: 38b93de1d057df18f491e5cdecbcaabc603fb220
**Reviewed Skill SHA-256**: 84299eda649c646fd9f8ac800c36289514c5c215ed4a6b5fa9cf71219dafad67
**Reviewed Manifest SHA-256**: 641f4d346c0da2c3b33687921e2fb3d9eff453b9cef4ca7f30a7cffd1f4e40e1

## Executive Summary

The candidate separates inspection from operator-approved changes and records the conditions that limit coverage. Its local reader checks nine domains and reconciles finding counts with the reported verdict before creating a report. I support registration as a local source candidate. Windows runtime qualification remains open.

## Evidence Reviewed

Full manifest receipt `641f4d346c0da2c3b33687921e2fb3d9eff453b9cef4ca7f30a7cffd1f4e40e1` was received and independently verified.

- I matched all eleven files against their Git bytes and SHA-256 digests and recomputed the ordered manifest hash. The embedded skill matches `SKILL.md`. The registry identity and heading now agree with the canonical set and display name in `tools/test-cli.sh`.
- I traced the skip reasons in `scripts/win-health-audit.ps1` through the reader in `scripts/remote-win-audit.sh` and compared the reporting and approval steps with `references/finding-severity-rubric.md` and `references/remediation-playbooks.md`. The local PowerShell invocation now fits a single line. The wrapper reports unconfirmed cleanup after successful upload.
- `python3 -IB tools/test-windows-report.py` passed seven offline checks. They exercise the embedded report reader with synthetic data and inspect static probe boundaries. Malformed input, contradictory counts and existing output paths were rejected. A partial report preserved the skipped check and used mode 0600. The wrapper passed Bash syntax checking. The remote instructions and happy-path dataset now describe the short PowerShell invocation used after upload.
- At lines 1105–1116 the collector now records `proxy_listener:unavailable` and leaves `proxy_port_alive` null on a query error. Only an explicit false result produces `DEAD_SYSTEM_PROXY`. The independent proxy probe remains eligible when the listener state is unknown. The new regression checks source structure. I did not exercise Windows listener queries.
- The collector records the presence of proxy and PAC settings, filters unsupported endpoints and removes inherited proxy variables from curl child processes. The privacy test checks source structure. A real PowerShell run is still needed to evaluate the resulting output.
- `bash tools/validate.sh skills/bs-windows-health-audit/` passed all 16 checks, including six patterns from `skills.json` and four resources. I checked the three Windows cases in `evaluation/datasets/batch-1-test-prompts.json`. Running `node evaluation/harness/runner.js --skill bs-windows-health-audit` confirmed their structure with `EVAL_SCHEMA_ONLY` and behavior `NOT_RUN`.
- I inspected the scope checks in `tools/peer-review.js`. Both `node tools/test-peer-review-scope.js` and `node evaluation/harness/test-runner-scope.js` passed.

## Dimension Scores

| Dimension | Score | Key Strength | Key Concern |
|---|---:|---|---|
| Clarity of trigger description | 9/10 | Named symptoms and supported hosts | Many domains share a single entry |
| Hard rules / safety gates | 8/10 | Approval precedes remediation | Redaction is best effort |
| Workflow correctness | 8/10 | Provenance precedes interpretation | HTTP replies alone cannot prove service health |
| Pattern application | 9/10 | Six patterns with concrete steps | Timeouts apply to individual probes |
| Test prompt coverage | 8/10 | Includes limited privileges and pressure to skip checks | No live agent trials in this review |
| Bundled resources | 8/10 | Report reader validates domain and severity totals | Synthetic inputs cannot establish collector accuracy |
| Maintainability | 8/10 | Schema and offline reader tests can run locally | Reader and collector share a domain list |
| Production readiness | 6/10 | Source bundle and registry are consistent | Windows, SSH and recovery paths remain unverified |

## Strongest Aspect

The reader requires skipped checks to accompany a partial result. An operator viewing a display diagnosis can see that the session prevented an interactive check even if the aggregate finding count is zero. Keeping these details visible gives the operator a reason to postpone configuration changes until the missing evidence is available.

## One Improvement

Distinguish receiving an HTTP reply from getting the expected endpoint result. The proxy probe accepts an HTTP status in the 100–599 range when curl exits successfully. A login redirect or upstream error can therefore count as a reply. Add offline cases for a redirect and an unexpected server response before relying on this signal to assess endpoint health.

## Verdict

**Verdict**: PASS

The listener-state correction resolves the source-level classification issue. This judgment covers source registration and offline evidence only. I did not run PowerShell, SSH, a system audit or remediation. Before distribution, obtain human sign-off and verify Windows serialization, probe behavior, sensitive-data handling, transport cleanup and recovery on an authorized test host. The local registry cannot establish managed installation or use.
