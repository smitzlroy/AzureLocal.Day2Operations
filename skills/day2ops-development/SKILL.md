---
name: day2ops-development
description: |
  Use when contributing to or modifying AzureLocal.Day2Operations. Captures lessons
  carried forward from AksArc.DeploymentReadiness so we don't repeat them.
  WHEN: editing src/ in AzureLocal.Day2Operations, adding a public cmdlet, calling
  external processes (az / azcmagent / kubectl), writing Pester tests for this
  module, resolving an MSI principalId, dealing with Azure RP api-version skew,
  designing return shapes for cmdlets in this module.
---

# Skill: AzureLocal.Day2Operations development

This skill encodes lessons from `AksArc.DeploymentReadiness` v0.7–0.8 so we don't relearn them. Read fully before changing code.

## 1. Always read SPEC and ROADMAP first

`docs/SPEC.md` is the source of truth. `docs/ROADMAP.md` says what milestone we are in. If a proposed change is out of scope per SPEC §4, the answer is no — do not write the code.

## 2. One function per file (ADR-0003)

- Public cmdlets in `src/Public/<Verb>-<Noun>.ps1`.
- Private helpers in `src/Private/<area>/<Verb>-<Noun>.ps1`.
- File name must match function name exactly.
- The `.psm1` is a loader. Putting business logic there will be rejected in review.

## 3. External processes (ADR-0004) — never call az / kubectl / azcmagent directly

Always use `Invoke-ExternalProcess` (M1, under `src/Private/Common/`). Direct `&` and `cmd /c` are banned. The lessons paid for this rule:

- `& cmd /c "$exe args"` strips quotes around `C:\Program Files (x86)\…\az.cmd`.
- `& $exe args` merges stderr into stdout, breaking `ConvertFrom-Json`.
- `Invoke-Expression` is a security smell and PSScriptAnalyzer flags it.

`Invoke-ExternalProcess` uses `[System.Diagnostics.ProcessStartInfo]`, returns a typed result with separate `Stdout`/`Stderr`/`ExitCode`/`Duration`, and never throws on non-zero exit. Callers decide.

## 4. Per-RP api-version skew is real

Azure Resource Manager doesn't have one global "current" api-version. In westeurope on Azure Local, `Microsoft.ResourceConnector/appliances` requires `2022-10-27` and `Microsoft.ExtendedLocation/customLocations` requires `2021-08-15`. The "newest" version is registered region-by-region.

Rule: if you add an `Invoke-AzRestCall` call to a new RP, look up the supported api-versions for that region first (`az provider show -n <ns> --query "resourceTypes[?resourceType=='<rt>'].apiVersions[]"`) and add the chosen version to the `ApiVersionMap`. Do not assume the global default works.

## 5. MSI logins return a useless `user.name`

When `az login --identity` is used (the default on Arc-onboarded Azure Local nodes), `az account show` returns `user.name = "systemAssignedIdentity"`. That string is **not a valid `--assignee`** value — most cmdlets that take an assignee will fail with a non-obvious "graph lookup failed" error.

To resolve to a real principalId:

```powershell
$machineUri = "/subscriptions/$sub/resourceGroups/$rg/providers/Microsoft.HybridCompute/machines/$machineName"
$machine = Invoke-AzRestCall -Uri $machineUri  # uses correct api-version automatically
$principalId = $machine.identity.principalId
```

Wrap this in `Resolve-CallerPrincipalId` (private helper, M1) so every gate uses the same logic.

## 6. CLI extension argument aliases are inconsistent

`az stack-hci-vm network lnet show` rejects `-n` even though `az vm show` accepts it. Always use long-form names (`--name`, `--resource-group`) and prefer `--ids <full-arm-id>` when the calling context already has the id. This avoids a class of bugs that only shows up on specific extension versions.

## 7. Return objects, never strings

Every public cmdlet returns a typed object. Define a class in `src/Private/Models/` (PowerShell 5.1 supports `class`). `Write-Host` is for status messages only and must use `Write-Information -InformationAction Continue` if it needs to be capturable.

## 8. `-WhatIf` is mandatory for state-changing cmdlets

`SupportsShouldProcess` plus `$PSCmdlet.ShouldProcess(...)` around every mutation. Untested in `-WhatIf` mode = the change should not merge.

## 9. Pester tests (ADR-0005)

- Unit tests under `tests/Unit/`. No live calls. Mock externals using captured fixtures from `tests/Fixtures/`.
- Integration tests under `tests/Integration/` with `-Tag Integration`. Skipped by default. Need the lab env vars from `tests/Integration/README.md`.
- Do not add `[CmdletBinding()]` calls into a test file that calls live Azure unless tagged `Integration`.

## 10. Secrets are forever in git history

GitHub push protection is on. If a secret slips past it, do **not** just delete it in the next commit — rewrite history (`git filter-repo`) and rotate the secret. The PSGallery API key is in our `AksArc.DeploymentReadiness` history because of an earlier mistake; we will not repeat that here.

## 11. Idempotency

Every cmdlet must be safe to re-run on a state where the work is already done. The expected behaviour is "no-op with a clear 'already done' message", not "throw" and not "do it again silently".

## 12. Don't reinvent first-party tooling

We **wrap** Cluster-Aware Updating, Azure Update Manager, `Send-DiagnosticData`, `azcmagent`. We do not reimplement them. If a feature request would re-implement a Microsoft tool, the answer is to add value on top, not replace.
