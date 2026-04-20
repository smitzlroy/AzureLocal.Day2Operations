# Integration tests

Run against a real Azure Local cluster. Skipped by default in CI.

## Required environment

```powershell
$env:AZUREL_LAB_SUBSCRIPTION  = 'fbaf508b-cb61-4383-9cda-a42bfa0c7bc9'   # London
$env:AZUREL_LAB_RESOURCE_GROUP = 'London'
$env:AZUREL_LAB_CLUSTER       = 'London'
$env:AZUREL_LAB_REGION        = 'westeurope'
```

## Running

```powershell
Invoke-Pester -Path .\tests\Integration -Tag Integration
```

Tests that need lab access call `Get-LabContext` (helper, M1) which throws a clear `Inconclusive` if env vars are missing — so the test skips, not fails.
