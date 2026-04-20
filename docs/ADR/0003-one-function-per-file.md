# ADR-0003: One function per file

- **Status:** Accepted
- **Date:** 2026-04-20
- **Deciders:** smitzlroy

## Context

`AksArc.DeploymentReadiness.psm1` reached ~2,800 lines in a single file. It became hard to navigate, hard to review (line-context noise in PR diffs), and hard to test in isolation. Renaming a private function required reading several screens of context to confirm uniqueness.

## Decision

Every public and private function lives in its own `.ps1` file in `src/Public/` or `src/Private/<area>/`. The file name matches the function name exactly, including verb-noun casing.

`src/AzureLocal.Day2Operations.psm1` is a loader only. It dot-sources every `.ps1` under `src/Public/` and `src/Private/` and exports only what the manifest declares. No business logic in `.psm1`.

## Consequences

**Good:** one function, one file, one Pester test file. PR diffs show only what changed. Renames are a single-file rename. Function-level git history is meaningful.

**Bad:** ~50 small files instead of one big one. Mitigated by clear directory structure (see [ARCHITECTURE](../ARCHITECTURE.md#2-module-layout)).

**Neutral:** small load-time cost from many file reads on `Import-Module`. Measured at <50ms on a node — irrelevant for an ops module.

## Alternatives considered

- **Status quo from the predecessor module** (one big `.psm1`). Rejected for the reasons in Context.
- **Group by feature area, multiple functions per file.** Rejected: same problem at smaller scale, plus arbitrary grouping decisions to argue about.
- **PowerShell module compilation (PSM1Build, ModuleBuilder).** Considered. Adds a build step and dual representation (source vs. shipped). Defer until we feel pain from the simple approach. Recordable as a future ADR if we change.
