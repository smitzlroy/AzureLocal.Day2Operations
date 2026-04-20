# Security Policy

## Reporting a vulnerability

**Do not open a public GitHub issue for security reports.**

Email: **security@adaptivecloudlab.com** with:
- A clear description of the issue
- Steps to reproduce
- Affected version(s)
- Your proposed remediation if you have one

We will acknowledge within 5 working days and aim for a fix or mitigation within 30 days for confirmed issues. Coordinated disclosure preferred — let us ship a fix before public discussion.

## Supported versions

Pre-1.0: only the latest tagged release on `main` is supported. Once we hit 1.0 we will publish a proper support window here.

## What is in scope

- Vulnerabilities in module code that could lead to credential exposure, privilege escalation, or unintended cluster mutation.
- Insecure defaults.
- Insufficient validation of input that flows to `az`, `kubectl`, or process invocation.

## What is not in scope

- Vulnerabilities in upstream tools we wrap (`az`, `kubectl`, `azcmagent`, PowerShell itself). Report those upstream.
- Issues that require an attacker to already have administrative access to the Azure Local node — at that point the cluster is already compromised by every meaningful definition.

## Secret hygiene

GitHub secret scanning and push protection are enabled for this repo. Do not push secrets. If you accidentally do, contact us immediately — we will rewrite history and rotate.
