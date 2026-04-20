# Architecture — AzureLocal.Day2Operations

> Companion to [`SPEC.md`](SPEC.md). This document describes *how* we build what the spec says we build.

## 1. High-level shape

```
┌─────────────────────────────────────────────────────────────┐
│                     Public cmdlets                          │
│  Invoke-AzureLocalNodeMaintenance, Get-StackHealth, ...     │
└─────────────────────────────────────────────────────────────┘
                          │
        ┌─────────────────┼──────────────────┐
        ▼                 ▼                  ▼
   ┌─────────┐      ┌──────────┐       ┌─────────┐
   │  Host   │      │   Arc    │       │ AKS Arc │
   │ adapter │      │ adapter  │       │ adapter │
   └────┬────┘      └─────┬────┘       └────┬────┘
        │                 │                 │
        ▼                 ▼                 ▼
   Failover Cluster   azcmagent         kubectl + ARM
   Storage Spaces     ARM (Hybrid       (HybridContainer
   PowerShell         Compute)           Service)
```

**Three internal adapter layers**, one public cmdlet surface. Adapters are private. They handle the gnarly stuff (process invocation, stderr separation, retries, version skew). Public cmdlets are thin orchestration over adapters.

## 2. Module layout

```
src/
├── AzureLocal.Day2Operations.psd1         # manifest
├── AzureLocal.Day2Operations.psm1         # loader ONLY — no logic here
├── Public/
│   ├── Invoke-AzureLocalNodeMaintenance.ps1
│   ├── Get-AzureLocalStackHealth.ps1
│   └── ...                                  # one function per file
├── Private/
│   ├── Adapters/
│   │   ├── Host/                            # Get-Cluster, S2D, etc.
│   │   ├── Arc/                             # azcmagent + Hybrid Compute ARM
│   │   └── AksArc/                          # kubectl + HybridContainerService ARM
│   ├── Common/
│   │   ├── Invoke-ExternalProcess.ps1       # ProcessStartInfo wrapper
│   │   ├── Get-ApiVersionForUri.ps1         # carried forward from AksArc.DeploymentReadiness
│   │   └── Write-Log.ps1
│   └── Models/
│       └── (PowerShell classes for typed return objects)
└── Classes/                                 # public-facing classes if any
```

**Lessons applied from `AksArc.DeploymentReadiness`:**

| Lesson | How it is applied here |
|---|---|
| 2,800-line `.psm1` was unmanageable | One function per file. `.psm1` is a 30-line dot-source loader. |
| `cmd /c "$exe args"` strips quotes around paths with spaces | Adapters use `[System.Diagnostics.ProcessStartInfo]` exclusively. Direct `&` invocation banned. |
| `-n` does not alias `--name` on every `az` extension | Always pass long-form arg names. Always prefer `--ids`. |
| Per-RP api-version skew | `Get-ApiVersionForUri` ported and extended. |
| `account show` returns `systemAssignedIdentity` for MSI logins | `Resolve-CallerPrincipalId` private function handles this once for everyone. |
| Secrets in commit history are forever | `gitleaks`-style scan in CI plus GitHub push protection plus a hard rule documented in `CONTRIBUTING.md`. |

## 3. Key design decisions (see ADR/ for full records)

- [ADR-0001](ADR/0001-record-architecture-decisions.md): we record decisions in numbered ADRs.
- [ADR-0002](ADR/0002-module-scope-azure-local-and-aks-arc.md): the module covers Azure Local AND AKS Arc together, not one or the other.
- [ADR-0003](ADR/0003-one-function-per-file.md): we use one function per file.
- [ADR-0004](ADR/0004-process-invocation-pattern.md): all external process calls go through `Invoke-ExternalProcess`.
- [ADR-0005](ADR/0005-pester-fixture-strategy.md): integration tests are opt-in; unit tests use captured JSON fixtures.

## 4. Testing strategy

| Tier | Where | When | Needs |
|---|---|---|---|
| **Unit** | `tests/Unit/` | Every PR (CI) | Pure logic. Mocks. Captured fixtures from `tests/Fixtures/`. Runs on Linux GH-hosted runners. |
| **Integration** | `tests/Integration/` | Manual / nightly on a self-hosted runner | Real London cluster. Tagged `-Tag Integration`. Skipped by default. |
| **PSScriptAnalyzer** | All `.ps1` files | Every PR (CI) | Settings in `tests/PSScriptAnalyzerSettings.psd1`. Errors fail the build. |

**No live calls in unit tests, ever.** A unit test that calls `az` is reclassified as an integration test on first contact.

## 5. Compatibility matrix

| Surface | Supported | Notes |
|---|---|---|
| PowerShell 5.1 | ✅ | Default on Azure Local Server Core. Primary target. |
| PowerShell 7.4+ | ✅ | Workstation use. Preferred for fleet operations. |
| Windows Server 2022 / Azure Local 23H2+ | ✅ | Tested target. |
| Linux | ⚠️ | Module loads, but most cmdlets need `Get-Cluster`, `azcmagent.exe`. Treated as best-effort. |

## 6. Versioning

SemVer. Public cmdlet signature changes bump major. New cmdlets bump minor. Bug fixes bump patch.

Pre-1.0 is "anything can change". 1.0 ships when the [SPEC](SPEC.md#5-success-criteria-for-v10) success criteria are met.
