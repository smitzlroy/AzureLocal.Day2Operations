# AzureLocal.Day2Operations

<p align="center">
  <strong>Day-2 operations for Azure Local and AKS Arc, in one PowerShell module.</strong><br/>
  <em>Safe maintenance &bull; rolling fleet updates &bull; certificate rotation &bull; storage health &bull; patch orchestration</em>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/status-M0%20%7C%20scaffolding-orange" alt="Status: M0 | scaffolding">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/smitzlroy/AzureLocal.Day2Operations" alt="License"></a>
  <img src="https://img.shields.io/badge/PowerShell-5.1%20%7C%207.x-blue" alt="PowerShell 5.1 / 7.x">
</p>

> **Status (April 2026):** Milestone 0 — repository scaffolding only. No working cmdlets yet.
> Active development. Spec is the source of truth — read [`docs/SPEC.md`](docs/SPEC.md) before any code change.

---

## Why this exists

The Day-0 deployment story for Azure Local and AKS Arc is well-tooled (Environment Checker, the portal wizard, [`AksArc.DeploymentReadiness`](https://www.powershellgallery.com/packages/AksArc.DeploymentReadiness)). **Day-2 is a wasteland.** Customers running Azure Local plus AKS Arc workloads have no first-party PowerShell story for:

- Safe node drain → reboot → rejoin with health gates between nodes
- Rolling AKS Arc cluster upgrades across a fleet
- Combined certificate rotation (ARB, custom location, AKS API server, Key Vault)
- Storage Spaces Direct repair workflows with progress + ETA
- Pre-patch readiness checks (CAU + AKS Arc node availability + workload distribution)

This module is opinionated about doing those workflows safely, in the right order, with clear rollback if a step fails.

## Scope

In scope: **Azure Local host operations AND AKS Arc workload-cluster operations** — treated as one stack because in reality they are. A patch on the host affects pods on it; a cert rotation on ARB affects every AKS Arc cluster on the box.

Out of scope: greenfield deployment (use `AksArc.DeploymentReadiness` and `azd`), application-level concerns inside customer pods, and anything Microsoft is actively shipping in first-party tooling (CAU, Update Manager) — we wrap those, we don't replace them.

See [`docs/SPEC.md`](docs/SPEC.md) for the formal in/out-of-scope list.

## Documentation

| Document | Purpose |
|---|---|
| [`docs/SPEC.md`](docs/SPEC.md) | What the module does and explicitly does not do. Source of truth. |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | How it is built. Diagrams, module layout, key patterns. |
| [`docs/ROADMAP.md`](docs/ROADMAP.md) | Milestones M1..Mn with demoable outcomes per milestone. |
| [`docs/ADR/`](docs/ADR/) | Architecture Decision Records. One file per non-obvious decision. |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | How to develop, test, and propose changes. |

## Install (when M1 ships)

```powershell
Install-Module AzureLocal.Day2Operations -Scope CurrentUser
```

Until M1 ships, install from source:

```powershell
git clone https://github.com/smitzlroy/AzureLocal.Day2Operations.git
Import-Module .\AzureLocal.Day2Operations\src\AzureLocal.Day2Operations.psd1
```

## Validation environment

Primary lab: **Azure Local cluster `London`** (2-node, westeurope, sub `fbaf508b-cb61-4383-9cda-a42bfa0c7bc9`). All integration tests run there. CI runs unit tests only — see [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md#testing-strategy).

## License

[MIT](LICENSE).
