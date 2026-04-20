# ADR-0001: We record architecture decisions in numbered ADR files

- **Status:** Accepted
- **Date:** 2026-04-20
- **Deciders:** smitzlroy

## Context

`AksArc.DeploymentReadiness` accumulated several non-obvious decisions (per-RP api-version map, MSI principalId resolution, `cmd /d /s /c` outer-quoting, `ProcessStartInfo` for stderr separation) with no record of *why*. Six months from now, future-us will not remember. Without records, decisions get re-litigated or quietly reversed.

## Decision

Every non-obvious technical decision in this repository gets an ADR.

ADRs live in `docs/ADR/`, are numbered sequentially starting at `0001`, and follow this template:

```markdown
# ADR-NNNN: short imperative title

- **Status:** Proposed | Accepted | Superseded by ADR-MMMM | Deprecated
- **Date:** YYYY-MM-DD
- **Deciders:** github-handles

## Context
What forces are at play. What problem are we trying to solve. Why is this not obvious.

## Decision
The chosen approach, stated as a complete sentence in the active voice.

## Consequences
Good: ...
Bad: ...
Neutral but worth knowing: ...

## Alternatives considered
- Option A — rejected because ...
- Option B — rejected because ...
```

Format adapted from Michael Nygard's original ADR template.

## Consequences

**Good:** future contributors (including future-us) can answer "why was X done this way" without archaeology.

**Bad:** small ongoing writing tax. Mitigated by keeping ADRs short — one screen is fine.

**Neutral:** ADRs are write-mostly. They get read on three occasions: when proposing a contradictory change, when onboarding a new contributor, when something breaks in a way the ADR predicted.

## Alternatives considered

- **No ADRs, rely on commit messages.** Rejected: commit messages are not discoverable when the question is "why is the *current* state like this".
- **A wiki.** Rejected: lives outside the repo, drifts, requires separate auth.
- **Comments in code.** Rejected: cannot capture rejected alternatives or discussion.
