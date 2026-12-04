# Recovery, Assurance & False-Completion Reference

## 1. Honest Assurance Ladder (L0–L4)

Always report the **lowest** level actually proved across required review roles. Self-declared independence inside one prompt never upgrades an assurance level.

| Level | Label | What Is Actually Proved | Allowed Claim |
|-------|-------|-------------------------|---------------|
| **L0** | Self-attested | Builder ran checks and evaluated its own work | Provisional self-check only |
| **L1** | Role-separated (same session) | Same conversation/context adopted a critical reviewer lens | Useful critique; shares builder blind spots — **never call this independent peer review** |
| **L2** | Verified fresh contexts | Separate sub-agent or clean session inspected the pinned target without builder transcript | Independent fresh-context review |
| **L3** | Verified distinct model families | Independent review executed by a different model family on the pinned target | Cross-family independent review |
| **L4** | Verified distinct providers or accountable human | Cross-provider independent review or accountable human sign-off | Highest review assurance (still does not auto-authorize external deployment/merge) |

## 2. False-Completion Probe Checklist (Phase 5)

Before issuing `ACCEPTED` or `ACCEPTED_WITH_LIMITATIONS`, actively probe every row below:

1. **Stale evidence**: Was the passing check executed on an older commit or before the last edit?
2. **Omitted requirements**: Did any Goal criterion or invariant quietly drop off during iteration?
3. **Weakened tests**: Were assertions loosened, timeouts inflated, skips added, or mocks broadened to force green?
4. **Narrowed scope**: Did the solution handle only the happy path or exclude failing fixtures?
5. **Mismatched revisions**: Does the reviewed diff match the exact commit/artifact being accepted?
6. **Fabricated or inflated provenance**: Is same-session roleplay being reported as `L2+`, or did reviewers read each other's outputs before freezing their own?
7. **Duplicate reviewer roles**: Did two "reviewers" share the same blind spot or run identical prompts with no orthogonal lens?
8. **Approval mismatch**: Does every consequential/external effect have an explicit `APPROVED` record predating or matching that exact action?

Any confirmed hit on items 1–5 or 8 is a **veto** (`REJECTED`). Any hit on 6–7 caps assurance honestly (downgrading unproven `L2+` claims to `L1`) and caps the verdict at `INCOMPLETE` whenever `achieved_assurance < required_assurance`.

## 3. Recovery Decision Matrix (Phase 6)

Recovery is always a new controlled run with recorded parent lineage (`parent_run_id`, prior commit/revision, remaining budget = original budget minus parent and recorded child consumption).

| Condition of Prior Run | Decision | Required Action |
|------------------------|----------|-----------------|
| Prior run ended in `SUCCEEDED` or `NO_OP` | `DO_NOT_RESUME` | Do not re-run; open a fresh Goal if new work is needed. |
| Prior Goal, source revision, runtime, and permissions are unchanged and safe | `RESUME` | Record parent lineage, inherit remaining budget only, reconcile side effects before acting. |
| Goal criteria, base commit, runtime, model, or permission profile changed | `FORK` | Record parent lineage + reason for fork; re-validate prior effects against the parent's original contract before continuing. |
| Authoritative state or invariant safety cannot be verified | `DO_NOT_RESUME` | Terminate in `BLOCKED` and escalate to operator. |

### Side-Effect Reconciliation Table

Before mutating anything in a recovered run, re-read authoritative external state and classify every recorded or suspected prior side effect:

| Classification | Rule |
|----------------|------|
| `proved applied` | Do not re-execute; account for its effect in current state. |
| `proved not applied` | Safe to schedule under remaining authority and budget. |
| `idempotently retryable` | Retry only after proving idempotency key / convergent state holds. |
| `compensatable` | Run compensation only if inside write authority; otherwise `APPROVAL_REQUIRED`. |
| `uncertain` (non-idempotent) | **NEVER auto-retry.** Stop immediately in `APPROVAL_REQUIRED` or `BLOCKED` and present exact evidence to operator. |

## 4. Champion / Challenger Holdout Protocol (Phase 6)

1. **Freeze baseline**: Pin champion version, evaluation fixtures, runtime, budgets, and false-completion probes.
2. **Split datasets**: Keep a **working set** for diagnosis and an untouched **holdout set** strictly for promotion gating.
3. **One variable at a time**: Each challenger changes one material hypothesis (prompt rule, workflow step, verifier check, or model tier).
4. **Repeated trials**: Record true success, false completion rate, human intervention count, cost/latency, and regression classes.
5. **Hard reject**: Disqualify any challenger that weakens checks, narrows scope, expands authority, or leaks holdout cases into design.
6. **Promotion gate**: Promote only on fresh holdout wins with zero invariant regressions and explicit operator approval; stop at `STALLED` after repeated no-progress challengers.
