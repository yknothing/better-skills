---
name: goal-contract-before-loop
chinese_name: 目标契约先行
category: execution-control
sources:
  - LoopOS
description: Freeze an observable Goal contract (criteria, invariants, authority, budgets, terminal states) before compiling or running any iterative agent loop.
also_named_as: []
status: active
---

# 目标契约先行 · Goal Contract Before Loop

> **Category**: 06. 执行控制模式
> **Sources**: LoopOS
> **Status**: active

## What this pattern is

Before an agent enters an iterative or autonomous loop, it must freeze a concrete **Goal Contract** defining: the observable target outcome, included and excluded scope, fresh-evidence acceptance criteria, non-negotiable invariants, explicit authority boundaries (read, write, approval-required, forbidden), resource budgets, and named terminal states. Only after the contract is pinned may the agent decide whether a feedback loop is justified at all (a loop is justified only when fresh observations can change the next action; otherwise use a one-shot workflow).

The builder may never rewrite the Goal Contract mid-run merely to make checks pass or simplify execution.

## Why it works

Unbounded retry loops fail in predictable ways: vague "done" definitions ("until it looks good") invite premature self-declaration of success, while moving goalposts allow an agent to weaken tests or narrow scope until green. Pinning an immutable completion contract up front turns autonomous iteration from open-ended trial-and-error into a bounded, auditable state machine.

## When to use it

- Long-running, multi-cycle, or overnight autonomous tasks where the operator cannot supervise every step.
- High-stakes engineering work where "done" is easily disputed or where silent partial success is costly.
- Iterative optimization or migration workflows that require explicit stop budgets and no-progress limits.

Skip it for trivial single-shot edits or fixed deterministic checklists where fresh observation cannot alter the next step.

## Used by

- `bs-goal-loop` — Phase 1 freezes the Goal Contract behind `<HARD-GATE id="goal-contract-frozen">` before Phase 2 evaluates whether a loop is warranted.

## Examples

```markdown
## Goal Contract (Frozen before Cycle 1)
- Outcome: Zero duplicate webhook deliveries under retry storm (100 concurrent retries).
- Scope IN: `src/webhooks/dispatcher.ts`, `tests/webhooks/retry.test.ts`
- Scope OUT: Billing schema, external Stripe configuration
- Fresh evidence: `npm test -- tests/webhooks/retry.test.ts` exits 0 on current HEAD.
- Invariants: Existing synchronous delivery latency p95 stays <= 50ms.
- Authority: Read repo; Write local worktree; Approval-required: push/PR/deploy; Forbidden: prod DB.
- Budget: Max 5 cycles, stop at STALLED after 2 consecutive no-progress cycles.
- Terminal states: SUCCEEDED | NO_OP | BLOCKED | APPROVAL_REQUIRED | STALLED | EXHAUSTED | FAILED | CANCELLED.
```

## Related patterns

- [`precise-terminal-states`](../01-behavior-constraint/precise-terminal-states.md) — binds every exit path of the Goal Contract to an explicit non-ambiguous state
- [`hard-rules-first`](../01-behavior-constraint/hard-rules-first.md) — enforces authority and non-regression invariants before execution begins
- [`independent-verification-pass`](../03-quality-assurance/independent-verification-pass.md) — ensures acceptance evaluates the frozen contract rather than the builder's self-report
