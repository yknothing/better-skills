# System Architecture, Cross-Session Recurrence & Anti-Rot Lens

Use this lens when reflection covers recurring failures across multiple sessions, multi-host or multi-service operations, cross-repository drift, or governance documents that failed to stop a known failure class.

## 1. Cross-Session Recurrence Mining

Single-session retrospectives often mistake a recurring architectural flaw for an isolated local bug. Before framing a systemic conclusion within the reflection evidence budget:

1. Search **read-only historical records within authorized scope**: prior retrospectives, incident logs, bug notes, decision records, lessons registers, and available prior session artifacts.
2. Classify each material failure as:
   - `isolated_case` — observed once with no corroborated structural twin; stays bounded case learning unless a Validated mechanism receipt exists.
   - `recurring_class` — two or more independent occurrences across sessions, hosts, or repositories sharing the same underlying mechanism (even if surface symptoms look unrelated).
3. Record the exact search scope. Absence of prior records in a bounded search is not proof that the failure never happened before.

## 2. Four System-Design Diagnostic Axes

Inspect beyond the immediate error line across four structural axes:

| Axis | Core Question | Typical Failure Mode |
|---|---|---|
| **Single Ownership (No Split-Brain)** | How many processes, UIs, schedulers, or directory lifecycles can write or claim this port, config, or runtime path? | A GUI and a background daemon overwrite the same config or contend for the same port; a production runtime lives inside an auto-GC worktree or temp directory. |
| **Cross-Layer Assumptions** | What unverified assumption did this change make about an adjacent layer (physical/underlay network, overlay mesh, egress proxy/DNS, OS runtime, application)? | Enabling a downstream setting without verifying upstream topology; assuming system proxy covers native CLI/SDK subprocesses; tuning timeouts only for ideal local latency. |
| **Fault-Domain Isolation** | Does monitoring, alerting, or recovery share a single point of failure with the component it watches? | Alerts depend on the monitored host's own proxy or gateway, so outages silence their own notifications. |
| **Prior Governance Failure** | If a rule or lesson already existed for this class of issue, why did it fail to prevent recurrence? | Undiscovered skill or doc (routing/context budget gap), stale prose without freshness TTL, oversized unreadable ledger, or proxy-signal verification instead of end-to-end probes. |

## 3. Proxy-Signal vs. End-to-End Verification Audit

During `REPLAY` and `CHALLENGE`, test whether prior verification checked the real invariant or merely a comforting proxy:

- Interface address assigned != end-to-end packet forwarding works.
- Config file compiled != surviving cold start, reload, and concurrent scheduler ticks.
- Local health check green != external user path or degraded-network path works.
- Skill or rule exists on disk != agent discovery surface loads it in live sessions.

## 4. Anti-Rot Mechanism Ladder (`L0 -> L3`)

Prose records alone decay quickly as systems evolve. For every `Confirmed` or `Supported` recurring learning, assign the **minimum prevention level** required to keep the lesson from rotting:

| Level | Mechanism | When it is sufficient | Decay resistance |
|---|---|---|---|
| **L0 — Prose Record** | Incident report, ADR, or case note | One-off historical context; explicitly label as *non-preventive alone*. | Low (decays as docs grow) |
| **L1 — Probe + Freshness TTL** | Read-only drift check paired with `verified_at` and `ttl_days` that fails closed when stale | Detecting runtime or contract drift across hosts, configs, or discovery surfaces. | Medium |
| **L2 — Deterministic Gate** | Pre-commit hook, CI check, schema validator, or runtime guard | Blocking forbidden topologies, dual owners, line-budget bloat, or sensitive leaks before activation. | High |
| **L3 — Architectural Elimination** | Structural refactor that removes the failure mode physically | Eliminating split-brain control planes, decoupling identity from temp paths, isolating out-of-band alerting. | Highest |

## 5. Boundary Preservation

Selecting `L1`, `L2`, or `L3` inside Reflect Loop **never authorizes immediate execution**. Record the recommended prevention level, target owner boundary, and end-to-end verification criterion in the structured handoff, and keep executable changes in a separate authorized execution phase.
