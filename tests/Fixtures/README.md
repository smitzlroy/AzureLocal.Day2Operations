# Test fixtures

Captured JSON responses from real Azure Local / Arc / AKS Arc systems, anonymised, used by unit tests so they don't need a live cluster.

## Layout (planned, M1)

```
Fixtures/
├── Host/
│   ├── Get-Cluster.json
│   ├── Get-ClusterNode.json
│   └── Get-StoragePool.json
├── Arc/
│   ├── azcmagent-show.json
│   └── machine-arm.json
└── AksArc/
    ├── connectedCluster.json
    └── provisionedClusterInstance.json
```

## Capturing a new fixture

1. On the lab cluster (London), run the equivalent live command and pipe to a JSON file.
2. Run `tools/Invoke-Anonymiser.ps1` (M1) which replaces real subscription IDs, tenant IDs, principal IDs, and machine names with the canonical fake set:
   - Sub:    `00000000-0000-0000-0000-000000000001`
   - Tenant: `00000000-0000-0000-0000-000000000002`
   - RG:     `lab-rg`
   - Cluster: `lab-cluster`
   - Nodes:  `lab-node-1`, `lab-node-2`, ...
3. Manually inspect the diff. Commit only after confirming no real identifiers remain.

## Hard rules

- No real subscription IDs.
- No real tenant IDs.
- No real principal IDs / object IDs.
- No real hostnames except the fake `lab-*` set.
- No SAS tokens, bearer tokens, or any other credential, even expired.
