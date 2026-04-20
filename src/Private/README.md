# Private functions

Internal helpers. Not exported. Organised by area:

- `Adapters/Host/`   — Failover Cluster, Storage Spaces, Hyper-V
- `Adapters/Arc/`    — `azcmagent`, Microsoft.HybridCompute ARM
- `Adapters/AksArc/` — `kubectl`, Microsoft.HybridContainerService ARM
- `Common/`          — `Invoke-ExternalProcess`, logging, config helpers
- `Models/`          — typed return classes

One function per file. See [ADR-0003](../../docs/ADR/0003-one-function-per-file.md).
