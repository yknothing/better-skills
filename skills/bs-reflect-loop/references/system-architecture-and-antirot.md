# System Architecture, Cross-Session Recurrence & Anti-Rot Lens

Use this lens when reflection covers recurring failures across multiple sessions, multi-host or multi-service operations, cross-repository drift, or governance documents that failed to stop a known failure class.

## 1. Cross-Session Recurrence Mining

Single-session retrospectives often mistake a recurring architectural flaw for an isolated local bug—and conversely, loose analogy can falsely merge unrelated bugs into a fake pattern. Before framing a systemic conclusion within the reflection evidence budget:

1. **Enforce read-scope, sensitivity, and budget limits:**
   - Inspect only read-only historical records inside the **current workspace** plus **explicitly caller-authorized** session, host, or repository sources (prior retrospectives, incident logs, bug notes, decision records, lessons registers).
   - Never sweep discoverable global session transcripts, personal memory, or adjacent repositories merely because they are readable on disk.
   - Apply the sensitivity classification and redaction rules in [deposition routing](./deposition-routing.md) (`Public` / `Internal` / `Restricted`) before synthesizing cross-session facts into a broader-audience workspace.
   - Every cross-session or cross-repository lookup consumes the global `Additional evidence checks` budget in `SKILL.md`. When exhausted, stop and set `evidence_blocked: true` if a material candidate remains unverified.
2. **Classify each material failure conservatively:**
   - `isolated_case` — observed once, or claimed historical twins lack inspectable evidence or fail shared-mechanism challenge. Stays bounded case learning unless a complete `Validated mechanism receipt` exists.
   - `recurring_class` — allowed **only** when at least two independent occurrences are **each** backed by inspectable evidence (`Supported` or `Confirmed`), share a concrete, falsifiable causal mechanism that survives `CHALLENGE` (explicitly testing the alternative hypothesis that distinct failure modes were grouped under a loose abstract umbrella), and retain applicability and disconfirmation boundaries.
3. **Fallback & scope disclosure:** If a claimed historical twin cannot be verified within authorized scope or fails `CHALLENGE`, downgrade to `isolated_case` and set `evidence_blocked: true` when material. Always record the exact search scope; absence in a bounded search is not proof of global absence.

## 2. Four System-Design Diagnostic Axes

Inspect beyond the immediate error line across four structural axes:

| Axis | Core Question | Typical Failure Mode |
|---|---|---|
| **Single Ownership (No Split-Brain)** | How many processes, UIs, schedulers, or directory lifecycles can write or claim this port, config, or runtime path? | A GUI and a background daemon overwrite the same config or contend for the same port; a production runtime lives inside an auto-GC worktree or temp directory. |
| **Cross-Layer Assumptions** | What unverified assumption did this change make about an adjacent layer (physical/underlay network, overlay mesh, egress proxy/DNS, OS runtime, application)? | Enabling a downstream setting without verifying upstream topology; assuming system proxy covers native CLI/SDK subprocesses; tuning timeouts only for ideal local latency. |
| **Fault-Domain Isolation** | Does monitoring, alerting, or recovery share a single point of failure with the component it watches? | Alerts depend on the monitored host's own proxy or gateway, so outages silence their own notifications. |
| **Prior Governance Failure** | If a rule or lesson already existed for this class of issue, why did it fail to prevent recurrence? | Undiscovered skill or doc (routing/context budget gap), stale prose without freshness TTL, oversized unreadable ledger, or proxy-signal verification instead of end-to-end probes. |

## 3. Proxy-Signal vs. End-to-End Verification Audit (Read-Only)

During `REPLAY` and `CHALLENGE`, **audit existing read-only verification artifacts** (logs, test outputs, CI runs, runbooks) to determine whether prior verification checked the real invariant or merely a comforting proxy:

- Interface address assigned != end-to-end packet forwarding works.
- Config file compiled != surviving cold start, reload, and concurrent scheduler ticks.
- Local health check green != external user path or degraded-network path works.
- Skill or rule exists on disk != agent discovery surface loads it in live sessions.

**Never run live cold starts, daemon reloads, packet-forwarding tests, fault-injection probes, or other side-effecting checks inside Reflect Loop.** If end-to-end verification evidence is missing from existing artifacts, mark the gap unverified (`evidence_blocked: true` when material) and route live probing to a separately authorized execution workflow.

## 4. Anti-Rot Mechanism Ladder (`L0 -> L3`)

Prose records alone decay quickly as systems evolve. Whenever this lens is loaded, assign an `Anti-rot level` to every durable learning unit (`Confirmed` or `Supported`):

- Use **L0** (explicitly labeled *non-preventive alone*) for any `isolated_case` learning that lacks a complete `Validated mechanism receipt`.
- Assign the **minimum prevention level** (`L1`, `L2`, or `L3`) only after the learning is promotion-ready (a corroborated `recurring_class` or a complete `Validated mechanism receipt`):

| Level | Mechanism | When it is sufficient | Decay resistance |
|---|---|---|---|
| **L0 — Prose Record** | Incident report, ADR, or case note | One-off historical context or unpromoted case learning; explicitly label as *non-preventive alone*. | Low (decays as docs grow) |
| **L1 — Probe + Freshness TTL** | Read-only drift check paired with `verified_at` and `ttl_days` that fails closed when stale | Detecting runtime or contract drift across hosts, configs, or discovery surfaces. | Medium |
| **L2 — Deterministic Gate** | Pre-commit hook, CI check, schema validator, or runtime guard | Blocking forbidden topologies, dual owners, line-budget bloat, or sensitive leaks before activation. | High |
| **L3 — Architectural Elimination** | Structural refactor that removes the failure mode physically | Eliminating split-brain control planes, decoupling identity from temp paths, isolating out-of-band alerting. | Highest |

## 5. Boundary Preservation

Selecting `L1`, `L2`, or `L3` inside Reflect Loop **never authorizes immediate execution or governance mutation**. Reflect Loop never mutates executable **or governance** surfaces—including code, scripts, probes, hooks, CI checks, configuration, Agent Skills, `AGENTS.md`, `CLAUDE.md`, constitution documents, or policy files—even during governance-rot audits or when `records_authorized: true` for a separate non-executable knowledge record.

Every `L1`–`L3` or governance recommendation must remain a structured proposal in the `SKILL.md` Handoff carrying the full independent receipt (`remediation_authorized`, `authorization_source`, `target_scope`, with `proposals_pending: true` when unauthorized), plus target owner boundary and end-to-end verification criterion, while keeping `records_status` strictly independent.
