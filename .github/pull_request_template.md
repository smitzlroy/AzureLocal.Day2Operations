<!-- Thanks for contributing. Fill in every section. -->

## What this PR does

<!-- One sentence. -->

## Why

<!-- Link to the issue / SPEC section / milestone. PRs without a documented reason will be asked to add one. -->

Fixes # / Refs #

## Checklist

- [ ] My change fits the SPEC and an active ROADMAP milestone
- [ ] I have read the relevant ADRs and am not silently overturning one (if I am, I have written ADR-XXXX proposing supersession)
- [ ] One function per file (ADR-0003)
- [ ] External processes go through `Invoke-ExternalProcess` (ADR-0004)
- [ ] Public cmdlets have comment-based help (`.SYNOPSIS`, `.EXAMPLE`, `.OUTPUTS`)
- [ ] Public cmdlets that mutate state support `-WhatIf` and `-Confirm`
- [ ] Pester unit tests added or updated
- [ ] Integration tests added or updated for new public cmdlets
- [ ] CHANGELOG.md updated under `[Unreleased]`
- [ ] No secrets, real subscription IDs, or real principal IDs in tests or fixtures
- [ ] PSScriptAnalyzer is clean

## How I tested this

<!-- Local Pester run output (paste). Lab integration run if applicable. -->
