# ADR-0002: The module covers Azure Local AND AKS Arc together

- **Status:** Accepted
- **Date:** 2026-04-20
- **Deciders:** smitzlroy

## Context

Azure Local and AKS Arc are sold and documented as separate products. The natural temptation is to ship `AzureLocal.Day2Operations` and `AksArc.Day2Operations` as separate modules, mirroring the marketing seams.

In practice the seams do not exist where customers feel pain. A safe node reboot must drain pods (AKS Arc), wait for S2D resync (Azure Local), and confirm Arc agent reconnects (Azure Local + Azure). A certificate rotation involves ARB (Azure Local), custom location (Arc), and the AKS Arc API server (AKS Arc). Splitting these forces the customer to install two modules and orchestrate them manually, which is precisely the work this module is supposed to remove.

## Decision

`AzureLocal.Day2Operations` covers the *whole stack on the box*: host operations, Arc agent operations, and AKS Arc workload-cluster operations, as a single coherent surface.

The module name uses `AzureLocal` because the box is the unit of operation. AKS Arc is one of the layers running on the box.

## Consequences

**Good:** customers install one module. Cmdlets reflect the real workflow. We can implement workflows that span layers (a maintenance window is one such workflow) cleanly.

**Bad:** the module surface is broader. Mitigated by adapter-pattern internals (see [ARCHITECTURE](../ARCHITECTURE.md#1-high-level-shape)) that keep host / Arc / AKS Arc concerns isolated inside.

**Neutral:** if a future scenario only needs AKS Arc (no host involvement) we can still cleanly expose just those cmdlets — the adapters were designed with that in mind. Splitting later is reversible.

## Alternatives considered

- **Two modules, one per product.** Rejected: forces customers to do the orchestration we are supposed to do for them.
- **One module, AKS Arc only.** Rejected: most Day-2 pain (patching, drain, reboot) is host-rooted.
- **One module, host only.** Rejected: ignores the workloads, which are the point.
