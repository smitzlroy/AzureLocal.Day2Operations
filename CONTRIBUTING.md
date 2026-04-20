# Contributing to AzureLocal.Day2Operations

Thanks for your interest. Read this first — it'll save us both time.

## Before you start

1. **Read [`docs/SPEC.md`](docs/SPEC.md).** If your change is out of scope per §4, the answer is no.
2. **Read [`docs/ROADMAP.md`](docs/ROADMAP.md).** Make sure your change fits an active milestone.
3. **Check existing ADRs.** If you are about to argue against a documented decision, write an ADR proposing supersession rather than just opening a PR.

## Development setup

```powershell
git clone https://github.com/smitzlroy/AzureLocal.Day2Operations.git
cd AzureLocal.Day2Operations
Install-Module Pester -MinimumVersion 5.5 -Scope CurrentUser -Force
Install-Module PSScriptAnalyzer -Scope CurrentUser -Force
Import-Module .\src\AzureLocal.Day2Operations.psd1 -Force
```

## Running tests

```powershell
# Unit tests only (default; what CI runs)
Invoke-Pester -Path .\tests\Unit -Output Detailed

# Integration tests (needs lab env vars set; runs against a real cluster)
$env:AZUREL_LAB_SUBSCRIPTION = '<sub-id>'
$env:AZUREL_LAB_RESOURCE_GROUP = '<rg>'
$env:AZUREL_LAB_CLUSTER = '<cluster-name>'
Invoke-Pester -Path .\tests\Integration -Tag Integration -Output Detailed

# Lint
Invoke-ScriptAnalyzer -Path .\src -Recurse -Settings .\tests\PSScriptAnalyzerSettings.psd1
```

## Code rules

These are not preferences. They are enforced by CI and by review.

1. **One function per file.** ADR-0003.
2. **No direct external process invocation.** Use `Invoke-ExternalProcess`. ADR-0004.
3. **No secrets in commits, ever.** GitHub secret scanning + push protection are on for this repo. If you bypass them, your PR will be rejected. The lesson is `AksArc.DeploymentReadiness` history.
4. **Every public cmdlet supports `-WhatIf` if it mutates state.**
5. **Every public cmdlet returns an object.** No `Write-Host` for output, only for status messaging.
6. **Comment-based help on every public cmdlet.** Including `.SYNOPSIS`, `.EXAMPLE`, and `.OUTPUTS`.
7. **PSScriptAnalyzer must pass with zero errors.** Warnings allowed only with an `# justification:` comment on the same line.
8. **Pester unit tests required for every new function.** Integration tests required for every new public cmdlet.

## Commit messages

Conventional Commits. Examples:

```
feat(maintenance): add Invoke-AzureLocalNodeMaintenance with safe drain
fix(adapters/arc): handle azcmagent versions that return connectionType under .gateway
docs(adr): record decision to use one-function-per-file
chore(ci): pin Pester to 5.5
```

## Pull request workflow

1. Branch from `main`. Name: `feat/<short>` / `fix/<short>` / `docs/<short>`.
2. Open a draft PR early. PR description must reference the milestone and link to the relevant section of SPEC.
3. Make sure the PR template's checklist is complete.
4. Mark ready for review when CI is green.
5. Squash-merge to `main`.

## Reporting issues

Use the issue templates. For bugs, include the output of `Get-AzureLocalDay2OpsDiagnostic` (M1+).

## Reporting security issues

See [`SECURITY.md`](SECURITY.md). Do **not** open a public issue for a security report.
