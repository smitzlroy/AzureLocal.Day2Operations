# Specification — AzureLocal.Day2Operations

> **Status:** v0.1 draft. This document is the source of truth. Code that diverges from this spec is a bug — fix the code or update the spec, never both at once silently.
> **Last updated:** 2026-04-20

## 1. Problem statement

Azure Local customers running production AKS Arc workloads have rich tooling for **deploying** the platform and very little for **operating** it after Day 0. The gaps that hurt most, in order:

1. **Patching is dangerous and manual.** A node reboot during a Cluster-Aware Update (CAU) cycle can drain AKS Arc pods to nodes that are themselves about to reboot, repeatedly, until the cluster is degraded. CAU has no awareness of AKS Arc. Customers either skip patching or accept downtime.
2. **No combined health view.** Cluster health, S2D health, ARB health, custom-location state, and AKS Arc cluster state live in five different `Get-*` cmdlets and three Azure Portal blades.
3. **Certificate rotation is a stitch-up.** ARB certs, custom-location, AKS API-server, and (when used) Key Vault TLS each have their own rotation procedure. No tool that does the whole stack atomically.
4. **Fleet operations don't exist.** Customers running 5–20 Azure Local sites manage them as 5–20 individual operations.

This module addresses gaps 1, 2, 3, and 4 in that priority order.

## 2. Personas

| Persona | Goals | Pain |
|---|---|---|
| **Platform operator** (primary) | Patch and maintain Azure Local + AKS Arc safely on a recurring schedule | One bad reboot can take down workloads; current process is a 12-step runbook in Confluence |
| **Incident responder** (secondary) | Diagnose a misbehaving cluster fast | Health signals scattered across host, ARB, AKS, Azure |
| **Fleet manager** (tertiary) | Apply the same change across N clusters with consistent reporting | Today this is 20 RDP windows |

App developers / pod owners are explicitly **not** a persona for this module.

## 3. In scope

### 3.1 Maintenance workflows
- `Invoke-AzureLocalNodeMaintenance` — safe drain → reboot → rejoin of a single node, with health gates between each step. Aware of S2D resync, AKS Arc PDBs, and Arc agent reconnection.
- `Invoke-AzureLocalClusterMaintenance` — orchestrate `Invoke-AzureLocalNodeMaintenance` across all nodes in a cluster, one at a time, abort-on-failure.
- `Invoke-AzureLocalFleetMaintenance` — orchestrate `Invoke-AzureLocalClusterMaintenance` across N clusters in parallel with concurrency caps.

### 3.2 Health
- `Get-AzureLocalStackHealth` — single object combining cluster, S2D, ARB, custom-location, AKS Arc cluster status. One call, one report.
- `Get-AzureLocalUpgradeReadiness` — does this cluster look safe to begin a maintenance window right now? Returns Ready / Wait-for-X / Blocked plus reasons.

### 3.3 Certificate operations
- `Get-AzureLocalCertificateInventory` — every relevant cert (ARB, CL, AKS Arc API server, KV TLS, Arc agent), with expiry, issuer, subject.
- `Update-AzureLocalArbCertificate`, `Update-AzureLocalAksArcApiServerCertificate` (M2+).

### 3.4 Patching
- `Invoke-AzureLocalPatchCycle` — wraps Cluster-Aware Updating with AKS Arc awareness and per-node validation. M2.

## 4. Out of scope (explicit)

These are NOT goals. If a feature request hits any of these, the answer is "no" or "different module".

- **Greenfield deployment.** Use `AksArc.DeploymentReadiness` + `azd` + the portal wizard.
- **Application-level operations** inside customer pods. We deal with the platform, not the workloads on it.
- **Backup / restore of customer data.** That's a Velero / ASR / vendor problem.
- **Cost optimisation, security baseline scanning, FinOps.** Different modules, possibly future.
- **Replacing Microsoft first-party tooling.** We *wrap* CAU, Update Manager, Send-DiagnosticData. We never reimplement them.
- **Cross-cloud parity.** This is Azure Local + AKS Arc only.
- **Windows or Linux container image management.** That's CI/CD, not operations.

## 5. Success criteria for v1.0

- A platform operator can patch a 4-node Azure Local cluster running AKS Arc workloads in <2 hours **with zero workload downtime** using one cmdlet, and get a structured report afterwards.
- A fleet manager can run the same operation across 10 clusters concurrently with one cmdlet and one consolidated report.
- Mean time to identify "is this cluster safe to touch right now?" goes from minutes (multiple portal blades) to seconds (one cmdlet).
- All cmdlets work on PowerShell 5.1 (the default on Azure Local nodes) and PowerShell 7.x.

## 6. Non-functional requirements

- **Idempotent.** Re-running any cmdlet on an already-completed state is a no-op with a clear "already done" message.
- **`-WhatIf` everywhere** that mutates state.
- **Structured output.** Every cmdlet returns objects, never just text. Text is for `Write-Host` only.
- **Stderr separation.** External tools (`azcmagent`, `kubectl`, `az`) called via `ProcessStartInfo`, never via `&` or `Invoke-Expression`. Lesson from `AksArc.DeploymentReadiness`.
- **No silent failures.** A check that cannot run produces a `Skipped` result with a reason, never absence.
- **Operates on the *right* identity.** Honest about whether the running identity has the permissions to do the operation. No false-negative RBAC failures (lesson from `AksArc.DeploymentReadiness` v0.8.3).

## 7. Assumptions and constraints

- Target host: Azure Local 23H2 or later, fully Arc-onboarded.
- Target AKS Arc: HybridContainerService stack (NOT the deprecated AksHci/MOC stack).
- The module runs **on a node** by default. It can run from a workstation, but loses the local-data fast paths.
- Kubectl access via the cluster admin or AAD-integrated kubeconfig is required for any AKS-touching workflow.

## 8. What "done" looks like per milestone

See [ROADMAP.md](ROADMAP.md). Each milestone has a single demoable outcome. We do not call a milestone done until that outcome can be reproduced live on the London cluster.
