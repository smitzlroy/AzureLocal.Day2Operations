@{
    RootModule        = 'AzureLocal.Day2Operations.psm1'
    ModuleVersion     = '0.0.1'
    GUID              = 'a8f3c5d2-1b4e-47e3-9c2d-8a6f1e0b3d4c'
    Author            = 'smitzlroy'
    CompanyName       = 'Adaptive Cloud Lab'
    Copyright         = '(c) smitzlroy. MIT License.'
    Description       = 'Day-2 operations for Azure Local and AKS Arc: safe node maintenance, rolling fleet updates, certificate rotation, storage health, and patch orchestration.'
    PowerShellVersion = '5.1'
    FunctionsToExport = @()
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
    PrivateData       = @{
        PSData = @{
            Tags         = @('AzureLocal','AzureStackHCI','AKSArc','AKS','Arc','Day2','Operations','Maintenance','Patching','Health')
            LicenseUri   = 'https://github.com/smitzlroy/AzureLocal.Day2Operations/blob/main/LICENSE'
            ProjectUri   = 'https://github.com/smitzlroy/AzureLocal.Day2Operations'
            ReleaseNotes = 'M0 — repository scaffolding. No working cmdlets in this version. See ROADMAP.md.'
        }
    }
}
