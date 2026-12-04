# Contract Templates (CLI-Free)

Use these lightweight Markdown/YAML templates directly in chat or commit them under a repo's tracking directory (e.g., `docs/plans/` or `.agents/runs/`) without needing any external CLI.

## 1. Goal Contract (Phase 1)

```yaml
goal_id: "<kebab-case-id>"
revision: "v1" # bump only via explicit operator-approved FORK
outcome: "<observable end state, no subjective adjectives>"
scope:
  in:
    - "<file, module, or subsystem>"
  out:
    - "<explicitly excluded area>"
success_criteria:
  - id: "C1"
    statement: "<measurable condition>"
    fresh_evidence_command: "<exact command or verifiable check>"
invariants:
  - id: "I1"
    statement: "<must never regress>"
    check: "<exact command or assertion>"
authority:
  read: ["<repo files, logs, docs>"]
  write: ["<local worktree / specific paths>"]
  approval_required: ["git push", "PR creation", "merge", "deploy", "external message", "destructive delete"]
  forbidden: ["<production secrets, unrelated repos, out-of-scope data>"]
budget:
  max_cycles: 5
  no_progress_limit: 2 # consecutive cycles without measurable criterion gain -> STALLED
  time_or_cost_cap: "<user-supplied or unspecified>"
required_assurance: "L2" # L0 | L1 | L2 | L3 | L4
terminal_states:
  - SUCCEEDED
  - NO_OP
  - BLOCKED
  - APPROVAL_REQUIRED
  - STALLED
  - EXHAUSTED
  - FAILED
  - CANCELLED
```

## 2. Bounded Loop Specification (Phase 2)

```yaml
loop_id: "<kebab-case-id>"
goal_ref: "<goal_id>@<revision>"
justified_because: "<how fresh observation changes the next action>"
workspace_isolation: "<git worktree path or isolated directory>"
working_signals:
  - "<diagnostic metric or focused check used to choose next edit>"
acceptance_gates:
  - "<separate full check / invariant suite required for SUCCEEDED>"
allowed_actions:
  - "<bounded reversible edit or check>"
stop_rules:
  - "All acceptance_gates pass on current HEAD -> candidate SUCCEEDED (enter Phase 4/5)"
  - "Fresh observation proves criteria already met -> NO_OP"
  - "no_progress_cycles >= no_progress_limit -> STALLED"
  - "cycles_used >= max_cycles -> EXHAUSTED"
  - "Next step hits approval_required -> APPROVAL_REQUIRED"
  - "External blocker or violated unrecoverable invariant -> BLOCKED / FAILED"
```

## 3. Cycle Run Ledger (Phase 3 — Append-Only)

```markdown
## Run Ledger: <run-id>
- Goal: `<goal_id>@<revision>`
- Parent Run (if recovery): `NONE` | `<parent-run-id> (mode: RESUME | FORK)`
- Base Commit / Revision: `<git sha>`
- Budget Remaining: `cycles=5/5`

| Cycle | Fresh Observation | Bounded Action | Authority Check | Fresh Check Output | Progress? | Effects (incl. rolled back) |
|------:|-------------------|----------------|-----------------|--------------------|-----------|-----------------------------|
| 1 | ... | ... | write (allowed) | ... | yes/no | ... |

- **Terminal State**: `SUCCEEDED | NO_OP | BLOCKED | APPROVAL_REQUIRED | STALLED | EXHAUSTED | FAILED | CANCELLED`
- **Completed At**: `<ISO-8601 timestamp>` (no mutations or entries appended after this line)
```

## 4. Acceptance Verdict (Phase 5)

```markdown
## Acceptance Verdict
- **Target Identity**: `<repo>@<commit-sha>` (immutable)
- **Goal Reference**: `<goal_id>@<revision>`
- **Verdict**: `ACCEPTED | ACCEPTED_WITH_LIMITATIONS | INCOMPLETE | REJECTED`
- **Assurance Level**: `L0 | L1 | L2 | L3 | L4` — <provenance justification; lowest level proved>
- **Gates**:
  1. Identity: PASS | FAIL
  2. Fresh Evidence & False-Completion Probes: PASS | FAIL
  3. Deterministic Checks & Invariants: PASS | FAIL (veto on FAIL)
  4. Adversarial Review Findings: PASS | FAIL
  5. Provenance Honesty: PASS | FAIL
  6. Approval & Impact Compliance: PASS | FAIL
- **Limitations / Required Follow-Up**: <explicit gaps or human sign-off required before push/merge/deploy>
```
