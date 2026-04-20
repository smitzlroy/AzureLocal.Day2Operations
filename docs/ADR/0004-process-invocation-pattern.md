# ADR-0004: All external process invocation goes through one wrapper

- **Status:** Accepted
- **Date:** 2026-04-20
- **Deciders:** smitzlroy

## Context

`AksArc.DeploymentReadiness` accumulated three different ways of calling `az`, `azcmagent`, and `kubectl`:

1. `& cmd /c "$exe args"` — silently stripped quotes around `C:\Program Files (x86)\…`. Took two release cycles to find.
2. Direct `&` invocation — merged stderr into stdout, polluting JSON parsing.
3. `[System.Diagnostics.ProcessStartInfo]` — correct, but only used in some places.

The pattern matters because every adapter in this module shells out to something.

## Decision

Every external process call in this module goes through one private function `Invoke-ExternalProcess` (under `src/Private/Common/`).

The wrapper:
- Uses `[System.Diagnostics.ProcessStartInfo]` always.
- Captures stdout and stderr separately.
- Returns a typed object: `[ExternalProcessResult]` with `ExitCode`, `Stdout`, `Stderr`, `Duration`, `Command`.
- Never throws on non-zero exit. Callers decide.
- Has an opt-in `-ParseJson` switch that runs `ConvertFrom-Json` on stdout and surfaces parse errors clearly.
- Logs the redacted command (no secrets) at `Verbose` level.

Direct `&` invocation of external binaries is **banned by PSScriptAnalyzer rule** in this repo (custom rule under `tests/PSScriptAnalyzerRules/`).

## Consequences

**Good:** one place to fix process bugs. Stderr never pollutes JSON. Quoting handled once.

**Bad:** small overhead per call. Negligible.

**Neutral:** a few cmdlets that just want a single line of output (e.g. `azcmagent config get connection.type`) need three lines of wrapper boilerplate. Acceptable.

## Alternatives considered

- **Per-tool wrappers** (`Invoke-Az`, `Invoke-AzCmAgent`, `Invoke-Kubectl`). Considered, may be added on top of `Invoke-ExternalProcess` for ergonomics. The base wrapper stays mandatory.
- **PSReadLine / Start-Process / Start-Job.** Rejected — each has subtle issues with stderr capture and large-output buffering.
