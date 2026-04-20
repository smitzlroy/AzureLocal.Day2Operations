# ADR-0005: Pester fixture and integration-test strategy

- **Status:** Accepted
- **Date:** 2026-04-20
- **Deciders:** smitzlroy

## Context

`AksArc.DeploymentReadiness` had 87 unit tests, none of which exercised the actual happy paths because the happy paths required a live Azure Local cluster. Real bugs were found by manual testing on the London cluster, not by CI. We want better.

## Decision

Two test tiers, separately taggable:

1. **Unit tests** (`tests/Unit/`)
   - Pure logic, no live calls.
   - Mock external commands (`az`, `azcmagent`, `kubectl`, `Get-Cluster`) using Pester `Mock`.
   - Realistic data comes from **captured JSON fixtures** in `tests/Fixtures/`. We capture once on a real cluster, anonymise, commit, then reuse forever.
   - Run on every PR on Linux GitHub-hosted runners (cheap, fast).
   - Pester tag: none (default set).

2. **Integration tests** (`tests/Integration/`)
   - Hit the real London cluster.
   - Require `AZUREL_LAB_SUBSCRIPTION` and friends to be set in the environment, else skip cleanly.
   - Pester tag: `Integration`.
   - Skipped by default. Run on a self-hosted runner attached to the lab on a nightly schedule (when we set that up — M3+).

`Invoke-Pester` defaults exclude `-Tag Integration`. Contributors can opt in locally with `Invoke-Pester -Tag Integration` once they have lab access.

### Capturing a new fixture

```powershell
# On the London cluster, with appropriate az login:
az resource show --ids <id> -o json > tests/Fixtures/Arc/connectedCluster-london.json
# Then run the anonymise script (M1) before committing.
```

## Consequences

**Good:** unit tests cover the parsing/logic surface that real bugs hide in. CI runs in seconds. Integration tests catch the real-world skew that fixtures miss.

**Bad:** fixtures drift. When Microsoft changes a JSON shape, captured fixtures get stale and unit tests pass while reality breaks. Mitigated by running integration tests at least nightly once we have a runner.

**Neutral:** anonymisation tooling is on us to build. Captured fixtures must never contain real subscription IDs, tenant IDs, principal IDs, or hostnames beyond the deliberately fake `lab-*` set.

## Alternatives considered

- **Mock everything by hand.** Rejected: the mocks become wrong representations of reality faster than fixtures do.
- **Skip unit tests, only integration tests.** Rejected: feedback loop too slow, costs money, blocks PRs from non-lab contributors.
- **Recorded HTTP cassettes (VCR-style).** Considered for ARM calls. Reasonable, but Pester has no clean equivalent. Stick with fixture JSON for now.
