# Roadmap — AzureLocal.Day2Operations

> **Rule:** a milestone is not done until its **demoable outcome** can be reproduced live on the London cluster.
> **No** milestone is "implementation done" until its tests pass and its docs are updated.

## M0 — scaffolding (current)

- [x] Repo created
- [x] SPEC, ARCHITECTURE, ROADMAP drafts
- [x] Initial ADRs
- [x] CI pipeline (Pester + PSScriptAnalyzer + CodeQL on PRs)
- [x] Empty module manifest publishable to local PSGallery
- **Demoable outcome:** `Import-Module .\src\AzureLocal.Day2Operations.psd1` succeeds and CI is green.

## M1 — single-node safe maintenance

The smallest useful thing.

- `Invoke-AzureLocalNodeMaintenance -ClusterName X -NodeName Y [-WhatIf]`
- Pre-checks: cluster healthy, S2D not resyncing, target node not the only ARB host
- Drain: `Suspend-ClusterNode -Drain`, AKS Arc `kubectl drain` with PDB awareness
- Reboot
- Post-checks: node returns Up, Arc agent reconnects, S2D resync acceptable, AKS Arc nodes Ready
- Resume: `Resume-ClusterNode`, `kubectl uncordon`
- Returns a structured report object with timing per phase
- **Demoable outcome:** safely patch and reboot one London node with workloads running, no pod restarts beyond what PDBs allow, full report.

## M2 — whole-cluster orchestration

- `Invoke-AzureLocalClusterMaintenance -ClusterName X` — runs M1 across all nodes one at a time
- Adds `Get-AzureLocalUpgradeReadiness` (a single yes/no/wait answer)
- Adds `Get-AzureLocalStackHealth` (one combined health view)
- Adds CAU integration (we wrap, we don't reimplement)
- **Demoable outcome:** patch every node in the London cluster end-to-end with one cmdlet, abort cleanly if any phase fails.

## M3 — fleet operations

- `Invoke-AzureLocalFleetMaintenance -ClusterName @('London','Paris','Frankfurt') -MaxConcurrent 2`
- Consolidated reporting across N clusters
- Per-cluster failure does not block others (configurable)
- **Demoable outcome:** patch 2+ clusters concurrently with a single command and one report.

## M4 — certificate operations

- `Get-AzureLocalCertificateInventory`
- `Update-AzureLocalArbCertificate`
- `Update-AzureLocalAksArcApiServerCertificate`
- **Demoable outcome:** rotate every cert in the stack on London with one cmdlet.

## M5 — public 1.0

- All v1.0 success criteria from [SPEC §5](SPEC.md#5-success-criteria-for-v10) met
- PSGallery publish
- README + docs polished for external readers
- **Demoable outcome:** an external user installs from PSGallery and successfully patches their own cluster following only the README.

## Explicitly NOT in this roadmap

- Workload-level operations (M5+ at earliest, possibly never)
- Anything Microsoft is shipping in first-party tooling that we cannot improve on by wrapping
- A web UI
- Cross-cloud — see [SPEC §4](SPEC.md#4-out-of-scope-explicit)
